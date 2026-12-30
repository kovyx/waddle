#!/usr/bin/env bash
# test/distro.sh IMAGE KIND: runs the installer in a distro's container. KIND is pacman, apt, dnf, zypper or xbps.
cd "$(dirname "$0")/.." && docker run --rm -e WADDLE_REPO -e WADDLE_BRANCH -v "$PWD:/w:ro" "$1" sh -c "command -v bash >/dev/null || xbps-install -Sy bash >/dev/null; exec bash /w/test/inside.sh $2"
