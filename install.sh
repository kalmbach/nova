#!/bin/bash

set -e
set -o pipefail

trap 'error_fn' ERR
trap 'exit_fn' EXIT

function exit_fn() {
  if [ -f "$ERROR_FILE" ]; then
    rm -f "$ERROR_FILE"
  fi
  echo "exiting installation."
}

function error_fn() {
  echo "$(tput setaf 1)nova installation failed!$(tput sgr0)"
  if [ -s "$ERROR_FILE" ]; then
    echo "last command output:"
    cat "$ERROR_FILE"
  fi
  echo "you can retry by running: bash $NOVA_PATH/nova.sh"
}

function press_any_key_to_contine() {
  # -n 1: Read only one character
  # -r: Do not allow backslashes to escape characters
  # -s: Do not echo the input character
  # -p: Display a prompt
  read -n 1 -r -s -p $'Press any key to install, or ctrl+c to abort...\n' key
}

clear 

# Get script execution base path
NOVA_PATH="$(realpath "$(dirname -- "${BASH_SOURCE[0]}")")"
source "$NOVA_PATH/install/lib.sh"

echo "

  ▐▛███▜▌    Nova System
  ▝▜█████▛▘  v2.0 
    ▘▘ ▝▝  

"

p "nova is an opinionated Linux operating system!"
press_any_key_to_contine

p "installation starting..."

# avoid debconf unable to initialize frontend errors
echo 'debconf debconf/frontend select Noninteractive' | sudo debconf-set-selections

# Install applications
source "$NOVA_PATH/install/applications.sh"

# Security
source "$NOVA_PATH/install/security.sh"

# Install fonts
source "$NOVA_PATH/install/fonts.sh"

echo "installation complete."
