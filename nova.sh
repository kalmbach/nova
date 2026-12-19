#!/bin/bash

set -e
set -o pipefail

if [ ! -f /etc/os-release ]; then
  echo "error: unable to determine OS. /etc/os-release file not found."
  echo "installation stopped."
  exit 1
fi

. /etc/os-release

# Check if running on Ubuntu 26.04 or higher
if [ "$ID" != "ubuntu" ] || ! dpkg --compare-versions "$VERSION_ID" ge "26.04"; then
  echo "error: OS requirement not met."
  echo "you are currently running: $ID $VERSION_ID."
  echo "OS required: Ubuntu 26.04 or higher."
  echo "installation stopped."
  exit 1
fi

# Check if running on x86
ARCH=$(uname -m)
if [ "$ARCH" != "x86_64" ]; then
  echo "error: unsupported architecture detected"
  echo "current architecture: $ARCH."
  echo "this installation is only supported on x86_64 architectures."
  echo "installation stopped."
  exit 1
fi

echo "detected $ID $VERSION_ID running on $ARCH."

if ! command -v git &> /dev/null; then 
  # avoid debconf unable to initialize frontend errors
  echo 'debconf debconf/frontend select Noninteractive' | sudo debconf-set-selections

  echo "updating apt repositories..."
  sudo apt-get update -qq 
  sudo apt-get install -y git -qq
fi

echo "fetching Nova..."
if [ -d "$HOME/.local/share/nova" ]; then
  cd ~/.local/share/nova
  if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    if ! git pull --ff-only; then
      echo "error: could not update $HOME/.local/share/nova git repository."
      exit 1
    fi
  else
    echo "error: $HOME/.local/share/nova is not a git repository."
    exit 1
  fi 
else
  git clone -q https://github.com/kalmbach/nova.git ~/.local/share/nova
fi

exec ~/.local/share/nova/install.sh
