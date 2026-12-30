#!/system/bin/sh
# 30-minute guarded monkey. Push to /data/local/tmp and run with nohup.
# Usage: sh monkey_guard.sh [package] [seed] [events]
PKG=${1:-com.example.ninefold}
SEED=${2:-16}
EVENTS=${3:-34000}
LOG=/data/local/tmp/monkey.txt
GUARD=/data/local/tmp/monkey_guard.txt
: > $GUARD
svc power stayon true
am force-stop $PKG
logcat -b all -c
am start -a android.intent.action.MAIN -c android.intent.category.LAUNCHER $PKG > /dev/null 2>&1
i=0
while ! logcat -d | grep -q OnGodotMainLoopStarted; do
  sleep 2
  i=$((i+1))
  [ $i -gt 90 ] && { echo "BOOT_TIMEOUT" >> $GUARD; exit 1; }
done
sleep 5
echo "start $(date +%T) pid=$(pidof $PKG)" >> $GUARD
monkey -p $PKG -s $SEED --throttle 300 --pct-syskeys 0 --pct-appswitch 0 --pct-anyevent 0 --pct-rotation 0 --ignore-timeouts -v $EVENTS > $LOG 2>&1 &
M=$!
n=0
fg=0
total=0
while kill -0 $M 2>/dev/null; do
  sleep 5
  n=$((n+1))
  total=$((total+1))
  f=$(dumpsys window | grep mCurrentFocus)
  case "$f" in
    *$PKG*) fg=$((fg+1)) ;;
    *)
      echo "away $(date +%T) $f" >> $GUARD
      am start -a android.intent.action.MAIN -c android.intent.category.LAUNCHER $PKG > /dev/null 2>&1 ;;
  esac
  if [ $((n % 60)) -eq 0 ]; then
    screencap -p /data/local/tmp/guard_$n.png
    echo "sample $(date +%T) pid=$(pidof $PKG) fg=$fg/$total shot=$(stat -c %s /data/local/tmp/guard_$n.png)" >> $GUARD
  fi
done
echo "end $(date +%T) pid=$(pidof $PKG) fg=$fg/$total" >> $GUARD
logcat -d -b crash >> $GUARD
logcat -d | grep -E "SCRIPT ERROR|ANR in|FATAL" >> $GUARD
echo GUARD_DONE >> $GUARD
