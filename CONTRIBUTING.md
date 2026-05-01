# Contributing

本仓库是 agent skills 仓库模板，提交内容请保持 `skills/` 为唯一事实来源，并确保模板使用者可以直接运行校验与测试。

## 新增 Skill 流程

1. 在 `skills/` 下创建 kebab-case 目录
2. 添加 `SKILL.md`
3. 在 frontmatter 中至少声明：

```yaml
---
name: your-skill-name
description: 一句话描述 skill 解决的问题
---
```

4. 将长文档放入 `references/`
5. 将可执行辅助内容放入 `scripts/`
6. 将静态模板和资源放入 `assets/`
7. 在 `SKILL.md` 中用明确触发条件引用子文件，而不是只写“见 references”

## 命名规范

- 目录名使用 kebab-case
- `SKILL.md` 的 `name` 必须与目录名一致
- 优先使用动作导向命名，例如 `creating-agent-skills`

## Progressive Disclosure 规则

- `SKILL.md` 只保留入口说明、适用场景、核心流程和一个高价值示例
- 详细说明拆到 `references/`
- 只有在需要时才引导 agent 读取额外材料，并说明读取顺序

## 校验与测试

在提交任何改动前，至少运行：

Windows PowerShell：

```powershell
./scripts/validate-skills.ps1
./tests/validate-skills.ps1
```

macOS/Linux Bash：

```bash
bash scripts/validate-skills.sh
bash tests/validate-skills.sh
```

校验脚本会检查：

- 每个 skill 目录是否存在 `SKILL.md`
- frontmatter 是否包含 `name` 与 `description`
- `name` 是否与目录名一致
- `SKILL.md` 中引用的 `references/`、`scripts/`、`assets/` 文件是否存在

## 版本策略

- `MAJOR`：不兼容结构调整
- `MINOR`：新增 skill 或增强行为
- `PATCH`：文案修正、示例修正、非破坏性改动

对外发布前，请同步更新：

- `.claude-plugin/plugin.json` 中的 `version`
- `CHANGELOG.md`
