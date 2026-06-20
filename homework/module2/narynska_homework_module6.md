# ПІБ: Наринська Неллі Вікторівна
# Домашнє завдання №6. Bash-скрипт (варіант A — бекап логів)

> Скрипт перевірено у Git Bash на Windows. Нижче — код та короткий опис роботи.

---

## Код скрипта `backup.sh`

```bash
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
```

---

## Короткий опис

Скрипт `backup.sh` створює резервну копію логів у форматі `.tar.gz`.

1. **Перевірка аргументів** — скрипт очікує рівно 2 аргументи (каталог логів і каталог бекапів). Якщо аргументів не 2 або каталоги не існують — виводиться `Usage: ./backup.sh <log_dir><backup_dir>` і завершення з кодом `1`.

2. **Захист від паралельного запуску** — через lock-файл `/tmp/backup.lock`. Якщо він уже є — виводиться `Backup already running` і скрипт завершується. Lock автоматично видаляється при завершенні (`trap`).

3. **Архівація** — у каталог бекапів створюється файл `logs_backup_YYYY-MM-DD_HH-MM.tar.gz` з усіх файлів із каталогу логів (команда `tar`).

4. **Перевірка результату** — при помилці архівації: `Backup failed`, код `2`. При успіху: `Backup created: /full/path/to/archive`.

---

## Результати тестування

### Тест 1. Без аргументів

```bash
./backup.sh
```

```text
Usage: ./backup.sh <log_dir><backup_dir>
(exit code: 1)
```

### Тест 2. Неіснуючий каталог

```bash
./backup.sh /tmp/nonexistent_logs /tmp/backup_test
```

```text
Usage: ./backup.sh <log_dir><backup_dir>
(exit code: 1)
```

### Тест 3. Успішний бекап

```bash
mkdir -p /tmp/test_logs_hw6 /tmp/test_backup_hw6
echo "log entry 1" > /tmp/test_logs_hw6/app.log
echo "log entry 2" > /tmp/test_logs_hw6/error.log
./backup.sh /tmp/test_logs_hw6 /tmp/test_backup_hw6
```

```text
Backup created: /tmp/test_backup_hw6/logs_backup_2026-06-20_11-58.tar.gz
(exit code: 0)
```

### Тест 4. Паралельний запуск (lock-файл)

```bash
touch /tmp/backup.lock
./backup.sh /tmp/test_logs_hw6 /tmp/test_backup_hw6
```

```text
Backup already running
(exit code: 1)
```

### Тест 5. Помилка архівації (недоступний каталог для запису на Linux)

```bash
chmod 000 /tmp/test_backup_hw6
./backup.sh /tmp/test_logs_hw6 /tmp/test_backup_hw6
```

```text
Backup failed
(exit code: 2)
```

**Коментар:** На Linux при відсутності прав на запис у каталог бекапів `tar` завершується з помилкою, і скрипт виводить `Backup failed` з кодом `2`.
