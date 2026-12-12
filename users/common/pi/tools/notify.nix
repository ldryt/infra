{
  coreutils,
  msmtp,
  writeShellScriptBin,
}:
writeShellScriptBin "notify" ''
  set -eo pipefail
  subject="''${1:?Usage: notify SUBJECT < body.txt}"
  subject="''${subject//[$'\r\n']/ }"
  origin="$(${coreutils}/bin/id -un)@$HOSTNAME"
  origin="''${origin//[^a-zA-Z0-9@._-]/_}"

  {
    printf 'From: "%s" <"pi+%s"@ldryt.dev>\nSubject: %s\n\n' "$origin" "$origin" "$subject"
    ${coreutils}/bin/cat
  } | ${msmtp}/bin/msmtp --account=pi -- ldryt@ldryt.dev
''
