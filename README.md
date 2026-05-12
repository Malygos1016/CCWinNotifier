# CCWinNotifier

> Native Windows Toast notifications for [Claude Code](https://claude.com/claude-code) — no more squinting at the terminal to notice "task done" or "permission needed".

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
![Platform](https://img.shields.io/badge/platform-Windows%2010%20%7C%2011-blue)
![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-blueviolet)

**[English](#english) | [中文](#中文)**

---

## English

### What it does

Two Claude Code hooks that fire native Windows 10/11 toast notifications (bottom-right + Action Center) instead of forcing you to keep eyes on the terminal:

| Hook | When it fires | Toast content |
|---|---|---|
| `Stop` | Claude finishes a task | **Claude Code** / 任务完成 |
| `Notification` | Claude needs your approval to run a command | **Claude Code 需要你批准** / *(actual message)* |

The `Notification` hook **filters out idle pings** (`waiting for your input`, `idle`, `is idle`) so you only get pinged when a real decision is required — not every time Claude pauses.

### Why this exists

Claude Code is great, but the built-in cross-platform `afplay`/`tput bel` notifications are inadequate on Windows. PowerShell `Wscript.Popup` dialogs work but block focus and look dated. This repo uses the **WinRT `ToastNotificationManager` API** directly for proper system-integrated toasts that stack in the Action Center.

### Quick start

```powershell
git clone https://github.com/Malygos1016/CCWinNotifier.git
cd CCWinNotifier
Set-ExecutionPolicy -Scope Process Bypass -Force
.\install.ps1
```

Then restart Claude Code (or run `/hooks` in a session). Done.

`install.ps1` will:
- Back up your existing `%USERPROFILE%\.claude\settings.json` → `.bak`
- Merge the `Stop` and `Notification` hooks (preserving any other fields)

### Manual install

If you'd rather not run the script, copy the `hooks` block from `settings-snippet.json` into `%USERPROFILE%\.claude\settings.json`.

### Test it without Claude

```powershell
# Stop toast
powershell -NoProfile -File .\stop.ps1

# Permission-request toast
'{"message":"Claude wants to run: rm -rf *"}' | powershell -NoProfile -File .\notification.ps1

# Idle ping (should be silent — filtered out)
'{"message":"Claude is waiting for your input"}' | powershell -NoProfile -File .\notification.ps1
```

### Requirements

- Windows 10 or 11
- PowerShell 5.1+ (ships with Windows)
- System notifications enabled (`Settings → System → Notifications`)
- Claude Code installed

### How it works (technical notes)

1. **`-EncodedCommand` + Base64 UTF-16LE**: The embedded commands in `settings.json` bypass the Bash→PowerShell ANSI codepage layer (which corrupts CJK characters on Chinese Windows).
2. **AppId borrowing**: Toasts require a registered AppId. We piggyback on PowerShell's own AppId `{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe` so toasts show with an icon and persist in Action Center.
3. **XML escaping**: User-supplied messages are run through `SecurityElement::Escape` before being injected into the toast XML.
4. **`async: true`**: Hooks run non-blocking so Claude Code doesn't wait for the toast to render.
5. **Idle filter**: A regex on the JSON `message` field short-circuits idle notifications.

### Repo layout

```
.
├── stop.ps1              # Stop event handler (UTF-8 BOM)
├── notification.ps1      # Notification event handler (UTF-8 BOM)
├── settings-snippet.json # Self-contained hooks JSON (EncodedCommand, no path deps)
├── install.ps1           # One-shot installer (merges into ~/.claude/settings.json)
├── README.md             # This file
└── LICENSE               # MIT
```

### Uninstall

Delete the `Stop` and `Notification` entries under `hooks` in `~/.claude/settings.json`, or restore `settings.json.bak` left by the installer.

### Contributing

Issues and PRs welcome. Ideas:
- macOS / Linux equivalents (`osascript` / `notify-send`)
- Custom toast images / actions (Snooze / Reply)
- Hook for `SessionStart` / `PreToolUse`

---

## 中文

### 这是什么

两个 Claude Code hook，把 Windows 10/11 原生 toast 通知接到 Claude Code 上，让你不用一直盯着终端：

| Hook | 触发时机 | 通知内容 |
|---|---|---|
| `Stop` | Claude 完成任务时 | **Claude Code** / 任务完成 |
| `Notification` | Claude 需要你批准命令时 | **Claude Code 需要你批准** / *(具体消息)* |

`Notification` hook **过滤掉闲置提示**（"waiting for your input"、"idle" 等），只在真正需要决策的时候响一下，不打扰。

### 为什么做这个

Claude Code 自带的跨平台通知（`afplay`、`tput bel`）在 Windows 上几乎听不见。PowerShell 弹窗能用但抢焦点且丑。这个仓库直接调 WinRT `ToastNotificationManager` API，生成系统标准 toast，会留在操作中心。

### 一键安装

```powershell
git clone https://github.com/Malygos1016/CCWinNotifier.git
cd CCWinNotifier
Set-ExecutionPolicy -Scope Process Bypass -Force
.\install.ps1
```

然后重启 Claude Code 或 `/hooks` 刷新即可。

`install.ps1` 会自动备份原 settings.json 到 `.bak`，再合并 `Stop` 和 `Notification` 两个 hook（保留你已有的其他字段）。

### 手动安装

不想跑脚本？把 `settings-snippet.json` 里的 `hooks` 字段贴到 `%USERPROFILE%\.claude\settings.json` 即可。

### 测试

```powershell
# Stop toast
powershell -NoProfile -File .\stop.ps1

# 权限请求 toast
'{"message":"Claude wants to run: rm -rf *"}' | powershell -NoProfile -File .\notification.ps1

# 闲置（应该静默）
'{"message":"Claude is waiting for your input"}' | powershell -NoProfile -File .\notification.ps1
```

### 环境要求

- Windows 10 / 11
- PowerShell 5.1+（系统自带）
- 系统通知开启：`设置 → 系统 → 通知`
- 已安装 Claude Code

### 实现细节

1. **`-EncodedCommand` + Base64 UTF-16LE**：绕过 Bash→PowerShell 传参时的 ANSI 代码页（中文 Windows = GBK）转码，保证中文不乱码。
2. **借 AppId**：Toast 必须有注册过的 AppId，这里复用 PowerShell 自己的 AppId `{1AC14E77-...}\WindowsPowerShell\v1.0\powershell.exe`，让通知带图标并保留在操作中心。
3. **XML 转义**：用户消息先经 `SecurityElement::Escape` 处理，防止 `<` `>` `&` 破坏 toast XML。
4. **`async: true`**：异步执行 hook，不阻塞 Claude Code。
5. **闲置过滤**：正则匹配 `waiting for your input|idle|is idle`，命中就 `exit 0` 静默退出。

### 卸载

删除 `~/.claude/settings.json` 里 `hooks` 下的 `Stop` 和 `Notification`，或恢复安装时备份的 `.bak` 文件。

### 贡献

欢迎 PR / Issue，想做的方向：

- macOS / Linux 等价实现（`osascript` / `notify-send`）
- 自定义 toast 图标、操作按钮（稍后提醒 / 直接回复）
- 给 `SessionStart` / `PreToolUse` 加 hook

---

## License

MIT © Malygos1016
