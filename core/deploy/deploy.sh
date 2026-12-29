deploy() {

  local CONFIG_SRC="/home/reese/Projects/nixosConfig"
  local KEY_PATH="/home/reese/.ssh/id_ed25519"

  local USER=whoami

  echo "user is $USER"

  local BAD="\n\033[31m" # Red
  local OK="\033[33m"    # Yellow
  local GOOD="\033[32m"  # Green

  local RESET="\033[0m"1

  if [ $# -eq 0 ]; then
    echo "Please list hosts to deploy to. :3"
    return
  fi

  local HOSTS="$@"

  # Get the current NixOS generation locally
  CURRENT_GEN=$(nixos-rebuild list-generations | awk 'NR==2 {print $1}')
  NEXT_GEN=$((CURRENT_GEN + 1))
  COMMIT_MSG="$(date) - Attempting Build on ${HOSTS[*]}"


  # Commit changes before rebuilding (untracked files are missing for flakes so this is need to avoid a mess)
  git -C $CONFIG_SRC add .
  git -C $CONFIG_SRC commit -m "$COMMIT_MSG" || echo -e "${BAD}No changes to commit${RESET}"
  echo -e ""


  eval "$(ssh-agent -s)"
  ssh-add $KEY_PATH

  echo -e "${OK}Rebuilding hosts...${RESET}"
  for host in "$@"; do
    nixos-rebuild --build-host ${USER}@${host} --target-host ${USER}@${host} switch --sudo --flake $CONFIG_SRC/#${host} > /dev/null &
  done
  wait > /dev/null 2>&1

  echo -e "${OK}Removing old generations...${RESET}"
  for host in "$@"; do
    ssh ${USER}@${host} sudo nix-env --profile /nix/var/nix/profiles/system --delete-generations +5 > /dev/null &
  done
  wait > /dev/null 2>&1

  echo -e "${OK}Collecting Garbage...${RESET}"
  for host in "$@"; do
    ssh ${USER}@${host} sudo nix-collect-garbage > /dev/null &
  done
  wait > /dev/null 2>&1


  echo -e "${GOOD}Pushing changes to GitHub...${RESET}"

  # Push changes to GitHub
  git -C $CONFIG_SRC  push
}
