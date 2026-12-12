# 游戏制作工作流

| 目标 | 按需读取 |
| --- | --- |
| 制作可玩原型、自动试玩、调整手感和难度、回归测试 | [game-playtest](game-playtest/SKILL.md) |
| 建模、精修、减面、蒙皮、导出与引擎验收 | [game-asset-iteration](game-asset-iteration/SKILL.md) |

两条流程交接时传递模型路径、导入设置、测试场景和复现输入。只有证据指向资产问题时才切换到建模流程。

## 项目适配

- 试玩模板记录项目实际的启动命令、输入方式、测试场景、状态读取和截图路径。
- 建模模板记录源资产与导出目录、目标引擎、比例、骨骼约定、性能预算和验收场景。
- 模板由 chezmoi 的 `dot_local/share/project-skills/game-dev/` 维护。通过全局 `project-skills` 按需复制，项目副本独立维护。

## 参考实现

- [OpenAI 的 Astra 游戏开发案例](https://developers.openai.com/blog/how-to-build-games-with-astra) 展示固定场景和完整操作路径的分工。[GPT-6.3 Astra 发布说明](https://openai.com/index/introducing-gpt-6-3-astra/) 描述用批量模拟定位难度突增。
- [HybridIndie](https://github.com/hybridindie/godot-mcp) 提供 Godot 输入、回放和截图。[Epic 官方方案](https://github.com/EpicGames/unreal-engine-skills-for-claude-code-plugin) 和 [UE 实验记录](https://github.com/rioX432/ue-mcp-playground) 展示编辑器操作与运行验证。
- [Blender Game Skills](https://github.com/majidmanzarpour/blender-game-skills) 提供分阶段检查、烘焙和重新导入脚本。

这些是可选参考。复制流程不会安装工具或启动服务。

[团队安装与上游版本](upstream.md) 记录 Blender、Godot 和 UE 的具体选择。
