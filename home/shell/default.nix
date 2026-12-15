{
  lib,
  pkgs,
  ...
}: {
  imports = [./zellij.nix ./git.nix ./tmux.nix ./maki.nix];
  home.packages = [pkgs.pi pkgs.semble];
  home.file.".pi/agent/skills/protocol-review/SKILL.md".source = ./pi/skills/protocol-review/SKILL.md;
  home.file.".config/linear/linear.toml" = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    source = ../../.linear.toml;
  };

  programs.codex = {
    enable = true;
    package = pkgs.codex;
  };

  programs.nushell = {
    enable = true;
    loadSessionVariables = false;
    configFile.source = ./config.nu;
    environmentVariables.SHELL = "nu";
    envFile.source = ./env.nu;
    shellAliases.vi = "nvim";
    shellAliases.vim = "nvim";
    shellAliases.cat = "bat";
  };

  programs.bat.enable = true;
  programs.ripgrep.enable = true;

  programs.atuin = {
    enable = true;
    enableNushellIntegration = false;
    settings = builtins.fromTOML (builtins.readFile ./atuin.toml);
  };

  programs.nushell.extraConfig = lib.mkOrder 2000 ''
    source ${
      pkgs.runCommand "atuin-nushell-config.nu" {
        nativeBuildInputs = [pkgs.writableTmpDirAsHomeHook];
      } ''
        ${lib.getExe pkgs.atuin} init nu | awk '
          /name: atuin/ {
            count++
            sub("name: atuin", "name: atuin-" count)
          }
          { print }
        ' > "$out"
      ''
    }
    source ${./completions.nu}
    ${lib.optionalString pkgs.stdenv.hostPlatform.isDarwin ''
      $env.PATH = ($env.PATH | append '/opt/homebrew/bin' | append ($env.HOME | path join '.local' 'bin'))
    ''}
  '';

  programs.starship = {
    enable = true;
    enableNushellIntegration = true;
    settings = builtins.fromTOML (builtins.readFile ./starship.toml);
  };

  programs.direnv = {
    enable = true;
    enableNushellIntegration = true;
  };

  programs.fd.enable = true;

  programs.eza = {
    enable = false;
    enableNushellIntegration = true;
  };

  programs.carapace = {
    enable = true;
    enableNushellIntegration = true;
  };
}
