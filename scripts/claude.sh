#!/usr/bin/env bash
# Запуск Claude Code с хранением всех данных в <проект>/.claude
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root" && CLAUDE_CONFIG_DIR="$root/.claude" exec claude "$@"
