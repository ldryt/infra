{ pkgs, ... }:
{
  imports = [
    ../mcp/playwright.nix
    ../packages/web-search
    ../tools/capture-url.nix
  ];

  home.packages = [
    pkgs.curl
    pkgs.git
  ];

  home.file.".pi/agent/skills/check-sources/SKILL.md".text = ''
    ---
    name: check-sources
    description: Use to verify facts against sources outside the project.
    ---

    A supplied URL MUST be checked directly. Otherwise, `web_search` SHOULD be used to find the original source.
    Open the original source before relying on a search result.
    The answer SHOULD link to the sources used and say what remains unverified.

    ## Web

    - Use `curl` for API calls and status checks.
    - Use `pi-capture-url <URL>` to keep a copy of a static source.
    - Use Playwright when the page needs rendering or interaction.

    ## Repositories

    Repositories MAY be cloned, checked out, or downloaded into a session subfolder from `pi-task-dir repo-<label>`.
  '';
}
