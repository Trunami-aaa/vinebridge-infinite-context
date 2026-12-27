#!/usr/bin/env bash
# 蔓桥状态。不依赖 PATH。
cd "$(dirname "$0")" || exit 1
hp() { for p in $(pgrep -x python3 2>/dev/null); do cat /proc/$p/cmdline 2>/dev/null | tr '\0' ' ' | grep -q 'harness\.py' && echo $p; done; }
gp() { for p in $(pgrep -x bash 2>/dev/null); do cat /proc/$p/cmdline 2>/dev/null | tr '\0' ' ' | grep -q 'guard\.sh' && echo $p; done; }
PY=""
for c in "$(command -v python3 2>/dev/null)" /usr/bin/python3 /usr/local/bin/python3 /data/data/com.termux/files/usr/bin/python3 /system/bin/python3; do
  if [ -n "$c" ] && [ -x "$c" ] && "$c" -V >/dev/null 2>&1; then PY="$c"; break; fi
done
PY="${PY:-python3}"
PORT=$("$PY" -c "import json;print(json.load(open('config.json')).get('server',{}).get('port',8787))" 2>/dev/null || echo 8787)
echo "--- python ---"; echo "$PY"
echo "--- guard ---"; G=$(gp | head -1); [ -n "$G" ] && echo "guard pid=$G" || echo "(guard 没在跑)"
echo "--- harness ---"; H=$(hp | head -1); [ -n "$H" ] && echo "harness pid=$H" || echo "(harness 没在跑)"
echo "--- health (port $PORT) ---"
"$PY" - "$PORT" <<'PYEND'
import sys, urllib.request
port = sys.argv[1] if len(sys.argv) > 1 else '8787'
try:
    print(urllib.request.urlopen("http://127.0.0.1:%s/health" % port, timeout=3).read().decode())
except Exception as e:
    print("down:", e)
PYEND
echo "--- guard.log 尾 ---"; tail -n 5 logs/guard.log 2>/dev/null || echo "(还没有)"
echo "--- 最近 5 条 trace ---"; tail -n 5 "logs/trace-$(date +%Y%m%d).jsonl" 2>/dev/null | cut -c1-220 || echo "(今天还没有)"
