#!/usr/bin/env bash
# Tools which the ARC runner image lacks and GitHub's hosted image has, root-free and checksum-verified:
#   make  Ubuntu noble's package ( the image is Ubuntu 24.04 ), unpacked without dpkg -i.
#   cc    zig as the C compiler of cgo, which the race detector needs.
# e.g.) .github/ci-tools.sh make cc
set -euo pipefail
cd "$RUNNER_TEMP"
for tool; do
  case $tool in
  make)
    curl -fsSLo make.deb https://archive.ubuntu.com/ubuntu/pool/main/m/make-dfsg/make_4.3-4.1build2_amd64.deb
    echo "1fe6a815b56c7b6e9ce4086a363f09444bbd0a0d30e230c453d0b78e44b57a99  make.deb" | sha256sum -c
    dpkg-deb -x make.deb make
    echo "$RUNNER_TEMP/make/usr/bin" >> "$GITHUB_PATH"
    ;;
  cc)
    curl -fsSLo zig.txz https://ziglang.org/download/0.16.0/zig-x86_64-linux-0.16.0.tar.xz
    echo "70e49664a74374b48b51e6f3fdfbf437f6395d42509050588bd49abe52ba3d00  zig.txz" | sha256sum -c
    python3 -I -c 'import sys, tarfile; tarfile.open(sys.argv[1]).extractall(filter="tar")' zig.txz # the image has no xz
    echo "CC=$RUNNER_TEMP/zig-x86_64-linux-0.16.0/zig cc" >> "$GITHUB_ENV"
    ;;
  *) echo "unknown tool: $tool" >&2; exit 1 ;;
  esac
done
