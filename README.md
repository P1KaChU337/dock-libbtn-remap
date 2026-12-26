# DockUI: кнопка «Библиотека» → своё приложение

Модуль Magisk для Meta Quest (Horizon OS). В режиме **DockUI** кнопка «Библиотека» в доке открывает выбранное приложение вместо библиотеки. По умолчанию это **поиск**, из которого запускается всё остальное.

Zygisk не нужен: модуль сам ждёт оболочку (`com.oculus.vrshell`) и встраивает в неё маленький хук через `frida-inject`.

## Скачать

Готовый модуль: **[Releases → dock-library-button.zip](https://github.com/P1KaChU337/dock-libbtn-remap/releases/latest)**.

## Требования

- Режим интерфейса **DockUI**

## Установка

1. Magisk → Модули → Установить из хранилища → `dock-library-button.zip`
2. Перезагрузиться (получить рут как обычно, модуль запустится вместе с Magisk).
3. Нажать «Библиотека» в доке: откроется поиск.

> Если на вашей прошивке окна поиска нет, кнопка останется обычной библиотекой.

## Сменить приложение

Одной командой от root, в терминале HX/SL на шлеме или через `adb shell`. Применяется сразу.

```sh
su -c dockbtn com.whatsapp          # активити найдётся сама
su -c dockbtn com.oculus.browser/com.oculus.browser.OculusLauncherActivity # пример
su -c dockbtn off                   # кнопка снова открывает библиотеку
su -c dockbtn status                # что назначено и работает ли модуль
su -c dockbtn list                  # установленные приложения
```

Если команда `dockbtn` не находится, укажите полный путь:

```sh
su -c sh /data/adb/modules/dock_library_button/dockbtn <пакет>
```

Можно и без команды:

```sh
su -c settings put global dockbtn_target <пакет>
```

Приложение по умолчанию задаётся в `target.conf` (`DEFAULT=...`).

## Выключение и лог

- **Выключить:** выключить модуль в Magisk и перезагрузиться.
- **Лог:** `/data/adb/modules/dock_library_button/log.txt` и `adb logcat -s dockbtn`.

## Защита

Если оболочка перезапустится больше 3 раз за 2 минуты, модуль сам выключится (создаст файл `disable`). Чтобы включить обратно, удалите файл `disable` или нажмите «Действие» у модуля в Magisk.

## Если не работает на вашей прошивке

Найдите в `logcat` строку, которая появляется при нажатии кнопки:

```
START ... cmp=.../...LibraryActivity
```

Если имя активити другое, поправьте его в `hook.js.in` (строка с `LibraryActivity`).

## Сборка из исходников

`frida-inject` в репозиторий не входит из-за размера. Скачайте `frida-inject-16.7.19-android-arm64.xz` из [релизов Frida](https://github.com/frida/frida/releases/tag/16.7.19), распакуйте в `module/bin/frida-inject` и соберите zip:

```sh
cd module && zip -r9 ../dock-library-button.zip .
```

Нужна именно Frida 16.x: во Frida 17 нет встроенного Java-моста.

## Как это работает

1. По нажатию кнопки библиотеку запускает не док (`com.oculus.systemux`), а оболочка `com.oculus.vrshell`.
2. Штатный ключ переадресации `system_ux_route_library_remap` в DockUI игнорируется.
3. Хук на Frida внутри оболочки перехватывает `Instrumentation.execStartActivity` и `Intent.writeToParcel`. Если целью запуска оказывается `LibraryActivity`, он подменяет компонент на выбранное приложение.
4. Цель хук читает при каждом нажатии из `settings global dockbtn_target`, поэтому смена приложения срабатывает сразу.

## Проверено

Quest 3, прошивка `53145330033300520`, DockUI, Lantern (HorizonX + Magisk): модуль сам стартует после получения рута. Frida 16.7.19.

## Благодарности

В модуль входит [`frida-inject`](https://frida.re) из проекта Frida.
