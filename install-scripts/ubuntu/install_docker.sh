#!/bin/bash
# This script will install docker on ubuntu server

set -e  # 遇到错误立即退出
set -u  # 使用未定义变量时报错

apt-get update

if ! command -v curl >/dev/null 2>&1; then
    echo 'curl not exists'
    apt-get install -y curl
else
    echo 'curl exists'
fi

keyring_dir="/etc/apt/keyrings"
docker_keyring="$keyring_dir/docker.asc"
if [ ! -d "$keyring_dir" ]; then
    install -m 0755 -d "$keyring_dir"
fi

# Download the Docker GPG key if it doesn't exist
if [ ! -f "$docker_keyring" ]; then
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o "$docker_keyring"
    chmod a+r "$docker_keyring"
fi

ubuntu_arch=$(dpkg --print-architecture)
ubuntu_codename=$(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
docker_repo="https://download.docker.com/linux/ubuntu"

# Add the Docker repository to APT sources
echo \
  "deb [arch=$ubuntu_arch signed-by=$docker_keyring] $docker_repo $ubuntu_codename stable" | \
  tee /etc/apt/sources.list.d/docker.list > /dev/null

# list docker source
cat /etc/apt/sources.list.d/docker.list

apt-get update

apt-get install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

docker_version=$(docker --version)
echo "Docker installation completed successfully. Installed version: $docker_version"

# add the current user to the docker group to run docker commands without sudo
USER=${USER:-root}
usermod -aG docker $USER
echo "User $USER added to the docker group. You may need to log out and log back in for the changes to take effect."

systemctl enable docker
systemctl start docker