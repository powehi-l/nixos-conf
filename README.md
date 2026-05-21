# NixOS Flake Configuration

这个仓库是一份可直接用于 NixOS 的 flake 配置，默认主机名为 `nixos`，默认用户为 `yongjun`。

默认假设：

- CPU 架构：`x86_64-linux`
- 启动方式：UEFI + systemd-boot
- 桌面环境：GNOME + GDM
- 时区/区域：`Asia/Shanghai` / `zh_CN.UTF-8`
- flake input：`github:NixOS/nixpkgs/nixos-unstable`

已启用或安装：

- `nix-command` 和 `flakes`
- `git`
- `ripgrep`，命令为 `rg`
- `neovim`，并设置为默认编辑器
- `clash-verge-rev`，通过 `programs.clash-verge`
- 常用命令行工具：`curl`、`wget`、`fd`、`jq`、`eza`、`tree`、`btop`、`fastfetch` 等
- GNOME 桌面、Firefox、PipeWire、蓝牙、打印、OpenSSH

## 新系统部署命令

下面假设你已经完成 NixOS 的基础安装，并能进入刚安装好的系统。

如果还没有把本仓库推到远程，先在当前机器上执行：

```sh
git remote add origin <REPO_URL>
git branch -M main
git push -u origin main
```

在新装好的 NixOS 上，以 root 执行：

```sh
mkdir -p /etc/nix
printf 'experimental-features = nix-command flakes\n' >> /etc/nix/nix.conf
systemctl restart nix-daemon

nix-shell -p git --run 'git clone <REPO_URL> /etc/nixos.new'
mv /etc/nixos "/etc/nixos.bak.$(date +%Y%m%d-%H%M%S)"
mv /etc/nixos.new /etc/nixos
cd /etc/nixos

nixos-generate-config --show-hardware-config > hosts/nixos/hardware-configuration.nix

nixos-rebuild switch --flake /etc/nixos#nixos
passwd yongjun
reboot
```

第一次 `nixos-rebuild` 会生成 `flake.lock`。重启后可以提交机器硬件配置和锁文件：

```sh
cd /etc/nixos
git add hosts/nixos/hardware-configuration.nix flake.lock
git commit -m "Add hardware configuration for nixos"
```

如果你的用户名、主机名或架构不同，先改 `flake.nix` 里的 `username`、`hostname`、`system`，再执行 `nixos-rebuild`。

如果不是 UEFI/systemd-boot，而是 BIOS/GRUB，先改 `modules/base.nix` 里的 `boot.loader` 配置。

## 日常更新

```sh
cd /etc/nixos
nix flake update
nixos-rebuild switch --flake /etc/nixos#nixos
git add flake.lock
git commit -m "Update flake inputs"
```

## 回滚

```sh
nixos-rebuild switch --rollback
```
