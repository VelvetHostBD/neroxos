#!/usr/bin/env bash

export TERM=xterm

# ================= COLORS =================
RED='\033[1;31m'
GREEN='\033[1;32m'
BLUE='\033[1;34m'
CYAN='\033[1;36m'
YELLOW='\033[1;33m'
NC='\033[0m'

# ================= CLEAR =================
clear_screen() {
    clear
}

# ================= BANNER =================
banner() {
    clear_screen
    echo -e "${RED}"
    cat << "EOF"

 ███╗   ██╗███████╗██████╗  ██████╗ ██╗  ██╗
 ████╗  ██║██╔════╝██╔══██╗██╔═══██╗╚██╗██╔╝
 ██╔██╗ ██║█████╗  ██████╔╝██║   ██║ ╚███╔╝ 
 ██║╚██╗██║██╔══╝  ██╔══██╗██║   ██║ ██╔██╗ 
 ██║ ╚████║███████╗██║  ██║╚██████╔╝██╔╝ ██╗
 ╚═╝  ╚═══╝╚══════╝╚═╝  ╚═╝ ╚═════╝ ╚═╝  ╚═╝

EOF

echo -e "${CYAN}        AUTO VPS SETUP MENU${NC}"
echo -e "${BLUE}            By : NeroxBD${NC}"
echo
}

# ================= MAIN MENU =================
main_menu() {
    banner

    echo -e "${YELLOW}# -------- MAIN MENU -------- #${NC}"
    echo
    echo -e "${GREEN}[1]${NC} 24/7 Setup (Codespace/VPS)"
    echo -e "${GREEN}[2]${NC} Docker Setup"
    echo -e "${GREEN}[3]${NC} Pterodactyl Setup"
    echo -e "${GREEN}[4]${NC} Crafty Controller Setup"
    echo -e "${RED}[0]${NC} Exit"
    echo

    read -r -p "Select Your Choice : " choice

    case $choice in
        1) setup_247 ;;
        2) docker_setup ;;
        3) ptero_menu ;;
        4) crafty_setup ;;
        0) exit_screen ;;
        *) invalid ;;
    esac
}

# ================= 24/7 =================
setup_247() {
    banner

    echo -e "${GREEN}Installing Basic VPS Tools...${NC}"

    sudo apt update -y
    sudo apt install -y screen curl wget htop nano git

    mkdir -p ~/keepalive

    cat > ~/keepalive/keepalive.sh << 'EOF'
#!/bin/bash
while true
do
    echo "Nerox Active: $(date)"
    sleep 300
done
EOF

    chmod +x ~/keepalive/keepalive.sh

    echo
    echo "Run:"
    echo "screen -S nerox ~/keepalive/keepalive.sh"

    back_menu
}

# ================= DOCKER =================
docker_setup() {
    banner

    echo -e "${GREEN}Installing Docker...${NC}"

    sudo apt update -y
    sudo apt install -y curl wget

    curl -fsSL https://get.docker.com | sudo bash

    sudo systemctl enable docker
    sudo systemctl start docker

    echo
    echo -e "${GREEN}Docker Installed Successfully!${NC}"

    back_menu
}

# ================= PTERO =================
ptero_menu() {
    banner

    echo -e "${YELLOW}# ---- PTERODACTYL ---- #${NC}"
    echo
    echo -e "${GREEN}[1]${NC} Panel + Wings"
    echo -e "${GREEN}[2]${NC} Panel Only"
    echo -e "${GREEN}[3]${NC} Wings Only"
    echo -e "${YELLOW}[9]${NC} Back"
    echo -e "${RED}[0]${NC} Exit"
    echo

    read -r -p "Select : " p

    case $p in
        1) ptero_install full ;;
        2) ptero_install panel ;;
        3) ptero_install wings ;;
        9) main_menu ;;
        0) exit_screen ;;
        *) invalid ;;
    esac
}

ptero_install() {
    banner

    echo -e "${GREEN}Installing Dependencies...${NC}"

    sudo apt update -y
    sudo apt install -y curl wget git sudo nano unzip tar

    if [[ "$1" == "full" || "$1" == "wings" ]]; then
        curl -fsSL https://get.docker.com | sudo bash
        sudo systemctl enable docker
        sudo systemctl start docker
    fi

    echo -e "${GREEN}Running Pterodactyl Installer...${NC}"
    bash <(curl -fsSL https://pterodactyl-installer.se)

    back_menu
}

# ================= CRAFTY =================
crafty_setup() {
    banner

    echo -e "${GREEN}Installing Docker (Required)...${NC}"

    sudo apt update -y
    sudo apt install -y curl wget git

    curl -fsSL https://get.docker.com | sudo bash

    sudo systemctl enable docker
    sudo systemctl start docker

    echo -e "${GREEN}Installing Crafty Controller...${NC}"

    mkdir -p ~/crafty
    cd ~/crafty

    cat > docker-compose.yml << 'EOF'
version: "3"

services:
  crafty:
    container_name: crafty
    image: registry.gitlab.com/crafty-controller/crafty-4:latest
    restart: always
    ports:
      - "8000:8000"
      - "8443:8443"
    volumes:
      - ./app:/crafty/app
      - ./logs:/crafty/logs
      - ./backups:/crafty/backups
EOF

    docker compose up -d

    echo
    echo -e "${GREEN}Crafty Installed!${NC}"
    echo "Open: http://YOUR-IP:8000"

    back_menu
}

# ================= BACK =================
back_menu() {
    echo
    echo -e "${YELLOW}[9] Back${NC}"
    echo -e "${RED}[0] Exit${NC}"
    echo

    read -r -p "Choice : " b

    case $b in
        9) main_menu ;;
        0) exit_screen ;;
        *) main_menu ;;
    esac
}

# ================= INVALID =================
invalid() {
    echo -e "${RED}Invalid Option!${NC}"
    sleep 2
    main_menu
}

# ================= EXIT =================
exit_screen() {
    clear
    echo -e "${RED}Thanks For Using NeroxOS Setup!${NC}"
    exit 0
}

# ================= START =================
main_menu
