p "installing mono fonts..."

if ! command -v fc-cache &> /dev/null; then
  p "installing fontconfig..."
  sudo apt-get install -y fontconfig | log
fi

mkdir -p ~/.local/share/fonts

if [ ! -f "$HOME/.local/share/fonts/MononokiNerdFontMono-Regular.ttf" ]; then
  p "installing mononoki font..."
  cd /tmp
  wget -q -O mononoki.zip "https://github.com/ryanoasis/nerd-fonts/releases/download/v3.2.1/Mononoki.zip"
  unzip -q mononoki.zip -d MononokiFont
  cp MononokiFont/*.ttf ~/.local/share/fonts
  rm -rf mononoki.zip MononokiFont
  cd -
fi

if [ ! -f "$HOME/.local/share/fonts/AnnotationMono-VF.ttf" ]; then
  p "installing annotation mono font..."
  cd /tmp
  wget -q -O AnnotationMono-VF.ttf "https://github.com/qwerasd205/AnnotationMono/releases/download/v0.4/AnnotationMono-VF.ttf"
  mv AnnotationMono-VF.ttf ~/.local/share/fonts
  cd -
fi

p "refreshing font cache..."
fc-cache
