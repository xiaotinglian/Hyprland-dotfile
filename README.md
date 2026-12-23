
## Fedora minimal install

From a TTY, run the bootstrap script with curl:

```sh
curl -fsSL https://raw.githubusercontent.com/xiaotinglian/Hyprland-dotfile/main/bootstrap-fedora.sh | bash
```

Run it as your normal user with sudo access. The bootstrap installs Git if
needed, clones the repository to `~/.local/share/Hyprland-dotfile`, and starts
the main installer.

The script enables the COPR and RPM Fusion repositories used by this setup,
installs Ly, Hyprland, UWSM, Vibepanel, Zen Browser, NVIDIA's akmod driver, OBS
Studio, Steam, GameMode, MangoHud, and the configured utilities, then links the
repository configs into `~/.config`.
Existing configs are backed up before links are created. Keep the cloned
repository in place so those links continue to work.

Before installing NVIDIA, the script prepares and stages an akmods signing
key, then reboots for MOK enrollment. Set a temporary enrollment password when
prompted. In the firmware enrollment screen, select **Enroll MOK**, confirm the
key, and enter that password. The script cannot enable Secure Boot in firmware:
if it is currently off, enable it in UEFI settings during this reboot. After
enrollment, log in to the TTY with Bash; the installer resumes automatically
and completes the package and config setup. Keep the akmods private key secure.

The installer enables Ly on TTY 2, disables the getty on that TTY, and sets
graphical boot as the default. After installation and reboot, choose the
Hyprland UWSM session in Ly and log in. TTY 1 remains available for recovery
(switch with `Ctrl`+`Alt`+`F1`). To start manually from a TTY, run:

```sh
uwsm start hyprland-uwsm.desktop
```

The launcher is Rofi, media/audio/brightness controls use standard standalone
tools, and Vibepanel supplies the panel and quick settings.
