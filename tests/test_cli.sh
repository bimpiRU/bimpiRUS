#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
SCRIPT="$ROOT/bimpiRUS"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
export BIMPIRUS_REPORT_DIR="$TMP/reports"

pass=0
ok() { pass=$((pass + 1)); printf 'ok %s - %s\n' "$pass" "$1"; }
fails() {
    if "$@" >"$TMP/out" 2>&1; then
        printf 'Команда должна была завершиться ошибкой: %s\n' "$*" >&2
        exit 1
    fi
}

"$SCRIPT" --help | grep -q -- '--dry-run'
ok "справка доступна без зависимостей"

fails "$SCRIPT"
ok "пустой запуск завершается ошибкой"

fails "$SCRIPT" --unknown
ok "неизвестный аргумент отклоняется"

fails "$SCRIPT" -sQ https://example.com --dry-run
ok "URL вместо домена отклоняется"

fails "$SCRIPT" -sQ 'bad..example' --dry-run
ok "некорректный домен отклоняется"

"$SCRIPT" -sQ Example.COM --dry-run >"$TMP/quiet"
grep -q 'example.com' "$TMP/quiet"
grep -q 'wafw00f' "$TMP/quiet"
ok "тихий dry-run показывает корректный план"

fails "$SCRIPT" -sW example.com
ok "активный запуск без --yes остановлен до сети"

"$SCRIPT" -sW example.com --dry-run >"$TMP/active"
grep -q 'nmap' "$TMP/active"
grep -q 'nuclei' "$TMP/active"
ok "активный dry-run доступен без сети"

[[ ! -e "$TMP/reports" ]]
ok "dry-run не создаёт отчёты"

printf '1..%s\n' "$pass"
