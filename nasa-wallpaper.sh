mode="${1:-fetch}"

pictures="${XDG_PICTURES_DIR:-$HOME/Pictures}/nasa"
state="${XDG_STATE_HOME:-$HOME/.local/state}/nasa-wallpaper"
current="$pictures/current.jpg"
wal_json="$HOME/.cache/wal/colors.json"
apod_url="${NASA_APOD_URL:-https://science.nasa.gov/wp-json/wp/v2/apod-basic}"
min_w="${NASA_MIN_WIDTH:-2560}"
min_h="${NASA_MIN_HEIGHT:-1440}"
max_tries=8
keep=30

mkdir -p "$pictures" "$state"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

log() { printf '[nasa-wallpaper] %s\n' "$*" >&2; }

api_key="${NASA_API_KEY:-}"
key_file="$HOME/.config/nasa-wallpaper/api-key"
if [ -z "$api_key" ] && [ -r "$key_file" ]; then
  api_key="$(tr -d '[:space:]' < "$key_file")"
fi
api_key="${api_key:-DEMO_KEY}"

ensure_hypr_env() {
  export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"

  if [ -z "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] &&
     [ -d "$XDG_RUNTIME_DIR/hypr" ]; then
    local socket
    socket="$(find "$XDG_RUNTIME_DIR/hypr" \
      -mindepth 2 -maxdepth 2 -type s -name .socket.sock \
      -print -quit 2>/dev/null || true)"

    if [ -n "$socket" ]; then
      local signature
      signature="$(basename "$(dirname "$socket")")"
      export HYPRLAND_INSTANCE_SIGNATURE="$signature"
    fi
  fi
}

pick_candidates() {
  local json
  json="$(curl -fsS --retry 5 --retry-delay 10 --retry-all-errors --max-time 90 \
    "$apod_url?api_key=$api_key&count=25")"
  jq -r --arg allow "${NASA_ALLOW_COPYRIGHTED:-1}" '
    (if type == "array" then .[] else empty end)
    | select(.media_type == "image" and ((.hdurl // .url // "") != ""))
    | select($allow == "1" or ((.copyright // "") == ""))
    | [(.hdurl // .url), (.title // "Untitled"), (.date // ""), ((.copyright // "NASA") | gsub("\n"; " "))]
    | @tsv' <<<"$json" | shuf
}

fetch() {
  local url title date credit dims w h px
  local best_px=0 best_title="" best_date="" best_credit="" tries=0

  while IFS=$'\t' read -r url title date credit; do
    tries=$((tries + 1))
    if [ "$tries" -gt "$max_tries" ]; then break; fi
    log "candidate $tries: $title"

    if ! curl -fsSL --retry 3 --retry-delay 5 --max-time 300 -o "$work/cand" "$url"; then
      continue
    fi
    if ! dims="$(magick identify -format '%w %h' "$work/cand[0]" 2>/dev/null)"; then
      continue
    fi
    read -r w h <<<"$dims"
    if [ "$w" -le "$h" ]; then
      log "  skipping portrait image (${w}x${h})"
      continue
    fi
    log "  ${w}x${h}"

    px=$((w * h))
    if [ "$px" -gt "$best_px" ]; then
      mv -f "$work/cand" "$work/best"
      best_px="$px"
      best_title="$title"
      best_date="$date"
      best_credit="$credit"
    fi
    if [ "$w" -ge "$min_w" ] && [ "$h" -ge "$min_h" ]; then
      break
    fi
  done < <(pick_candidates)

  if [ "$best_px" -eq 0 ]; then
    log "no usable image found; keeping the current wallpaper"
    return 1
  fi

  local stamp
  stamp="$(date +%F-%H%M%S)"
  magick "$work/best[0]" -auto-orient -background '#000000' -alpha remove -alpha off \
    -resize '3840x2160>' -strip -quality 93 "$pictures/$stamp.jpg"
  ln -sf "$stamp.jpg" "$current"

  printf '%s\n' "$best_title" > "$state/title"
  jq -n --arg title "$best_title" --arg date "$best_date" --arg credit "$best_credit" \
    '{title: $title, apod_date: $date, credit: $credit}' > "$state/current.json"

  find "$pictures" -maxdepth 1 -name '20*.jpg' -printf '%T@ %p\n' \
    | sort -rn | tail -n +"$((keep + 1))" | cut -d' ' -f2- \
    | xargs -r -d '\n' rm --

  log "saved $stamp.jpg (${best_title})"
}

apply_wallpaper() {
  local img="$1" swaybg_bin
  local -a old=()

  swaybg_bin="$(command -v swaybg)" || {
    log "swaybg is not installed or not in PATH"
    return 1
  }

  ensure_hypr_env

  if [ -z "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
    log "Hyprland IPC socket not found"
    return 1
  fi

  mapfile -t old < <(pgrep -x swaybg || true)

  if hyprctl dispatch "hl.dsp.exec_cmd([[$swaybg_bin -i '$img' -m fill]])" >/dev/null 2>&1; then
    sleep 1
    if [ "${#old[@]}" -gt 0 ]; then
      kill "${old[@]}" 2>/dev/null || true
    fi
  else
    log "Hyprland rejected the wallpaper launch command"
    return 1
  fi
}

apply_borders() {
  if [ ! -r "$wal_json" ]; then return 0; fi

  local c4 c5 c8

  c4="$(jq -r '.colors.color4' "$wal_json" | tr -d '#')"
  c5="$(jq -r '.colors.color5' "$wal_json" | tr -d '#')"
  c8="$(jq -r '.colors.color8' "$wal_json" | tr -d '#')"

  if [[ ! "$c4$c5$c8" =~ ^[[:xdigit:]]{18}$ ]]; then
    log "Invalid Pywal colours; cannot update borders"
    return 0
  fi

  ensure_hypr_env

  if [ -z "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
    log "Hyprland IPC socket not found; cannot update borders"
    return 0
  fi

  hyprctl eval "hl.config({ general = { col = { active_border = { colors = {'rgba(${c4}ee)', 'rgba(${c5}ee)'}, angle = 45 }, inactive_border = 'rgba(${c8}66)' } } })" >/dev/null 2>&1 || {
    log "Could not update Hyprland border colours"
    return 1
  }
}

retheme() {
  if ! wal -i "$current" -n -q -e; then
    log "pywal failed to build a palette from $current"
    return 0
  fi
  apply_borders
  pkill -USR2 -x 'waybar|\.waybar-wrapped' || true
}

make_fallback() {
  log "no wallpaper cached yet; using a plain gradient until the first download"
  magick -size 2560x1440 'radial-gradient:#2b2552-#04050d' "$pictures/fallback.jpg"
  ln -sf fallback.jpg "$current"
}

case "$mode" in
  fetch)
    if fetch; then
      apply_wallpaper "$current"
      retheme
    else
      exit 1
    fi
    ;;
  restore)
    if [ ! -e "$current" ]; then
      make_fallback
      systemctl --user start --no-block nasa-wallpaper.service || true
    fi
    apply_wallpaper "$current"
    retheme
    ;;
  borders)
    apply_borders
    ;;
  *)
    log "usage: nasa-wallpaper [fetch|restore|borders]"
    exit 2
    ;;
esac
