#!/bin/bash

set -euo pipefail
shopt -s nullglob

if [ $# -lt 1 ]; then
  echo "用法: bash scripts/sync-skill.sh <skill-name>"
  echo "示例: bash scripts/sync-skill.sh openclaw-watchdog"
  exit 1
fi

SKILL_NAME="$1"
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORKSPACE_ROOT="${WORKSPACE_ROOT:-$REPO_ROOT/../openclaw-work/.openclaw}"
SOURCE_SKILL="${SOURCE_SKILL:-}"
TARGET_SLUG="${TARGET_SLUG:-}"

if [ -z "$TARGET_SLUG" ] && [ "$SKILL_NAME" = "openclaw-watchdog" ]; then
  TARGET_SLUG="openclaw-safety-guard"
fi

if [ -z "$TARGET_SLUG" ]; then
  TARGET_SLUG="$SKILL_NAME"
fi

TARGET_SKILL="$REPO_ROOT/$TARGET_SLUG"

if [ -z "$SOURCE_SKILL" ]; then
  MATCHES=( "$WORKSPACE_ROOT"/workspace-*/skills/"$SKILL_NAME" )
  if [ ${#MATCHES[@]} -eq 0 ]; then
    echo "ERROR: 在 $WORKSPACE_ROOT 下找不到 $SKILL_NAME"
    exit 1
  fi
  if [ ${#MATCHES[@]} -gt 1 ]; then
    echo "ERROR: 找到多个候选源，请显式传 SOURCE_SKILL"
    printf '  %s\n' "${MATCHES[@]}"
    exit 1
  fi
  SOURCE_SKILL="${MATCHES[0]}"
fi

if [ ! -d "$SOURCE_SKILL" ]; then
  echo "ERROR: 源 skill 不存在: $SOURCE_SKILL"
  exit 1
fi

mkdir -p "$TARGET_SKILL/scripts" "$TARGET_SKILL/frontend"

echo "Syncing $SKILL_NAME from workspace source:"
echo "  $SOURCE_SKILL"
echo "to standalone repo:"
echo "  $TARGET_SKILL"

echo ""
echo "Syncing scripts..."
rsync -a --delete \
  --exclude='__pycache__/' \
  "$SOURCE_SKILL/scripts/" "$TARGET_SKILL/scripts/"

echo "Syncing frontend source..."
rsync -a --delete \
  --exclude='node_modules/' \
  --exclude='dist/' \
  "$SOURCE_SKILL/frontend/" "$TARGET_SKILL/frontend/"

echo ""
echo "Not synced (intentional):"
echo "  README.md"
echo "  SKILL.md"
echo "  config.example.json"
echo "  .gitignore"
echo ""
echo "Done."
