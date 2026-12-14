#!/bin/bash
set -euo pipefail

function install_app() {
    sudo pacman -S \
        adobe-source-han-sans-cn-fonts adobe-source-han-serif-cn-fonts chafa \
        clang cowsay debugedit dmidecode dnsmasq elfutils engrampa exfatprogs \
        fakeroot fcitx5-gtk fcitx5-nord fcitx5-qt fcitx5-rime ffmpegthumbnailer \
        fuzzel fwupd firefox-i18n-zh-cn game-devices-udev glow greetd grim \
        gucharmap gvfs jq hyprland imagemagick kvantum less lftp libadwaita \
        libmtp lolcat lshw lsof lzop mako mate-polkit mpc mpd mpv-mpris \
        mtpaint noto-fonts-emoji ntfsprogs nwg-look obs-studio openbsd-netcat \
        oxygen-icons oxygen-icons-svg pandoc-bin passt pavucontrol pipewire-alsa \
        pipewire-pulse python-ffmpeg-progress-yield python-flake8 python-pip \
        python-pylint pqiv qemu-desktop qpwgraph qt6ct qt6-wayland rime-emoji \
        slurp smartmontools socat swaybg swaylock swtpm tesseract-data-chi_sim \
        tesseract-data-chi_sim_vert tesseract-data-eng tftp-hpa thunar-volman \
        tio translate-shell tsocks ttf-jetbrains-mono-nerd tumbler typst unrar \
        unzip v2raya virtio-win virt-manager virt-viewer waybar wezterm-git \
        wl-clipboard xdg-desktop-portal-hyprland xorg-xrdb zathura-pdf-poppler 7zip

    paru -S \
        ventoy-bin vscodium-xdg-dir-patch
}

function init_greetd() {
    if ! grep -q wm_start /etc/pacman.conf;  then
        admin_usr=$(id -nu 1000)
        {
            echo ""
            echo "[initial_session]"
            echo "command = '/usr/bin/bash -c \"bash /home/${admin_usr}/.local/bin/wm_start\"'"
            echo "user = ${admin_usr}"
        } | sudo tee -a /etc/greetd/config.toml > /dev/null
    fi
    sudo systemctl enable greetd.service
}

function gpu_amd() {
    gpus=$(lspci -d ::03xx -nn | grep -i '1002:' || true)
    [[ -z "$gpus" ]] && return;

    paru -S vulkan-radeon libvdpau-va-gl
}

function gpu_intel() {
    local old=(11 25 27 29 35 71 a0)
    local libva=(00 01 04 0a 0d 0f 22 2a 2e)
    local force_xe=(46 9a)

    local -a packages=(libvdpau-va-gl)
    local -a xe_ids=()
    local line id p

    while read -r line; do
        id=$(grep -oP '(?<=8086:)[0-9a-fA-F]{4}' <<<"$line" || true)
        [[ -z "$id" ]] && continue
        id=${id,,}
        p=${id:0:2}

        if [[ " ${old[*]} " == *" $p "* ]]; then
            echo "0x$id: old, VA-API not supported"
            return
        elif [[ " ${libva[*]} " == *" $p "* ]]; then
            echo "0x$id: libva-intel-driver"
            packages+=(libva-intel-driver)
        else
            echo "0x$id: intel-media-driver"
            packages+=(vulkan-intel)
            packages+=(intel-media-driver)
            packages+=(linux-firmware-intel)
            if [[ " ${force_xe[*]} " == *" $p "* ]]; then
                echo "0x$id: force xe driver"
                xe_ids+=("$id")
            fi
        fi
    done < <(lspci -nnd ::03xx | grep -i '8086:' || true)

    # write modprobe config (merge multiple devices)
    if (( ${#xe_ids[@]} > 0 )); then
        mapfile -t xe_ids < <(printf '%s\n' "${xe_ids[@]}" | sort -u)
        local i915_force xe_force
        i915_force=$(printf '!%s,' "${xe_ids[@]}"); i915_force=${i915_force%,}
        xe_force=$(printf '%s,'  "${xe_ids[@]}"); xe_force=${xe_force%,}
        {
            echo "options i915 force_probe=${i915_force}"
            echo "options xe   force_probe=${xe_force}"
        } | sudo tee /etc/modprobe.d/intel_xe.conf > /dev/null
    fi

    # install drivers
    if (( ${#packages[@]} > 0 )); then
        mapfile -t packages < <(printf '%s\n' "${packages[@]}" | sort -u)
        paru -S "${packages[@]}"
    fi
}

function gpu_nvidia() {
    gpus=$(lspci -d ::03xx -nn | grep -i '10de:' || true)
    [[ -z "$gpus" ]] && return;

    open=0; private=0

    while read -r line; do
        id=$(grep -oP '10de:\K[0-9a-fA-F]{4}' <<< "$line" | head -1) || continue
        n=$((16#$id))
        if (( n >= 0x1E00 )); then
            open=1  # Turing+       → nvidia-open
        elif (( n >= 0x1300 )); then
            private=1   # Maxwell~Volta → nvidia-580xx-dkms
        fi
    done <<< "$gpus"

    local -a packages=(nvidia-settings nvidia-prime libva-nvidia-driver)
    if (( open ));    then
        echo "install: nvidia-open"
        packages+=(nvidia-open)
    elif (( private )); then
        echo "install: nvidia-580xx-dkms"
        packages+=(linux-headers nvidia-580xx-dkms)
    else
        echo "install: nouveau"
        packages=(nouveau-fw)
    fi

    paru -S "${packages[@]}"
}

function init_gpu() {
    paru -S mesa-utils vulkan-tools libva-utils nvtop

    gpu_amd
    gpu_intel
    gpu_nvidia

    sudo mkinitcpio -P
}

function init_mpd() {
    mkdir -p "${HOME}/.local/share/mpd"
    systemctl enable --user mpd
    mpc update
    mpc listall | mpc add
    mpc repeat on
    mpc random on
}

function init_flathub() {
    flatpak remote-add --if-not-exists --user flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    flatpak remote-modify --user flathub --url=https://mirrors.cernet.edu.cn/flathub
}

function init_rcm() {
    rcup -t rcm
    RCRC="${HOME}/.config/rcm/rcrc" rcup
}

install_app
init_gpu

init_greetd
init_mpd
init_flathub
init_rcm
