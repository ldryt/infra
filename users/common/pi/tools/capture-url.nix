{ config, pkgs, ... }:
let
  piTaskDir = pkgs.callPackage ./task-dir/package.nix { inherit (config.home) homeDirectory; };
in
{
  imports = [ ./task-dir ];

  home.packages = [
    (pkgs.writeShellApplication {
      name = "pi-capture-url";
      runtimeInputs = [
        pkgs.coreutils
        pkgs.curl
        piTaskDir
      ];
      text = ''
        if (( $# != 1 )); then
          echo 'Usage: pi-capture-url <URL or hostname>' >&2
          exit 2
        fi

        dir=$(pi-task-dir source)
        printf 'url=%s\nfetched_at=%s\n' "$1" "$(date -u +%FT%TZ)" > "$dir/source.txt"
        curl -q -gfsSL --proto-default https --proto '=http,https' \
          --proto-redir '=http,https' -o "$dir/body" \
          -w 'effective_url=%{url_effective}\nhttp_status=%{response_code}\n' -- "$1" >> "$dir/source.txt" || {
          status=$?
          rm -r -- "$dir"
          exit "$status"
        }
        printf '%s\n' "$dir"
      '';
    })
  ];
}
