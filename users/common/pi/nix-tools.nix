{
  home.file.".pi/agent/skills/nix-tools/SKILL.md".text = ''
    ---
    name: nix-tools
    description: Use when a command is missing or you need the project's dev shell.
    ---

    Use tools that are already installed. Only evaluate Nix files and flakes you trust.

    - In a project with a dev shell, run the command with `nix develop -c <command>`. Use `nix develop .#<shell> -c <command>` for a named shell.
    - For a one-off command that needs a package on `PATH`, use `nix shell nixpkgs#<package> -c <command>`.
    - To run an app directly, use `nix run nixpkgs#<app> -- <args>`.
  '';
}
