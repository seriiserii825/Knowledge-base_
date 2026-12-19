# Xorg сломался после `pacman -Syu`: выкинуло в TTY

Дата: 2026-12-19. Видеокарта: GTX 1060 Mobile, драйвер `nvidia-580xx-dkms`
580.196.07 (AUR), i3 + SDDM.

## Симптом

Во время `sudo pacman -Syu` графическая сессия упала, остался только TTY. SDDM
не смог запустить экран входа.

## Что произошло

1. Обновление подняло Xorg с 21.1.26 до **26.1.0**. Xorg — это дисплейный
   сервер, на котором работает i3.
2. Драйвер NVIDIA 580.196.07 **не поддерживает** эту версию Xorg: в ней
   изменился ABI видеодрайвера (теперь 28.0).
3. Старый Xorg упал (SIGSEGV) ещё во время обновления и закрыл сессию вместе со
   всеми окнами.
4. SDDM трижды попытался запустить новый Xorg, но тот не смог загрузить драйвер,
   и SDDM сдался.

Сам рабочий стол не ломался: i3 и его конфиг ни при чём.

Ключевые строки в `/var/log/Xorg.0.log`:

```
This server has a video driver ABI version of 28.0 that is not supported by this NVIDIA driver.
(EE) NVIDIA: Use the -ignoreABI option to override this check.
(EE) Failed to load module "nvidia" (module requirement mismatch, 0)
```

## Диагностика

```bash
grep -E '\(EE\)|ABI' /var/log/Xorg.0.log
systemctl status sddm
pacman -Q | grep -E '^(xorg-server|nvidia)'
grep xorg-server /var/log/pacman.log | tail
```

## Не перезагружаться, пока pacman не закончил

Pacman продолжал работать и после падения сессии. В какой-то момент в `/boot`
**не было ни ядра, ни initramfs**: они появились только ближе к концу
обновления. Перезагрузка в этот момент, скорее всего, оставила бы систему
незагружаемой.

```bash
pgrep -a pacman                  # не должно ничего вывести
tail -5 /var/log/pacman.log
dkms status                      # "installed" для каждого ядра
ls -la /boot                     # должны быть vmlinuz-* и initramfs-*
```

## Решение

Запустить из TTY и перезагрузиться, если в конце написано `Done`:

```bash
bash ~/Documents/bash/bash-scripts/fix-xorg.sh
sudo reboot
```

В меню загрузки выбрать **Arch Linux (linux)**, а не `linux-fallback`: его файла
initramfs не существует, и он не загрузится.

## Скрипт `fix-xorg.sh`

Путь: `~/Documents/bash/bash-scripts/fix-xorg.sh`. Запускать от обычного
пользователя, `sudo` он вызывает сам.

1. Скачивает прежние пакеты из
   [Arch Linux Archive](https://archive.archlinux.org/packages/) и ставит их
   через `pacman -U` (спросит подтверждение):
   - 21.1.26-1: `xorg-server`, `xorg-server-common`, `xorg-server-devel`,
     `xorg-server-src`, `xorg-server-xephyr`, `xorg-server-xnest`,
     `xorg-server-xvfb`
   - 1.5.0-1: `xf86-input-libinput`
   - 2.6.0-3: `xf86-video-vesa`
2. Копирует `/etc/pacman.conf` в `/etc/pacman.conf.bak-xorg` и добавляет эти
   пакеты в `IgnorePkg`, чтобы `pacman -Syu` их пропускал.
3. Показывает строку `IgnorePkg` и установленные версии.

При первой ошибке останавливается.

Ограничения:

- Версии прописаны жёстко. Для другой поломки их нужно поменять (старые версии
  есть в `/var/log/pacman.log`).
- Ставит все 9 пакетов, даже те, которых раньше не было.
- Меняет `IgnorePkg`, только если строка ровно `IgnorePkg = flameshot`. Иначе
  пакеты нужно добавить вручную.

## Обновления, пока Xorg заблокирован

- `sudo pacman -Syu` и `yay` запускать как обычно. Предупреждение
  `xorg-server: ignoring package upgrade` нормально.
- Если pacman спросит, установить ли пакет из `IgnorePkg`, ответить `n`.
- Ошибку зависимостей из-за Xorg не обходить через `-Rdd` или `--nodeps`, лучше
  отложить обновление.

Навсегда блокировку не оставлять: старый Xorg перестанет получать исправления
безопасности и однажды может не запуститься с новыми библиотеками.

## Когда снимать блокировку

Когда NVIDIA добавит версию Xorg из репозитория в список поддерживаемых.
Проверять примерно раз в месяц или когда `yay` предложит новую версию
`nvidia-580xx-utils`.

### Скриптом

```bash
~/Documents/bash/bash-scripts/check-xorg-26.1.sh
```

Сравнивает версию Xorg в репозитории со списком NVIDIA для драйвера из AUR.

- **Не поддерживается:** пишет об этом и ничего не меняет.
- **Поддерживается:** просит перейти в TTY (`Ctrl+Alt+F3`) и запустить его там,
  потому что при обновлении графика может упасть.

В TTY после подтверждения скрипт:

1. Обновляет драйвер, пока Xorg ещё заблокирован.
2. Делает копию `/etc/pacman.conf` и убирает пакеты Xorg из `IgnorePkg`
   (`flameshot` остаётся).
3. Запускает `sudo pacman -Syu`. Если обновление не прошло, возвращает
   блокировку.
4. Проверяет модуль NVIDIA и файлы в `/boot` для каждого ядра.

Если в конце написано `Готово`, выполнить `sudo reboot`.

### Проверка вручную

```bash
v=$(curl -fsSg 'https://aur.archlinux.org/rpc/v5/info?arg[]=nvidia-580xx-utils' | sed -E 's/.*"Version":"([0-9.]+).*/\1/')
echo "AUR driver: $v"
curl -fsSL "https://download.nvidia.com/XFree86/Linux-x86_64/$v/README/minimumrequirements.html" | sed 's/<[^>]*>/ /g' | grep '1.20, '
```

Вывод на 2026-12-19 (`26.1` нет, значит, снимать рано):

```
AUR driver: 580.196.11
1.18, 1.19, 1.20, 21.1
```

Комментарии пользователей о проблеме есть на
[странице AUR](https://aur.archlinux.org/packages/nvidia-580xx-utils).

## Альтернатива: `IgnoreABI` (не используется)

Заставляет Xorg загрузить драйвер без проверки совместимости. Файл
`/etc/X11/xorg.conf.d/99-ignore-abi.conf`:

```
Section "ServerFlags"
    Option "IgnoreABI" "true"
EndSection
```

Один из пользователей AUR сообщил, что из-за этого ломаются `xrandr` и смена
разрешения.

## Статус

На 2026-12-19: скрипт `fix-xorg.sh` отработал без ошибок, после перезагрузки
графика работает. Установлен Xorg 21.1.26, модуль NVIDIA собран для обоих ядер
(7.3.9 и 6.18 LTS). Xorg заблокирован в `IgnorePkg`, снимать блокировку рано.
