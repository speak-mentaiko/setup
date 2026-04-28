# !/bin/sh
set -e


# sudo パスワード
printf "password: "
read -s password


# apt
echo "$password" | sudo -S apt update && sudo apt upgrade -y


# Volta
curl https://get.volta.sh | bash
if ! grep -q 'export VOLTA_HOME=' ~/.bashrc; then
  echo 'export VOLTA_HOME="$HOME/.volta"' >> ~/.bashrc
  echo 'export PATH="$VOLTA_HOME/bin:$PATH"' >> ~/.bashrc
fi
export VOLTA_HOME="$HOME/.volta"
export PATH="$VOLTA_HOME/bin:$PATH"

volta install node@latest
volta install corepack

corepack enable
corepack enable pnpm


# Bun
if ! command -v unzip &>/dev/null; then
  sudo -S apt install -y unzip
fi
curl -fsSL https://bun.sh/install | bash

if ! grep -q '.bun/bin' ~/.bashrc; then
  echo 'export PATH="$HOME/.bun/bin:$PATH"' >> ~/.bashrc
fi
export PATH="$HOME/.bun/bin:$PATH"


# rbenv
if [ ! -d "$HOME/.rbenv" ]; then
  git clone https://github.com/rbenv/rbenv.git ~/.rbenv
  git clone https://github.com/rbenv/ruby-build.git ~/.rbenv/plugins/ruby-build
fi

if ! grep -q 'rbenv init' ~/.bashrc; then
  echo 'export PATH="$HOME/.rbenv/bin:$PATH"' >> ~/.bashrc
  echo 'eval "$(rbenv init - bash)"' >> ~/.bashrc
fi
export PATH="$HOME/.rbenv/bin:$PATH"
eval "$(rbenv init - bash)"

sudo apt update
sudo apt install -y build-essential zlib1g-dev libffi-dev libyaml-dev

latest_ruby=$(rbenv install -l | grep -v - | tail -1)
rbenv install -s "$latest_ruby"
rbenv global "$latest_ruby"


# bashrc
. ~/.bashrc


echo "=== Setup complete! ==="