#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

function config_livecd() {
    timedatectl > /dev/null
    ln -sf /usr/share/zoneinfo/Asia/Shanghai /etc/localtime

    reflector --verbose \
        --country China \
        --protocol https \
        --age 12 \
        --fastest 5 \
        --sort rate \
        --save /etc/pacman.d/mirrorlist

    sed -i 's/#Color/Color/g' /etc/pacman.conf
    if ! grep -q archlinuxcn /etc/pacman.conf;  then
        {
            echo '[archlinuxcn]'
            # shellcheck disable=SC2016
            echo 'Server = https://mirrors.ustc.edu.cn/archlinuxcn/$arch'
        } >> /etc/pacman.conf
    fi
    pacman -Syy
}

function gen_partation() {
    python3 "${SCRIPT_DIR}"/gen_part.py /dev/nvme0n1
    sfdisk /dev/nvme0n1 < part.sfdisk
}

function mount_partation() {
    mkfs.fat -F 32 -I -n EFI /dev/nvme0n1p1
    mkfs.ext4 -F -L Kernel /dev/nvme0n1p2
    mkfs.btrfs -f -L Arch -n 32k /dev/nvme0n1p3

    mount /dev/nvme0n1p3 /mnt
    btrfs subvolume create /mnt/{@,var,home}
    umount /mnt

    mount /dev/nvme0n1p3 -o compress=zstd:3,subvol=/@ /mnt
    mount /dev/nvme0n1p3 -o compress=zstd:3,subvol=/var --mkdir /mnt/var
    mount /dev/nvme0n1p3 -o compress=zstd:3,subvol=/home --mkdir /mnt/home
    chattr +C /mnt/var

    mount -o x-initrd.mount /dev/nvme0n1p2 /mnt/boot --mkdir
    mkdir -p /mnt/boot/{modules,efi}
    mount -o fmask=0077,dmask=0077 /dev/nvme0n1p1 /mnt/boot/efi
    mount -o x-initrd.mount --bind /mnt/boot/modules /mnt/usr/lib/modules --mkdir
}

function install_base() {
    if grep -qi intel /proc/cpuinfo;    then
        ucode=intel-ucode
    elif grep -qi amd /proc/cpuinfo;    then
        ucode=amd-ucode
    else
        echo "======================"
        echo "this CPU not intel/amd"
        echo "======================"
    fi
    pacstrap -K /mnt base linux "$ucode" linux-firmware archlinuxcn-keyring btrfs-progs

    genfstab -U /mnt > /mnt/etc/fstab
    sed -i -E '/^[^#][^[:space:]]*[[:space:]]+\/boot[[:space:]]/ s|(rw,relatime)|\1,x-initrd.mount|' /mnt/etc/fstab
    sed -i -E '\|/usr/lib/modules[[:space:]]+none| s|(rw,bind)|\1,x-initrd.mount|' /mnt/etc/fstab
}

config_livecd
gen_partation
mount_partation
install_base

cp -R "$SRC_DIR/tag-system/." /mnt/
mkdir -p /mnt/root/config
cp -R "$SRC_DIR/." /mnt/root/config/
arch-chroot -S /mnt /root/config/tag-install/chroot.sh
