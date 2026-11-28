#!/usr/bin/env bash
# Загружает секреты из config/.env в переменные окружения текущей оболочки.
# Использование (именно через source!):
#   source scripts/load-env.sh [path/to/.env]
_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
_env_file="${1:-$_root/config/.env}"
if [ ! -f "$_env_file" ]; then
  echo "Файл $_env_file не найден. Скопируйте config/.env.example в config/.env" >&2
  return 1 2>/dev/null || exit 1
fi
set -a
# shellcheck disable=SC1090
source <(sed -e 's/\r$//' "$_env_file")
set +a
echo "Загружены переменные из $_env_file"
unset _root _env_file
