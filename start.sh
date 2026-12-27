#!/usr/bin/env bash
# 蔓桥启动（带守护）。不依赖 PATH：自己找 python3。
cd "$(dirname "$0")" || exit 1
PIDF=logs/harness.pid
mkdir -p logs/raw data

# 只在 python 进程里找 harness，不误认 bash 命令行里的字符串
hp() { for p in $(pgrep -x python3 2>/dev/null); do cat /proc/$p/cmdline 2>/dev/null | tr '\0' ' ' | grep -q 'harness\.py' && echo $p; done; }
gp() { for p in $(pgrep -x bash 2>/dev/null); do cat /proc/$p/cmdline 2>/dev/null | tr '\0' ' ' | grep -q 'guard\.sh' && echo $p; done; }

# ---- 1. 找 python3 ----
PY=""
for c in "$(command -v python3 2>/dev/null)" /usr/bin/python3 /usr/local/bin/python3 /data/data/com.termux/files/usr/bin/python3 /system/bin/python3; do
  if [ -n "$c" ] && [ -x "$c" ] && "$c" -V >/dev/null 2>&1; then PY="$c"; break; fi
done
if [ -z "$PY" ]; then
  echo "找不到可用的 python3。试过：PATH 里的 python3、/usr/bin、/usr/local/bin、termux、/system/bin"
  exit 1
fi
PORT=$("$PY" -c "import json;print(json.load(open('config.json')).get('server',{}).get('port',8787))" 2>/dev/null || echo 8787)
health() { "$PY" -c "import urllib.request;urllib.request.urlopen('http://127.0.0.1:$PORT/health',timeout=3).read()" >/dev/null 2>&1; }

rm -f logs/guard.stop
GUARD=$(gp | head -1)
if health && [ -n "$GUARD" ]; then echo "already running (guard pid=$GUARD)"; exit 0; fi

# ---- 2. 起守护（它会在 harness 不在时拉起来）----
: > logs/guard.out
if command -v setsid >/dev/null 2>&1; then setsid bash guard.sh >> logs/guard.out 2>&1 < /dev/null &
else nohup bash guard.sh >> logs/guard.out 2>&1 < /dev/null & fi

for i in $(seq 1 40); do
  sleep 0.4
  if health; then
    HP=$(hp | head -1); [ -n "$HP" ] && echo "$HP" > "$PIDF"
    GP=$(gp | head -1)
    echo "started pid=${HP:-?} guard=${GP:-?} port=$PORT"; exit 0
  fi
done

echo "起不来。python3=$PY"
echo "--- boot stderr ---"; tail -n 20 logs/harness.boot.log 2>/dev/null
echo "--- harness.out 尾 ---"; tail -n 10 logs/harness.out 2>/dev/null
echo "--- guard 尾 ---"; tail -n 10 logs/guard.log 2>/dev/null
echo "--- 进程 ---"; pgrep -af 'harness\.py|guard\.sh' | head -5
exit 1
