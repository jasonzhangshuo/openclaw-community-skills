#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SKILL_SRC="$SCRIPT_DIR/openclaw-safety-guard"

if [ ! -d "$SKILL_SRC" ]; then
  echo "未找到 openclaw-safety-guard 目录：$SKILL_SRC"
  exit 1
fi

choose_item() {
  local label="$1"
  shift
  local items=("$@")

  if [ "${#items[@]}" -eq 0 ]; then
    echo "没有可选项：$label"
    exit 1
  fi

  if [ "${#items[@]}" -eq 1 ]; then
    printf '%s\n' "${items[0]}"
    return 0
  fi

  echo "$label"
  local i=1
  for item in "${items[@]}"; do
    echo "  [$i] $item"
    i=$((i + 1))
  done

  local choice
  while true; do
    echo -n "输入编号后回车："
    read -r choice
    choice="${choice:-1}"
    if [[ "$choice" =~ ^[0-9]+$ ]] && [ "$choice" -ge 1 ] && [ "$choice" -le "${#items[@]}" ]; then
      printf '%s\n' "${items[$((choice - 1))]}"
      return 0
    fi
    echo "编号无效，请重新输入。"
  done
}

pick_project_root() {
  local preset="${1:-}"
  if [ -n "$preset" ]; then
    printf '%s\n' "$preset"
    return 0
  fi

  local candidates
  candidates="$(python3 - <<'PY'
from pathlib import Path
home = Path.home()
roots = []
for config in home.rglob(".openclaw/config"):
    roots.append(str(config.parent.parent))
for root in sorted(set(roots)):
    print(root)
PY
)"

  if [ -z "$candidates" ]; then
    echo "没有自动找到 OpenClaw 项目。"
    echo "请把你的 OpenClaw 项目目录拖进这个窗口后回车："
    read -r manual_path
    printf '%s\n' "${manual_path/#\~/$HOME}"
    return 0
  fi

  mapfile -t items <<<"$candidates"
  choose_item "找到多个 OpenClaw 项目，请选择：" "${items[@]}"
}

pick_workspace_dir() {
  local project_root="$1"
  local preset="${2:-}"
  local workspace_root="$project_root/.openclaw"

  if [ -n "$preset" ]; then
    if [ -d "$workspace_root/$preset" ]; then
      printf '%s\n' "$workspace_root/$preset"
      return 0
    fi
    if [ -d "$workspace_root/workspace-$preset" ]; then
      printf '%s\n' "$workspace_root/workspace-$preset"
      return 0
    fi
  fi

  mapfile -t items < <(python3 - "$workspace_root" <<'PY'
from pathlib import Path
import sys
root = Path(sys.argv[1])
for path in sorted(root.glob("workspace-*")):
    if (path / "skills").is_dir():
        print(path)
PY
)

  if [ "${#items[@]}" -eq 0 ]; then
    echo "这个项目下没有找到 workspace-*/skills 目录。"
    exit 1
  fi

  if [ "${#items[@]}" -eq 1 ]; then
    printf '%s\n' "${items[0]}"
    return 0
  fi

  local labels=()
  local item
  for item in "${items[@]}"; do
    labels+=("$(basename "$item") | $item")
  done

  local selected_label
  selected_label="$(choose_item "找到多个 lobster workspace，请选择要安装到哪一个：" "${labels[@]}")"
  printf '%s\n' "${selected_label##* | }"
}

PROJECT_ROOT="$(pick_project_root "${1:-}")"
PROJECT_ROOT="${PROJECT_ROOT/#\~/$HOME}"

if [ ! -d "$PROJECT_ROOT/.openclaw" ]; then
  echo "这不是一个有效的 OpenClaw 项目：$PROJECT_ROOT"
  exit 1
fi

WORKSPACE_DIR="$(pick_workspace_dir "$PROJECT_ROOT" "${2:-}")"
TARGET_DIR="$WORKSPACE_DIR/skills/openclaw-safety-guard"

mkdir -p "$WORKSPACE_DIR/skills"

echo ""
echo "正在安装到：$TARGET_DIR"

rsync -a --delete \
  --exclude='frontend/node_modules/' \
  --exclude='frontend/dist/' \
  --exclude='data/' \
  --exclude='config.json' \
  --exclude='__pycache__/' \
  "$SKILL_SRC/" "$TARGET_DIR/"

echo ""
echo "安装完成。"
echo ""
echo "下一步："
echo "1. 确认这台机器的 OpenClaw 环境已配置 FEISHU_APP_ID / FEISHU_APP_SECRET。"
echo "2. 在这只龙虾的聊天窗口里说："
echo "   帮我读取 skills/openclaw-safety-guard，并完成初始化。"
echo "3. 如果龙虾不会自动执行 setup，也可以手动在终端运行："
echo "   python3 \"$TARGET_DIR/scripts/setup.py\" --receive_id <你的 Feishu open_id>"
echo ""
echo "已为你打开安装目录。"
open "$TARGET_DIR"
