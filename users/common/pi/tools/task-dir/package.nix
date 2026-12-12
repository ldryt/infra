{
  coreutils,
  homeDirectory,
  lib,
  writeShellApplication,
}:
writeShellApplication {
  name = "pi-task-dir";
  runtimeInputs = [ coreutils ];
  text = ''
    session=''${PI_SESSION_ID:-}
    if [[ -z "$session" || "$session" == *[!a-zA-Z0-9_-]* ]]; then
      echo 'pi-task-dir: must be run in Pi (invalid PI_SESSION_ID)' >&2
      exit 1
    fi

    label=''${1:-}
    if [[ $# -gt 1 || "$label" == *[!a-zA-Z0-9_-]* ]]; then
      echo 'Usage: pi-task-dir [label]' >&2
      exit 2
    fi

    root=${lib.escapeShellArg "${homeDirectory}/.pi/agent/tasks"}
    dir="$root/$session"
    if [[ -L "$root" || -L "$dir" ]]; then
      echo 'pi-task-dir: task root and session folder must not be symlinks' >&2
      exit 1
    fi
    install -d -m 700 -- "$root" "$dir"

    if [[ -n "$label" ]]; then
      exec mktemp -d -- "$dir/$label.XXXXXX"
    fi
    printf '%s\n' "$dir"
  '';
}
