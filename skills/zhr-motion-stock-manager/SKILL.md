---
name: ZHR Motion-Stock-Manager
description: نظام الإدارة المركزي، الفحص الدوري والتحديث الأسبوعي لكافة أدوات ومحركات الموشن جرافيك والمونتاج (Remotion, Hyperframes, Three.js, GSAP, auto-editor, Rough.js, Anime.js, Mo.js, Motion-Canvas, FFmpeg, Whisper). يراقب التحديثات عبر API ويضمن استقرار السكلات وسلامة بيئة العمل.
---

# 🎬 ZHR Motion-Stock-Manager (سكل الإدارة المركزية لحزم الموشن جرافيك)

هذا السكل هو **المرجع الهندسي ومدير الحزم المركزي** لكافة أدوات ومحركات الموشن جرافيك والمونتاج المثبتة على بيئة العمل الخاصة بك (macOS Apple Silicon).

---

## 📌 الأهداف الرئيسية
1. **المراقبة والاستعلام الدوري:** مقارنة الإصدارات المحلية المثبتة مع أحدث الإصدارات الرسمية عبر (NPM Registry و PyPI API و GitHub Releases).
2. **فحص الصحة والسلامة (Doctor Check):** التأكد من أن جميع الحزم قابلة للاستدعاء والتنفيذ داخل Node.js، وPython، ومسار الطرفية العام ($PATH).
3. **التحديث الآمن (Safe Upgrades):** ترقية الحزم تلقائياً دون كسر التوافق، مع عزل التحذيرات وحظر التحديثات المكسورة.
4. **خدمة السكلات الشقيقة:** توفير مسارات وحزم موحدة لـ `Sudadom`، `ikhtiardhaki`، `Pixlar`، `b-studio`، و `majed-video`.

---

## 🛠️ خريطة الأدوات الـ 12 ومسؤولياتها

| الأداة | النوع | المسار / الحزمة | السكل أو النمط المستفيد |
| :--- | :--- | :--- | :--- |
| **Remotion** | CLI + React | `remotion` (`@remotion/cli`) | `Sudadom` و `ZHR Text-to-Motion-NodeJS` |
| **Hyperframes** | CLI (HeyGen) | `hyperframes` | توليد فيديو MP4 برمجياً من HTML+CSS+GSAP للوكلاء |
| **auto-editor** | CLI (Python) | `auto-editor` | قص السكتات والصمت لسكلات `video-edit` و `video-ad-editor` |
| **Three.js** | Node/Web Lib | `three` (عالمي عبر `NODE_PATH`) | سكل `ikhtiardhaki 3D` وديمو الأجهزة ثلاثية الأبعاد |
| **GSAP** | Web Motion | `gsap` (عالمي عبر `NODE_PATH`) | سكل `Pixlar` والتايبوجرافي الحركي |
| **Rough.js** | Canvas/SVG | `roughjs` (عالمي عبر `NODE_PATH`) | الرسوم التخطيطية اليدوية بنمط Vox والشروحات |
| **Anime.js** | JS Animation | `animejs` (عالمي عبر `NODE_PATH`) | تحريكات المسارات والـ SVG الخفيفة |
| **Mo.js** | Web FX | `@mojs/core` | تأثيرات الانفجارات الحركية (Bursts) والنبضات |
| **Motion Canvas** | TypeScript | `@motion-canvas/core` و `2d` | الموشن الرياضي والهندسي بالتايم لاين البصري |
| **FFmpeg & FFprobe** | Binaries | `/Users/zhr/.gemini/antigravity/bin/ffmpeg` | معالجة وضغط ودمج الفيديو والصوت الأساسية |
| **MLX Whisper** | Python AI | `mlx-whisper` و `whisper-cli` | التفريغ الصوتي وتوقيت الكلمات بأقصى سرعة لعتاد M1/M2/M3/M4 |
| **Manim** | Python Math | `manim` (معلقة) | الرسوم الرياضية المعقدة (تتطلب Cairo/Pango) |

---

## ⚡ أوامر التشغيل المباشرة

### 1. فحص التحديثات والمقارنة السريعة:
```bash
python3 "/Users/zhr/.gemini/config/plugins/zhr-motion-stock-manager/scripts/check_updates.py"
```

### 2. فحص الدكتور وجاهزية البيئة (Doctor Health Check):
```bash
python3 "/Users/zhr/.gemini/config/plugins/zhr-motion-stock-manager/scripts/doctor.py"
```

### 3. ترقية وتحديث كافة الحزم الآمنة بنقرة واحدة:
```bash
bash "/Users/zhr/.gemini/config/plugins/zhr-motion-stock-manager/scripts/update_all.sh"
```

---

## 🤖 إرشادات للوكيل (Agent Directives)
- عند رغبة المستخدم في بدء مشروع موشن جرافيك جديد لأول مرة، يُفضل تشغيل `doctor.py` للتأكد من سلامة كافة المكتبات قبل الرندرة.
- عند رغبة المستخدم في قص صمت فيديو أو بودكاست، استخدم `auto-editor` مباشرة عبر الأمر:
  `auto-editor "input.mp4" --margin 0.2s -o "output.mp4"`
- مكتبات الويب (`three`, `gsap`, `roughjs`, `animejs`) متاحة ومربوطة مباشرة في بيئة النظام عبر `export NODE_PATH="$HOME/.local/lib/node_modules"`.

---

## 📋 التعريف والواجبات والـ Pipeline
- **الوظيفة:** الإدارة المركزية وفحص وتحديث أدوات ومحركات الموشن جرافيك (Remotion, FFmpeg, Whisper).
- **الـ Pipeline:** 1. تشغيل الفحص الدوري (`doctor.py`) ← 2. رصد التحديثات الآمنة ← 3. التحقق من توافق البيئة ← 4. تقرير الجاهزية.
