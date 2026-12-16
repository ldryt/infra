set -euo pipefail

eval "$(ssh-agent -s)"
trap 'ssh-agent -k >/dev/null' EXIT
printf '%s\n' "$NIX_CACHE_SSH_PRIVKEY" | ssh-add -
unset NIX_CACHE_SSH_PRIVKEY
export NIX_SSHOPTS="-F /dev/null -o UserKnownHostsFile=$PWD/hosts/domus/ssh/known_hosts -o StrictHostKeyChecking=yes -o HostKeyAlgorithms=ssh-mldsa44-ed25519"
nix eval --json ".#checks.$(nix config show system)" | jq -r '.[]' | nix copy --stdin --to ssh://nix-ssh@domus.ldryt.dev:34971
