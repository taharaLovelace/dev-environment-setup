#!/bin/bash

# Ensure the script is run with sudo privileges
if [ "$EUID" -ne 0 ]; then
  echo -e "\e[31mPlease run this script with sudo:\e[0m sudo ./setup.sh"
  exit 1
fi

echo -e "\e[36mStarting Ubuntu environment setup with redundancy checks...\e[0m"

# Update apt package index silently
echo -e "\n\e[33mUpdating package lists...\e[0m"
apt-get update -y -qq

# Function to install standard packages via APT
install_apt() {
    local name=$1
    local pkg=$2
    local cmd=$3

    echo -ne "\nChecking for $name..."
    if command -v "$cmd" &> /dev/null; then
        echo -e " \e[32m[ALREADY INSTALLED]\e[0m"
        echo -e "    -> Found '$cmd'. Skipping download."
    else
        echo -e " \e[33m[NOT FOUND]\e[0m"
        echo -e "    -> Installing $name via apt..."
        DEBIAN_FRONTEND=noninteractive apt-get install -y -qq $pkg
        
        if [ $? -eq 0 ]; then
            echo -e "    \e[32m[SUCCESS] $name is ready.\e[0m"
        else
            echo -e "    \e[31m[ERROR] Failed to install $name.\e[0m"
        fi
    fi
}

# Function to install developer tools via SNAP (better for getting the latest versions)
install_snap() {
    local name=$1
    local pkg=$2
    local cmd=$3

    echo -ne "\nChecking for $name..."
    if command -v "$cmd" &> /dev/null; then
        echo -e " \e[32m[ALREADY INSTALLED]\e[0m"
        echo -e "    -> Found '$cmd'. Skipping download."
    else
        echo -e " \e[33m[NOT FOUND]\e[0m"
        echo -e "    -> Installing $name via snap..."
        snap install $pkg --classic
        
        if [ $? -eq 0 ]; then
            echo -e "    \e[32m[SUCCESS] $name is ready.\e[0m"
        else
            echo -e "    \e[31m[ERROR] Failed to install $name.\e[0m"
        fi
    fi
}

# 1. Install APT packages (Core utilities & Runtimes)
install_apt "Git" "git" "git"
install_apt "Python 3 & PIP" "python3 python3-pip python3-venv" "python3"
install_apt "Java JDK" "default-jdk" "java"

# 2. Install SNAP packages (Developer Tools)
install_snap "Node.js" "node" "node"
install_snap "Go" "go" "go"
install_snap "VS Code" "code" "code"

# 3. Custom Install for Docker (Using the official convenience script for the latest engine)
echo -ne "\nChecking for Docker..."
if command -v docker &> /dev/null; then
    echo -e " \e[32m[ALREADY INSTALLED]\e[0m"
    echo -e "    -> Found 'docker'. Skipping download."
else
    echo -e " \e[33m[NOT FOUND]\e[0m"
    echo -e "    -> Downloading and installing Docker Engine..."
    
    # Download and run Docker's official install script
    curl -fsSL https://get.docker.com -o get-docker.sh
    sh get-docker.sh --quiet
    rm get-docker.sh
    
    # Add the current user to the 'docker' group so you don't need 'sudo docker' every time
    SUDO_USER_NAME=${SUDO_USER:-$USER}
    usermod -aG docker "$SUDO_USER_NAME"
    
    echo -e "    \e[32m[SUCCESS] Docker installed. User '$SUDO_USER_NAME' added to docker group.\e[0m"
fi

echo -e "\n\e[36m=================================================\e[0m"
echo -e "\e[32mSetup script finished!\e[0m"
echo -e "\e[33mIMPORTANT: You may need to log out and log back in for Docker group permissions to apply.\e[0m"
echo -e "\e[36m=================================================\e[0m"