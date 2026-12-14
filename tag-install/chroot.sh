#!/bin/bash
set -euo pipefail

export LANG="${LANG:-C.UTF-8}"
export LC_ALL="${LC_ALL:-C.UTF-8}"

function init_host() {
    echo "Yi-Arch" > /etc/hostname
    if ! grep -q Yi-Arch /etc/hosts;  then
        printf "127.0.0.1\tYi-Arch\n" >> /etc/hosts
    fi

    ln -sf /usr/share/zoneinfo/Asia/Shanghai /etc/localtime

    sed -i 's|^#en_GB.UTF-8 UTF-8|en_GB.UTF-8 UTF-8|; s|^#zh_CN.UTF-8 UTF-8|zh_CN.UTF-8 UTF-8|' /etc/locale.gen
    echo "LANG=en_GB.UTF-8" > /etc/locale.conf
    locale-gen

    sed -i 's/^[[:space:]]*#set bell-style none[[:space:]]*$/set bell-style none/' /etc/inputrc
}

function init_pacman() {
    sed -i 's/#Color/Color/g' /etc/pacman.conf
    if ! grep -q archlinuxcn /etc/pacman.conf;  then
        {
            echo '[archlinuxcn]'
            # shellcheck disable=SC2016
            echo 'Server = https://mirrors.ustc.edu.cn/archlinuxcn/$arch'
        } >> /etc/pacman.conf
    fi
    pacman -Syyuu
    pacman -S \
        bash-completion bc bluez bluez-utils bottom brightnessctl dosfstools \
        downgrade efifs flatpak htop iwd lazygit libqalculate mandoc man-pages \
        neovim nfs-utils nnn openssh paru patch pciutils pv rsync smbclient \
        shellcheck-static sudo tinyxxd tlp tree usbutils wget xdg-user-dirs \
        zram-generator sof-firmware alsa-ucm-conf

    ln -sf /usr/bin/nvim /usr/bin/vim
    ln -sf /usr/bin/nvim /usr/bin/vi
    ln -sf /usr/bin/systemctl /usr/bin/reboot
    ln -sf /usr/bin/systemctl /usr/bin/poweroff
}

function config_passwd() {
    if [ $# -eq 0 ]; then
        echo "====================="
        echo ""
        echo "Add Admin username: "
        echo ""
        echo "====================="
        read -r -p "Enter Admin username: " username
        echo
        if ! grep -q "^$username:" /etc/passwd; then
            useradd -m -G wheel -s /bin/bash "$username" || {
                echo "Failed to create user $username" >&2
                return 1
            }
        fi
        mkdir -p /etc/sudoers.d/
        {
            echo "Defaults timestamp_timeout=0"
            echo "$username ALL=(ALL:ALL) ALL"
        } > /etc/sudoers.d/99_custom
    else
        username=$1
    fi

    echo "================="
    echo ""
    echo "Config $username:"
    echo ""
    echo "================="

    local rootpw rootpw2
    while :; do
        read -r -s -p "Enter password: " rootpw
        echo
        read -r -s -p "Confirm password: " rootpw2
        echo

        # 1. 不能为空（必须先于匹配检查，否则两个空密码会被当成"匹配成功"）
        if [[ -z "$rootpw" ]]; then
            echo "Password cannot be empty. Please try again." >&2
            continue
        fi

        # 2. 两次必须一致
        if [[ "$rootpw" != "$rootpw2" ]]; then
            echo "Passwords do not match. Please try again." >&2
            continue
        fi

        break
    done

    printf '%s:%s\n' "$username" "$rootpw" | chpasswd
    unset rootpw rootpw2
}

function config_users() {
    config_passwd root
    config_passwd
}

function config_boot() {
    PARTUUID=$(findmnt -no PARTUUID /)
    if grep -qi intel /proc/cpuinfo;    then
        UCODE=intel-ucode
    else
        UCODE=amd-ucode
    fi

    {
        echo "default  Arch.conf"
        echo "timeout  0"
        echo "console-mode auto"
        echo "editor   no"
    } > /boot/efi/loader/loader.conf

    {
        printf "title\tArch Linux\n"
        printf "linux\tvmlinuz-linux\n"
        printf "initrd\t/initramfs-linux.img\n"
        printf "initrd\t/%s.img\n" "$UCODE"
        printf "options\troot=PARTUUID='%s' rw rootflags=subvol=@ zswap.enabled=0\n" "$PARTUUID"
    } > /boot/loader/entries/Arch.conf

    {
        printf "title\tArch Linux (Fallback Kernel)\n"
        printf "linux\tvmlinuz-linux-fallback\n"
        printf "initrd\t/initramfs-linux-fallback.img\n"
        printf "initrd\t/%s.img\n" "$UCODE"
        printf "options\troot=PARTUUID='%s' rw rootflags=subvol=@ zswap.enabled=0\n" "$PARTUUID"
    } > /boot/loader/entries/Arch-fallback-kernel.conf

    {
        printf "title\tArch Linux (Fallback Rootfs)\n"
        printf "linux\tvmlinuz-linux\n"
        printf "initrd\t/initramfs-linux.img\n"
        printf "initrd\t/%s.img\n" "$UCODE"
        printf "options\troot=PARTUUID='%s' rw rootflags=subvol=/@ro zswap.enabled=0\n" "$PARTUUID"
    } > /boot/loader/entries/Arch-fallback-rootfs.conf

    {
        printf "title\tArch Linux (Fallback All)\n"
        printf "linux\tvmlinuz-linux-fallback\n"
        printf "initrd\t/initramfs-linux-fallback.img\n"
        printf "initrd\t/%s.img\n" "$UCODE"
        printf "options\troot=PARTUUID='%s' rw rootflags=subvol=@ro zswap.enabled=0\n" "$PARTUUID"
    } > /boot/loader/entries/Arch-fallback-all.conf

    unset PARTUUID
    unset UCODE
}

function install_boot() {
    bootctl --esp-path=/boot/efi/ --boot-path=/boot install
    mkdir -p /boot/efi/EFI/systemd/drivers
    cp /usr/lib/efifs-x64/ext2_x64.efi /boot/efi/EFI/systemd/drivers
    config_boot
    mkinitcpio -P
}

function systemd_enable() {
    systemctl enable systemd-zram-setup@zram0.service
    systemctl enable systemd-networkd
    systemctl enable systemd-resolved
    systemctl enable bluetooth
    systemctl enable iwd
}

init_host
init_pacman
install_boot
systemd_enable
config_users

admin_usr=$(id -nu 1000)
mv /root/config "/home/$admin_usr/.dotfiles"
chown -R "${admin_usr}":"${admin_usr}" "/home/$admin_usr/.dotfiles"
