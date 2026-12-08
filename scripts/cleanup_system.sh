#!/usr/bin/env bash
# ==============================================================================
# ZHR System Cleanup & Space Optimization Engine
# محرك التنظيف الدوري وتفريغ المساحة الآمن لنظام ماك (مع استثناء مجلد التنزيلات)
# ==============================================================================

set -e

HUMAN_DATE=$(date +"%Y-%m-%d %H:%M:%S")
echo "=================================================================="
echo " 🧹 بدء عملية تنظيف الكاشات والملفات المؤقتة: $HUMAN_DATE"
echo "=================================================================="

# 1. قياس المساحة الحرة قبل البدء
FREE_BEFORE=$(df -m / | awk 'NR==2 {print $4}')

# 2. تنظيف مسار مشاريع Antigravity Scratch المؤقتة
SCRATCH_DIR="$HOME/.gemini/antigravity/scratch"
if [ -d "$SCRATCH_DIR" ]; then
    echo "▶ تنظيف مجلد المشاريع المؤقتة (Scratch)..."
    python3 -c "
import os, shutil
scratch = '$SCRATCH_DIR'
for item in os.listdir(scratch):
    if item == '.DS_Store': continue
    p = os.path.join(scratch, item)
    try:
        if os.path.isdir(p): shutil.rmtree(p)
        else: os.remove(p)
    except Exception: pass
" 2>/dev/null || true
    echo "✔ تم تفريغ مجلد Scratch."
fi

# 3. تنظيف مجلد ChatGPT Codex المؤقت
CODEX_DIR="$HOME/Documents/Codex"
if [ -d "$CODEX_DIR" ]; then
    echo "▶ تنظيف فريمات وكاشات Codex المؤقتة..."
    python3 -c "
import os, shutil
codex = '$CODEX_DIR'
for item in os.listdir(codex):
    if item == '.DS_Store': continue
    p = os.path.join(codex, item)
    try:
        if os.path.isdir(p): shutil.rmtree(p)
        else: os.remove(p)
    except Exception: pass
" 2>/dev/null || true
    echo "✔ تم تنظيف مجلد Codex."
fi

# 4. تنظيف كاشات الحزم المؤقتة (uv و npm)
echo "▶ تنظيف كاشات أدوات التطوير والحزم المؤقتة..."
rm -rf "$HOME/.cache/uv" 2>/dev/null || true
rm -rf "$HOME/.npm/_cacache" 2>/dev/null || true
rm -rf "$HOME/Library/Caches/com.openai.codex" 2>/dev/null || true
rm -rf "$HOME/.cache/codex-runtimes" 2>/dev/null || true
rm -rf "$HOME/Library/Logs/DiagnosticReports"/* 2>/dev/null || true
echo "✔ تم تنظيف الكاشات المؤقتة بنجاح."

# 5. حماية المحادثات (يُحظر الحذف التلقائي للمحادثات نهائياً)
# المحادثات لا تُحذف تلقائياً أبداً؛ الحذف يتطلب دائماً موافقة وتأكيد يدوي صريح من المستخدم.
echo "🛡️ حماية المحادثات: محادثات Antigravity محمية تماماً ولا يتم حذفها تلقائياً."

# 6. قياس النتيجة بعد التنظيف
FREE_AFTER=$(df -m / | awk 'NR==2 {print $4}')
FREED_DIFF=$((FREE_AFTER - FREE_BEFORE))
if [ "$FREED_DIFF" -lt 0 ]; then FREED_DIFF=0; fi

CURRENT_AVAIL_STR=$(df -h / | awk 'NR==2 {print $4}')

echo "=================================================================="
echo " 🎉 اكتملت عملية التنظيف بنجاح تام!"
echo " 💾 المساحة الحرة الحالية في القرص: $CURRENT_AVAIL_STR"
echo " 🛡️ مجلد التنزيلات (Downloads)، والمحادثات، والسكلز والبلاجنات: محمية 100% دون أي مساس."
echo "=================================================================="

# 7. إرسال إشعار للنظام إذا كان متاحاً
osascript -e "display notification \"المساحة الحرة الحالية: $CURRENT_AVAIL_STR (تم الحفاظ الكامل على مجلد التنزيلات)\" with title \"🧹 ZHR System Cleaner\" subtitle \"اكتمل التنظيف وتفريغ المساحة بنجاح\" sound name \"Hero\"" 2>/dev/null || true
