deploy() {

  local CONFIG_SRC="/home/reese/Projects/nixosConfig"
  local KEY_PATH="/home/reese/.ssh/id_ed25519"

  local BAD="\n\033[31m" # Red
  local OK="\033[33m"    # Yellow
  local GOOD="\033[32m"  # Green

  local RESET="\033[0m"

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


  eval "$(ssh-agent -s)" &>/dev/null
  ssh-add $KEY_PATH >/dev/null

  echo -e "\n${OK}Rebuilding hosts...${RESET}\n"
  local pids=()
  for host in "$@"; do
    nixos-rebuild --build-host ${USER}@${host} --target-host ${USER}@${host} switch --sudo --flake $CONFIG_SRC/#${host}  &>/tmp/nixos-switch.log || (cat /tmp/nixos-switch.log | grep --color error && false) &
    pids+=("$!")
  done
  wait &>/dev/null

  failed=0
  for pid in "${pids[@]}"; do
    wait "$pid" || failed=1
  done
  if [ failed -eq 1 ]; then
    return
  fi

  echo -e "\n${OK}Removing old generations...${RESET}\n"
  for host in "$@"; do
    ssh ${USER}@${host} sudo nix-env --profile /nix/var/nix/profiles/system --delete-generations +5 &>/dev/null &
  done
  wait &>/dev/null

  echo -e "\n${OK}Collecting Garbage...${RESET}\n"
  for host in "$@"; do
    ssh ${USER}@${host} sudo nix-collect-garbage &>/dev/null &
  done
  wait &>/dev/null


  echo -e "\n${GOOD}Pushing changes to GitHub...${RESET}\n"

  # Push changes to GitHub
  git -C $CONFIG_SRC  push
}
