{
  home.file.".pi/agent/skills/nix-tools/SKILL.md".text = ''
    ---
    name: nix-tools
    description: Use when a command is missing or a task needs the project's dev shell.
    ---

    Installed tools MAY be used directly. Only trusted tools and Nix inputs are allowed.

    Commands that need the project environment MUST run in its dev shell or equivalent. For Nix, use `nix develop -c <command>`, or `nix develop .#<shell> -c <command>` for a named shell.

    Use `nix shell <installable>...` to put packages on `PATH`. Add `-c <command> [args]` to run a command in that environment.
    Use `nix run <installable> -- [args]` to run a package or app without opening a shell.
  '';
}
