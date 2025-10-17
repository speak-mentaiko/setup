# !/bin/sh
set -e


# sudo パスワード
printf "password: "
read -s password


# apt
echo "$password" | sudo -S apt update && sudo apt upgrade -y


# Git
if ! git config --global user.name >/dev/null; then
  read -p "Git ユーザー名: " git_name
  git config --global user.name "$git_name"
fi
if ! git config --global user.email >/dev/null; then
  read -p "Git メールアドレス: " git_email
  git config --global user.email "$git_email"
fi

git config --global init.defaultBranch main
git config --global core.autocrlf input


# GPG
if ! command -v gpg &>/dev/null; then
  sudo apt update && sudo apt install -y gnupg
fi

GIT_NAME=$(git config --global user.name)
GIT_EMAIL=$(git config --global user.email)

if ! gpg --list-secret-keys --keyid-format=long "$GIT_EMAIL" >/dev/null 2>&1; then
  gpg --batch --gen-key <<EOF
%no-protection
Key-Type: RSA
Key-Length: 4096
Subkey-Type: RSA
Name-Real: $GIT_NAME
Name-Email: $GIT_EMAIL
Expire-Date: 0
%commit
EOF
fi

KEY_ID=$(gpg --list-secret-keys --keyid-format=long "$GIT_EMAIL" | grep 'sec' | tail -n1 | awk '{print $2}' | cut -d'/' -f2)

git config --global user.signingkey "$KEY_ID"
git config --global commit.gpgsign true


# SSH
SSH_KEY="$HOME/.ssh/id_ed25519"
mkdir -p ~/.ssh
ssh-keygen -t ed25519 -C "$GIT_EMAIL" -f "$SSH_KEY" -N ""
eval "$(ssh-agent -s)"
ssh-add "$SSH_KEY"



echo "=== GitHubに登録する公開鍵 GPG ==="
gpg --armor --export "$KEY_ID"
echo "=== GitHubに登録する公開鍵 SSH ==="
cat "$SSH_KEY.pub"