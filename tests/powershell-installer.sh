#!/usr/bin/env bash

set -Eeuo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
test_dir="$(mktemp -d "${TMPDIR:-/tmp}/dotfiles-powershell-test.XXXXXX")"
trap 'rm -rf -- "$test_dir"' EXIT
test_home="$test_dir/home"
mock_bin="$test_dir/bin"
mkdir -p -- "$test_home" "$mock_bin"

cat >"$mock_bin/uname" <<'EOF'
#!/bin/sh
case "$1" in
    -s) printf 'Linux\n' ;;
    -m) printf '%s\n' "$MOCK_ARCH" ;;
    *) exit 1 ;;
esac
EOF
cat >"$mock_bin/curl" <<'EOF'
#!/bin/sh
printf 'unexpected download\n' >"$MOCK_SENTINEL"
exit 1
EOF
chmod +x -- "$mock_bin/uname" "$mock_bin/curl"

run_dry() {
    env HOME="$test_home" PATH="$mock_bin" MOCK_ARCH="$1" MOCK_SENTINEL="$test_dir/downloaded" \
        /bin/bash "$repo_dir/scripts/tools/powershell.sh" --dry-run 2>&1
}

cat >"$mock_bin/pwsh" <<'EOF'
#!/bin/sh
exit 99
EOF
chmod +x -- "$mock_bin/pwsh"
output="$(run_dry aarch64)"
[[ "$output" == *'already available'* ]] || {
    printf 'FAIL: existing pwsh was not reused\n' >&2; exit 1
}
[[ ! -e "$test_home/.local" ]] || {
    printf 'FAIL: existing pwsh changed HOME\n' >&2; exit 1
}
rm -- "$mock_bin/pwsh"
printf 'PASS existing PowerShell is reused\n'

output="$(run_dry aarch64)"
[[ "$output" == *'powershell-7.6.10-linux-arm64.tar.gz'* &&
    "$output" == *'439432cdecf4418413b9a8f547e3ab4d9b40e8e4258913ec3d15fc92c67a9235'* ]] || {
        printf 'FAIL: ARM64 dry-run did not select the expected archive\n' >&2
        exit 1
    }
output="$(run_dry x86_64)"
[[ "$output" == *'powershell-7.6.10-linux-x64.tar.gz'* &&
    "$output" == *'e261cabc91c78a9afe8d1e5f24731ab0d38204735ab2ec94b0af55102652e10d'* ]] || {
        printf 'FAIL: x86-64 dry-run did not select the expected archive\n' >&2
        exit 1
    }
[[ ! -e "$test_home/.local" && ! -e "$test_dir/downloaded" ]] || {
    printf 'FAIL: dry-run changed HOME or attempted a download\n' >&2
    exit 1
}
printf 'PASS architecture-specific dry-runs are read-only\n'

if output="$(run_dry unsupported)"; then
    printf 'FAIL: unsupported architecture was accepted\n' >&2
    exit 1
fi
[[ "$output" == *'unsupported Linux architecture'* ]] || {
    printf 'FAIL: missing architecture error\n' >&2; exit 1
}
printf 'PASS unsupported architectures are rejected\n'

mkdir -p -- "$test_home/.local/bin"
printf '#!/bin/sh\nexit 99\n' >"$test_home/.local/bin/pwsh"
chmod +x -- "$test_home/.local/bin/pwsh"
output="$(run_dry aarch64)"
[[ "$output" == *'already installed'* && -x "$test_home/.local/bin/pwsh" ]] || {
    printf 'FAIL: PowerShell outside PATH was not reused\n' >&2
    exit 1
}
printf 'PASS local PowerShell is reused even when absent from PATH\n'

printf 'preserve me\n' >"$test_home/.local/bin/pwsh"
chmod 600 -- "$test_home/.local/bin/pwsh"
if output="$(run_dry aarch64)"; then
    printf 'FAIL: existing command path was accepted\n' >&2
    exit 1
fi
[[ "$output" == *'refusing to replace existing command path'* ]] || {
    printf 'FAIL: missing command-conflict error\n' >&2
    exit 1
}
[[ "$(<"$test_home/.local/bin/pwsh")" == 'preserve me' ]] || {
    printf 'FAIL: existing file changed\n' >&2; exit 1
}
rm -- "$test_home/.local/bin/pwsh"
ln -s -- "$test_dir/missing" "$test_home/.local/bin/pwsh"
if output="$(run_dry aarch64)"; then
    printf 'FAIL: dangling command symlink was accepted\n' >&2
    exit 1
fi
[[ -L "$test_home/.local/bin/pwsh" ]] || {
    printf 'FAIL: dangling symlink changed\n' >&2; exit 1
}
rm -- "$test_home/.local/bin/pwsh"
printf 'PASS existing files and dangling links are preserved\n'

release="$test_home/.local/opt/pwsh-7.6.10-linux-arm64"
mkdir -p -- "$release"
printf 'preserve release\n' >"$release/unmanaged"
if output="$(run_dry aarch64)"; then
    printf 'FAIL: unmanaged release directory was accepted\n' >&2
    exit 1
fi
[[ "$output" == *'unmanaged or incomplete PowerShell release'* && -f "$release/unmanaged" ]] || {
    printf 'FAIL: unmanaged release directory changed\n' >&2
    exit 1
}
rm -- "$release/unmanaged"
printf '7.6.10-linux-arm64\n' >"$release/.dotfiles-powershell-managed"
printf '#!/bin/sh\nexit 99\n' >"$release/pwsh"
chmod +x -- "$release/pwsh"
output="$(run_dry aarch64)"
[[ "$output" == *'reuse managed release'* && ! -e "$test_home/.local/bin/pwsh" ]] || {
    printf 'FAIL: managed release was not reused safely\n' >&2
    exit 1
}
printf 'PASS managed release can be reused\n'

output="$(HOME="$test_home" /bin/bash "$repo_dir/install.sh" --dry-run --skip-user-tools)"
[[ "$output" != *'tools/powershell.sh'* ]] || {
    printf 'FAIL: skip-user-tools included PowerShell\n' >&2; exit 1
}
printf 'PASS skip-user-tools omits PowerShell\n'

output="$(HOME="$test_home" /bin/bash "$repo_dir/install.sh" --dry-run --skip-system)"
[[ "$output" == *'tools/powershell.sh'* && ! -e "$test_dir/downloaded" ]] || {
    printf 'FAIL: installer dry-run did not include PowerShell safely\n' >&2
    exit 1
}
printf 'PASS installer dry-run includes PowerShell without downloads\n'
