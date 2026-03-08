# OpenClaw Community Skills

这个仓库专门存放对外可发布、可同步到 GitHub / Clawhub 的 OpenClaw skills。

## 目录约定

- `openclaw-safety-guard/`：`OpenClaw 安全卫士`，系统健康巡检与 dashboard skill（内部源名仍为 `openclaw-watchdog`）

后续新的可共享 skill 也直接放在仓库根目录下，与 `openclaw-safety-guard/` 平级。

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

## 给同事安装

如果同事已经有自己的 OpenClaw 项目，但不知道 `~/.openclaw` 在哪，可以直接把这个仓库打包给他，然后让他双击：

```bash
install-openclaw-safety-guard.command
```

这个安装器会：

- 自动扫描这台 Mac 上的 OpenClaw 项目
- 自动让用户选择要安装到哪只 lobster 的 workspace
- 自动把 `openclaw-safety-guard/` 拷到正确的 `skills/` 目录
- 自动打开安装结果目录，并提示下一步初始化命令

如果要无交互验证，也可以直接带参数运行：

```bash
bash install-openclaw-safety-guard.command /你的/OpenClaw项目路径 techops
```

## 后续建议

- 在这个仓库里单独 commit / push
- 再从这里做 Clawhub 发布
- 后续如需多 skill 发布，可继续沿用相同结构
- `openclaw-work/community-skills/` 已降级为历史中间层，不再作为正式发布源
