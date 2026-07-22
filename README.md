# iTerm2 Project Badge

在每个 iTerm2 session 内显示项目水印，帮助你在多窗口、多标签和分屏间快速确认正在操作的项目。水印使用 iTerm2 原生的 Badge，不启动常驻应用、不请求辅助功能权限。

```text
my-project【feature/login】
```

项目目录名和 Git 分支显示在同一行；分支以全角方括号标识。每个 session 会在显示 shell 提示符时独立刷新，并会每 2 秒检查一次分支变化，因此 Codex CLI 等长时间运行的命令期间也会更新。

## 效果与范围

| 当前目录状态 | 水印内容 |
| --- | --- |
| Git 分支上 | `项目名【分支名】` |
| Git detached HEAD | `项目名【短提交号】` |
| 非 Git 目录或未安装 Git | `项目名` |

第一版适用于本机 iTerm2 + zsh。常规 tmux 和远程 SSH 中的工作目录不会自动同步；iTerm2 的 shell integration 可改善部分远程场景。

## 前提条件

- macOS 与 iTerm2
- zsh（macOS 默认 shell）
- Git（用于显示分支；没有 Git 仍可显示项目名）

可选检查：

```sh
echo "$SHELL"
git --version
```

## 安装

克隆或下载本项目后，进入项目目录运行：

```sh
cd iterm2_watermark
sh install.sh
exec zsh
```

安装器会：

1. 将集成脚本复制到 `~/.config/iterm2-project-badge/`；
2. 在 `~/.zshrc` 添加一个带清晰标记的 `source` 区块；
3. 保留原有 `.zshrc` 内容。重复执行不会产生重复配置。

若当前 iTerm2 会话没有立刻变化，请按一次 Enter，或新开一个 iTerm2 session。

## 配置 iTerm2 外观

脚本负责动态内容；水印的大小、位置和颜色由 iTerm2 Profile 控制。打开 **Settings → Profiles → General → Badge → Edit…**，按下面配置：

1. 确认当前 Profile 已启用 Badge。Badge 初始文字可随意填写，下一次提示符会被脚本动态替换。
2. 位置选 **Top Right**，最大宽度建议为窗口的 **35%–45%**。
3. 字体选粗体等宽字体，例如 **SF Mono Bold**，大小建议 **28–36 pt**。
4. 打开 **Settings → Profiles → Colors**，将 **Badge Color** 设为：
   - 深色主题：明亮青色 `#43D9D0`；
   - 浅色主题：深青色 `#007C78`。

这样项目名在右上方足够显眼，同时保持终端命令文字可读。你可以在不同 iTerm2 Profile 中使用不同颜色，例如工作项目用青色、生产环境 Profile 用橙色。

## 验证

进入一个 Git 项目后，水印应显示当前目录的最后一段名称和分支：

```sh
cd /path/to/a/git-project
```

再进入普通目录，方括号中的 Git 信息应自动消失：

```sh
cd ~/Downloads
```

在两个 iTerm2 窗口或分屏中分别进入不同项目，它们会显示各自的项目名与分支。

## 更新

获取新版后，在本项目目录再次执行：

```sh
sh install.sh
exec zsh
```

安装器会覆盖它管理的脚本并保留一份配置区块。

## 卸载

```sh
cd iterm2_watermark
sh uninstall.sh
exec zsh
```

卸载会立即清空执行命令的当前 iTerm2 session 水印，并移除安装器创建的 `.zshrc` 标记区块和它复制的脚本，不会修改其他 shell 配置。

已打开的其他 session 仍保留已加载到内存中的 hook 和上一次的 Badge 内容；请在这些 session 执行 `exec zsh`，或关闭后重新打开它们，即可完全停止并清空水印。

## 开发验证

```sh
zsh tests/test_badge.zsh
sh tests/test_install.sh
```
