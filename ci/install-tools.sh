#!/usr/bin/env bash
set -euo pipefail
prefix="${1:?tool installation directory required}"
mkdir -p "$prefix/bin"
install_tool() {
    local name=$1 repo=$2 version=$3 digest=$4
    local stem="$name-$version-x86_64-unknown-linux-gnu" archive="$prefix/$name.tgz"
    curl -fsSL --retry 3 "https://github.com/$repo/releases/download/$version/$stem.tar.gz" -o "$archive"
    echo "$digest  $archive" | sha256sum -c -
    tar -xzf "$archive" -C "$prefix"
    cp "$prefix/$stem/bin/"* "$prefix/bin/"
}
install_tool scarb software-mansion/scarb v2.18.0 8e80c4017fed8047569247431fb52238f4c87e34808dfb4f475ed14bf0e9ad39
install_tool starknet-foundry foundry-rs/starknet-foundry v0.59.0 cd0377defe199e397686e0803334d30138067988d594a079c20f8a3c621abbd4
install_tool universal-sierra-compiler software-mansion/universal-sierra-compiler v2.9.0 c51bdb3fd5a544085c0b635de2431687f1decb224ff41a87be52f6afc518ab8a
# The standard SLH signer needs OpenSSL's post-quantum provider support.
curl -fsSL --retry 3 https://github.com/openssl/openssl/releases/download/openssl-3.6.3/openssl-3.6.3.tar.gz -o "$prefix/openssl.tgz"
echo "243a86649cf6f23eeb6a2ff2456e09e5d77dd9018a54d3d96b0c6bdd6ba6c7f1  $prefix/openssl.tgz" | sha256sum -c -
tar -xzf "$prefix/openssl.tgz" -C "$prefix"
(cd "$prefix/openssl-3.6.3"; ./Configure no-shared no-tests --prefix="$prefix/ssl" > configure.log; make -s -j4 apps/openssl > build.log)
cp "$prefix/openssl-3.6.3/apps/openssl" "$prefix/bin/"
