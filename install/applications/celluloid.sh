if ! command -v celluloid &> /dev/null; then
  p "installing celluloid..."
  sudo apt-get install -y celluloid | log
else
  p "found celluloid $(celluloid --version 2>/dev/null | awk 'NR==1{print $2}')"
fi
