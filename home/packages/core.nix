{
  inputs,
  pkgs,
  pkgs-unstable,
  lib,
  hostMeta,
  ...
}:
let
  isDesktop = hostMeta.platform == "nixos" && hostMeta.role == "desktop";
  isLinux = pkgs.stdenv.hostPlatform.isLinux;
in
{
  xdg.configFile."iets/iets.toml".text = ''
    build-gc-root = false
  '';

  home.packages =
    (with pkgs; [
      comma
      vim
      nixd
      nil
      alejandra
      nixfmt
      fastfetch
      tree
      jq
      wget
      lazygit
      gh
      attic-client
      nmap
      dig
    ])
    ++ lib.optionals isLinux [ pkgs.tailscale ]
    ++ [
      inputs.iets.packages.${hostMeta.system}.default
      pkgs-unstable.git-xet
      pkgs-unstable.wakatime-cli
      (if isDesktop then pkgs.btop-cuda else pkgs.btop)
    ];
}
