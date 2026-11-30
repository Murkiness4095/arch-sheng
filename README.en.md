# Arch Sheng

English · [简体中文](README.md)

Arch Linux ARM port for the Xiaomi Pad 6S Pro (`sheng`). The build uses `pacstrap` and the Arch Linux ARM repositories to create an aarch64 root filesystem. U-Boot from [nixos-sheng](https://github.com/Murkiness4095/nixos-sheng) boots it from ext4. The available profiles are TTY, GNOME, Plasma Desktop, Plasma Mobile, Niri, Denial Desktop, and Denial Mobile. All profiles use NetworkManager and include Fastfetch.

The earlier Omarchy port is available under the [omarchy-archive tag](https://github.com/Murkiness4095/arch-sheng/tree/omarchy-archive). Moving an existing Omarchy installation to Arch Linux ARM requires a fresh install.

## Download official images

Choose `flash-userdata-<profile>.zip` for single boot or `flash-linux-<profile>.zip` for dual boot from [GitHub Releases](https://github.com/Murkiness4095/arch-sheng/releases). Each ZIP includes the matching U-Boot image, flashable root filesystem, and image checksums. Official images include the signed `[sheng]` repository and its public key. Connect to the network and run `sudo pacman -Syu` to update.

Each release has 14 flash bundles. Both layouts are available for TTY, GNOME, Plasma Desktop (`kde`), Plasma Mobile, Niri, Denial Desktop (`denial`), and Denial Mobile. If a bundle reaches GitHub’s 2 GiB limit, download and join the numbered ZIP parts as described in the release notes.

CI publishes the full set after all images build and the same run publishes and verifies the signed repository on GitHub Pages. Forks can opt in by setting the Actions variable `SHENG_PUBLISH_RELEASES=true` after configuring Pages and the package repository.

## GitHub Actions

A push to `main` builds the packages once on ARM64, then assembles both layouts in parallel. Official release builds include every desktop profile. You can also run either workflow manually. Both include device firmware by default.

| Workflow | Root partition | Artifact |
| --- | --- | --- |
| [Single boot](https://github.com/Murkiness4095/arch-sheng/actions/workflows/build-single.yml) | `userdata` | `flash-userdata-<profile>` |
| [Dual boot](https://github.com/Murkiness4095/arch-sheng/actions/workflows/build-dual.yml) | `linux` | `flash-linux-<profile>` |

Download and extract the matching `flash-*` ZIP to get the Android sparse rootfs image, its matching U-Boot image, and `SHA256SUMS`. The ext4 filesystem expands to fill its partition on first boot. The dual-boot layout follows [nixos-sheng](https://github.com/Murkiness4095/nixos-sheng), with Android in slot A and Linux in slot B. Flashing overwrites an existing Linux installation on the same partition.

The default username and password are both `sheng`. Manual builds accept `username` and `password`. The password is visible in the workflow run inputs. Graphical images start at the graphical login screen. Use `nmtui` to connect to a network.

## Rolling updates and signing

Run `sudo pacman -Syu` to update Arch Linux ARM packages and the device kernel. After installing a newer `linux-sheng`, pacman hooks install the kernel image, DTB, and modules, build the initramfs, and write the extlinux entries. Use the tablet buttons in the U-Boot menu to boot the previous kernel. After verifying the new kernel, run `sudo sheng-boot confirm`. If boot entry generation fails, retry with `sudo sheng-boot install`.

After booting the fallback kernel from U-Boot, run `sudo sheng-boot rollback` to make it the default. Reinstalling the same kernel package preserves that choice. Installing a different version makes it the default candidate and retains a fallback. Run `sudo sheng-boot retry` and reboot to try the current candidate again. Confirm it after verifying the boot.

Official images include the [Arch Sheng package repository](https://murkiness4095.github.io/arch-sheng/sheng.db) and its public key. The signing key fingerprint is `A65F04B9A574102C80A6419C2514325F46504FB2`. Increment `pkgver` or `pkgrel` when releasing a changed kernel so pacman can detect the upgrade.

### Configure a fork

1. Set the Actions secret `SHENG_SIGNING_KEY` to a dedicated GPG private key that CI can use noninteractively.
2. Set the Actions variable `SHENG_REPO_URL` to the repository root URL, such as `https://your-user.github.io/arch-sheng`.
3. For GitHub Pages, select **GitHub Actions** as the Pages publishing source, set `SHENG_PUBLISH_PAGES=true`, and push to the fork's `main` branch.

CI signs packages and the repository index with the long-lived key and embeds the corresponding public key and URL in images built from the fork's `main` branch. After flashing, `sudo pacman -Syu` picks up Arch Linux ARM packages and newer Sheng packages published by the fork. Sync upstream changes into the fork and publish them to deliver those changes to installed devices.

A build without a remote repository uses an embedded repository signed with a temporary key. Official Arch Linux ARM packages still receive updates, while the embedded Sheng packages stay at their image-build versions. To receive Sheng updates on a device already using an embedded repository, configure a remote repository and verify its public key before trusting it, or flash an image with that repository preconfigured.

## Weekly builds and kernel update PRs

Every Wednesday at 10:00 China Standard Time (02:00 UTC), CI bypasses the finished package caches and rebuilds against the current Arch Linux ARM repositories. It builds TTY images for both partition layouts. PRs targeting `main` also run build checks. Scheduled and PR builds use temporary signing keys and skip Pages deployment. Enable the workflow in the fork's Actions tab to run scheduled checks there.

After the weekly build passes, CI compares the [sm8550-mainline](https://github.com/ianchb/sm8550-mainline) default branch with `_upstream_branch` in the kernel PKGBUILD. An update qualifies only when upstream makes a newer `sheng-X.Y.Z` branch its default and the kernel version in that branch tip's Makefile matches the branch name. If the same default branch has moved, the run summary lists the packaged commit, the upstream tip and a comparison link for manual review.

Set the Actions secret `SHENG_UPDATE_TOKEN` to open update PRs automatically. A fine-grained PAT scoped to this repository with read and write access to Contents and Pull requests lets the PR trigger CI. Without a token, CI lists eligible updates in the run summary. The PR updates the recorded branch, pinned commit, package version, and source checksum. Review the [debian-sheng](https://github.com/ianchb/debian-sheng) kernel configuration separately.

When packaging and both image checks pass, CI checks the tested commit against the latest `main`. If the branch is behind, CI updates it and waits for another build. It then merges the validated commit and triggers the `main` release workflow. To enforce the base check at merge time, configure required build checks on `main` and enable **Require branches to be up to date before merging**. If a check fails, the PR remains open for investigation. For weekly failures, inspect the first failed step. Retry transient network or mirror failures and fix persistent dependency or packaging errors in a PR. Pages deployment on a push to `main` requires successful signing and image builds for both layouts. If the post-deployment check fails, verify the live `sheng.db`, signature, and public key before redeploying. The deployment may already be live.

To troubleshoot on hardware after release, check TTY login and networking, install the newer kernel with `pacman -Syu`, reboot and check `uname -r`, then boot the old kernel through U-Boot. The rollback entry switches the kernel and its boot files.

## Desktop profiles

Automatic builds use TTY. For manual builds, select TTY, GNOME, KDE, Niri, or Denial. Enable `plasma_mobile` with KDE to build Plasma Mobile. Denial defaults to its mobile shell. Disable `denial_mobile` for the desktop shell.

- **Niri** starts Noctalia. Super+Space opens the Noctalia launcher, Super+D opens Fuzzel, Super+S opens the control center, Super+Enter opens a terminal, Super+Q closes the window, and Super+O opens the overview. Use the arrow keys to move focus, hold Shift to move a window, and use Page Up or Page Down to switch workspaces. The user template installs `~/.config/niri/config.kdl`. The published Sheng repository includes `noctalia`.
- **Plasma Desktop and Plasma Mobile** use the same Arch Linux ARM package repositories and share KWin, Plasma Workspace, and device packages. The mobile image includes the touch shell and on-screen keyboard, with Plasma Mobile preselected at login.
- **Denial Desktop and Denial Mobile** share the aarch64 package and use the signed upstream repository. The mobile profile enables the mobile shell, status bar, and on-screen keyboard. Enable `include_droidloom` for the Droidloom preview or `include_droidloom_gapps` to include Droidloom with Google Play services and the Play Store. Both options are off by default. The upstream preview packages are distributed over HTTPS and are currently unsigned. See the [Droidloom installation guide](https://github.com/denialwm/droidloom/blob/main/docs/INSTALL.md) for existing systems.
- **Graphical images** include Firefox, Fcitx5, Rime with Luna Pinyin, and CJK fonts. Use Ctrl+Space to switch input methods. GNOME uses native Wayland text input and may need the Kimpanel extension for its candidate popup. Mobile profiles keep their session's on-screen keyboard.

## Build caches

On pushes to `main`, both images share one package repository signed during the current run. Manual builds can reuse unsigned device, kernel, and Noctalia packages and the matching U-Boot image. Signing keys and signed repository indexes stay out of the build caches.

A kernel package cache miss can still reuse the compiler cache. Changes to package recipes, build scripts, or the pinned build container trigger a rebuild. If an upstream toolchain or library changes ABI, update `SHENG_PACKAGE_CACHE_EPOCH` to invalidate the package and compiler caches.

### Update an existing Denial installation

For an installation with a published `[sheng]` repository, these commands preserve the active login session. The new login screen takes effect on reboot.

```sh
sudo pacman -Syu greetd greetd-agreety bluez bluez-utils upower power-profiles-daemon sheng-devauth
sudo sheng-denial-login "$(id -un)" --activate
sudo systemctl enable --now bluetooth.service power-profiles-daemon.service sheng-devauth.service
```

Denial uses greetd for its native lock screen and offers a text login after logout. Niri uses greetd with Noctalia Greeter. The original keyboard requires device firmware and the authentication service. Inspect its logs with `sudo journalctl -b -u sheng-devauth -u qteesupplicant --no-pager`.
