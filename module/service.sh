#!/system/bin/sh
# Ждёт оболочку и встраивает хук при каждом её (пере)запуске.
MODDIR=${0%/*}; LOG=$MODDIR/log.txt; STATE=/dev/dockbtn; mkdir -p $STATE
log() { echo "$(date +%T) $*" >> $LOG; }
[ -f $MODDIR/disable ] && exit 0
pgrep -f "$MODDIR/service.sh" | grep -v $$ | grep -q . && exit 0   # уже запущен
: > $LOG; log "старт"
while :; do
  [ -f $MODDIR/disable ] && { log "модуль выключен -> выход"; exit 0; }
  PID=$(pidof com.oculus.vrshell)
  if [ -n "$PID" ] && [ "$(cat $STATE/pid 2>/dev/null)" != "$PID" ]; then
    sleep 3; [ "$(pidof com.oculus.vrshell)" = "$PID" ] || continue
    NOW=$(date +%s); echo $NOW >> $STATE/hist
    N=$(awk -v n=$NOW '$1>n-120' $STATE/hist | wc -l)
    if [ "$N" -gt 3 ]; then log "оболочка перезапускалась $N раз за 2 мин -> стоп (защита)"; touch $MODDIR/disable; exit 1; fi
    . $MODDIR/target.conf
    sed "s#@DEFAULT@#$DEFAULT#" $MODDIR/hook.js.in > $STATE/hook.js
    OUT=$(timeout 40 $MODDIR/bin/frida-inject -p $PID -s $STATE/hook.js -e 2>&1 | tr '\n' ' ' | cut -c1-200)
    echo $PID > $STATE/pid; log "vrshell $PID: ${OUT:-ok} (цель: $(settings get global dockbtn_target))"
  fi
  sleep 5
done
