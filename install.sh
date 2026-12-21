#!/usr/bin/env bash
set -euo pipefail

INSTALL_DIR="${INSTALL_DIR:-/usr/local/bin}"
SCRIPT_NAME="bimpiRUS"
SCRIPT_URL="https://raw.githubusercontent.com/bimpiRU/bimpiRUS/main/bimpiRUS"

command -v curl >/dev/null 2>&1 || { echo "Ошибка: нужен curl" >&2; exit 1; }
TMP_FILE=$(mktemp)
trap 'rm -f "$TMP_FILE"' EXIT

echo "Скачиваю bimpiRUS во временный файл..."
curl --proto '=https' --tlsv1.2 -fsSL "$SCRIPT_URL" -o "$TMP_FILE"
[[ -s "$TMP_FILE" ]] || { echo "Ошибка: скачан пустой файл" >&2; exit 1; }

mkdir -p "$INSTALL_DIR" 2>/dev/null || sudo mkdir -p "$INSTALL_DIR"
if [[ -w "$INSTALL_DIR" ]]; then
    install -m 0755 "$TMP_FILE" "$INSTALL_DIR/$SCRIPT_NAME"
else
    command -v sudo >/dev/null 2>&1 || { echo "Ошибка: нет прав на $INSTALL_DIR и sudo недоступен" >&2; exit 1; }
    sudo install -m 0755 "$TMP_FILE" "$INSTALL_DIR/$SCRIPT_NAME"
fi

echo "Готово: $INSTALL_DIR/$SCRIPT_NAME"
echo "Проверка: bimpiRUS --check"
