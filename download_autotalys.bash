#!/usr/bin/env bash

# October 15, 2026
# Arjan Koning
#
# Download the complete Autotalys source tree without git.

set -euo pipefail

AUTOTALYS_DIR="$HOME/autotalys"

if [[ -e "$AUTOTALYS_DIR" ]]; then
    echo "ERROR: $AUTOTALYS_DIR already exists."
    echo "Remove it first if you want a completely new installation."
    exit 1
fi

mkdir "$AUTOTALYS_DIR"
cd "$AUTOTALYS_DIR"

echo "Downloading the entire Autotalys system"
echo

download()
{
    local owner=$1
    local repo=$2
    local branch=$3

    local archive="${repo}.tar.gz"
    local url="https://github.com/${owner}/${repo}/archive/refs/heads/${branch}.tar.gz"

    echo "***** Downloading $repo"

    curl -fL "$url" -o "$archive"

    mkdir "$repo"

    tar -xzf "$archive" \
        --strip-components=1 \
        -C "$repo"

    rm "$archive"

    echo
}

#
# My codes
#
for code in \
    talys \
    tefal \
    tasman \
    endftables \
    autonorm \
    autoendf \
    autotalys_tools \
    resonancetables \
    resbase \
    nubarbase \
    fnsbase 
do
    download arjankoning1 "$code" main
done

echo "Downloading EXFORTABLES (n, p, d, g, t, h, a, FY only)"

mkdir -p exfortables

curl -fL https://github.com/arjankoning1/exfortables/archive/refs/heads/main.tar.gz |
    tar -xz -C exfortables --strip-components=1 \
        exfortables-main/n \
        exfortables-main/p \
        exfortables-main/g \
        exfortables-main/a \
        exfortables-main/d \
        exfortables-main/t \
        exfortables-main/h \
        exfortables-main/FY

#
# Other codes
#
download njoy NJOY2016 main

download IAEA-NDS PREPRO master

download IAEA-NDS ENDF-utility-codes master

download LLNL fudge master

#
# FUDGE normally determines its version from git metadata.
# GitHub source archives contain no .git directory, so provide
# a fallback version for versioningit.
#
echo "***** Preparing FUDGE for archive-based installation"

cd "$AUTOTALYS_DIR/fudge"

if [[ ! -d .git ]]; then

    if ! grep -q '^\[tool.versioningit\]' pyproject.toml; then
        sed -i.bak \
            '/^\[tool.versioningit.tag2version\]/i\
[tool.versioningit]\
default-version = "0+autotalys"\
' pyproject.toml

        rm -f pyproject.toml.bak
    fi

fi

cd "$AUTOTALYS_DIR"

#
# Put the main installation script at the top level
#
chmod +x autotalys_tools/bin/install_autotalys.bash
ln -sfn  autotalys_tools/bin/install_autotalys.bash install_autotalys.bash

echo
echo "Autotalys source tree created."
echo
echo "Now run:"
echo "    cd $AUTOTALYS_DIR"
echo "    ./install_autotalys.bash"

echo
echo "OpenMC support:"
echo "  autoopenmc and autoopenmc.py are included in autoendf/bin/."
echo "  OpenMC itself is an optional Conda dependency, not a cloned repository."
echo "  To install OpenMC, run:"
echo "    cd $AUTOTALYS_DIR"
echo "    INSTALL_OPENMC=1 ./install_autotalys.bash"
echo "  The standard installer skips OpenMC unless INSTALL_OPENMC=1."

