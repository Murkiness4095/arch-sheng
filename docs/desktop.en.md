# Desktop profiles

[Project home](../README.en.md) · [简体中文](desktop.md)

For manual builds, select TTY, GNOME, KDE, Niri, or Denial. Enable `plasma_mobile` with KDE to build Plasma Mobile. Denial defaults to its mobile shell. Disable `denial_mobile` for the desktop shell.

- **Niri** starts Noctalia. Super+Space opens the Noctalia launcher, Super+D opens Fuzzel, Super+S opens the control center, Super+Enter opens a terminal, Super+Q closes the window, and Super+O opens the overview. Use the arrow keys to move focus, hold Shift to move a window, and use Page Up or Page Down to switch workspaces. The user template installs `~/.config/niri/config.kdl`. The published Sheng repository includes `noctalia`.
- **Plasma Desktop and Plasma Mobile** use the same Arch Linux ARM package repositories and share KWin, Plasma Workspace, and device packages. The mobile image includes the touch shell and on-screen keyboard, with Plasma Mobile preselected at login.
- **Denial Desktop and Denial Mobile** share the aarch64 package and use the signed upstream repository. The mobile profile enables the mobile shell, status bar, and on-screen keyboard. Enable `include_droidloom` for the Droidloom preview or `include_droidloom_gapps` to include Droidloom with Google Play services and the Play Store. Both options are off by default. The upstream preview packages are distributed over HTTPS and are currently unsigned. See the [Droidloom installation guide](https://github.com/denialwm/droidloom/blob/main/docs/INSTALL.md) for existing systems.
- **Graphical images** include Firefox, Fcitx5, Rime with Luna Pinyin, and CJK fonts. Use Ctrl+Space to switch input methods. GNOME uses native Wayland text input and may need the Kimpanel extension for its candidate popup. Mobile profiles keep their session's on-screen keyboard.

## Update an existing Denial installation

For an installation with a published `[sheng]` repository, these commands preserve the active login session. The new login screen takes effect on reboot.

```sh
sudo pacman -Syu greetd greetd-agreety bluez bluez-utils upower power-profiles-daemon sheng-devauth
sudo sheng-denial-login "$(id -un)" --activate
sudo systemctl enable --now bluetooth.service power-profiles-daemon.service sheng-devauth.service
```

Denial uses greetd for its native lock screen and offers a text login after logout. Niri uses greetd with Noctalia Greeter. The original keyboard requires device firmware and the authentication service. Inspect its logs with `sudo journalctl -b -u sheng-devauth -u qteesupplicant --no-pager`.
