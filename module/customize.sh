ui_print "- DockUI: кнопка «Библиотека» -> своё приложение"
ui_print "- Сменить приложение: su -c dockbtn <пакет>   (help: su -c dockbtn)"
set_perm_recursive $MODPATH 0 0 0755 0644
set_perm $MODPATH/bin/frida-inject 0 0 0755
set_perm $MODPATH/service.sh 0 0 0755
set_perm $MODPATH/action.sh 0 0 0755
set_perm $MODPATH/dockbtn 0 0 0755
set_perm $MODPATH/system/bin/dockbtn 0 0 0755
