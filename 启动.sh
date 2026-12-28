#!/bin/sh
cd "$(dirname "$0")" || exit 1
echo "正在启动打码工具…"
if command -v node >/dev/null 2>&1; then
  (sleep 1; open http://127.0.0.1:8000/ 2>/dev/null || xdg-open http://127.0.0.1:8000/ 2>/dev/null) &
  node server.mjs 8000
elif command -v python3 >/dev/null 2>&1; then
  (sleep 1; open http://127.0.0.1:8000/ 2>/dev/null || xdg-open http://127.0.0.1:8000/ 2>/dev/null) &
  python3 -m http.server 8000
else
  echo "没找到 node 或 python3，先装一个。"
fi
