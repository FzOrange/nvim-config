# Neovim · C / C++ / Python

基于 LazyVim。保留默认导航、补全、格式化和 Git 操作，使用 Catppuccin Mocha 透明背景。适合单文件练习、读代码和快速修改。

## 从这里开始

在项目根目录执行 `nvim .`。下面的按键在普通模式下依次按，Leader 为默认的空格。

| 按键 | 操作 |
| --- | --- |
| `Space Space` / `Space /` | 查文件 / 搜项目文本 |
| `gd` / `K` | 跳转定义 / 查看文档 |
| `Space c a` / `Space c f` | 代码操作 / 格式化 |
| `Space c v` | 在 Python 文件中调用 LazyVim 的环境选择器 |
| `Space r p` | 保存当前 Python 文件并运行 |
| `Space r c` | 保存当前 C 或 C++ 文件，编译成功后运行 |

程序在下方终端运行，可输入标准输入。退出程序后按回车关闭已结束的终端。运行中可用 `Ctrl+\\` 再按 `Ctrl+n` 回到终端普通模式，用 `Ctrl+w k` 返回上方。关闭运行中的终端会中断程序，长任务请用独立的 tmux 会话。

C 采用 C11，C++ 采用 C++17，优先使用 Clang，依次回退到 GCC 和系统 cc/c++。参数分开传递，路径可含空格。编译使用独立临时文件，程序退出后清理。多文件项目请使用自己的构建系统，并为 clangd 生成 `compile_commands.json`。

## 新机器

准备符合 [LazyVim 要求](https://www.lazyvim.org/) 的 Neovim、Git、curl、C 编译工具链、tree-sitter CLI、ripgrep、fd（Ubuntu 的 fdfind 也可以）。按需安装 Python、Clang 或 GCC。推荐 Nerd Font。首次启动需联网下载插件和工具。

先在 Neovim 中用 `:echo stdpath('config')` 确认配置目录。已有配置先备份，不要覆盖本地修改。下面是 Linux、WSL 和 macOS 的默认路径示例。

```sh
git clone https://github.com/FzOrange/nvim-config.git "${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
nvim
```

等待首次安装完成。用 `:Lazy restore` 对齐仓库锁定版本，重启后用 `:checkhealth lazy`、`:Mason` 和 `:LspInfo` 检查。若安装受网络影响，可在 Mason 中检查 ty、ruff 及 clangd。已有 clangd 时沿用系统程序。

以后在配置仓库执行 `git pull --ff-only`，锁文件有变化时再执行 `:Lazy restore`。遇到本地修改先查看 `git status`。

## Python

使用 LazyVim 的 Python Extra，ty 提供类型分析，Ruff 负责检查与格式化。建议每个项目单开一个 Neovim 进程。

1. 在 Python 文件中用 `Space c v` 或 `:VenvSelect` 选择解释器。插件可按项目缓存选择。
2. 未选择时，依次查找已激活的 virtualenv、Conda 环境、项目 `.venv`、本机可选默认环境。
3. 都没有时运行命令从 PATH 找 python3 或 python，ty 使用自己的环境发现机制。

切换项目遇到解释器不一致时先检查缓存选择。用 `import sys; print(sys.executable)` 配合 `Space r p` 核实。只运行可信项目及其虚拟环境。

可选的本机默认环境是 `stdpath('data')/python-env` 指向环境根目录的符号链接，放在仓库外。完全可以省略。若使用默认数据路径，在激活目标环境后执行一次：

```sh
envdir="${VIRTUAL_ENV:-${CONDA_PREFIX:-}}"
link="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/python-env"
if [ -n "$envdir" ] && [ -x "$envdir/bin/python" ] && [ ! -e "$link" ] && [ ! -L "$link" ]; then
  ln -s "$envdir" "$link"
fi
```

## 维护

- `lazyvim.json` 管理 Extras，`lua/config/options.lua` 设定 LazyVim 全局选项。
- `lua/plugins/` 下的插件规格扩展主题、语言服务和按文件类型生效的按键。解释器发现逻辑在 `lua/config/python.lua`。
- 保留 `lazy-lock.json`。更新插件时先在一台机器测试，再提交锁文件。机器路径、虚拟环境和凭据留在本地。
