#!/bin/bash
# Tahoe non-monotonic kernel patches by miramwh (MacHackvery, release EVERYONE: nonmonotomic.sh).
# Adapted by exo273: also accepts 25G332 (26.7.2) and 25G342 (26.7.3) and skips patches already present in config.plist.
# The Find bytes match exactly once in the 25G241, 25G332 and 25G342 kernels (checked against the KDKs).
# The EFI in this branch already carries these 6 patches: you only need this script for another EFI.
sudo bash <<'EOF'
set -e

echo "=== AUTO KERNEL PATCHER (Tahoe 25.6.0) ==="

OS=$(sw_vers -buildVersion)
KERNEL=$(uname -r)
ARCH=$(uname -m)

echo "macOS Build: $OS"
echo "Darwin Kernel: $KERNEL"
echo "Architecture: $ARCH"

P=""
for D in /Volumes/*; do
    if [ -f "$D/EFI/OC/config.plist" ]; then
        P="$D/EFI/OC/config.plist"
        break
    fi
done

if [ -z "$P" ]; then
    echo "ERROR: OpenCore EFI not found or not mounted."
    exit 1
fi

echo "OpenCore config: $P"

[ "$ARCH" = "x86_64" ] || {
    echo "Unsupported architecture"
    exit 1
}

case "$OS" in
    25G241|25G332|25G342) ;;
    *) echo "Unsupported macOS build: $OS (only 25G241 / 25G332 / 25G342)"; exit 1 ;;
esac

cp "$P" "$P.bak-nonmono"

add() {
    if plutil -convert xml1 -o - "$P" | grep -q "non-monotonic: $1"; then
        echo "= $1 (already present, skipped)"
        return
    fi

    N=$(plutil -extract Kernel.Patch raw "$P")

    plutil -insert Kernel.Patch -json \
    "{\"Arch\":\"x86_64\",\"Base\":\"\",\"Comment\":\"Tahoe 25.6.0 non-monotonic: $1\",\"Count\":1,\"Enabled\":true,\"Identifier\":\"kernel\",\"Limit\":0,\"MaxKernel\":\"25.6.0\",\"MinKernel\":\"25.6.0\",\"Skip\":0}" \
    -append "$P"

    plutil -insert "Kernel.Patch.$N.Find" -data "$2" "$P"
    plutil -insert "Kernel.Patch.$N.Replace" -data "$3" "$P"

    echo "+ $1 ($N)"
}

add quantum_expire TDn+D4cVAwAA TDn+kJCQkJCQ
add check_monotonic SDn+dwE= SDn+kJA=
add thread_unblock SDnGD4dwAwAA SDnGkJCQkJCQ
add block_reason1 TDnmD4f5BAAA TDnmkJCQkJCQ
add block_reason2 TTumkAQAAA+CyAQAAA== TTumkAQAAJCQkJCQkA==
add thread_dispatch TCu7kAQAAA+CUAIAAA== TCu7kAQAAJCQkJCQkA==

plutil -lint "$P"

echo "=== PATCH COMPLETE ==="
EOF
