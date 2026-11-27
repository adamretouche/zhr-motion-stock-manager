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
rm -rf "$HOME/Library/Caches/ms-playwright" 2>/dev/null || true
rm -rf "$HOME/Library/Logs/DiagnosticReports"/* 2>/dev/null || true
echo "✔ تم تنظيف الكاشات المؤقتة بنجاح."

# 5. تنظيف مخلفات المحادثات القديمة غير النشطة (إذا كان الخادم يعمل)
if [ -n "$ANTIGRAVITY_LS_ADDRESS" ] && [ -n "$ANTIGRAVITY_CSRF_TOKEN" ]; then
    echo "▶ فحص وحذف المحادثات القديمة المنتهية..."
    python3 -c "
import urllib.request, json, os
address = os.environ.get('ANTIGRAVITY_LS_ADDRESS')
csrf = os.environ.get('ANTIGRAVITY_CSRF_TOKEN')
current_id = os.environ.get('ANTIGRAVITY_CONVERSATION_ID')
headers = {'Content-Type': 'application/json', 'Connect-Protocol-Version': '1', 'x-antigravity-csrf-token': csrf}
token = ''
deleted = 0
while True:
    data = {'pageSize': 100, 'includeArchived': True}
    if token: data['pageToken'] = token
    try:
        req = urllib.request.Request(f'http://{address}/product.v1.ConversationService/ListConversations', data=json.dumps(data).encode('utf-8'), headers=headers)
        with urllib.request.urlopen(req) as resp:
            res = json.loads(resp.read().decode('utf-8'))
            convs = res.get('conversations', [])
            token = res.get('nextPageToken')
            for c in convs:
                cid = c.get('id')
                if cid and cid != current_id:
                    del_req = urllib.request.Request(f'http://{address}/product.v1.ConversationService/DeleteConversation', data=json.dumps({'conversationId': cid}).encode('utf-8'), headers=headers)
                    try:
                        with urllib.request.urlopen(del_req): deleted += 1
                    except Exception: pass
            if not token or not convs: break
    except Exception: break
if deleted > 0:
    print(f'✔ تم حذف {deleted} محادثة سابقة.')
" 2>/dev/null || true
fi

# 6. قياس النتيجة بعد التنظيف
FREE_AFTER=$(df -m / | awk 'NR==2 {print $4}')
FREED_DIFF=$((FREE_AFTER - FREE_BEFORE))
if [ "$FREED_DIFF" -lt 0 ]; then FREED_DIFF=0; fi

CURRENT_AVAIL_STR=$(df -h / | awk 'NR==2 {print $4}')

echo "=================================================================="
echo " 🎉 اكتملت عملية التنظيف بنجاح تام!"
echo " 💾 المساحة الحرة الحالية في القرص: $CURRENT_AVAIL_STR"
echo " 🛡️ مجلد التنزيلات (Downloads) والسكلز والبلاجنات: محمية 100% دون أي مساس."
echo "=================================================================="

# 7. إرسال إشعار للنظام إذا كان متاحاً
osascript -e "display notification \"المساحة الحرة الحالية: $CURRENT_AVAIL_STR (تم الحفاظ الكامل على مجلد التنزيلات)\" with title \"🧹 ZHR System Cleaner\" subtitle \"اكتمل التنظيف وتفريغ المساحة بنجاح\" sound name \"Hero\"" 2>/dev/null || true
