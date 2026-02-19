#!/bin/bash

# 1. Zaroori packages install karna (QEMU aur Cloud Image Utils)
echo "Packages update aur install ho rahe hain..."
sudo apt update
sudo apt install -y qemu-system-x86 qemu-utils cloud-image-utils wget

# 2. Variables set karna
IMAGE_URL="https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img"
BASE_IMG="jammy-server-cloudimg-amd64.img"
DISK_IMG="my-ubuntu-disk.qcow2"
SEED_IMG="seed.img"
DISK_SIZE="20G" # Tum isko 50G bhi kar sakte ho, starting me space nahi lega

# 3. Ubuntu Cloud Image download karna (sirf tab agar pehle se nahi hai)
if [ ! -f "$BASE_IMG" ]; then
    echo "Ubuntu 22.04 Cloud Image download ho rahi hai (~600MB)..."
    wget -O $BASE_IMG $IMAGE_URL
else
    echo "Cloud image pehle se downloaded hai."
fi

# 4. Login details ke liye Cloud-init configuration banana
echo "Cloud-init configuration ban rahi hai..."
cat > user-data <<EOF
#cloud-config
password: password123
chpasswd: { expire: False }
ssh_pwauth: True
EOF

touch meta-data

# 5. Cloud-init config se seed image banana
echo "Seed image (login configs) create ho rahi hai..."
cloud-localds $SEED_IMG user-data meta-data

# 6. Thin-provisioned disk banana (Base image ko link karke)
echo "Thin-provisioned disk create ho rahi hai..."
qemu-img create -f qcow2 -b $BASE_IMG -F qcow2 $DISK_IMG $DISK_SIZE

echo "=================================================="
echo "✅ Setup Complete! Disk space bacha liya gaya hai."
echo "=================================================="
echo "VM start karne ke liye ye command run karo:"
echo ""
echo "qemu-system-x86_64 -machine accel=kvm:tcg -m 2048 -smp 2 -hda $DISK_IMG -hdb $SEED_IMG -nographic"
echo ""
echo "👉 Login Username: ubuntu"
echo "👉 Login Password: password123"
