{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.kvmd;
  inherit (pkgs.formats.yaml { }) generate;

  plugCommand = action: {
    type = "cmd";
    cmd = [
      "${pkgs.curl}/bin/curl"
      "-fsS"
      "--max-time=10"
      "--config"
      config.sops.templates."domus.curl".path
      "https://${config.ldryt-infra.dns.records.home-assistant}:48448/api/services/switch/turn_${action}"
    ];
  };
  plugDrivers = {
    plug_on = plugCommand "on";
    plug_off = plugCommand "off";
  };

  domus = generate "kvmd-domus.yaml" {
    kvmd = {
      streamer = {
        cmd_remove = [
          "--device=/dev/kvmd-video"
          "--jpeg-sink=kvmd::ustreamer::jpeg"
        ];
        cmd_append = [ "--device=/dev/kvmd-usb-video" ];
        unix = "/run/kvmd-domus/ustreamer.sock";
      };
      server.unix = "/run/kvmd-domus/kvmd.sock";
      auth.internal.file = cfg.htpasswdFile;
      auth.totp.secret.file = cfg.totpSecretFile;
      info.meta = generate "domus-meta.yaml" { server.host = "domus"; };
      gpio = {
        drivers = plugDrivers;
        scheme = lib.mapAttrs (driver: _: {
          inherit driver;
          mode = "output";
          switch = false;
        }) plugDrivers;
        view.table = [
          [
            "plug_on|Plug on"
            "plug_off|confirm|Cut power"
          ]
        ];
      };
      atx.type = "disabled";
    };
  };

  # Reuse PiKVM's routes, but bind each backend to this instance's sockets.
  vhost =
    dir:
    let
      routes = pkgs.runCommand "${dir}-nginx.conf" { } ''
        substitute ${cfg.configsDir}/nginx/kvmd.ctx-server.conf $out \
          --replace-fail /etc/kvmd/nginx ${cfg.configsDir}/nginx \
          --replace-fail /etc/kvmd/web.css ${cfg.webCss} \
          --replace-fail http://kvmd http://unix:/run/${dir}/kvmd.sock: \
          --replace-fail http://ustreamer http://unix:/run/${dir}/ustreamer.sock: \
          --replace-fail http://media http://unix:/run/${dir}/media.sock: \
          --replace-fail http://janus-ws http://unix:/run/${dir}/janus-ws.sock:
      '';
    in
    {
      forceSSL = true;
      useACMEHost = config.ldryt-infra.dns.records.pikvm-domus;
      extraConfig = "include ${routes};";
    };
in
{
  imports = [ ../../../../modules/dns.nix ];

  sops.secrets."acme/desecToken" = { };
  security.acme.certs.${config.ldryt-infra.dns.records.pikvm-domus} = {
    extraDomainNames = [ config.ldryt-infra.dns.records.pikvm-bobble ];
    dnsProvider = "desec";
    credentialFiles.DESEC_TOKEN_FILE = config.sops.secrets."acme/desecToken".path;
    group = "nginx";
  };

  sops.secrets."pikvm/htpasswd".owner = "kvmd";
  sops.secrets."pikvm/homeAssistantToken" = { };
  sops.templates."domus.curl" = {
    owner = "kvmd";
    content = ''
      header = "Authorization: Bearer ${config.sops.placeholder."pikvm/homeAssistantToken"}"
      json = "{\"entity_id\":\"switch.plug_server_domus\"}"
    '';
  };

  services.kvmd = {
    enable = true;
    nginx.enable = false;
    webterm.enable = false;
    metaConfig.server.host = "bobble";
    htpasswdFile = config.sops.secrets."pikvm/htpasswd".path;
    # Bobble's Visual BIOS needs 1280x1024 instead of the V2 default of 720p.
    edidHex = ./tc358743-edid.hex;
    overrideConfig = {
      kvmd.server.unix = "/run/kvmd-bobble/kvmd.sock";
      kvmd.streamer.unix = "/run/kvmd-bobble/ustreamer.sock";
      media.server.unix = "/run/kvmd-bobble/media.sock";
      # The V2 GPIO ATX driver already uses BCM23 for power.
      kvmd.atx.click_delay = 0.5;
    };
  };

  # Upstream units still order themselves against kvmd.service.
  systemd.services.kvmd = {
    name = lib.mkForce "kvmd-bobble.service";
    aliases = [ "kvmd.service" ];
  };
  # The directory is shared with the independently running kvmd-media service.
  systemd.tmpfiles.rules = [ "d /run/kvmd-bobble 0775 kvmd kvmd -" ];

  # The V1 USB profile matches Domus's Pico SPI wiring and disables OTG storage.
  systemd.services.kvmd-domus = {
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      User = "kvmd";
      RuntimeDirectory = "kvmd-domus";
      Restart = "on-failure";
      ExecStart = "${lib.getExe cfg.package} --main-config ${cfg.configsDir}/kvmd/main/v1-hdmiusb-rpi3.yaml --override-dir ${pkgs.emptyDirectory} --override-config ${domus} --run";
    };
  };

  users.users.nginx.extraGroups = [
    "kvmd"
    "kvmd-media"
  ];
  services.nginx = {
    virtualHosts.${config.ldryt-infra.dns.records.pikvm-domus} = vhost "kvmd-domus";
    virtualHosts.${config.ldryt-infra.dns.records.pikvm-bobble} = vhost "kvmd-bobble";
  };
}
