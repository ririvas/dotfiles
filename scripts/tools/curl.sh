#!/bin/bash -i
curl -fsSL https://t3.codes/install.sh | sh
curl -sSfL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh
curl https://sh.rustup.rs -sSf | sh -s -- -y
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.41.0/install.sh | bash
curl -fsSL https://opencode.ai/v2/install | bash


wget https://dot.net/v1/dotnet-install.sh
chmod +x dotnet-install.sh
./dotnet-install.sh --channel 10.0

source ~/.bashrc
nvm install --lts

