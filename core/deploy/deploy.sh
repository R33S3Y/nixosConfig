deploy() {

  local CONFIG_SRC="/home/reese/Projects/nixosConfig"
  local KEY_PATH="/home/reese/.ssh/id_ed25519"

  local BAD="\033[31m" # Red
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

  local HOSTS="$@"
  local DELIM=""
  local JOINED=""
  local LAST=HOSTS[-1]
  unset HOSTS[-1]

  echo "last = $LAST"

  for ITEM in "${HOSTS[@]}"; do
    JOINED="$JOINED$DELIM$ITEM"
    DELIM=", "
  done
  if [ -n $JOINED]; then
  JOINED="$JOINED & $LAST"
  else
  JOINED=$LAST
  fi
  COMMIT_MSG="$(date) - Attempting Build on $JOINED"


  # Commit changes before rebuilding (untracked files are missing for flakes so this is need to avoid a mess)
  git -C $CONFIG_SRC add .
  git -C $CONFIG_SRC commit -m "$COMMIT_MSG" || echo -e "${BAD}No changes to commit${RESET}"
  echo -e ""


  eval "$(ssh-agent -s)" &>/dev/null
  ssh-add $KEY_PATH >/dev/null

  echo -e "\n${OK}Rebuilding hosts...${RESET}\n"
  for host in "$@"; do
    nixos-rebuild --build-host ${USER}@${host} --target-host ${USER}@${host} switch --sudo --flake $CONFIG_SRC/#${host} &>/tmp/nixos-switch.log &
  done
  wait &>/dev/null

  # Print each "evaluation warning:" block, including its indented continuation lines
  awk '/^evaluation warning:/{p=1} /^[^ ]/ && !/^evaluation warning:/{p=0} p' /tmp/nixos-switch.log  | sed 's/evaluation warning/\o033[31mevaluation warning\o033[0m/g'
  # Remove "evaluation warning:" from the file
  awk '/^evaluation warning:/{p=1} /^[^ ]/ && !/^evaluation warning:/{p=0} !p' /tmp/nixos-switch.log > /tmp/nixos-switch.filtered.log
  mv /tmp/nixos-switch.filtered.log /tmp/nixos-switch.log

  # Print error ignored
  awk '/^error \(ignored\):/{p=1} /^[^ ]/ && !/^error \(ignored\):/{p=0} p' /tmp/nixos-switch.log  | sed 's/error (ignored)/\o033[31merror (ignored)\o033[0m/g'
  # Remove
  awk '/^error \(ignored\):/{p=1} /^[^ ]/ && !/^error \(ignored\):/{p=0} !p' /tmp/nixos-switch.log > /tmp/nixos-switch.filtered.log
  mv /tmp/nixos-switch.filtered.log /tmp/nixos-switch.log

  local ERROR_STRING="$(grep --color=always -i error /tmp/nixos-switch.log)"
  if [ -n "$ERROR_STRING" ]; then
    echo $ERROR_STRING
    rm /tmp/nixos-switch.log
    return
  fi

  rm /tmp/nixos-switch.log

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
