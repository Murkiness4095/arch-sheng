# 构建与发布

[项目首页](../README.md) · [English](release.en.md)

## 什么时候发布 Release

| 事件 | Pages 与 GitHub Releases |
| --- | --- |
| 推送到 `main`，包括内核 PR 合并 | 启用发布后，构建和 Pages 校验通过即更新软件源。只有本次推送改了内核版本或固定的源码提交，才会发布刷机镜像。 |
| 周三北京时间 10:00 定时运行 | 重建软件包和两种 TTY 镜像，再检查上游。没有符合条件的新内核时，流程到此结束，本次不会发 Release。若生成 PR，合并到 `main` 后会另起一次发布构建。 |
| PR 构建或普通手动构建 | 只生成 Actions 产物，不部署 Pages 或发 Release。 |
| 在平板上运行 `pacman -Syu` | 从现有软件源更新已安装系统，不触发 CI。 |

发布构建先生成并签名一套软件包，再按七种配置各构建单、双系统镜像。14 份镜像全部成功后，CI 部署 Pages，核对线上索引、签名和公钥与当次产物一致。Pages 校验通过后，构建产物会记录这次发布的内核版本、修订号和提交。Release 工作流校验刷机包并上传到草稿，逐一比对本地 SHA-256 和 GitHub 记录的附件摘要，再公开发布。Pages 线上校验失败时，先核对线上文件，因为部署可能已经生效。 [构建工作流](../.github/workflows/build-single.yml) · [发布工作流](../.github/workflows/release-images.yml)

Release 标题形如 **Arch Sheng · Linux 7.3.6 · r1**，标签为 `sheng-7.3.6-r1`。修订号取自内核 `PKGBUILD` 的 `pkgrel`。同一内核版本更新源码固定提交时，递增 `pkgrel`。发布说明记录内核源码提交、镜像构建提交和 CI 链接。

## 手动发布镜像修订版

如果修复了 U-Boot、固件或刷机内容，内核源码版本可以保持原样。将内核 `PKGBUILD` 的 `pkgrel` 递增并合入 `main`，然后在 **Build Arch Sheng (single boot)** → **Run workflow** 选择 `main`，勾选 `publish_flash_images`。流程会使用正式发布的默认配置构建全部 14 套镜像，并在 Pages 验证通过后发布。例如 `pkgver=7.3.6` 和 `pkgrel=2` 对应 **Arch Sheng · Linux 7.3.6 · r2**。

## 每周构建与内核更新 PR

每周三北京时间 10:00，CI 跳过成品包缓存，使用 Arch Linux ARM 当前软件源重建包和两种分区布局的 TTY 镜像。面向 `main` 的 PR 也会做构建验证。定时和 PR 构建使用临时签名，不发布到 Pages。fork 如需定时验证，请在 fork 的 Actions 中启用此工作流。

每周构建通过后，CI 比较 `sm8550-mainline` 的默认分支和 `PKGBUILD` 里的 `_upstream_branch`。只有上游把版本更高的 `sheng-X.Y.Z` 分支设为默认，且该分支头部的内核 Makefile 版本与分支名相符，才会产生更新候选。同一默认分支的提交与当前打包版本不同时，运行摘要会显示两端提交和对比链接，供维护者审查。非默认分支保持现有处理方式。

为 arch-sheng 创建独立的 GitHub App，仅安装到此仓库，授予 Contents 和 Pull requests 读写权限。配置 Actions 变量 `SHENG_UPDATE_APP_CLIENT_ID` 和 Secret `SHENG_UPDATE_APP_PRIVATE_KEY`，并在仓库设置中开启自动合并和 squash 合并。未配置 App 客户端 ID 时，候选版本只会出现在运行摘要中。PR 更新分支记录、固定提交、包版本和源码校验和。`debian-sheng` 的内核配置由维护者审查决定是否同步。

自动内核 PR 必须通过打包和六项镜像构建，覆盖两种分区布局的 TTY、Niri 和 Denial Mobile。`Arch Sheng PR build` 汇总这些任务，并检查同仓 PR 只修改内核 PKGBUILD。更新脚本建 PR 后开启 GitHub 自动合并。`main` 有新提交时，工作流刷新落后的自动更新分支，让 CI 检查新提交。分支保护要求汇总检查通过且分支与 `main` 同步，GitHub 随后以 squash 方式合并，触发发布。在 fork 上开启更新前，先配置相同的分支保护。如果建 PR 后开启自动合并失败，下次运行会对 Arch 更新 App 创建且符合条件的 PR 重试。如果分支与 `main` 冲突，在 PR 分支上解决冲突。

任何检查失败时，PR 会保持打开，等待排查。定时构建失败时查看首个失败步骤，镜像源或网络的临时错误可重跑，依赖或打包错误通过 PR 修复。

发布后如需真机排查，可依次检查 TTY 登录和联网、`pacman -Syu` 安装递增版本的内核、重启核对 `uname -r`，再从 U-Boot 启动旧内核验证回退。回退入口只切换内核和它的启动文件。

## GitHub Actions

| 工作流 | 根分区 | 镜像产物 |
| --- | --- | --- |
| [单系统](https://github.com/Murkiness4095/arch-sheng/actions/workflows/build-single.yml) | `userdata` | `flash-userdata-<profile>` |
| [双系统](https://github.com/Murkiness4095/arch-sheng/actions/workflows/build-dual.yml) | `linux` | `flash-linux-<profile>` |

手动构建可用 `username` 和 `password` 设置普通用户。密码会出现在 Actions 输入记录中。`include_firmware` 控制设备固件覆盖层。

## 构建缓存

主分支推送构建只打包和签名一次，所有镜像任务共用同一份签名软件仓库。手动构建也会从 Actions 缓存复用未签名内核包、设备包、Noctalia 包和对应布局的 U-Boot。软件包在当前运行中重新签名，签名密钥和已签名索引不会进入缓存。

内核包缓存未命中时，构建仍会尝试复用 Linux 编译器缓存。软件包配方、构建脚本或固定构建容器有变化时会重新打包。遇到 Arch Linux ARM 上游工具链或库 ABI 变更时，可以更新仓库变量 `SHENG_PACKAGE_CACHE_EPOCH`，让下一次运行重建软件包与编译缓存。

## 配置 Fork

Fork 要让已刷入的设备持续收到自定义包，先在 fork 的 Actions Secrets 中设置 `SHENG_SIGNING_KEY`，填入专用于这个软件源、可在 CI 中无交互使用的 GPG 私钥。在 Actions Variables 中设置 `SHENG_REPO_URL`，填入软件源根目录，例如 `https://用户名.github.io/arch-sheng`。使用 GitHub Pages 时，在 Pages 设置里选择 GitHub Actions 作为发布来源，再设置 `SHENG_PUBLISH_PAGES=true`，推送到 fork 的 `main` 触发首次发布。

CI 自动用同一把长期密钥签署软件包和仓库索引，并把对应公钥及源地址写入 fork 的 `main` 镜像。刷入后执行 `sudo pacman -Syu` 即可同时更新 Arch Linux ARM 官方包和 fork 发布的新版 Sheng 包。fork 需要同步上游代码并重新发布，设备才会收到 fork 的内核更新。没有配置远程源的镜像使用临时签名的内置软件源，仍能更新 Arch 官方包，但内置源只有构建时的 Sheng 包。已经刷入这类镜像的设备需要配置远程源并信任经核对的公钥，或刷入配置好远程源的镜像。

需要同时发布刷机镜像时，设置 `SHENG_PUBLISH_RELEASES=true`。
