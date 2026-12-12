# 团队安装与上游版本

只安装用户确认的项目包。优先遵守仓库约定。默认复制到项目根目录下的 `.agents/skills/<name>`。Claude Code 独用时选 `.claude/skills/<name>`。双客户端默认写入两份普通文件，适配后逐文件比较。已有副本先对比，只补缺失端。避免依赖 Windows 开发者模式或 Git 软链接设置。检查路径留在仓库内，已有副本先对比。不要将指向个人主目录的链接提交给团队。

## Blender

与 `game-asset-iteration` 一起推荐。源目录为本机已部署的完整快照，版本见 [上游](https://github.com/majidmanzarpour/blender-game-skills/tree/f5a1a73aad4a75911185df76dcafd60b1a506c6d/skills/blender-image-to-3d)。在项目根目录操作。

macOS、Linux 和 WSL 使用当前环境的 Python 3。

```sh
python3 "$HOME/.local/scripts/project-skill-copy" blender-image-to-3d --client both
```

Windows PowerShell 使用本机 Python 3，也可以把 python 换成 py -3。

```powershell
python "$HOME/.local/scripts/project-skill-copy" blender-image-to-3d --client both
```

只使用一个客户端时将 both 换成 codex 或 claude。命令同样支持 game-playtest 和 game-asset-iteration。先确认当前目录是项目根。WSL 和 Windows 分别使用各自部署的模板与工具，同一检出目录只安装一次。

确认副本包含 LICENSE、UPSTREAM.md、assets、references、evals 和 scripts。用项目副本运行 Blender 4.2+ 的 `scripts/validate.py`，核对报告确实包含目标网格。项目内的路径、预算和验收约定写入自有流程。队友需要自行具备 Blender 运行环境。

## 引擎按需选取

| 引擎 | 上游和固定提交 | 可复制的目录 |
| --- | --- | --- |
| Godot | [hybridindie/godot-mcp](https://github.com/hybridindie/godot-mcp/tree/d00a069bbea7bd18e86d7cfa228ff356cec21696/skills) | 优先 `godot-playtest-and-debug`，首次接入用 `godot-getting-started`，需要引擎专项规则时选 `godot-expert` |
| UE | [EpicGames/unreal-engine-skills-for-claude-code-plugin](https://github.com/EpicGames/unreal-engine-skills-for-claude-code-plugin/tree/0e27bde2b55c5d3f6948532f4296aaa3654d8f4b/skills) | 仅 `unreal-mcp`，包括 references |

从表中的仓库取固定提交到临时目录，用 `git rev-parse HEAD` 核对完整哈希。逐项检查 `skills/<name>/`，完整复制获准的目录并附上仓库根 LICENSE 和记录仓库地址、提交的 UPSTREAM.md。不要复制上游仓库自己的隐藏 Agent 目录或 hooks。

Godot 需要匹配的编辑器插件和 MCP 服务。UE 需要运行编辑器并启用 ModelContextProtocol、AllToolsets 和服务。先发现工具并只读查询当前场景或关卡，再验证输入和截图。缺失依赖时明确记录，单独取得安装授权。交付前检查新文件能被 Git 跟踪，并从项目路径读取，避免仅靠个人全局安装通过测试。
