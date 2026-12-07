#!/bin/bash
# Swap fedora-repos for the built fvf-repos in a stock Fedora container and
# check the result. `make test` runs it on every release in %fvf_releases.
set -uo pipefail

rel=$(rpm -E %fedora)
rpm=$(ls /p/build/rpm/RPMS/noarch/fvf-repos-*.noarch.rpm)
fail=0
ok()  { echo "PASS[f$rel]: $*"; }
bad() { echo "FAIL[f$rel]: $*"; fail=1; }

rpm -q fedora-repos >/dev/null && ok "starts with $(rpm -q fedora-repos)" || bad "no fedora-repos to replace"

# the Conflicts makes dnf remove fedora-repos; nothing else may change
dnf -y -q --disablerepo='*' install --allowerasing "$rpm" >/tmp/swap.log 2>&1 \
    && ok "swap done" || { bad "swap failed"; cat /tmp/swap.log; }
rpm -q fedora-repos >/dev/null && bad "fedora-repos still installed" || ok "fedora-repos removed"
rpm -q --whatprovides "fedora-repos($rel)" | grep -q '^fvf-repos-' \
    && ok "fedora-repos($rel) provided by fvf-repos" || bad "fedora-repos($rel) not provided"
rpm -q fedora-release-common fedora-gpg-keys >/dev/null && ok "fedora-release-common and keys kept" || bad "release/keys removed"
rpm -e --test fvf-repos >/dev/null 2>&1 && bad "fvf-repos removable (nothing requires it?)" \
    || ok "fedora-release-common depends on it"
rpm -Va --nofiles --nodigest --noscripts 2>&1 | grep -i 'unsatisfied\|requires' && bad "broken dependencies" || ok "no broken dependencies"

enabled=$(dnf repo list 2>/dev/null | awk 'NR>1{print $1}' | sort | tr '\n' ' ')
[ "$enabled" = "fedora-riscv-koji fvf-tool " ] && ok "enabled repos: $enabled" || bad "enabled repos: $enabled"
dnf repo info fedora-riscv-koji 2>/dev/null | grep -q "repos/f$rel-build/latest" \
    && ok "fedora-riscv-koji points to f$rel-build" || bad "fedora-riscv-koji URL"
dnf repo list --all >/dev/null 2>&1 && ok "all repo files parse" || bad "repo files do not parse"

dnf -q --repo=fvf-tool repoquery grub2-fedoravforce-theme 2>/dev/null | grep -q grub2-fedoravforce-theme \
    && ok "fvf-tool metadata loads" || bad "fvf-tool metadata"

exit $fail
