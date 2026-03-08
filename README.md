# OpenClaw Community Skills

这个仓库专门存放对外可发布、可同步到 GitHub / Clawhub 的 OpenClaw skills。

## 目录约定

- `openclaw-safety-guard/`：`OpenClaw 安全卫士`，系统健康巡检与 dashboard skill（内部源名仍为 `openclaw-watchdog`）

后续新的可共享 skill 也直接放在仓库根目录下，与 `openclaw-watchdog/` 平级。

## 发布原则

- 内部开发继续在 `openclaw-work/` 进行
- 对外发布前，再同步到这个独立仓库
- 只把适合公开分享的 skill 放进这里
- 不要把 workspace 记忆、运行日志、内部配置一起带进来

## 同步方式

默认从相邻目录的 `../openclaw-work/.openclaw/workspace-*/skills/` 直连同步：

```bash
bash scripts/sync-skill.sh openclaw-watchdog
```

脚本会自动在 `workspace-*/skills/` 下查找同名 skill；若有多个候选，也可以手动指定精确源目录：

```bash
SOURCE_SKILL="/path/to/openclaw-work/.openclaw/workspace-techops/skills/openclaw-watchdog" TARGET_SLUG="openclaw-safety-guard" bash scripts/sync-skill.sh openclaw-watchdog
```

## 后续建议

- 在这个仓库里单独 commit / push
- 再从这里做 Clawhub 发布
- 后续如需多 skill 发布，可继续沿用相同结构
- `openclaw-work/community-skills/` 已降级为历史中间层，不再作为正式发布源
