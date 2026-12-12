{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [ ./default.nix ];

  ldryt-infra.pi.mcpServers.playwright = {
    command = lib.getExe pkgs.playwright-mcp;
    args = [
      "--headless"
      "--isolated"
      "--sandbox"
      "--output-dir"
      "${config.xdg.cacheHome}/playwright-mcp"
      "--config"
      (pkgs.writeText "playwright-mcp-config.json" (
        builtins.toJSON {
          browser.launchOptions.chromiumSandbox = true;
        }
      ))
    ];
    description = "Open specific pages to verify their contents or interact with them.";
    exposure = "deferred";
    toolExposure = {
      "*" = "hidden";
    }
    // lib.genAttrs [
      "browser_click"
      "browser_close"
      "browser_fill_form"
      "browser_find"
      "browser_hover"
      "browser_navigate"
      "browser_navigate_back"
      "browser_press_key"
      "browser_select_option"
      "browser_snapshot"
      "browser_tabs"
      "browser_take_screenshot"
      "browser_type"
      "browser_wait_for"
    ] (_: "deferred");
  };

  xdg.configFile."user-tmpfiles.d/playwright-mcp.conf".text = ''
    d "${config.xdg.cacheHome}/playwright-mcp" 0700 - - 7d -
  '';
}
