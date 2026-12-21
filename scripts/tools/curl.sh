#!/bin/bash -i
curl -fsSL https://t3.codes/install.sh | sh
curl -sSfL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh
curl https://sh.rustup.rs -sSf | sh -s -- -y
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.41.0/install.sh | bash
curl -fsSL https://opencode.ai/v2/install | bash

install_devtunnel() {
    local arch
    local download_url
    local bin_dir="$HOME/.local/bin"
    local tmp_file

    case "$(uname -m)" in
        x86_64)
            arch=x64
            ;;
        aarch64 | arm64)
            arch=arm64
            ;;
        *)
            printf 'Skipping devtunnel: unsupported architecture %s.\n' "$(uname -m)" >&2
            return 0
            ;;
    esac

    download_url="https://tunnelsassetsprod.blob.core.windows.net/cli/linux-${arch}-devtunnel"
    mkdir -p -- "$bin_dir"
    tmp_file="$(mktemp "$bin_dir/.devtunnel.XXXXXX")"
    if curl -fsSL --output "$tmp_file" "$download_url"; then
        chmod +x -- "$tmp_file"
        mv -f -- "$tmp_file" "$bin_dir/devtunnel"
    else
        rm -f -- "$tmp_file"
        return 1
    fi
}
install_devtunnel

wget https://dot.net/v1/dotnet-install.sh
chmod +x dotnet-install.sh
./dotnet-install.sh --channel 10.0

source ~/.bashrc
nvm install --lts
