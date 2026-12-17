#!/usr/bin/env bash
# ZHR Motion-Stock-Manager: Weekly Cron Runner with macOS Notification
set -e

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PYTHON="/Library/Frameworks/Python.framework/Versions/3.14/bin/python3"
REPORT_JSON="$DIR/reports/last_check.json"
REPORT_LOG="$DIR/reports/last_weekly_report.log"

export PATH="/Library/Frameworks/Python.framework/Versions/3.14/bin:/Users/zhr/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
export NODE_PATH="/Users/zhr/.local/lib/node_modules"

echo "=== تشغيل الفحص الأسبوعي التلقائي: $(date) ===" > "$REPORT_LOG"
"$PYTHON" "$DIR/scripts/check_updates.py" >> "$REPORT_LOG" 2>&1 || true

# تشغيل النسخ الاحتياطي التلقائي الأسبوعي لجميع بلاجنات ZHR إلى Google Drive
echo "=== تشغيل النسخ الاحتياطي الأسبوعي إلى Google Drive: $(date) ===" >> "$REPORT_LOG"
for sync_script in "$HOME/.gemini/config/plugins"/zhr-*/scripts/sync_to_gdrive.sh; do
    if [ -x "$sync_script" ]; then
        echo "▶ مزامنة: $(basename "$(dirname "$(dirname "$sync_script")")")" >> "$REPORT_LOG"
        "$sync_script" >> "$REPORT_LOG" 2>&1 || true
    fi
done

# تشغيل النسخ الاحتياطي الأسبوعي إلى GitHub للبلاجنات المرتبطة
echo "=== تشغيل النسخ الاحتياطي الأسبوعي إلى GitHub: $(date) ===" >> "$REPORT_LOG"
for gh_backup in "$HOME/.gemini/config/plugins"/*/scripts/backup_to_github.sh; do
    if [ -x "$gh_backup" ]; then
        echo "▶ GitHub Backup: $(basename "$(dirname "$(dirname "$gh_backup")")")" >> "$REPORT_LOG"
        "$gh_backup" >> "$REPORT_LOG" 2>&1 || true
    fi
done

# تشغيل التنظيف الأسبوعي التلقائي لتفريغ المساحة (مع الحفاظ الكامل على مجلد التنزيلات)
echo "=== تشغيل التنظيف الأسبوعي وتفريغ المساحة: $(date) ===" >> "$REPORT_LOG"
"$DIR/scripts/cleanup_system.sh" >> "$REPORT_LOG" 2>&1 || true

# Check if updates were detected in json
if [ -f "$REPORT_JSON" ]; then
    UPDATES_COUNT=$("$PYTHON" -c "import json; d=json.load(open('$REPORT_JSON')); print(d.get('updates_count', 0))" 2>/dev/null || echo "0")
    if [ "$UPDATES_COUNT" -gt 0 ]; then
        osascript -e "display notification \"يتوفر تحديث لـ $UPDATES_COUNT من أدوات ومكتبات الموشن جرافيك.\" with title \"🎬 ZHR Motion-Stock-Manager\" subtitle \"تحديثات جديدة متوفرة\" sound name \"Hero\"" 2>/dev/null || true
    fi
fi
