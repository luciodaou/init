#!/bin/bash

# Define common packages
COMMON_PACKAGES="util-linux zsh binutils git wget cmake nano direnv net-tools"

# Function to run installation
install_packages() {
    MANAGER=$1
    shift
    PACKAGES=$@
    
    echo "Detected system. Installing with: $MANAGER"
    echo "Packages: $PACKAGES"
    
    $MANAGER $PACKAGES
}

# ==========================================
# 1. DETECT TERMUX (Android)
# ==========================================
if [ -n "$TERMUX_VERSION" ] || [ -d "/data/data/com.termux" ]; then
    echo "Termux environment detected."
    pkg update -y
    # Termux mappings: openssl-devel -> openssl, python -> python (is v3)
    install_packages "pkg install -y" $COMMON_PACKAGES python openssl which
    exit 0
fi

# ==========================================
# 2. LINUX CONFIGURATION (Root Required)
# ==========================================

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo "Error: This script must be run as root (use sudo) to configure sudoers and install packages."
    exit 1
fi

# Detect the Real User (who called sudo), otherwise fallback to whoami
if [ -n "$SUDO_USER" ]; then
    TARGET_USER=$SUDO_USER
else
    TARGET_USER=$(whoami)
fi

# --- Apply Sudoers Configuration ---
if [ "$TARGET_USER" != "root" ]; then
    echo "Configuring sudoers for user: $TARGET_USER"
    
    # Create separate file in sudoers.d (safer than editing /etc/sudoers directly)
    # Added pacman to the list since we support Arch in this script
    cat > "/etc/sudoers.d/$TARGET_USER" << EOF
$TARGET_USER ALL=(ALL:ALL) ALL
$TARGET_USER ALL = NOPASSWD : /usr/bin/dnf, /usr/bin/sudo, /usr/bin/yum, /usr/bin/apt, /usr/bin/nano, /usr/bin/pacman
EOF

    # Ensure correct permissions for sudoers file (must be 0440)
    chmod 0440 "/etc/sudoers.d/$TARGET_USER"
    echo "Sudoers updated."
else
    echo "Running as raw root user. Skipping sudoers self-configuration."
fi

# ==========================================
# 3. DETECT DISTRO & INSTALL
# ==========================================

if [ -f /etc/os-release ]; then
    . /etc/os-release
    
    case $ID in
        fedora|rhel|centos)
            install_packages "dnf install -y" $COMMON_PACKAGES python3 passwd cracklib-dicts which util-linux-user openssl-devel
            ;;

        debian|ubuntu|pop|kali|mint)
            apt update
            install_packages "apt install -y" $COMMON_PACKAGES python3 passwd cracklib-runtime libssl-dev
            ;;

        arch|manjaro|endeavouros)
            pacman -Sy
            # Arch mappings: openssl-devel -> openssl, passwd -> shadow
            install_packages "pacman -S --noconfirm" $COMMON_PACKAGES python shadow cracklib which openssl
            ;;

        *)
            echo "Unsupported distribution: $ID"
            exit 1
            ;;
    esac
else
    echo "Cannot detect operating system."
    exit 1
fi