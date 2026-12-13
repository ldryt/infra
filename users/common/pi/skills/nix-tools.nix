{
  home.file.".pi/agent/skills/nix-tools/SKILL.md".text = ''
    ---
    name: nix-tools
    description: Use when a tool is missing or a command needs a project environment.
    ---

    ## Project environment

    Commands that need a project environment MUST run in its dev shell or an
    equivalent environment.

    - Default shell: `nix develop -c <command> [args]`
    - Named shell: `nix develop .#<shell> -c <command> [args]`

    ## Standalone tools

    Use installed tools directly when no project environment is needed.

    - If a tool is missing, use `nix shell <installable>... -c <command> [args]`.
    - To run a packaged app once, use `nix run <installable> -- [args]`.
  '';
}
