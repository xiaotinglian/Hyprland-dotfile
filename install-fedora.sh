#!/usr/bin/env bash
set -Eeuo pipefail

if [[ ! -f /etc/fedora-release ]]; then
    printf 'This installer supports Fedora only.\n' >&2
    exit 1
fi

if [[ $EUID -eq 0 ]]; then
    PRIVILEGE=()
    DNF=(dnf)
else
    if ! command -v sudo >/dev/null 2>&1; then
        printf 'Install sudo or run this script as root.\n' >&2
        exit 1
    fi
    PRIVILEGE=(sudo)
    DNF=(sudo dnf)
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP_SUFFIX="$(date +%Y%m%d%H%M%S)"
STATE_DIR="$HOME/.local/state/hyprland-dotfile-installer"
RESUME_MARKER="$STATE_DIR/resume-after-mok"
PROFILE="$HOME/.bash_profile"
RESUME_AFTER_MOK="${1:-}"

if [[ -n "$RESUME_AFTER_MOK" && "$RESUME_AFTER_MOK" != "--resume-after-mok" ]]; then
    printf 'Usage: %s [--resume-after-mok]\n' "$0" >&2
    exit 2
fi

install_resume_hook() {
    install -d "$STATE_DIR"
    printf '%s\n' "$SCRIPT_DIR" > "$RESUME_MARKER"
    touch "$PROFILE"
    if ! grep -Fq '# BEGIN HYPRLAND DOTFILES RESUME' "$PROFILE"; then
        cat >> "$PROFILE" <<'EOF'

# BEGIN HYPRLAND DOTFILES RESUME
if [[ -f "$HOME/.local/state/hyprland-dotfile-installer/resume-after-mok" ]]; then
    HYPR_DOTFILES_REPO="$(< "$HOME/.local/state/hyprland-dotfile-installer/resume-after-mok")"
    bash "$HYPR_DOTFILES_REPO/install-fedora.sh" --resume-after-mok
fi
# END HYPRLAND DOTFILES RESUME
EOF
    fi
}

remove_resume_hook() {
    sed -i '/^# BEGIN HYPRLAND DOTFILES RESUME$/,/^# END HYPRLAND DOTFILES RESUME$/d' "$PROFILE"
    rm -f -- "$RESUME_MARKER"
}

reboot_for_mok_enrollment() {
    install_resume_hook
    printf 'On the MOK screen, choose Enroll MOK, confirm the key, and enter the enrollment password.\n'
    printf 'Rebooting now. The installer will resume after you log in to this TTY with Bash.\n'
    "${PRIVILEGE[@]}" systemctl reboot
    exit 0
}

if [[ "$RESUME_AFTER_MOK" == "--resume-after-mok" ]]; then
    if [[ ! -f "$RESUME_MARKER" ]]; then
        printf 'No Secure Boot resume checkpoint was found.\n' >&2
        exit 1
    fi
    if "${PRIVILEGE[@]}" mokutil --test-key /etc/pki/akmods/certs/public_key.der >/dev/null 2>&1; then
        remove_resume_hook
        printf 'MOK enrollment confirmed; resuming installation.\n'
    else
        printf 'The akmods key is not enrolled yet; stage it again for MOK enrollment.\n'
        "${PRIVILEGE[@]}" mokutil --import /etc/pki/akmods/certs/public_key.der
        reboot_for_mok_enrollment
    fi
else
    printf 'Installing Fedora package manager plugins and Git...\n'
    "${DNF[@]}" install -y dnf5-plugins git || "${DNF[@]}" install -y dnf-plugins-core git

    printf 'Enabling COPR repositories...\n'
    "${DNF[@]}" copr enable -y prankstr/vibepanel
    "${DNF[@]}" copr enable -y lionheartp/Hyprland
    "${DNF[@]}" copr enable -y sneexy/zen-browser
    "${DNF[@]}" copr enable poesty/go-musicfox

    printf 'Enabling RPM Fusion repositories...\n'
    FEDORA_VERSION="$(rpm -E %fedora)"
    "${DNF[@]}" install -y \
        "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm" \
        "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm"

    printf 'Preparing NVIDIA Secure Boot signing key...\n'
    "${DNF[@]}" install -y akmods kmodtool mokutil openssl
    if ! SB_STATE="$("${PRIVILEGE[@]}" mokutil --sb-state 2>&1)"; then
        printf 'Unable to query Secure Boot state. Secure Boot requires UEFI firmware.\n%s\n' "$SB_STATE" >&2
        exit 1
    fi
    printf '%s\n' "$SB_STATE"

    if [[ ! -s /etc/pki/akmods/certs/public_key.der ]]; then
        "${PRIVILEGE[@]}" kmodgenca -a
    fi

    if ! "${PRIVILEGE[@]}" mokutil --test-key /etc/pki/akmods/certs/public_key.der >/dev/null 2>&1; then
        printf 'Stage the akmods signing key for enrollment at the next reboot.\n'
        "${PRIVILEGE[@]}" mokutil --import /etc/pki/akmods/certs/public_key.der
        if [[ "$SB_STATE" != *"SecureBoot enabled"* ]]; then
            printf 'Secure Boot is not enabled in firmware. Enable it during the reboot to enroll the key.\n'
        fi
        reboot_for_mok_enrollment
    fi
    printf 'The akmods signing key is already enrolled.\n'
fi

printf 'Installing Hyprland, desktop utilities, and configured applications...\n'
"${DNF[@]}" install -y \
    akmod-nvidia \
    brightnessctl \
    cliphist  \
    gamemode \
    mangohud \
    obs-studio \
    playerctl \
    btop \
    fcitx5 \
    fcitx5-chinese-addons \
    fcitx5-gtk \
    fcitx5-qt \
    gnome-calculator \
    hyprland \
    hyprland-guiutils \
    hyprlock \
    hyprshot \
    kitty \
    nautilus \
    vim \
    NetworkManager \
    hyprpolkitagent \
    qt6ct \
    rofi-wayland \
    slurp \
    udisks2 \
    vibepanel \
    xdg-desktop-portal \
    xdg-desktop-portal-gtk \
    xdg-desktop-portal-hyprland \
    xdg-utils \
    xorg-x11-drv-nvidia-cuda \
    zen-browser \
    go-musicfox \
    wireplumber \
    steam \
    ly

install -d "$CONFIG_DIR"

link_config() {
    local source="$1"
    local destination="$2"

    if [[ -L "$destination" && "$(readlink -- "$destination")" == "$source" ]]; then
        return
    fi

    if [[ -e "$destination" || -L "$destination" ]]; then
        mv -- "$destination" "$destination.backup-$BACKUP_SUFFIX"
        printf 'Backed up existing config: %s\n' "$destination.backup-$BACKUP_SUFFIX"
    fi

    ln -s -- "$source" "$destination"
}

for config in hypr kitty rofi uwsm vibepanel papdieo fcitx5; do
    link_config "$SCRIPT_DIR/$config" "$CONFIG_DIR/$config"
done

link_config "$SCRIPT_DIR/environment.d" "$CONFIG_DIR/environment.d"
link_config "$SCRIPT_DIR/user-dirs.dirs" "$CONFIG_DIR/user-dirs.dirs"
link_config "$SCRIPT_DIR/user-dirs.locale" "$CONFIG_DIR/user-dirs.locale"

printf 'Enabling NetworkManager and Bluetooth...\n'
if [[ $EUID -eq 0 ]]; then
    systemctl enable --now NetworkManager bluetooth
else
    sudo systemctl enable --now NetworkManager bluetooth
fi

printf 'Configuring Ly as the display manager...\n'
if "${PRIVILEGE[@]}" systemctl is-active --quiet display-manager.service ||
    "${PRIVILEGE[@]}" systemctl is-enabled --quiet display-manager.service; then
    "${PRIVILEGE[@]}" systemctl disable --now display-manager.service
fi
"${PRIVILEGE[@]}" systemctl disable --now getty@tty2.service
"${PRIVILEGE[@]}" systemctl enable ly@tty2.service
"${PRIVILEGE[@]}" systemctl set-default graphical.target

printf '\nInstallation complete.\n'
printf 'Wait several minutes for akmods to build the NVIDIA kernel module.\n'
printf 'After the build finishes, reboot once more to load the NVIDIA driver.\n'
printf 'After reboot, select the Hyprland UWSM session in Ly and log in.\n'
printf 'To start it manually from a TTY, run:\n'
printf '  uwsm start hyprland-uwsm.desktop\n'
printf 'Review hypr/config/monitor.lua and uwsm/env for your hardware before starting.\n'
