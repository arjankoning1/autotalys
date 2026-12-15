#!/usr/bin/env bash

# October 15, 2026
# Arjan Koning

set -euo pipefail

AUTOTALYS_DIR="${1:-$PWD/autotalys}"

if [[ -e "$AUTOTALYS_DIR" ]]; then
    echo "ERROR: $AUTOTALYS_DIR already exists."
    echo "Remove it first if you want a completely new installation."
    exit 1
fi

mkdir "$AUTOTALYS_DIR"
cd "$AUTOTALYS_DIR"

echo "Cloning the entire Autotalys system into " $AUTOTALYS_DIR
echo

clone()
{
    local repo=$1
    local url=$2

    echo "***** Cloning $repo"
    git clone "$url" "$repo"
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
    clone "$code" "https://github.com/arjankoning1/${code}.git"
done

#
# Exfortables
#
git clone --depth=1 --filter=blob:none --no-checkout \
    https://github.com/arjankoning1/exfortables.git exfortables

git -C exfortables sparse-checkout set --no-cone '/n/' '/p/' '/g/' '/d/' '/a/' '/t/' '/h/' '/FY/'
git -C exfortables checkout main

#
# Other codes
#
clone NJOY2016 \
    "https://github.com/njoy/NJOY2016.git"

clone PREPRO \
    "https://github.com/IAEA-NDS/PREPRO.git"

clone ENDF-utility-codes \
    "https://github.com/IAEA-NDS/ENDF-utility-codes.git"

clone fudge \
    "https://github.com/LLNL/fudge.git"

#
# Put the main installation script at the top level
#
chmod +x autotalys_tools/bin/install_autotalys.bash
ln -sfn autotalys_tools/bin/install_autotalys.bash install_autotalys.bash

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
