#!/usr/bin/env python3
"""
ZHR Motion-Stock-Manager: Update Checker
Checks latest releases from NPM, PyPI, and GitHub APIs and compares with local installed versions.
"""

import os
import sys
import json
import urllib.request
import urllib.error
from datetime import datetime

PLUGIN_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REGISTRY_FILE = os.path.join(PLUGIN_DIR, "registry.json")
REPORT_FILE = os.path.join(PLUGIN_DIR, "reports", "last_check.json")
LOG_FILE = os.path.join(PLUGIN_DIR, "reports", "history.log")

# ANSI Colors
BOLD = "\033[1m"
GREEN = "\033[32m"
YELLOW = "\033[33m"
RED = "\033[31m"
CYAN = "\033[36m"
BLUE = "\033[34m"
RESET = "\033[0m"

def fetch_json(url, timeout=5):
    try:
        req = urllib.request.Request(url, headers={"User-Agent": "ZHR-Motion-Stock-Manager/1.0"})
        with urllib.request.urlopen(req, timeout=timeout) as response:
            return json.loads(response.read().decode("utf-8"))
    except Exception as e:
        return None

def get_latest_npm(package_name):
    data = fetch_json(f"https://registry.npmjs.org/{package_name}/latest")
    if data and "version" in data:
        return data["version"]
    return None

def get_latest_pypi(package_name):
    data = fetch_json(f"https://pypi.org/pypi/{package_name}/json")
    if data and "info" in data and "version" in data["info"]:
        return data["info"]["version"]
    return None

def get_latest_github_commit(repo_slug):
    data = fetch_json(f"https://api.github.com/repos/{repo_slug}/commits/main")
    if data and "sha" in data:
        return data["sha"][:7]
    return None


def check_all_tools(verbose=True):
    if not os.path.exists(REGISTRY_FILE):
        print(f"{RED}Error: Registry file not found at {REGISTRY_FILE}{RESET}")
        sys.exit(1)

    with open(REGISTRY_FILE, "r", encoding="utf-8") as f:
        registry = json.load(f)

    tools = registry.get("tools", [])
    report_items = []
    updates_available = []

    if verbose:
        print(f"\n{BOLD}{CYAN}=================================================================={RESET}")
        print(f"{BOLD} 🎬 ZHR Motion-Stock-Manager: فحص التحديثات والمحركات الدورية{RESET}")
        print(f"{BOLD}{CYAN}=================================================================={RESET}")
        print(f"التاريخ والوقت: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n")

    for tool in tools:
        t_id = tool["id"]
        t_name = tool["name"]
        t_type = tool["type"]
        pkg = tool["package"]
        current = tool["installed_version"]
        latest = None
        has_update = False
        note = ""

        if t_type == "npm":
            latest = get_latest_npm(pkg)
            if latest and latest != current:
                has_update = True
        elif t_type == "pypi":
            latest = get_latest_pypi(pkg)
            if latest and latest != current:
                has_update = True
        elif t_type == "pypi_special":
            if t_id == "whisperx":
                latest_pypi = get_latest_pypi("whisperx")
                latest = f"v{latest_pypi} (ملاحظة: ctranslate2 تتطلب Python <3.14)"
                note = "نظامك يستخدم MLX-Whisper المسرّع لعتاد أبل"
            elif t_id == "manim":
                latest_pypi = get_latest_pypi("manim")
                latest = f"v{latest_pypi}"
                note = "تتطلب تثبيت مكتبات النظام Cairo و Pango أولاً"
        elif t_type == "binary":
            latest = current
            note = "مُدار مركزياً في Antigravity Bin"
        elif t_type == "github_repo":
            latest = get_latest_github_commit(pkg)
            if latest and latest != current:
                has_update = True
            note = "مراقبة تحديثات مستودع GitHub المرجعي"

        item = {
            "id": t_id,
            "name": t_name,
            "type": t_type,
            "package": pkg,
            "current_version": current,
            "latest_version": latest or current,
            "has_update": has_update,
            "update_cmd": tool.get("update_cmd", ""),
            "note": note
        }
        report_items.append(item)

        if verbose:
            if has_update:
                updates_available.append(item)
                print(f" {YELLOW}⬆ [تحديث متوفر]{RESET} {BOLD}{t_name:<28}{RESET} الحالي: {RED}{current}{RESET}  ->  الأحدث: {GREEN}{latest}{RESET}")
                print(f"   └─ أمر التحديث: {CYAN}{tool.get('update_cmd')}{RESET}")
            else:
                ver_display = current if not latest else latest
                status_icon = f"{GREEN}✔ [محدث ومستقر]{RESET}" if tool["status"] == "active" else f"{BLUE}ℹ [بديل مخصص]{RESET}"
                extra = f" ({note})" if note else ""
                print(f" {status_icon} {BOLD}{t_name:<28}{RESET} الإصدار: {GREEN}{ver_display}{RESET}{extra}")

    if verbose:
        print(f"\n{BOLD}{CYAN}------------------------------------------------------------------{RESET}")
        if updates_available:
            print(f"{YELLOW}⚠️ هناك {len(updates_available)} أداة/مكتبة يتوفر لها إصدار أحدث!{RESET}")
            print(f"لتحديث كافة الحزم الآمنة مباشرة، شغّل: {BOLD}python3 scripts/check_updates.py --update{RESET}")
        else:
            print(f"{GREEN}🎉 كافة أدوات ومحركات الموشن جرافيك في أحدث نسخة ومستقرة تماماً 100%!{RESET}")
        print(f"{BOLD}{CYAN}=================================================================={RESET}\n")

    # Save to report file
    report_data = {
        "timestamp": datetime.now().isoformat(),
        "total_tools": len(tools),
        "updates_count": len(updates_available),
        "updates": updates_available,
        "items": report_items
    }
    os.makedirs(os.path.dirname(REPORT_FILE), exist_ok=True)
    with open(REPORT_FILE, "w", encoding="utf-8") as f:
        json.dump(report_data, f, indent=2, ensure_ascii=False)

    # Append to history log
    with open(LOG_FILE, "a", encoding="utf-8") as f:
        f.write(f"[{datetime.now().strftime('%Y-%m-%d %H:%M:%S')}] Check completed: {len(updates_available)} updates found.\n")

    return report_data

if __name__ == "__main__":
    if "--json" in sys.argv:
        data = check_all_tools(verbose=False)
        print(json.dumps(data, ensure_ascii=False))
    elif "--update" in sys.argv:
        data = check_all_tools(verbose=True)
        if data["updates_count"] > 0:
            print(f"\n{BOLD}جاري التحديث التلقائي للحزم الآمنة...{RESET}")
            update_script = os.path.join(PLUGIN_DIR, "scripts", "update_all.sh")
            os.system(f"bash '{update_script}'")
        else:
            print(f"{GREEN}لا توجد حزم تحتاج للتحديث حالياً.{RESET}")
    else:
        check_all_tools(verbose=True)
