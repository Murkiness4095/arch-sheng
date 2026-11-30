# Rolling updates and kernel rollback

[Project home](../README.en.md) · [简体中文](updates.md)

Run `sudo pacman -Syu` to update Arch Linux ARM packages and the device kernel. After installing a newer `linux-sheng`, pacman hooks install the kernel image, DTB, and modules, build the initramfs, and write the extlinux entries. Use the tablet buttons in the U-Boot menu to boot the previous kernel. After verifying the new kernel, run `sudo sheng-boot confirm`. If boot entry generation fails, retry with `sudo sheng-boot install`.

After booting the fallback kernel from U-Boot, run `sudo sheng-boot rollback` to make it the default. Reinstalling the same kernel package preserves that choice. Installing a different version makes it the default candidate and retains a fallback. Run `sudo sheng-boot retry` and reboot to try the current candidate again. Confirm it after verifying the boot.

Official images include the [Arch Sheng package repository](https://murkiness4095.github.io/arch-sheng/sheng.db) and its public key. The signing key fingerprint is `A65F04B9A574102C80A6419C2514325F46504FB2`. Increment `pkgver` or `pkgrel` when releasing a changed kernel so pacman can detect the upgrade.

Kernel rollback keeps the upgraded userspace and firmware in place. See the [release guide](release.en.md#what-triggers-a-release) for CI behavior.
