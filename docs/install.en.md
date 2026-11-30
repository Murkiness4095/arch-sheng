# Installation guide

[Project home](../README.en.md) · [简体中文](install.md)

## Choose an image

| Layout | Download | Root partition |
| --- | --- | --- |
| Arch single boot | `flash-userdata-<profile>.zip` | `userdata`. Flashing overwrites existing user data. |
| Android / Arch dual boot | `flash-linux-<profile>.zip` | `linux`. Flashing overwrites any Linux installation on that partition. |

Official releases cover TTY, GNOME, Plasma Desktop (`kde`), Plasma Mobile (`plasma-mobile`), Niri, Denial Desktop (`denial`), and Denial Mobile (`denial-mobile`) in both layouts. Choose one of the 14 bundles for your layout and profile. [GitHub Releases](https://github.com/Murkiness4095/arch-sheng/releases) · [Desktop profiles](desktop.en.md)

## Prepare a flash plan

You need an unlocked bootloader, Android platform-tools (`fastboot`), and Python 3.11 or later on the host. Download the matching release ZIP or all numbered parts into one directory. Boot the tablet into bootloader fastboot by powering it off, then holding Volume Down while connecting USB.

From the repository root, run the command for your layout. Substitute the desktop profile or pass the first `.zip.part-000` file for a split download.

```sh
# Arch single boot
python3 scripts/prepare-flash ~/Downloads/flash-userdata-tty.zip
# Android / Arch dual boot
python3 scripts/prepare-flash ~/Downloads/flash-linux-niri.zip.part-000
```

The tool joins split ZIPs, checks both images against the embedded SHA-256 manifest, and extracts them to a new directory. It checks the connected device's product, active slot and target partition sizes, then prints a serial-specific command plan. Run the printed commands yourself in order after reviewing the targets. Use `--serial SERIAL` to select a connected tablet or `--offline` to verify and extract without generating a device-checked plan. Use `--output DIRECTORY` to prepare another copy.

### Single boot

Back up `userdata`. The plan clears `dtbo_a` and `dtbo_b`, flashes the bundled U-Boot to both boot slots, erases and flashes `userdata`, then reboots. This layout replaces Android's data and the boot images for both slots.

### Dual boot

Start with Android booting from slot A and an existing `linux` partition that you can overwrite. The plan clears `dtbo_b`, flashes the bundled U-Boot to `boot_b`, erases and flashes `linux`, selects B, then reboots. Android uses slot A and `userdata`. To switch systems, enter bootloader fastboot, run `fastboot set_active a` for Android or `fastboot set_active b` for Arch, then run `fastboot reboot`. Recheck the active slot after Android OTA updates. [Partition and OTA reference](https://github.com/Murkiness4095/nixos-sheng/blob/main/docs/dual-boot.en.md)

Both plans erase the target root partition before flashing. The erase clears blocks omitted by the Android sparse image.

## First boot

The root filesystem expands on first boot. Sign in with `sheng` / `sheng` and change the password with `passwd`. Graphical images open their login screen. In TTY, use `nmtui` to connect to the network. All images include Fastfetch. [Rolling updates and kernel rollback](updates.en.md)

Moving an earlier Omarchy installation to Arch Linux ARM requires a fresh install. [Omarchy archive](https://github.com/Murkiness4095/arch-sheng/tree/omarchy-archive)
