#!/bin/bash
# Скрипт бекапу логів — домашнє завдання module 6 (варіант A)
# Використання: ./backup.sh /path/to/logs /path/to/backup

set -euo pipefail

LOCK_FILE="/tmp/backup.lock"

# --- 1. Перевірка аргументів ---
if [ "$#" -ne 2 ]; then
    echo "Usage: ./backup.sh <log_dir><backup_dir>"
    exit 1
fi

LOG_DIR="$1"
BACKUP_DIR="$2"

# Обидва аргументи мають бути існуючими каталогами
if [ ! -d "$LOG_DIR" ] || [ ! -d "$BACKUP_DIR" ]; then
    echo "Usage: ./backup.sh <log_dir><backup_dir>"
    exit 1
fi

# --- 2. Захист від паралельного запуску ---
if [ -f "$LOCK_FILE" ]; then
    echo "Backup already running"
    exit 1
fi

# Створюємо lock-файл і гарантуємо його видалення при завершенні
touch "$LOCK_FILE"
trap 'rm -f "$LOCK_FILE"' EXIT

# --- 3. Створення архіву логів ---
TIMESTAMP="$(date +"%Y-%m-%d_%H-%M")"
ARCHIVE_NAME="logs_backup_${TIMESTAMP}.tar.gz"
ARCHIVE_PATH="${BACKUP_DIR}/${ARCHIVE_NAME}"

# Архівуємо всі файли з каталогу логів
if ! tar -czf "$ARCHIVE_PATH" -C "$LOG_DIR" .; then
    echo "Backup failed"
    exit 2
fi

# --- 4. Перевірка результату ---
if [ ! -f "$ARCHIVE_PATH" ]; then
    echo "Backup failed"
    exit 2
fi

# Повний абсолютний шлях до архіву
FULL_PATH="$(cd "$(dirname "$ARCHIVE_PATH")" && pwd)/$(basename "$ARCHIVE_PATH")"
echo "Backup created: ${FULL_PATH}"
