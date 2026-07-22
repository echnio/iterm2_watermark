# iTerm2 Project Badge 设计

## 目标

在每一个 iTerm2 session 的内容区显示显眼、低干扰的项目水印，帮助用户在多个窗口或分屏中迅速辨认当前操作的项目。

## 方案

使用 iTerm2 原生 Badge，而不是单独的悬浮窗。Badge 会在每个 session 内独立渲染，天然支持多窗口与分屏，不需要辅助功能权限或常驻进程。

水印由一个 zsh hook 在每次 shell 提示符显示前更新：

```
PROJECT_NAME
git: branch-name
```

项目名使用当前工作目录的最后一段路径。它作为主信息，以大号、粗体显示；Git 分支作为辅助信息。两行结构便于在项目名称相近时快速扫描。

## 组件

### zsh 集成脚本

提供一个可 source 的脚本，定义私有更新函数并注册到 `precmd_functions`。它：

1. 获取当前目录的文件夹名称；
2. 用 `git -C "$PWD" symbolic-ref --short HEAD` 获取当前分支；
3. 在 detached HEAD 状态回退为短提交号；
4. 在非 Git 目录仅保留项目名；
5. 将格式化后的文字 Base64 编码，通过 iTerm2 的 `OSC 1337;SetBadgeFormat` 控制序列发送至当前 session。

Git 查询的错误输出会被抑制，不改变用户终端输出或退出状态。脚本仅在 `$TERM_PROGRAM` 为 `iTerm.app` 时发送控制序列。

### 安装器

安装器把脚本复制至用户配置目录，并以带标记的单独区块写入 `~/.zshrc`。重复运行必须幂等：不会产生重复 source 行。卸载器只移除该标记区块与安装的脚本，不影响其他 zsh 配置。

### iTerm2 配置说明

README 会说明一次性的界面设置：启用 Profile 的 Badge，并设置位置、大小、字体与颜色。脚本随即接管每个 session 的动态文案。

## 呈现设计

- 位置：右上角，避免覆盖正在输入的提示符。
- 文本：两行；项目名为第一行、Git 信息为第二行。
- 可见性：颜色使用当前 Profile 的 Badge 色，建议选高对比暖色或青色，并给出暗色主题推荐值。
- 尺寸：项目名占较高视觉权重；控制在不遮挡大面积命令输出的范围内。

默认文案示例：

```
iterm2_watermark
git: main
```

非 Git 目录：

```
Downloads
```

Detached HEAD：

```
service-api
git: a1b2c3d
```

## 错误与边界

- 未安装 Git 或当前路径不在 Git 工作树：静默退化为目录名。
- shell 为非 zsh：第一版不自动安装，并在文档中明确说明。
- 通过常规 tmux 或远程 SSH 进入的路径：第一版按 iTerm2 shell integration 的可见范围工作；不承诺同步远端路径。
- 目录名或分支名含特殊字符：使用 Base64 传输，避免破坏 iTerm2 控制序列。

## 验收与测试

单元测试覆盖格式化逻辑：普通 Git 分支、非 Git 目录、detached HEAD、带空格的项目名。Shell 集成测试验证：生成的 Badge 控制序列包含正确的 Base64 载荷；非 iTerm2 环境不产生控制序列。安装器测试验证重复安装不会重复修改 `.zshrc`，卸载器只移除自己的标记区块。
