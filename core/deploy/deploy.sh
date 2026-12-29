deploy() {
  local USER = whoami
  local CONFIG_SRC="/home/reese/Projects/nixosConfig"

  BAD="\n\033[31m" # Red
OK="\033[33m"    # Yellow
GOOD="\033[32m"  # Green

  if [ $# -eq 0 ]; then
    echo "yes this is deploy"
    return
  fi

  echo "rebuilding hosts..."
  for arg in "$@"; do
    nixos-rebuild --build-host ${USER}@${arg} --target-host ${USER}@${arg} switch --sudo --flake $CONFIG_SRC/#${arg} > /dev/null &
  done
  wait

  echo "removing older generations..."
  for arg in "$@"; do
    ssh ${USER}@${arg} sudo nix-env --profile /nix/var/nix/profiles/system --delete-generations +5 > /dev/null &
  done
  wait

  echo "collecting garbage..."
  for arg in "$@"; do
    ssh ${USER}@${arg} sudo nix-collect-garbage > /dev/null &
  done
  wait


}
