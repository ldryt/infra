{ pkgsCross, symlinkJoin }:
let
  pkgs = pkgsCross.aarch64-multiplatform-musl.pkgsStatic;
  runDir = "/data/adb/sunfish";
in
symlinkJoin {
  name = "wireguard-android";
  paths = [
    (pkgs.wireguard-go.overrideAttrs (old: {
      ldflags = old.ldflags ++ [
        "-X golang.zx2c4.com/wireguard/ipc.socketDirectory=${runDir}/wireguard"
      ];
    }))
    (pkgs.wireguard-tools.overrideAttrs {
      buildInputs = [ ];
      makeFlags = [
        "DESTDIR=$(out)"
        "PREFIX=/"
        "RUNSTATEDIR=${runDir}"
        "WITH_WGQUICK=no"
      ];
      postFixup = "";
    })
  ];
}
