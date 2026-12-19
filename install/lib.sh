#!/bin/bash

tbld=$(tput bold)
tred=$(tput setaf 1)
tgrn=$(tput setaf 2)
tmgt=$(tput setaf 5)
trst=$(tput sgr0)
p() { echo -e "\e[K${tbld}${tgrn}➜ $1${trst}"; }
e() { echo "${tbld}${tred}➜ $1${trst}"; }

ERROR_FILE="$(mktemp)"

log() {
  > "$ERROR_FILE"

  # exit if stdin is not connected to a pipe
  [[ -t 0 ]] && { echo "'log' should be used with piped input."; exit 1; }

  while IFS= read -r line || [ -n "$line" ]; do
    printf '%s\n' "$line" >> "$ERROR_FILE"
    printf '\033[2K\r%s' "$line"
  done

  printf '\033[2K\r' 
}
