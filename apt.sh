if [ "$(. /etc/os-release && echo "$ID")" = "ubuntu" ]; then
    add-apt-repository ppa:longsleep/golang-backports
else
    echo "deb https://deb.debian.org/debian bookworm-backports main" \
        >/etc/apt/sources.list.d/backports.list
fi


apt update

apt install gnome-keyring
apt install python3-minimal
apt install lazygit
apt install fd-find
apt install fzf
apt install libclang-dev clang
apt install -t bookworm-backports golang-go
apt install texlive dvipng
apt install btop
apt install build-essential

ln -s /usr/bin/python3 /usr/bin/python
