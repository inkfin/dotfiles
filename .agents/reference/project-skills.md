# project-skills 调研与设计记录

2026-12-12 · 初版入口见 Git 提交 `9810e0d`。维护时先看 [选择规则](../../dot_agents/skills/exact_project-skills/SKILL.md)、[模板索引](../../dot_local/share/project-skills/INDEX.md) 和 [团队安装指南](../../dot_local/share/project-skills/game-dev/upstream.md)。

## 决策

- [Codex](https://developers.openai.com/codex/skills/) 和 [Claude Code](https://code.claude.com/docs/en/skills) 各有发现路径。旧的 `~/.agents/workflows/` 依赖全局指令，已撤下。模板独立部署到 `~/.local/share/project-skills/`，跟随 dotfiles 版本管理。学习笔记库不承担安装依赖。
- 全局 `project-skills` 识别项目、询问一次、复制并适配。新增类别时更新索引和最少量触发词。只在缺少对应项目能力时询问。全局发现靠语义匹配，不能保证每次自动触发。可显式调用。
- Blender 是例外。个人临时任务也能使用 [完整快照](../../dot_agents/skills/exact_blender-image-to-3d/UPSTREAM.md)。团队建模时仍推荐把完整 Skill 和自有建模流程复制进项目并纳入项目版本控制。全局和本地同名可能同时出现，执行前核对脚本实际路径，优先项目副本。团队成员无需安装本人的 dotfiles。
- 项目副本独立演进。不要让 chezmoi 覆盖下游项目。复制前检查目标是否已存在、父目录链接是否越界，复制后用 Git 检查忽略项及相对链接。部署 Skill 与安装引擎、插件、调用付费服务分开授权。

## 选型依据

| 候选 | 取舍与复查条件 |
| --- | --- |
| [Astra 制作案例](https://developers.openai.com/blog/how-to-build-games-with-astra) 与 [6.3 发布说明](https://openai.com/index/introducing-gpt-6-3-astra/) | 采用固定场景、真实操作回放、状态与画面对照。批量模拟找难度异常，真人评价乐趣。没有把展示案例当成本机实测。 |
| [Blender Game Skills](https://github.com/majidmanzarpour/blender-game-skills) | 复用渲染、轮廓对比、质量检查、烘焙和导出脚本。Tripo 提供初始模型，自有流程判断局部修复或重新生成。尚未验证任意 Tripo 文件可直接匹配上游集合名称。 |
| [HybridIndie](https://github.com/hybridindie/godot-mcp) 与 [Coding-Solo](https://github.com/Coding-Solo/godot-mcp) | 优先前者的输入、回放和调试。若编辑器兼容性或连接稳定性不足，再验证后者。避免同时加载两个重叠服务。 |
| [Epic](https://github.com/EpicGames/unreal-engine-skills-for-claude-code-plugin) 与 [UE 实验](https://github.com/rioX432/ue-mcp-playground) | 按需取官方 unreal-mcp，借鉴编译、确认测试命中、PIE 截图、复测的顺序。Claude hooks 不随模板安装。 |
| [Quod Soler](https://github.com/quodsoler/unreal-engine-skills) 与 [GDScript Patterns](https://skills.sh/wshobson/agents/godot-gdscript-patterns) | 等实际动画系统或架构问题反复出现后再补充对应模块。 |
| [Game Studios](https://github.com/Donchitos/Claude-Code-Game-Studios) 与 [GDQuest](https://github.com/gdquest-demos/godot-4-3d-third-person-controller) | 参考前者的原型范围控制及后者的角色测试工程。暂不引入整套角色编排。GDQuest 美术有非商业限制，不能按代码许可直接复用。 |

## 维护与验证

1. 三个精选来源的提交和目录见团队安装指南。更新时读新许可、对比脚本和说明，核对外部依赖。Blender 从固定提交的 skills/blender-image-to-3d 整目录刷新并保留根 LICENSE，重新应用精简描述和团队安装提示，更新 UPSTREAM.md 与指南。检查 exact 目录的删除预览。
2. 验证三个场景。单次参考图建模可直接用全局版本。新团队项目确认后复制两个包，拒绝则不写入。已定制项目重复安装不得覆盖。检查全局 Claude 链接、临时项目副本和第二次 chezmoi 预览。
3. 本次已核对三个上游的源码目录及 MIT 许可。临时 Git 项目验证了 Blender 包复制、拒绝覆盖与相对链接。macOS Blender 5.3.1 用 LOW 集合的默认立方体运行项目副本 validate.py，预算 12 面返回 0，11 面返回 1。报告应含 Cube 和实际面数，空集合无法说明通过。
4. 后续优先在真实项目验证角色动作、导出回读、引擎输入和截图。记录引擎版本、实际命令、失败复现和修正依据。尚未验证自动询问命中率、完整烘焙链路、Windows 链接或多人检出。

## 跨平台补充（2026-12-12）

项目双客户端默认改用两份普通目录，取代早期的相对链接示例。安装器见 [project-skill-copy](../../dot_local/scripts/executable_project-skill-copy)，维护时同步检查 Windows 的 .chezmoiignore 白名单与 bat 包装。适配项目后比较两个目录，避免内容漂移。项目端无需创建链接。全局 Claude 仍沿用本仓链接方案，原生 Windows 没有链接权限时可从已部署的 .agents 源通过 Python 安装项目副本。WSL 使用独立的 home，避免混用 Windows 和 Linux 路径。

运行 `python3 -B -m unittest discover -s tests/project_skills`。macOS 已测含中文和空格的目录、双端独立副本、冲突保护、父目录链接和模拟的 Windows 重解析点。原生 Windows、Linux、WSL 仍需实机复测。升级上游时除描述外还需保留 Blender 路径与命令引用适配。
