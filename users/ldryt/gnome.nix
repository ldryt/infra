{ pkgs, ... }:
{
  home.file.".face".source = ./face.png;

  xdg.configFile."autostart/convey-autostart.desktop".source =
    "${pkgs.convey}/share/applications/convey-autostart.desktop";

  xdg.terminal-exec = {
    enable = true;
    settings.GNOME = [ "com.mitchellh.ghostty.desktop" ];
  };

  dconf = {
    enable = true;
    settings = {
      "com/github/stunkymonkey/nautilus-open-any-terminal".terminal = "ghostty";
      "net/donnybeelo/Convey".run-in-background = true;
      "org/gnome/desktop/peripherals/touchpad" = {
        tap-to-click = true;
        two-finger-scrolling-enabled = true;
      };
      "org/gnome/desktop/interface" = {
        color-scheme = "prefer-dark";
        enable-hot-corners = true;
      };
      "org/gnome/mutter" = {
        edge-tiling = true;
        dynamic-workspaces = true;
      };
      "org/gnome/desktop/search-providers" = {
        disabled = [
          "org.gnome.clocks.desktop"
          "org.gnome.Characters.desktop"
        ];
      };
      "org/gnome/desktop/sound" = {
        event-sounds = false;
      };
      "org/gnome/settings-daemon/plugins/power" = {
        power-button-action = "suspend";
      };
      "org/gnome/shell" = {
        enabled-extensions = [
          "launch-new-instance@gnome-shell-extensions.gcampax.github.com"
        ];
        favorite-apps = [
          "org.gnome.Nautilus.desktop"
          "com.mitchellh.ghostty.desktop"
          "zen-beta.desktop"
          "net.donnybeelo.Convey.desktop"
          "org.gnome.Calculator.desktop"
          "org.gnome.TextEditor.desktop"
        ];
      };
      "org/gnome/desktop/background" = {
        picture-uri = "file://" + ../common/wallpaper.jpg;
        picture-uri-dark = "file://" + ../common/wallpaper.jpg;
      };
      "org/gnome/desktop/screensaver" = {
        picture-uri = "file://" + ../common/wallpaper.jpg;
        primary-color = "#191724";
        secondary-color = "#000000";
      };
      "org/gnome/desktop/wm/keybindings" = {
        toggle-fullscreen = [ "<Super>f" ];
        switch-applications = [ ];
        switch-windows = [ "<Alt>Tab" ];
      };
    };
  };
  home.packages = [ pkgs.gnomeExtensions.launch-new-instance ];
}
