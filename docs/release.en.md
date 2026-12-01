# Build and release

[Project home](../README.en.md) · [简体中文](release.md)

## What triggers a release

| Event | Pages and GitHub Releases |
| --- | --- |
| Push to `main`, including a kernel PR merge | With publication enabled, a successful build and Pages verification update the rolling repository. Flash images are released only when the push changes the kernel version or pinned source commit. |
| Wednesday at 10:00 China Standard Time (02:00 UTC) | Rebuilds packages and both TTY layouts, then checks upstream. With no eligible kernel update, the run stops after the check. If it opens a PR, the merge to `main` triggers a separate publication run. |
| Pull request or regular manual build | Produces Actions artifacts without deploying Pages or publishing a Release. |
| Running `pacman -Syu` on the tablet | Updates the installed system from the existing repository without triggering CI. |

A publication run builds and signs one package repository, then builds all seven profiles for both partition layouts. After all 14 images succeed, CI deploys the repository to Pages and verifies the public index, signature, and key against that run's files. After Pages verification, an artifact records the kernel version, revision, and source commit for the release. The Release workflow checks and uploads the flash bundles to a draft, compares the local SHA-256 of every asset with the digest reported by GitHub, and publishes the draft. If a Pages verification fails, check the public files before redeploying, since the deployment may already be live. [Build workflow](../.github/workflows/build-single.yml) · [Release workflow](../.github/workflows/release-images.yml)

Release titles follow **Arch Sheng · Linux 7.3.6 · r1**, with a tag such as `sheng-7.3.6-r1`. The revision comes from `pkgrel` in the kernel `PKGBUILD`. Increment `pkgrel` when updating the source pin within the same kernel version. The release notes record the kernel commit, image build commit, and CI link.

## Manually publish an image revision

For fixes to U-Boot, firmware, or the flash images within the same kernel version, increment `pkgrel` in the kernel `PKGBUILD` and merge the change into `main`. In **Build Arch Sheng (single boot)** → **Run workflow**, select `main` and enable `publish_flash_images`. The workflow builds all 14 images with the standard release settings and publishes them after Pages verification. For example, `pkgver=7.3.6` and `pkgrel=2` produce **Arch Sheng · Linux 7.3.6 · r2**.

## Weekly builds and kernel update PRs

Every Wednesday at 10:00 China Standard Time (02:00 UTC), CI bypasses the finished package caches and rebuilds against the current Arch Linux ARM repositories. It builds TTY images for both partition layouts. PRs targeting `main` also run build checks. Scheduled and PR builds use temporary signing keys and skip Pages deployment. Enable the workflow in the fork's Actions tab to run scheduled checks there.

After the weekly build passes, CI compares the [sm8550-mainline](https://github.com/ianchb/sm8550-mainline) default branch with `_upstream_branch` in the kernel PKGBUILD. An update qualifies only when upstream makes a newer `sheng-X.Y.Z` branch its default and the kernel version in that branch tip's Makefile matches the branch name. If the same default branch has moved, the run summary lists the packaged commit, the upstream tip and a comparison link for manual review.

Create a dedicated GitHub App for arch-sheng, install it only on this repository, and grant it Contents and Pull requests read/write access. Set the Actions variable `SHENG_UPDATE_APP_CLIENT_ID` and secret `SHENG_UPDATE_APP_PRIVATE_KEY`. Enable repository auto-merge and squash merging. Without the App client ID, CI lists eligible updates in the run summary. The PR updates the recorded branch, pinned commit, package version, and source checksum. Review the [debian-sheng](https://github.com/ianchb/debian-sheng) kernel configuration separately.

Automatic kernel PRs must pass packaging and six image jobs covering TTY, Niri, and Denial Mobile for both partition layouts. The required `Arch Sheng PR build` check summarizes those jobs and verifies that the same-repository PR modifies only the kernel PKGBUILD. The updater enables GitHub auto-merge after opening the PR. A push to `main` refreshes outdated automatic PR branches so CI checks the new head. Branch protection requires the check and an up-to-date branch before GitHub squash-merges the PR. The resulting push triggers publication. Configure the same protection before enabling the updater on a fork. If enabling auto-merge fails after opening a PR, the updater retries on its next run for eligible PRs opened by the Arch update App. If a branch conflicts with `main`, resolve the conflict on the PR branch.

If a check fails, the PR remains open for investigation. For weekly failures, inspect the first failed step. Retry transient network or mirror failures and fix persistent dependency or packaging errors in a PR.

To troubleshoot on hardware after release, check TTY login and networking, install the newer kernel with `pacman -Syu`, reboot and check `uname -r`, then boot the old kernel through U-Boot. The rollback entry switches the kernel and its boot files.

## GitHub Actions

| Workflow | Root partition | Artifact |
| --- | --- | --- |
| [Single boot](https://github.com/Murkiness4095/arch-sheng/actions/workflows/build-single.yml) | `userdata` | `flash-userdata-<profile>` |
| [Dual boot](https://github.com/Murkiness4095/arch-sheng/actions/workflows/build-dual.yml) | `linux` | `flash-linux-<profile>` |

Manual builds accept `username` and `password`. The password is visible in Actions inputs. Use `include_firmware` to control the device firmware overlay.

## Build caches

On pushes to `main`, all image jobs share one package repository signed during the current run. Manual builds can reuse unsigned device, kernel, and Noctalia packages and the matching U-Boot image. Signing keys and signed repository indexes stay out of the build caches.

A kernel package cache miss can still reuse the compiler cache. Changes to package recipes, build scripts, or the pinned build container trigger a rebuild. If an upstream toolchain or library changes ABI, update `SHENG_PACKAGE_CACHE_EPOCH` to invalidate the package and compiler caches.

## Configure a fork

1. Set the Actions secret `SHENG_SIGNING_KEY` to a dedicated GPG private key that CI can use noninteractively.
2. Set the Actions variable `SHENG_REPO_URL` to the repository root URL, such as `https://your-user.github.io/arch-sheng`.
3. For GitHub Pages, select **GitHub Actions** as the Pages publishing source, set `SHENG_PUBLISH_PAGES=true`, and push to the fork's `main` branch.

CI signs packages and the repository index with the long-lived key and embeds the corresponding public key and URL in images built from the fork's `main` branch. After flashing, `sudo pacman -Syu` picks up Arch Linux ARM packages and newer Sheng packages published by the fork. Sync upstream changes into the fork and publish them to deliver those changes to installed devices.

A build without a remote repository uses an embedded repository signed with a temporary key. Official Arch Linux ARM packages still receive updates, while the embedded Sheng packages stay at their image-build versions. To receive Sheng updates on a device already using an embedded repository, configure a remote repository and verify its public key before trusting it, or flash an image with that repository preconfigured.

To publish flash images as well, set `SHENG_PUBLISH_RELEASES=true`.
