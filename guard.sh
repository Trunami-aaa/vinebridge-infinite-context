#!/usr/bin/env bash
# 蔓桥守护：harness 掉了就自动拉起；health 连续不通就重启。
# 由 start.sh 用 setsid 拉起；stop.sh 会放 logs/guard.stop 让它体面退出。
cd "$(dirname "$0")" || exit 1
mkdir -p logs

PIDF=logs/guard.pid
STOPF=logs/guard.stop
LOCKF=logs/guard.lock

# 单实例（不用 flock：这台 proot 的 flock 没实现）
if [ -f "$PIDF" ]; then
  OLD=$(cat "$PIDF" 2>/dev/null)
  if [ -n "$OLD" ] && kill -0 "$OLD" 2>/dev/null && grep -qa 'guard\.sh' /proc/$OLD/cmdline 2>/dev/null; then
    echo "guard already running pid=$OLD"; exit 0
  fi
fi
echo $$ > "$PIDF"
trap 'rm -f "$PIDF"; exit 0' INT TERM
trap 'rm -f "$PIDF"' EXIT

# ---- 找 python3 ----
PY=""
for c in "$(command -v python3 2>/dev/null)" /usr/bin/python3 /usr/local/bin/python3 \
         /data/data/com.termux/files/usr/bin/python3 /system/bin/python3; do
  if [ -n "$c" ] && [ -x "$c" ] && "$c" -V >/dev/null 2>&1; then PY="$c"; break; fi
done
if [ -z "$PY" ]; then
  echo "$(date '+%F %T') 找不到 python3，guard 退出" >> logs/guard.log
  exit 1
fi

PORT=$("$PY" -c "import json;print(json.load(open('config.json')).get('server',{}).get('port',8787))" 2>/dev/null || echo 8787)

gl() { echo "$(date '+%F %T') $*" >> logs/guard.log; }
hp() { for p in $(pgrep -x python3 2>/dev/null); do cat /proc/$p/cmdline 2>/dev/null | tr '\0' ' ' | grep -q 'harness\.py' && echo $p; done; }
health() {
  "$PY" -c "import urllib.request;urllib.request.urlopen('http://127.0.0.1:$PORT/health',timeout=3).read()" >/dev/null 2>&1
}

FAILS=0
while true; do
  [ -f "$STOPF" ] && exit 0
  HP=$(hp)
  if [ -z "$HP" ]; then
    gl "harness 不在，拉起"
    : > logs/harness.boot.log
    "$PY" harness.py >> logs/harness.out 2>> logs/harness.boot.log < /dev/null &
    sleep 2
    FAILS=0
  else
    if health; then
      FAILS=0
      echo "$HP" > logs/harness.pid
    else
      FAILS=$((FAILS+1))
      if [ "$FAILS" -ge 4 ]; then
        gl "health 不通 x$FAILS，重启 pid=$HP"
        kill "$HP" 2>/dev/null
        sleep 1
        kill -9 "$HP" 2>/dev/null
        FAILS=0
      fi
    fi
  fi
  # 日志别长成山
  SZ=$(wc -c < logs/guard.log 2>/dev/null || echo 0)
  if [ "${SZ:-0}" -gt 262144 ]; then tail -n 200 logs/guard.log > logs/guard.log.tmp && mv logs/guard.log.tmp logs/guard.log; fi
  sleep 4
done
