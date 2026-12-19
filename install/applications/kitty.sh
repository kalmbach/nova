if ! command -v kitty &> /dev/null; then
  p "installing kitty..."
  curl -fsSL https://sw.kovidgoyal.net/kitty/installer.sh | sh /dev/stdin launch=n | log

  mkdir -p ~/.local/bin
  mkdir -p ~/.local/share/applications

  ln -sf ~/.local/kitty.app/bin/kitty ~/.local/kitty.app/bin/kitten ~/.local/bin/
  cp ~/.local/kitty.app/share/applications/kitty.desktop ~/.local/share/applications/

  # Update the paths to the kitty and its icon in the kitty desktop file(s)
  sed -i "s|Icon=kitty|Icon=$(readlink -f ~)/.local/kitty.app/share/icons/hicolor/256x256/apps/kitty.png|g" ~/.local/share/applications/kitty*.desktop

  sed -i "s|Exec=kitty|Exec=$(readlink -f ~)/.local/kitty.app/bin/kitty|g" ~/.local/share/applications/kitty*.desktop
else
  p "found kitty $(kitty --version | awk 'NR==1{print $2}')"
fi

NOVA_KITTY_CONF="$NOVA_PATH/install/applications/kitty/kitty.conf"
HOME_KITTY_CONF="$HOME/.config/kitty/kitty.conf"

NOVA_KITTY_THEME="$NOVA_PATH/install/applications/kitty/theme.conf"
HOME_KITTY_THEME="$HOME/.config/kitty/theme.conf"

mkdir -p ~/.config/kitty

if [ -f "$HOME_KITTY_CONF" ]; then
  if ! cmp -s "$HOME_KITTY_CONF" "$NOVA_KITTY_CONF"; then
    read -p "Replace $HOME_KITTY_CONF (y/n): " -n 1 -r yn
    echo

    if [ "$yn" = "y" ] || [ "$yn" = "Y" ]; then
      p "updating $HOME_KITTY_CONF..."
      cp "$NOVA_KITTY_CONF" "$HOME_KITTY_CONF"
    fi
  fi
else
  p "installing $HOME_KITTY_CONF..."
  cp "$NOVA_KITTY_CONF" "$HOME_KITTY_CONF"
fi

if [ -f "$HOME_KITTY_THEME" ]; then
  if ! cmp -s "$HOME_KITTY_THEME" "$NOVA_KITTY_THEME"; then
    read -p "Replace $HOME_KITTY_THEME? (y/n): " -n 1 -r yn
    echo

    if [ "$yn" = "y" ] || [ "$yn" = "Y" ]; then
      p "updating $HOME_KITTY_THEME..."
      cp "$NOVA_KITTY_THEME" "$HOME_KITTY_THEME"
    fi
  fi
else
  p "installing $HOME_KITTY_THEME..."
  cp "$NOVA_KITTY_THEME" "$HOME_KITTY_THEME"
fi
