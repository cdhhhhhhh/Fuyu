# 浮屿个人版 · Windows 与 Codex Desktop

[个人分支](https://github.com/cdhhhhhhh/Fuyu/tree/personal/codex-desktop)保留桌面会话修复。[官方仓库](https://github.com/TixXin/Fuyu)提供后续更新。程序目录里的 `fuyu-personal.txt` 记录了这个版本对应的源码地址。

## 使用

1. 如果已运行浮屿，从系统托盘退出。等待托盘图标消失。
2. 打开个人版文件夹中的 `fuyu.exe`。保留旁边的 `plugins-v3`、`bin` 和 `fuyu-personal.txt`。不要同时运行两份浮屿。
3. 打开 Codex 桌面版，发一条消息。展开浮屿的 AI Agent 页，检查任务开始、结束以及在同一对话再次提问时的状态。打开另一条本机对话，再点原来的卡片核对标题。
4. 需要回到官方版时，退出个人版，再从原快捷方式启动。两个版本默认共用已有数据目录，个人版不会替换官方安装文件。若登录后仍由官方快捷方式启动，先退出它再打开个人版。

### 适用范围

- Windows 通知文件变化后，后台在下次检查时提前刷新，通常约一秒。系统负载、文件写入时机和轮询回退都会影响延迟。程序通过文件长度和事件时间识别变化，同一台主机内按会话编号去重。
- 对本机 Codex Desktop 的未归档用户对话，先在本机索引只读核对完整编号，再通过 Windows 的 `codex://threads/<id>` 打开。无需安装额外的会话跳转插件。系统接收链接后，由 Codex 完成界面切换。
- SSH 镜像、命令行会话、子代理和无法核实的会话沿用浮屿原来的窗口匹配。系统没有注册 Codex 链接时也会回退。跳转日志中 `codex thread link sent` 表示系统已接收链接。
- 保留 `fuyu-personal.txt` 可停用这份程序的官方内置更新。升级用新目录，保留上一份可运行版本即可回退。

## 合并官方改动

首次克隆个人分支时执行下面三行。已有克隆可用 `git remote -v` 确认 `origin` 指向个人仓库，`upstream` 指向官方仓库。

```powershell
git clone --config core.longpaths=true --branch personal/codex-desktop https://github.com/cdhhhhhhh/Fuyu.git
Set-Location Fuyu
git remote add upstream https://github.com/TixXin/Fuyu.git
```

个人仓库的 `main` 留给官方历史。在干净的个人分支上合并，保留个人提交。遇到冲突先检查两个版本的改动，不强推。若不想保留未完成的合并，可在确认合并前工作区干净后运行 `git merge --abort`。

```powershell
git status --short --branch
git fetch origin
git fetch upstream main
git merge --ff-only origin/personal/codex-desktop
git merge --no-edit upstream/main
```

## 测试与构建

开发环境按官方仓库的 Windows 构建要求准备。使用仓库固定的 Rust 工具链、Node.js 24 或 26、pnpm 11 及 Visual Studio C++ 构建工具。在 PowerShell 中逐行运行，任何一步失败时先处理错误。最后一个参数使用尚不存在的新目录。

```powershell
pnpm install --frozen-lockfile --ignore-scripts
pnpm heavy -- cargo test --locked --manifest-path src/desktop/tauri/Cargo.toml -p fuyu-kernel -p fuyu-platform --lib -- agent_status:: tree_watch:: --test-threads=4
pnpm build:exe
pnpm heavy --lane target:release -- node scripts/fuyu-cli/bundle.mjs
./scripts/personal/package-windows.ps1 -Destination ../Fuyu-Codex-build
```

确认测试、构建和切换对话符合预期后，使用 `git push origin HEAD:personal/codex-desktop` 保存源码。分支更新不会自动更换电脑上正在使用的程序。
