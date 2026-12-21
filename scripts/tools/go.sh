#!/usr/bin/env bash

set -Eeuo pipefail

mkdir -p -- "$HOME/.local/bin"
export GOBIN="$HOME/.local/bin"

go install github.com/jesseduffield/lazygit@latest
go install mvdan.cc/sh/v3/cmd/shfmt@latest
go install mvdan.cc/gofumpt@latest
go install golang.org/x/tools/cmd/goimports@latest
go install github.com/mikefarah/yq/v4@latest
go install charm.land/glow/v3@latest
