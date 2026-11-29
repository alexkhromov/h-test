#!/usr/bin/env bash
# Запуск Claude Code для текущего проекта (см. scripts/claude.ps1).
# Данные Claude — в .claude основной папки (шаблона); контекст разделяется по папкам проектов.
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
common="$(git -C "$root" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)"
main="${common:+$(dirname "$common")}"; main="${main:-$root}"
branch="$(git -C "$root" branch --show-current 2>/dev/null)"
echo "Проект (ветка): ${branch:-?}"
echo "Папка:          $root"
echo "Данные Claude:  $main/.claude"
if [ "$root" = "$main" ] && [ -n "$branch" ] && [ "$branch" != "main" ]; then
  echo "ВНИМАНИЕ: в папке шаблона открыта ветка '$branch' — контекст смешается. Используйте scripts/new-project.ps1" >&2
fi
cd "$root" && CLAUDE_CONFIG_DIR="$main/.claude" exec claude "$@"
