# arch-sheng

English · [简体中文](README.md)

Arch Linux ARM and U-Boot for the Xiaomi Pad 6S Pro (`sheng`), with separate single-boot and Android / Arch dual-boot images. Device support follows [debian-sheng](https://github.com/ianchb/debian-sheng), and the boot chain uses U-Boot from [nixos-sheng](https://github.com/Murkiness4095/nixos-sheng).

The current [kernel package recipe](packages/linux-sheng/PKGBUILD) records the packaged version. Single boot uses `userdata`. Dual boot keeps Android in slot A and uses slot B and the `linux` partition for Arch. Official images come with the signed `[sheng]` repository. Connect to the network and run `sudo pacman -Syu` to update.

| What you want to do | Start here |
| --- | --- |
| Download an image and check the flashing layout | [GitHub Releases](https://github.com/Murkiness4095/arch-sheng/releases) · [Installation guide](docs/install.en.md) |
| Update an existing system or roll back its kernel | [Rolling updates and kernel rollback](docs/updates.en.md) |
| Choose a desktop or find keyboard and input settings | [Desktop profiles](docs/desktop.en.md) |
| Understand release triggers or maintain a package repository | [Build and release](docs/release.en.md) |

Wednesday's scheduled run checks the build and looks for a new kernel. With no eligible kernel update, it publishes no Release. Publication starts with a push to `main`, including an automatically merged kernel update PR.
