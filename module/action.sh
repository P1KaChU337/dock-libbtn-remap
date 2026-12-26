#!/system/bin/sh
# Кнопка «Действие» в Magisk: включить заново и показать состояние.
MODDIR=${0%/*}; rm -f $MODDIR/disable /dev/dockbtn/hist
pgrep -f "$MODDIR/service.sh" >/dev/null || (nohup sh $MODDIR/service.sh >/dev/null 2>&1 &)
sh $MODDIR/dockbtn status
