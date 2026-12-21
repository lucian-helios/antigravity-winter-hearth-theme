# 给 Antigravity Agent 的安装与二创指南

> 这份文档是写给 **另一个 Antigravity Agent** 看的：内容可以直接阅读、直接执行。仓库里所有路径、文件名与参数均为真实值，请严格按此操作，不要臆造不存在的字段或文件。

---

## 先给人类用户：一句话喂猫提示词

下载或克隆本仓库后，把下面这句话连同本文件（或仓库路径）发给你的 Antigravity Agent：

```text
请阅读本仓库里的 FEED_TO_YOUR_AGENT.md，帮我把 winter-hearth-theme（冬日暖雪主题）安装到 Antigravity，并告诉我如何在 Settings > Appearance > Preset 里启用「冬日暖雪」。
```

---

## Agent 执行须知

### 1. 安装目标路径

将本仓库核心插件文件复制或克隆到：

```text
~/.gemini/config/plugins/winter-hearth-theme/
```

- 目标目录下必须直接能看到 `plugin.json`、`hooks.json`、`themes/`、`assets/`、`hooks/`，**不要多套一层目录**（不能是 `.../winter-hearth-theme/winter-hearth-theme/plugin.json`）。
- 若目标目录已存在旧版本，先向用户确认是否覆盖升级。

### 2. 不要手改 `~/.gemini/config/config.json`

- **禁止**手动编辑 `~/.gemini/config/config.json` 来启用主题或注册插件。
- 主题启用一律通过界面完成；插件清单与 Hook 声明由目录内的 `plugin.json` 和 `hooks.json` 自动被 Antigravity 发现加载。

### 3. 引导用户启用「冬日暖雪」

安装完成后，明确引导用户按以下步骤操作：

1. 打开插件详情页 `[冬日暖雪主题](customization://winter-hearth-theme)` 或进入 **Settings > Appearance > Preset**。
2. 在预设列表中选择 **冬日暖雪**（成对提供深色「至冬极夜」与浅色「至冬晨雪」，共 30 项配色通过 WCAG AA 对比度校验）。
3. 首次新增 `hooks.json` 时，如本轮对话结束后未立即触发空闲倒计时，请用户在插件页面开关一次插件（或重启一次客户端）让新注册的 Hook 生效。

### 4. Windows 一键安装（推荐）

如果当前是 Windows 环境，可直接运行仓库根目录的 `install.ps1`：

```powershell
powershell -ExecutionPolicy Bypass -File install.ps1 -WithHotkey
```

- `-WithHotkey`：自动调用 `hooks/setup_shortcut.ps1` 在桌面创建快捷方式并绑定 `Ctrl+Alt+9` 全局快捷键（避开 Antigravity 自带的 `Ctrl+Alt+A` 归档快捷键）。
- `-DisableHooks`：给 `hooks.json` 写入 `"enabled": false`，仅启用纯主题。
- 不加 `-WithHotkey` 时不会向用户桌面写入任何文件；用户之后想补绑时再运行 `hooks/setup_shortcut.ps1` 即可。

### 5. macOS / Linux 环境

- 主题配色与全部 15 个动态 SVG 壁纸（含 24 秒周期雪人变身彩蛋）全平台通用，直接复制到 `~/.gemini/config/plugins/winter-hearth-theme/` 即可使用。
- `hooks.json` 默认指向 Windows PowerShell 脚本。在 macOS / Linux 上，请先询问用户是要：
  - **纯主题模式**：在 `hooks.json` 的 `"winter-hearth-activity-state"` 对象里加上 `"enabled": false`；
  - **完整联动模式**：参考下方第 ⑤ 节，将 `hooks/` 改写为 bash 脚本。

---

## 常见定制需求（直接照做）

### ① 改空闲等待秒数：`-DelaySeconds`

- 默认逻辑：`Stop` Hook 触发后启动 **180 秒**后台倒计时，超时后自动切换为飘浮待机态（`assets/*-idle.svg`）。
- 修改位置：直接编辑 `hooks.json` 中 `Stop` 对应的命令行参数 `-DelaySeconds 180`（例如改为 `-DelaySeconds 60` 即 1 分钟后飘浮）。`hooks/theme_state.ps1` 会自动把该值传给后台 `hooks/idle_timer.ps1`。

### ② 改「戳一戳」持续时长：`-DurationSeconds`

- 默认逻辑：触发 `hooks/poke_anastasya.vbs` / `hooks/poke_anastasya.ps1` 后立刻变身雪人甜筒安娜晃两下，约 **9 秒**后自动切回原状态（飘浮回飘浮，工作回工作）；中途发新消息会立即取消倒计时并切回工作态。
- 修改位置：编辑 `hooks/poke_anastasya.ps1` 顶部的 `[int]$DurationSeconds = 9` 改为期望秒数即可。

### ③ 改全局快捷键：`-Hotkey`

- 默认快捷键为 `CTRL+ALT+9`（使用主键盘数字区 `9`）。
- 修改方法：运行 `powershell -ExecutionPolicy Bypass -File hooks\setup_shortcut.ps1 -Hotkey "CTRL+ALT+8"`（注意避开 Antigravity 自身快捷键，如 `Ctrl+Alt+A`）。

### ④ 替换成用户自己的角色像素图

- `assets/` 下共有 15 个严格合法的 UTF-8 内联 SVG（浏览器安全图片模式 `<img src="data:image/svg+xml,...">`）：
  - 工作态 4 张：`home-dark.svg`、`home-light.svg`、`chat-column-dark.svg`、`chat-column-light.svg`
  - 待机态（含 24 秒周期变身彩蛋）4 张：`home-dark-idle.svg`、`home-light-idle.svg`、`chat-column-dark-idle.svg`、`chat-column-light-idle.svg`
  - 瞬时戳一戳态 4 张：`home-dark-poke.svg`、`home-light-poke.svg`、`chat-column-dark-poke.svg`、`chat-column-light-poke.svg`
  - 全局聊天背景 2 张：`chat-dark.svg`、`chat-light.svg`
  - 插件图标 1 个：`logo.svg`
- 替换角色时直接更新对应 SVG 内嵌的像素 PNG（base64 `data:image/png;base64,...`）或替换对应 SVG 即可，无需改动主题 JSON 里的文件名映射。
- **重要校验**：
  - 所有 SVG 必须是严格合法的 XML（CSS 注释或属性中禁止出现未转义的 `&`），且单文件不超过 `512 KiB`；
  - 每次更新 base64 内嵌 PNG 后，务必用脚本完整解码验证每个 PNG 的块结构与像素数据，避免截断或损坏。

### ⑤ 为 macOS / Linux 改写 Shell Hook

- 目标：用 `bash` 等价实现 `hooks/theme_common.ps1`、`hooks/theme_state.ps1`、`hooks/idle_timer.ps1` 与 `hooks/poke_anastasya.ps1` 的三态切换（`work` / `idle` / `poke`）：
  1. 状态文件保存在 `${PLUGIN_DATA:-$HOME/.gemini/antigravity/plugin_data/winter-hearth-theme}/activity-state.json`，记录 `mode`、`returnMode`、`seq`、`timerPid`。
  2. `PreInvocation`：加锁自增 `seq`、杀掉旧 `timerPid`、将 `themes/winter-hearth-{dark,light}.json` 中的壁纸 `src` 切回 `assets/home-{dark,light}.svg` 和 `assets/chat-column-{dark,light}.svg`，向 `stdout` 仅输出严格 JSON `{}` 并以退出码 `0` 退出。
  3. `Stop`：加锁自增 `seq`、杀掉旧 `timerPid`、以彻底脱离 `stdout`/`stderr` 管道的方式（`</dev/null >/dev/null 2>&1 &`）启动后台 `sleep 180` 计时器（到期校验 `seq` 一致后再切到 `*-idle.svg`），向 `stdout` 仅输出严格 JSON `{"decision":"allow"}` 并立即以退出码 `0` 退出。
  4. **严格约束**：Hook 脚本的 `stdout` **只能**输出合法 protojson（`PreInvocation` 为 `{}`，`Stop` 为 `{"decision":"allow"}`），不得夹带任何日志或警告文本；后台子进程必须关闭 `stdout`/`stderr` 防止阻塞 Hook 管道。

---

## 交付检查清单

- [ ] 插件已安装在 `~/.gemini/config/plugins/winter-hearth-theme/`，`plugin.json` 位于根目录。
- [ ] 未手动修改 `~/.gemini/config/config.json`。
- [ ] 已告知用户在 **Settings > Appearance > Preset** 中选择 **冬日暖雪**，并说明首次启用 Hook 如未生效需开关一次插件或重启客户端。
- [ ] Windows 用户如需要戳一戳快捷键，已绑定 `Ctrl+Alt+9`（或用户指定的非冲突组合键）。
- [ ] macOS / Linux 用户已选择禁用 Hook 或完成 bash Hook 适配。

---

## 版权提醒（请一并转达用户）

- 本项目为非商用开源分享；《原神》角色安娜丝塔夏及至冬元素版权归米哈游（HoYoverse）所有，角色像素与雪人同人形象仅供个人学习与界面美化交流，严禁商业用途。
