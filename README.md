# Tern OMP · Windows 外观配置

这是我在 Windows 上使用的 Tern 主题和 omp 显示设置。聊天记录保留 Console 的紧凑布局，底部换成 Reader 风格的悬浮圆角输入框。基准版本：Tern 1.0.4、omp 19.8.14。

## 换电脑恢复

1. 安装 [Tern](https://stencil.so/tern)。已有 `omp` 就沿用；没有的话，在 Tern 的命令面板运行 **Install omp**。模型和登录在新电脑单独设置。
2. 下载 [Maple Mono NF CN v7.9（官方 ZIP）](https://github.com/subframe7536/maple-font/releases/download/v7.9/MapleMono-NF-CN.zip)，先解压，再选中全部 `.ttf` 文件，右键安装。选 **NF CN** 版，既有中文，也有 Nerd Font 图标。不要只装普通 Maple Mono 或 Normal 版。
3. 在 GitHub 点 **Code → Download ZIP** 并解压，或克隆本仓库。退出 Tern，在仓库根目录用 [PowerShell 7.5+](https://learn.microsoft.com/zh-cn/powershell/scripting/install/installing-powershell-on-windows) 运行：

   ```powershell
   pwsh -NoProfile -File .\install.ps1
   ```

4. 重新打开 Tern。外观应为深色 **Omp Terminal**，终端字体应为 **Maple Mono NF CN**。按 `Ctrl+Shift+M` 可以切换主题。输入框样式用于 Tern 的原生 omp 聊天，纯终端模式不会显示悬浮输入框。

脚本只合并 [Tern 设置](tern/settings.json) 并复制 [主题 CSS](tern/themes/omp-terminal.css)，不下载软件、不改系统字体、不改 omp 的配置。先预览可在命令末尾加 `-WhatIf`。没有 PowerShell 7.5 时，也可以按下文的文件位置手动复制和合并。

### 同时创建桌面快捷方式（可选）

如果在 PowerShell 能找到 `tern.exe` 和 `omp.exe`，可以用下面的命令代替第 3 步。把 `$HOME` 换成希望启动的项目目录即可。

```powershell
pwsh -NoProfile -File .\install.ps1 -Shortcut -WorkDir "$HOME"
```

这会在新电脑上生成 `Tern OMP.lnk`，用 `--dir` 指定工作目录，用 `--exec` 启动本机的 omp。已有同名快捷方式会保留。若程序不在 PATH 中，用 `-TernExe`、`-OmpExe` 传入对应 `.exe` 的完整路径；也可以不加 `-Shortcut`，直接在 Tern 中启动 omp。

### omp 的独立显示偏好（可选）

Tern 负责原生聊天的外观。单独运行 omp 时，我还用了 Nerd 图标、方框输入区、调整窗口宽度后重排滚动内容、启动时显示更新摘要。可先在仓库根目录临时试用：

```powershell
omp --config .\omp\appearance.yml
```

要长期使用，先备份 `omp config path` 指向的配置文件，再将 [appearance.yml](omp/appearance.yml) 中的键逐项合并进去。已有 `composer`、`tui` 或 `startup` 时，只改相应子项，不重复添加父项，也不要替换整份配置。omp 自身沿用内置明暗主题，不需要把 Tern 的 CSS 放进 omp 目录。

## 我改了什么

| 项目 | 设置 |
| --- | --- |
| 配色 | 深色 `omp-terminal`，浅色 `classic`；背景 `#0c0c0c`，正文 `#dcdcdc`，强调色 `#00b4ff` |
| 字体 | 终端 Maple Mono NF CN，字号 19；界面字号 17 |
| 窗口和光标 | 纯色背景、紧凑布局；彗星拖尾、涟漪脉冲 |
| 聊天 | 默认运行 `omp`，Console 全宽，自动折叠思考内容，标题按层级缩放 |
| 工具栏 | 隐藏分屏和滚动历史搜索按钮，保留文件、命令和设置入口 |
| 主题细节 | 16 色 ANSI、Markdown 和代码高亮、增删行颜色、圆角输入框、附件和状态栏 |

微调字号请改 `font_size` 和 `ui_font_size`；调色从 CSS 顶部的 `:root` 开始。底部输入区依赖 Tern 内部样式，升级后若布局变化，可先切回内置主题排查。

## 文件位置和撤销

默认目录是 `%APPDATA%\Tern`。设置过 `TERN_CONFIG_DIR` 时优先使用它，也可以用 `-ConfigDir` 指定其他目录。

- `settings.json`：合并同名设置，保留其他键，包括 `cursor` 下的其他子项。
- `themes\omp-terminal.css`：安装同名主题，不改其他主题。
- `backups\omp-terminal-时间戳\`：配置有变化时，脚本先按原目录结构备份已存在的文件。退出 Tern 后，将相应备份复制回配置目录即可撤销。原先不存在的文件不会有备份；若安装后没有另做修改，可以移除这些新增文件。

仓库不包含字体二进制、可执行程序、真实快捷方式、个人路径、账号、密钥、模型服务配置或会话记录。备份仅保存在新电脑本地，不要将整个配置目录上传。

字体由 [Maple Mono 项目](https://github.com/subframe7536/maple-font/releases/tag/v7.9) 按 SIL OFL 1.1 发布。上述 `MapleMono-NF-CN.zip` 的 SHA-256 为 `af913b6322905348b3f50e4397fedc35b3a880db5effcce7969003051dcd3e94`。
