{
  lib,
  pkgs,
  ...
}:
{
  programs.git = {
    enable = true;
    lfs.enable = true;
    settings = {
      user = {
        name = "akazdayo";
        email = "me@odango.app";
        signingKey = "~/.ssh/id_ed25519_sk_rk.pub";
      };
      init = {
        defaultBranch = "main";
      };
      lfs."customtransfer.xet" = {
        path = "git-xet";
        args = "transfer";
        concurrent = true;
      };
      commit = {
        gpgsign = true;
      };
      gpg = {
        format = "ssh";
      }
      // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
        ssh = {
          program = "/opt/homebrew/bin/ssh-keygen";
        };
      };
      core = lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
        sshCommand = "/opt/homebrew/bin/ssh";
      };
    };
  };
}
