#!/usr/bin/env bash
# ZHR Motion-Stock-Manager: Update All Script
set -e

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
echo "🎬 ZHR Motion-Stock-Manager: جاري تحديث الحزم الآمنة..."

# 1. Update Mo.js
echo "▶ تحديث Mo.js..."
npm install -g @mojs/core@latest

# 2. Update Hyperframes
echo "▶ فحص وتحديث Hyperframes..."
npm install -g hyperframes@latest

# 3. Update Remotion CLI
echo "▶ فحص وتحديث Remotion CLI..."
npm install -g --force @remotion/cli@latest

# 4. Update Three.js, GSAP, Rough.js, Anime.js, Motion-Canvas
echo "▶ فحص وتحديث مكتبات الرسوم والويب..."
npm install -g three@latest gsap@latest roughjs@latest animejs@latest @motion-canvas/core@latest @motion-canvas/2d@latest

# 5. Update Python auto-editor
echo "▶ فحص وتحديث auto-editor..."
pip3 install --upgrade auto-editor

# 6. Update Python MLX Whisper
echo "▶ فحص وتحديث MLX-Whisper..."
pip3 install --upgrade mlx-whisper openai-whisper

echo "✔ تم إكمال تحديث كافة الحزم بنجاح!"

# Run doctor to ensure all is well
python3 "$DIR/scripts/doctor.py"
