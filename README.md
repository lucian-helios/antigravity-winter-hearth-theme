![冬日暖雪主题预览](preview/showcase.png)

# 冬日暖雪 · 至冬宫安娜丝塔夏主题

> **winter-hearth-theme v1.8.0** —— 为 Antigravity UI 打造的原神至冬风格深浅双色主题插件：深色「至冬极夜」与浅色「至冬晨雪」成对出场，配上会随你的工作节奏自动结冰坐王座批阅、空闲飘浮、还能一键「戳一戳」变身雪人的像素女皇安娜丝塔夏。

---

## 主题亮点

### 成对深浅主题，全部通过 WCAG AA

- **至冬极夜**（`winter-hearth-dark`）与 **至冬晨雪**（`winter-hearth-light`）两套配色，在 **Settings > Appearance > Preset** 中预设名称均为 **冬日暖雪**。
- 全部 **30 项配色组合**均通过 WCAG AA 对比度校验，长时间编码与阅读清晰不刺眼。
- 视觉灵感取自《原神》至冬国 / 至冬宫：洋葱穹顶、哥特冰拱、霜金吊灯与极光沿左右边缘渐隐，中间对话区域保持干净易读。
- 输入框周围点缀冬季积雪、霜花、冰棱与雪花徽章；输入框右上方常驻像素全身 Q 版 **安娜丝塔夏（霜冕女皇）** 与漂浮小星星精灵。

### 三种动态形态

| 形态 | 触发条件 | 资产文件 | 表现 |
| --- | --- | --- | --- |
| **① 工作态** | 开始对话工作（`PreInvocation` Hook） | `assets/home-{dark,light}.svg`、`assets/chat-column-{dark,light}.svg` | 三棱冰晶王座与悬浮冰晶桌案一次性自下而上逐层结冰凝成（0s → 2.3s），随后安娜稳坐桌案前执羽毛笔持续批阅文书 |
| **② 空闲飘浮待机态** | Agent 停止输出并空闲 180 秒后（`Stop` Hook 启动倒计时） | `assets/*-idle.svg` | 自动切换为飘浮待机，并内置 24 秒周期的「雪人甜筒安娜」变身彩蛋：biu 爆星光圈 → 不倒翁左右晃两下 → poof 变回飘浮 |
| **③ 手动「戳一戳」瞬时变身态** | 双击静默触发器 `hooks/poke_anastasya.vbs`，或按桌面全局快捷键 `Ctrl+Alt+9` | `assets/*-poke.svg` | 零延迟 biu 变身雪人甜筒安娜并晃两下，约 9 秒后自动切回原状态；若中途发送新消息，立即取消倒计时并切回工作态 |

> 全局快捷键默认选用 **`Ctrl+Alt+9`**，专门避开 Antigravity 自带的 `Ctrl+Alt+A` 归档快捷键。

---

## 仓库目录结构

```text
winter-hearth-theme/
├── plugin.json                     # 插件清单（v1.8.0）
├── hooks.json                      # 生命周期 Hook：PreInvocation 切工作态，Stop 启动 180 秒空闲倒计时
├── themes/
│   ├── winter-hearth-dark.json     # 至冬极夜：深色配色与壁纸配置
│   └── winter-hearth-light.json    # 至冬晨雪：浅色配色与壁纸配置
├── assets/                         # 15 个内联 SVG 资产
│                                   #   - 4 张工作态（home-{dark,light}.svg / chat-column-{dark,light}.svg）
│                                   #   - 4 张待机含雪人彩蛋态（*-idle.svg）
│                                   #   - 4 张瞬时戳一戳态（*-poke.svg）
│                                   #   - 2 张全局聊天背景（chat-{dark,light}.svg）
│                                   #   - 1 个插件图标（logo.svg）
├── hooks/
│   ├── theme_common.ps1            # 互斥锁、状态读写与主题 JSON 原子切换函数
│   ├── theme_state.ps1             # PreInvocation / Stop 生命周期入口脚本
│   ├── idle_timer.ps1              # 后台分离倒计时器（支持空闲待机与戳一戳自动复原）
│   ├── poke_anastasya.ps1          # 「戳一戳」瞬时变身逻辑
│   ├── poke_anastasya.vbs          # 无黑框静默触发器（适合双击或绑定快捷键）
│   └── setup_shortcut.ps1          # 桌面全局快捷键创建脚本（默认 Ctrl+Alt+9）
├── install.ps1                     # Windows 一键安装脚本
├── preview/
│   └── showcase.png                # 三形态预览大图
├── FEED_TO_YOUR_AGENT.md           # 喂给其他 Antigravity 用户 AI 的一键安装与二创指南
├── LICENSE                         # MIT 协议 + 粉丝同人非商用免责说明
└── README.md
```

---

## 安装方式

### 方式 1（最懒人）：直接喂给你的 Antigravity Agent

下载或克隆本仓库后，把仓库里的 **`FEED_TO_YOUR_AGENT.md`** 整份发给你的 Antigravity Agent，让它帮你一键安装；如果想换成你喜欢的其他角色、改空闲时间、改快捷键或适配 macOS / Linux，也直接告诉它，文档里已经写好了完整规范。

### 方式 2（Windows 一键脚本）

在仓库根目录打开 PowerShell 运行：

```powershell
powershell -ExecutionPolicy Bypass -File install.ps1 -WithHotkey
```

常用参数：

- `-WithHotkey`：安装完成后自动在桌面创建快捷方式并绑定 **`Ctrl+Alt+9`** 全局快捷键（可通过 `-Hotkey "CTRL+ALT+8"` 自定义）。
- `-DisableHooks`：关闭生命周期自动切换 Hook，仅安装纯静态/自循环主题。

### 方式 3（一行 `git clone` 手动安装）

```bash
git clone https://github.com/lucian-helios/antigravity-winter-hearth-theme.git ~/.gemini/config/plugins/winter-hearth-theme
```

安装完成后：

1. 打开 Antigravity，进入 **Settings > Appearance > Preset**，选择 **冬日暖雪**。
2. 首次启用 `hooks.json` 时若下一轮结束未自动触发，请在 **Plugins** 页面将「冬日暖雪主题」开关切换一次，或重启一次客户端即可生效。

---

## 跨平台说明

- **主题配色与全部动态 SVG 壁纸**（含 24 秒周期雪人变身彩蛋）在 **Windows / macOS / Linux** 全平台通用，开箱即用。
- `hooks.json` 默认附带的是 **Windows PowerShell** 生命周期脚本与静默 `.vbs` 触发器。macOS / Linux 用户有两种选择：
  1. 在 `hooks.json` 中为 `"winter-hearth-activity-state"` 加上 `"enabled": false`，仅使用纯主题；
  2. 直接把 `FEED_TO_YOUR_AGENT.md` 喂给自己的 Agent，让它约 30 秒把 `hooks/` 里的脚本改写成等价的 bash 版本，即可在 macOS / Linux 上享受完全一致的三形态与「戳一戳」体验。

---

##致谢与版权声明（Credits & Disclaimer）

- **特别鸣谢**：
  - 感谢 **[@yiqiangchen2026](https://github.com/yiqiangchen2026)** 与开源项目 **[pixel-ai-chan](https://github.com/yiqiangchen2026/pixel-ai-chan)** 在像素小人主题制作思路上的先驱启发与开源分享！
  - 感谢 **Google Antigravity（猫猫 🐾）** 一路并肩共创——从至冬宫壁纸绘制、像素安娜与雪人甜筒精灵打磨、冰晶王座与桌案动画、三态生命周期 Hook 到打包发布全流程协力实现（以及协助起草文档的 DeepSeek「鱼」🐳）。
  - 本项目为**非商用开源分享**，希望能把这份冬日暖雪的小确幸继续传递下去，让更多 Antigravity 用户一键拥有属于自己的桌面小人。

- **版权说明**：
  - 《原神》角色**安娜丝塔夏**及**至冬**相关元素版权归 **米哈游（HoYoverse）** 所有。
  - 本仓库中的角色像素形象与雪人同人形象仅供个人学习与界面美化交流使用，**严禁任何商业用途**。若原作者或版权方认为内容不妥，请联系删除。
---

## 许可证

代码、脚本与 SVG 动画框架部分采用 **MIT License**，另附粉丝同人非商用免责说明，详见 [LICENSE](LICENSE)。
