#!/bin/bash

# --- Color Variables ---
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

echo -e "${CYAN}🚀 Starting Automated Thin-Provisioned Ubuntu VM Setup...${NC}"

# 1. Install Dependencies
echo -e "${YELLOW}📦 Installing required packages (QEMU, Cloud Utils)...${NC}"
sudo apt update -y > /dev/null 2>&1
sudo apt install -y qemu-system-x86 qemu-utils cloud-image-utils wget > /dev/null 2>&1
echo -e "${GREEN}✅ Packages installed successfully!${NC}"

# 2. Variables
BASE_IMG="jammy-server-cloudimg-amd64.img"
IMAGE_URL="https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img"
DISK_IMG="my-ubuntu-disk.qcow2"
SEED_IMG="seed.img"
DISK_SIZE="20G"

# 3. Download Cloud Image
if [ ! -f "$BASE_IMG" ]; then
    echo -e "${BLUE}⬇️ Downloading Ubuntu 22.04 Cloud Image (~600MB)...${NC}"
    wget -q --show-progress -O $BASE_IMG $IMAGE_URL
else
    echo -e "${GREEN}✅ Cloud image already exists! Skipping download.${NC}"
fi

# 4. Configure Cloud-init for ROOT access
echo -e "${YELLOW}⚙️ Configuring system for direct ROOT access...${NC}"
cat > user-data <<EOF
#cloud-config
disable_root: false
chpasswd:
  list: |
    root:root
  expire: False
ssh_pwauth: True
EOF

touch meta-data

# 5. Generate Seed Image
echo -e "${BLUE}🌱 Generating cloud-init seed image...${NC}"
cloud-localds $SEED_IMG user-data meta-data > /dev/null 2>&1

# 6. Create Thin QCOW2 Disk
echo -e "${YELLOW}💾 Creating ${DISK_SIZE} thin-provisioned disk...${NC}"
qemu-img create -f qcow2 -b $BASE_IMG -F qcow2 $DISK_IMG $DISK_SIZE > /dev/null 2>&1

echo -e "${GREEN}✨ Setup Complete! Booting the VM now...${NC}"
echo -e "${CYAN}==========================================${NC}"
echo -e "${CYAN}🔑 Username: ${GREEN}root${NC}"
echo -e "${CYAN}🔑 Password: ${GREEN}root${NC}"
echo -e "${CYAN}==========================================${NC}"
echo -e "${YELLOW}⏳ Note: During the first boot, cloud-init will run in the background."
echo -e "Press 'Enter' a couple of times if the login prompt doesn't show up immediately.${NC}\n"

# 7. Auto-start the VM
qemu-system-x86_64 \
  -machine accel=kvm:tcg \
  -m 2048 \
  -smp 2 \
  -hda $DISK_IMG \
  -hdb $SEED_IMG \
  -nographic
