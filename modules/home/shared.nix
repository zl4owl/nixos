{ config, lib, pkgs }:

let
  home = config.home.homeDirectory;
  wal = "${home}/.cache/wal";
  font = "JetBrainsMono Nerd Font";

  wal-pkg = pkgs.pywal16.overrideAttrs (old: {
    makeWrapperArgs = [
      "--prefix"
      "PATH"
      ":"
      (lib.makeBinPath [ pkgs.imagemagick ])
    ];
  });

  nasa-wallpaper = pkgs.writeShellApplication {
    name = "nasa-wallpaper";
    runtimeInputs = with pkgs; [
      coreutils
      findutils
      curl
      gh
      jq
      imagemagick
      wal-pkg
      swaybg
      hyprland
      procps
      systemd
    ];
    text = builtins.readFile ../../nasa-wallpaper.sh;
  };

  pyEnv = pkgs.python3.withPackages (ps: with ps; [
    numpy
    scipy
    pandas
    matplotlib
    seaborn
    sympy
    statsmodels
    scikit-learn
    networkx
    ipython
    jupyterlab
  ]);

  rEnv = pkgs.rWrapper.override {
    packages = with pkgs.rPackages; [
      tidyverse
      data_table
      rmarkdown
      knitr
      languageserver
    ];
  };

  tex = pkgs.texliveSmall.withPackages (ps: with ps; [
      scheme-medium
      collection-latexextra
      collection-mathscience
      collection-bibtexextra
      collection-fontsextra
      collection-publishers
      latexmk
      biber
  ]);

in
{
  inherit home wal font wal-pkg nasa-wallpaper pyEnv rEnv tex;
}
