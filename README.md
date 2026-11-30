# Arch Sheng

[English](README.en.md) · 简体中文

小米平板 6S Pro（`sheng`）的 Arch Linux ARM 移植。使用 Arch Linux ARM 软件源和 `pacstrap` 生成 aarch64 基础系统，使用 `nixos-sheng` 的 U-Boot 从 ext4 分区启动。镜像可选 TTY、GNOME、Plasma Desktop、Plasma Mobile、Niri、Denial Desktop 或 Denial Mobile，均使用 NetworkManager。

之前的 Omarchy 版已保留在 [omarchy-archive](https://github.com/Murkiness4095/arch-sheng/tree/omarchy-archive) 标签。已有 Omarchy 安装要换成 Arch Linux ARM，需要按新系统重新安装。

## 下载官方镜像

在 [GitHub Releases](https://github.com/Murkiness4095/arch-sheng/releases) 选择 `flash-userdata-<profile>.zip`（单系统）或 `flash-linux-<profile>.zip`（双系统）。每个 ZIP 都包含对应的 U-Boot、可刷写的 rootfs 和镜像校验和。官方镜像预装签名的 `[sheng]` 软件源和公钥，联网后运行 `sudo pacman -Syu` 即可滚动更新。

每个 Release 提供 TTY、GNOME、Plasma Desktop（`kde`）、Plasma Mobile、Niri、Denial Desktop（`denial`）和 Denial Mobile，单系统和双系统各一份，共 14 个刷机包。单包达到 GitHub 的 2 GiB 限制时，按 Release 说明下载并合并该 ZIP 的编号分片。

`main` 的全部镜像构建成功，并且同一轮签名软件源部署到 GitHub Pages、通过线上校验后，CI 才会发布这批镜像。Fork 配置好 Pages 和软件源后，可设置 Actions 变量 `SHENG_PUBLISH_RELEASES=true` 启用同样的流程。

## GitHub Actions

推送到 `main` 会由单系统工作流触发一条 ARM64 构建，先生成一次软件包，再并行组装单系统和双系统镜像。正式发布构建涵盖所有桌面配置。下列两个工作流也可独立手动运行。默认包含设备固件。

| 工作流 | 根分区 | 镜像产物 |
| --- | --- | --- |
| [单系统](https://github.com/Murkiness4095/arch-sheng/actions/workflows/build-single.yml) | `userdata` | `flash-userdata-<profile>` |
| [双系统](https://github.com/Murkiness4095/arch-sheng/actions/workflows/build-dual.yml) | `linux` | `flash-linux-<profile>` |

下载对应的 `flash-*` ZIP，解压一次即可得到可直接刷写的 Android sparse rootfs `.img`、配套 U-Boot `.img` 和 `SHA256SUMS`。刷机只需下载这个 ZIP。所有配置都会在打包前缩小 ext4，保留首次启动余量，启动后再扩容到分区大小。双系统布局参考 [nixos-sheng 的 Android A 槽 / Linux B 槽](https://github.com/Murkiness4095/nixos-sheng)，已有 Linux 系统如果占用同一个分区，刷写会覆盖它。镜像在构建时创建普通用户，默认用户名和密码都是 `sheng`。手动构建可以直接填写 `username` 和 `password`，留空使用默认值。图形镜像首次启动会进入图形登录。填写的密码会出现在 Actions 运行参数中。联网可用 `nmtui`。

## 内核滚动更新

Arch Linux ARM 软件包和设备内核使用同一个 `sudo pacman -Syu` 更新。安装新版 `linux-sheng` 后，pacman 钩子部署 Image、DTB 和模块，构建 initramfs，并写入 extlinux 启动项。U-Boot 平板按键菜单提供旧内核入口。确认新内核可用后执行 `sudo sheng-boot confirm`，启动项生成失败可用 `sudo sheng-boot install` 重试。

从 U-Boot 启动旧内核后，执行 `sudo sheng-boot rollback` 将其设为默认。重装同一版内核会保留这个选择。安装不同版本会默认尝试新版本，并保留旧内核作为回退项。想重新测试当前候选时，执行 `sudo sheng-boot retry` 后重启，验证通过再执行 `sudo sheng-boot confirm`。

主分支构建使用长期密钥签名，并把 `sheng-pacman-repository` 发布到 [Arch Sheng 软件源](https://murkiness4095.github.io/arch-sheng/sheng.db)。新镜像预装公钥和软件源地址。公钥指纹为 `A65F04B9A574102C80A6419C2514325F46504FB2`。内核有变更时递增 `pkgver` 或 `pkgrel`，平板即可通过 `sudo pacman -Syu` 收到新版。

Fork 要让已刷入的设备持续收到自定义包，先在 fork 的 Actions Secrets 中设置 `SHENG_SIGNING_KEY`，填入专用于这个软件源、可在 CI 中无交互使用的 GPG 私钥。在 Actions Variables 中设置 `SHENG_REPO_URL`，填入软件源根目录，例如 `https://用户名.github.io/arch-sheng`。使用 GitHub Pages 时，在 Pages 设置里选择 GitHub Actions 作为发布来源，再设置 `SHENG_PUBLISH_PAGES=true`，推送到 fork 的 `main` 触发首次发布。

CI 自动用同一把长期密钥签署软件包和仓库索引，并把对应公钥及源地址写入 fork 的 `main` 镜像。刷入后执行 `sudo pacman -Syu` 即可同时更新 Arch Linux ARM 官方包和 fork 发布的新版 Sheng 包。fork 需要同步上游代码并重新发布，设备才会收到 fork 的内核更新。没有配置远程源的镜像使用临时签名的内置软件源，仍能更新 Arch 官方包，但内置源只有构建时的 Sheng 包。已经刷入这类镜像的设备需要配置远程源并信任经核对的公钥，或刷入配置好远程源的镜像。

## 每周构建与内核更新 PR

每周三北京时间 10:00，CI 跳过成品包缓存，使用 Arch Linux ARM 当前软件源重建包和两种分区布局的 TTY 镜像。面向 `main` 的 PR 也会做构建验证。定时和 PR 构建使用临时签名，不发布到 Pages。fork 如需定时验证，请在 fork 的 Actions 中启用此工作流。

每周构建通过后，CI 比较 `sm8550-mainline` 的默认分支和 `PKGBUILD` 里的 `_upstream_branch`。只有上游把版本更高的 `sheng-X.Y.Z` 分支设为默认，且该分支头部的内核 Makefile 版本与分支名相符，才会产生更新候选。同一默认分支的提交与当前打包版本不同时，运行摘要会显示两端提交和对比链接，供维护者审查。非默认分支保持现有处理方式。

配置 Actions Secret `SHENG_UPDATE_TOKEN` 后，CI 会为候选版本开 PR，更新分支记录、固定提交、包版本和源码校验和。`debian-sheng` 的内核配置由维护者在审查时决定是否同步更新。令牌可使用仅限当前仓库、具备 Contents 和 Pull requests 读写权限的 fine-grained PAT。没有令牌时，候选版本只会出现在运行摘要中。

内核更新 PR 的打包和两种镜像构建都通过后，CI 核对受测提交和最新 `main`。候选落后时，CI 更新 PR 分支并等待新一轮验证。通过后自动合并并触发 `main` 的发布流程。要让 GitHub 在合并时也强制检查基线，可为 `main` 设置必需的构建检查并启用 **Require branches to be up to date before merging**。任何检查失败时，PR 会保持打开，等待排查。定时构建失败时查看首个失败步骤，镜像源或网络的临时错误可重跑，依赖或打包错误通过 PR 修复。推送 `main` 后，包签名和两种镜像都成功才会部署 Pages。如果 Pages 部署后的校验失败，先核对线上 `sheng.db`、签名和公钥，因为部署可能已经生效。

发布后如需真机排查，可依次检查 TTY 登录和联网、`pacman -Syu` 安装递增版本的内核、重启核对 `uname -r`，再从 U-Boot 启动旧内核验证回退。回退入口只切换内核和它的启动文件。

设备适配参考 [debian-sheng](https://github.com/ianchb/debian-sheng)，U-Boot 构建复用 [nixos-sheng](https://github.com/Murkiness4095/nixos-sheng)。

所有镜像均预装 Fastfetch。登录后运行 `fastfetch` 即可查看系统信息。

## 桌面配置

自动触发的构建使用 TTY。手动运行时，`profile` 提供 TTY、GNOME、KDE、Niri 和 Denial。KDE 可勾选 `plasma_mobile`，Denial 的 `denial_mobile` 默认勾选，取消即构建桌面模式。两个开关只对各自的桌面有效。

- Niri 镜像默认启动 Noctalia。Super+Space 打开 Noctalia 启动器，Super+D 打开 Fuzzel，Super+S 打开控制中心，Super+Enter 打开终端，Super+Q 关闭窗口，Super+O 打开概览。方向键用于切换窗口，按住 Shift 移动窗口，Page Up / Page Down 切换工作区。完整配置随用户模板安装到 `~/.config/niri/config.kdl`。
- `kde` 安装 Plasma Desktop。`plasma-mobile` 从同一个 Arch Linux ARM 软件源安装触屏 shell 和屏幕键盘，登录时预选 Plasma Mobile。两者各自构建镜像，共用 KWin、Plasma Workspace 和设备软件包。
- `denial` 使用 Denial 自带的 Flutter 桌面和状态栏。`denial-mobile` 使用同一个 aarch64 软件包，默认启用移动 shell、状态栏和屏幕键盘。两种模式都通过上游签名软件源更新。CI 的 `include_droidloom` 可为这两种镜像预装 Droidloom 预览版。两种布局均可勾选 `include_droidloom_gapps` 预装 Droidloom、Google Play 服务和 Play 商店。两个选项默认关闭。新版上游 Droidloom 软件源的预览包通过 HTTPS 分发，暂未签名。现有系统也可以按 [Droidloom 安装文档](https://github.com/denialwm/droidloom/blob/main/docs/INSTALL.md) 安装。
- 图形镜像预装 Firefox、Fcitx5、Rime 朙月拼音和 CJK 字体，用 Ctrl+Space 切换中英文。GNOME 继续使用原生 Wayland 文本输入，GNOME Shell 内的候选窗可能需要 Kimpanel 扩展。移动版保留会话自带的屏幕键盘。
- 主分支发布的长期软件源也包含 Niri 镜像所用的 `noctalia`。

## 构建缓存

主分支推送构建只打包和签名一次，两个镜像任务共用同一份签名软件仓库。手动构建也会从 Actions 缓存复用未签名内核包、设备包、Noctalia 包和对应布局的 U-Boot。软件包在当前运行中重新签名，签名密钥和已签名索引不会进入缓存。

内核包缓存未命中时，构建仍会尝试复用 Linux 编译器缓存。软件包配方、构建脚本或固定构建容器有变化时会重新打包。遇到 Arch Linux ARM 上游工具链或库 ABI 变更时，可以更新仓库变量 `SHENG_PACKAGE_CACHE_EPOCH`，让下一次运行重建软件包与编译缓存。

### 更新已安装的 Denial

有正式 `[sheng]` 软件源的现有 Denial 安装可以直接更新。以下命令会保留当前登录会话，新的登录界面在重启后生效。

```sh
sudo pacman -Syu greetd greetd-agreety bluez bluez-utils upower power-profiles-daemon sheng-devauth
sudo sheng-denial-login "$(id -un)" --activate
sudo systemctl enable --now bluetooth.service power-profiles-daemon.service sheng-devauth.service
```

Denial 由 greetd 启动原生锁屏，注销后可通过文字登录返回 Denial。Niri 使用 greetd 和 Noctalia Greeter。原装键盘依赖设备固件和认证服务，若仍失灵，可用 `sudo journalctl -b -u sheng-devauth -u qteesupplicant --no-pager` 查看认证日志。
