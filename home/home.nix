{ lib, pkgs, ... }:

let
  vars = import ./profile-vars.nix { inherit pkgs; };
  languages = vars.languages;
  noteriv = pkgs.callPackage ./packages/noteriv.nix { };

  languagePackages = lib.unique (
    builtins.concatLists (
      builtins.map (language: language.packages or [ ]) (builtins.attrValues languages)
    )
  );
in
{
  # Import your individual modular program configs explicitly
  imports = [
    ./packages/fastfetch.nix
    ./packages/foot.nix
    ./packages/git.nix
    ./packages/helix.nix
    ./packages/yazi.nix
    ./packages/zed.nix
    ./packages/zsh.nix
    ./niri/niri.nix
  ];

  # Basic packages you want available in your user environment globally
  home.packages =
    [ noteriv ]
    ++ (with pkgs; [
      nerd-fonts.jetbrains-mono
      kdePackages.breeze
      firefox
      _7zz
      steam

      fd
      dust
      duf
      ripgrep
      eza
      bat
      wl-clipboard
    ])
    ++ languagePackages;

  xdg.userDirs = {
    enable = true;
    createDirectories = true;
  };

  # Let Home Manager manage itself and your profile
  programs.home-manager.enable = true;
}
