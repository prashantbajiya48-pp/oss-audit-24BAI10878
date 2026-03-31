#!/bin/bash
# Script 2: FOSS Package Inspector
# Author: PRASHANT BAJIYA | Course: Open Source Software
# Date: 29 March 2026
# Description: Inspects VLC package installation and philosophy

# Configuration
PACKAGE="vlc-bin"                            # Target package for inspection
ALT_PACKAGES=("vlc-bin" "vlc-plugin-base" "libvlc-dev")  # Alternative names

echo "============================================================"
echo "      FOSS PACKAGE INSPECTOR - VLC MEDIA PLAYER"
echo "============================================================"
echo ""

# Installation instructions if not found
if dpkg -l | grep -q "^ii  $PACKAGE"; then
    echo "$PACKAGE is installed."

    # Get version
    version=$(dpkg -l | grep "^ii  $PACKAGE" | awk '{print $3}')
    echo "Version: $version"

else
    echo "$software is NOT installed."
    exit 1
fi

echo ""
echo "============================================================"
echo "          PHILOSOPHY ANALYSIS"
echo "============================================================"
echo ""

# Case statement for philosophical context
case $PACKAGE in
    vlc-bin)
        echo "VLC MEDIA PLAYER - PHILOSOPHICAL NOTE"
        echo "-------------------------------------"
        echo "Born from student necessity at École Centrale Paris in 1996,"
        echo "VLC embodies the transformative potential of educational"
        echo "open-source development. What began as a campus network"
        echo "streaming solution became a global multimedia standard,"
        echo "proving that technical excellence and ethical software"
        echo "licensing can coexist. The traffic cone mascot—originating"
        echo "from a student prank—symbolizes VLC's irreverent challenge"
        echo "to corporate software conventions. Dual-licensed under GPL"
        echo "and LGPL, VLC balances software freedom with practical"
        echo "commercial integration, enabling both community contribution"
        echo "and legitimate business usage."
        ;;
    httpd|apache2)
        echo "APACHE HTTP SERVER"
        echo "The web server that built the open internet through"
        echo "collaborative development and permissive licensing."
        ;;
    mysql|mariadb)
        echo "MYSQL/MARIADB"
        echo "Open-source database at the heart of millions of applications,"
        echo "demonstrating dual-license commercial viability."
        ;;
    firefox)
        echo "MOZILLA FIREFOX"
        echo "A nonprofit organization fighting for user privacy and"
        echo "web standards against corporate browser monopolies."
        ;;
    linux-image*)
        echo "LINUX KERNEL"
        echo "The foundation of modern computing, proving that complex"
        echo "technical infrastructure can be developed openly."
        ;;
    git)
        echo "GIT VERSION CONTROL"
        echo "Linus Torvalds' replacement for proprietary BitKeeper,"
        echo "enabling distributed collaboration at global scale."
        ;;
    *)
        echo "OPEN SOURCE PRINCIPLE"
        echo "This package contributes to the ecosystem of freely"
        echo "available, modifiable, and redistributable software."
        ;;
esac

echo ""
echo "============================================================"
echo "          End of Package Inspection"
echo "============================================================"
