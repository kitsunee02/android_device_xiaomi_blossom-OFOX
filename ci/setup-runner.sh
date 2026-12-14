#!/usr/bin/env bash
# Ubuntu 24.04 host packages for an OrangeFox fox_12.1 recovery build.
set -Eeuo pipefail
export DEBIAN_FRONTEND=noninteractive
sudo apt-get update -qq
sudo apt-get install -y -qq --no-install-recommends \
  aria2 bc bison build-essential ccache curl flex g++-multilib gcc-multilib \
  git git-lfs gnupg gperf imagemagick lib32readline-dev lib32z1-dev \
  libelf-dev lz4 libsdl1.2-dev libssl-dev libxml2 libxml2-utils lzop \
  pngcrush rsync schedtool squashfs-tools xsltproc zip unzip zlib1g-dev \
  p7zip-full python3 python3-venv python-is-python3 zstd pigz patchelf \
  fontconfig >/dev/null
sudo apt-get clean

mkdir -p "$HOME/bin"
curl -fsSL https://storage.googleapis.com/git-repo-downloads/repo -o "$HOME/bin/repo"
chmod +x "$HOME/bin/repo"
echo "$HOME/bin" >> "$GITHUB_PATH"

git config --global user.name "OrangeFox-CI"
git config --global user.email "orangefox-ci@users.noreply.github.com"
git config --global color.ui false
git config --global url."https://github.com/".insteadOf "ssh://git@github.com/"
git config --global --add url."https://github.com/".insteadOf "git@github.com:"
git config --global http.postBuffer 524288000
git lfs install --skip-repo
sudo sysctl -qw fs.inotify.max_user_watches=524288 || true
ulimit -n 65535 || true
java -version || true
free -h
nproc
df -h
