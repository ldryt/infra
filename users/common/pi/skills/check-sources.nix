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

    Use `web_search` to find source links. Its generated summary MUST NOT be
    used as evidence, even if it cites sources.

    Supplied URLs MUST be opened directly. Read the relevant part of the
    original source before relying on it. Passing a URL to `web_search` does
    not count as opening it.

    The answer SHOULD link to the sources consulted.

    The answer SHOULD identify claims that remain unverified.

    ## Web

    - Playwright SHOULD be used for HTML pages. Find it with `tool_search`.
    - Use `curl` for API requests and HTTP status checks.
    - Use `pi-capture-url <URL>` to save a copy of a static page.

    ## Repositories

    Source code SHOULD be inspected with `read` and `grep`, not `curl`.

    Repositories MAY be cloned, checked out, or downloaded into a session
    subfolder created with `pi-task-dir repo-<label>`.
  '';
}
