# fail2ban: защита SSH от подбора пароля

Следит за логами SSH и временно банит IP, с которых было много неудачных попыток входа.

Все команды выполняются на сервере (Ubuntu/Debian) и одинаковы для bash и zsh.

## пароль или SSH-ключ: когда fail2ban работает

Работает в обоих случаях. Он не смотрит, как подключаешься ты, а читает лог SSH и банит IP, с которых было много неудачных попыток входа.

- Вход по паролю: боты могут подобрать пароль, fail2ban им мешает. Можно забанить и себя, если ошибиться 3 раза.
- Вход по ключу: сам входишь с первого раза, поэтому бана не видно. Ботов fail2ban банит и дальше.

Даже если входишь по ключу, вход по паролю на сервере может быть включен, и боты будут его подбирать. Проверить:
```
sudo sshd -T | grep -E '^(passwordauthentication|kbdinteractiveauthentication|pubkeyauthentication)'
```

- `passwordauthentication yes`: пароль можно подбирать, fail2ban нужен
- `passwordauthentication no` и `kbdinteractiveauthentication no`: пароль подобрать нельзя. fail2ban не обязателен, но полезен: меньше мусора в логах и лишних подключений

Самый надежный вариант: вход только по ключам + fail2ban как дополнение.

Осторожно:
- Не отключать вход по паролю, пока в отдельном окне терминала не проверен вход по ключу, иначе можно потерять доступ.
- Если настроена 2FA, не отключать `kbdinteractiveauthentication`: через него вводится код (см. `03b.vps-ssh-2fa.md`).

## коротко
```
sudo apt update
sudo apt install fail2ban
sudoedit /etc/fail2ban/jail.local
sudo fail2ban-client -t && sudo systemctl restart fail2ban
sleep 3
sudo fail2ban-client status sshd
```

## 1. установить
```
sudo apt update
sudo apt install fail2ban
sudo systemctl enable --now fail2ban
```

## 2. в какой файл писать

| файл | что с ним делать |
|---|---|
| `/etc/fail2ban/jail.conf` | НЕ трогать: файл пакета, при обновлении может перезаписаться |
| `/etc/fail2ban/jail.local` | писать сюда: обновления его не трогают, настройки важнее, чем в `jail.conf` |

Если `jail.local` нет, его нужно создать. Копировать туда весь `jail.conf` не нужно, достаточно своих настроек.

## 3. узнать свой IP

На сервере, подключившись по SSH (показывает адрес, с которого ты пришел):
```
echo $SSH_CLIENT | awk '{print $1}'
```

Если пусто (tmux, `sudo -i`), IP будет в скобках в конце строки:
```
who
```

Для сверки на своем компьютере (не на сервере):
```
curl -4 ifconfig.me
```

- Адреса разные: скорее всего, включен VPN или прокси. Добавить можно оба.
- Домашний IP может быть динамическим. Если сменился, обновить строку `ignoreip`.

## 4. прописать конфиг
```
sudoedit /etc/fail2ban/jail.local
```

```ini
[sshd]
enabled = true
port = 22
filter = sshd
logpath = /var/log/auth.log
maxretry = 3
bantime = 3600
findtime = 600
ignoreip = 127.0.0.1/8 ::1 МОЙ_IP
```

Вместо `МОЙ_IP` подставить адрес из шага 3.

- `port`: порт SSH. Если SSH не на 22, указать свой, иначе бан не подействует
- `logpath`: лог, в котором искать неудачные входы
- `maxretry`: сколько неудачных попыток до бана
- `findtime`: за какое время они считаются, в секундах (600 = 10 минут)
- `bantime`: на сколько банить, в секундах (3600 = 1 час)
- `ignoreip`: кого не банить никогда

Проверить порт SSH на сервере (без `sudo` не работает, нужны права root):
```
sudo sshd -T | grep '^port'
```

Без `sudo`, порт текущего подключения (последнее число):
```
echo $SSH_CONNECTION
```

С локалки, порт из `~/.ssh/config`:
```
ssh -G vps | grep '^port '
```

### несколько IP
Все в одной строке через пробел:
```ini
ignoreip = 127.0.0.1/8 ::1 МОЙ_IP ВТОРОЙ_IP ТРЕТИЙ_IP
```

- Без `#` в начале, иначе строка не работает.
- Не добавлять вторую строку `ignoreip` в ту же секцию: дубликат ломает чтение конфига.
- `ignoreip` не дает доступ к серверу, а только защищает от бана. С других IP заходить можно и без него.
- Добавлять только постоянные и доверенные адреса.

## 5. применить
После каждого изменения:
```
sudo fail2ban-client -t && sudo systemctl restart fail2ban
```

## 6. проверить
Подождать пару секунд после перезапуска:
```
sudo systemctl status fail2ban --no-pager
sudo fail2ban-client status sshd
sudo fail2ban-client get sshd ignoreip
```

Все хорошо, если:
- `-t` вывел `OK: configuration test is successful`
- в статусе сервиса `active (running)`
- в `ignoreip` виден свой IP

`OK` от `-t` значит только, что конфиг читается. Сервис после этого все равно может не запуститься, поэтому проверять статус.

## конфиг в репозитории vps-dotfiles

Конфиг хранится в приватном репозитории `vps-dotfiles`, правится там, а на место его ставит скрипт.

- `fail2ban/jail.local`: конфиг
- `fail2ban/install.sh`: ставит его в `/etc/fail2ban/jail.local`

После правки на локалке:
```
cd ~/Documents/vps-dotfiles
git add fail2ban
git commit -m "feat: update fail2ban config"
git push
```

На сервере:
```
cd ~/Documents/vps-dotfiles
git pull
./fail2ban/install.sh
```
Запускать без `sudo`: скрипт сам вызовет его там, где нужно.

Что делает скрипт:
1. Сохраняет прежний конфиг в `/etc/fail2ban/jail.local.bak`.
2. Заменяет `/etc/fail2ban/jail.local` файлом из репозитория, владелец `root`, права `644`.
3. Проверяет конфиг и перезапускает fail2ban. Логи и статус не показывает, для них отдельные команды.
4. Если в конфиге ошибка или fail2ban не запустился, возвращает прежний файл.

- `/etc/fail2ban/jail.local` напрямую не править: следующий запуск скрипта его перезапишет.
- Нужна копия, а не симлинк: иначе любой, кто получит доступ к пользователю, сможет менять конфиг, который читает root.

## recidive: долгий бан для повторных нарушителей

Recidive («рецидив») читает не лог SSH, а лог самого fail2ban, и надолго банит тех, кого уже банили несколько раз.

Как работает вместе с `[sshd]`:
1. Бот 3 раза ошибся с паролем, `[sshd]` банит его на 1 час.
2. Через час бан снимается, бот возвращается и снова попадает в бан.
3. После 3 банов за сутки срабатывает `[recidive]`: бан на неделю и на всех портах, а не только на SSH.

Добавить в тот же `/etc/fail2ban/jail.local`, ниже `[sshd]`:
```ini
[recidive]
enabled = true
logpath = /var/log/fail2ban.log
filter = recidive
banaction = iptables-allports
bantime = 604800
findtime = 86400
maxretry = 3
```

- `logpath`: лог fail2ban, где записаны прошлые баны
- `banaction = iptables-allports`: закрыть для IP все порты, включая сайт
- `bantime`: бан на 7 дней
- `findtime`: считать баны за последние 24 часа
- `maxretry`: сколько банов нужно (именно банов, а не ошибок пароля)

Чтобы недельные баны переживали перезапуск, увеличить срок хранения базы (по умолчанию 1 день):
```
sudoedit /etc/fail2ban/fail2ban.local
```
```ini
[DEFAULT]
dbpurgeage = 648000
```

Применить и проверить:
```
sudo fail2ban-client -t && sudo systemctl restart fail2ban
sleep 3
sudo fail2ban-client status recidive
```

Разбанивать лучше сразу везде, потому что IP может быть и в `sshd`, и в `recidive`:
```
sudo fail2ban-client unban 1.2.3.4
```

Свой IP из `ignoreip` в `[sshd]` не банится, поэтому и в `recidive` сам не попадет.

## unban: разбанить IP

Выполнять на сервере.

1. Посмотреть, кто забанен (строка `Banned IP list`):
```
sudo fail2ban-client status sshd
```

2. Разбанить нужный IP:
```
sudo fail2ban-client set sshd unbanip 1.2.3.4
```
Выведет `1`, если IP был забанен и снят, и `0`, если его не было в бане.

3. Проверить, что IP пропал из списка:
```
sudo fail2ban-client status sshd
```

Разбанить IP во всех jail сразу (если неизвестно, в каком он):
```
sudo fail2ban-client unban 1.2.3.4
```

Разбанить всех:
```
sudo fail2ban-client unban --all
```

- Перезапускать fail2ban после unban не нужно.
- Бан снимается и сам, когда пройдет `bantime`.
- Unban не защищает от нового бана. Чтобы IP больше не банило, добавить его в `ignoreip` (шаг 4).

## сводка: сколько раз пытались зайти и кого забанили

Скрипт на локалке: `~/Documents/bash/bash-scripts/f2b-report.sh`. Папка уже в `PATH`, запускать можно откуда угодно. Он сам подключается к `vps` (имя из `~/.ssh/config`) и читает `/var/log/fail2ban.log`, на сервер ничего не копирует.

Как работает:
1. `f2b-report.sh` запускается на локалке.
2. Подключается к серверу: `ssh vps`.
3. Передает туда свои команды, они читают лог на сервере.
4. Результат выводится на локалке.

Править нужно только файл на локалке. Копия на сервере (`/usr/local/bin/f2b-report`) не используется, ее можно удалить:
```
ssh -t vps 'sudo rm -f /usr/local/bin/f2b-report /etc/sudoers.d/f2b-report'
```

### 1. дать доступ к логу (один раз, с локалки)
```
ssh -t vps 'sudo usermod -aG adm node'
```
- `-t`: чтобы `sudo` мог спросить пароль
- `usermod -aG adm node`: добавить пользователя `node` в группу `adm`, которой разрешено читать лог. `-a` обязательно, без него пользователь выйдет из остальных групп, в том числе из `sudo`
- группа `adm` дает читать и другие системные логи

Проверить, что в списке есть `adm`:
```
ssh vps id
```

Без этого шага скрипт напишет `Нет доступа к /var/log/fail2ban.log`.

### 2. запустить на локалке
```
f2b-report.sh      # за сутки
f2b-report.sh 7    # за неделю
```

- «Попытки» здесь: то, что засчитал fail2ban.
- Старые логи постепенно удаляются, поэтому за большой период данные могут быть неполными.
- Идея на потом: отправлять такую сводку в Telegram раз в день по cron.

### кто забанен прямо сейчас (без скрипта)
```
ssh -t vps sudo fail2ban-client status sshd
ssh -t vps sudo fail2ban-client status recidive
```

### скрипт
```bash
#!/bin/bash
# Сводка fail2ban с сервера vps: f2b-report.sh [дней], по умолчанию за 1 день.
# Запускается на локалке, на сервер ничего не копирует.
days=${1:-1}
[[ $days =~ ^[0-9]+$ ]] || { echo "Использование: f2b-report.sh [дней]"; exit 1; }

ssh -T vps "bash -s -- $days" <<'REMOTE'
days=$1
log=/var/log/fail2ban.log
if [[ ! -r $log ]]; then
  echo "Нет доступа к $log. Один раз выполните на локалке:"
  echo "  ssh -t vps 'sudo usermod -aG adm node'"
  exit 1
fi
since=$(date -d "$days days ago" '+%F %T')

data=$(zcat -f "$log"* | awk -v s="$since" '($1 " " $2) >= s')

count() { awk -v j="[$1]" -v a="$2" '$6 == j && $7 == a' <<< "$data" | wc -l; }
top() {
  awk -v a="$1" '$6 == "[sshd]" && $7 == a {print $8}' <<< "$data" |
    sort | uniq -c | sort -rn | head -10
}

echo "fail2ban на $HOSTNAME, дней: $days"
echo "Неудачных попыток: $(count sshd Found)"
echo "Разных IP:         $(awk '$6 == "[sshd]" && $7 == "Found" {print $8}' <<< "$data" | sort -u | wc -l)"
echo "Банов sshd:        $(count sshd Ban)"
echo "Банов recidive:    $(count recidive Ban)"
echo
echo "Топ-10 IP по попыткам:"
top Found
echo
echo "Топ-10 IP по банам:"
top Ban
REMOTE
```

## ошибки

### Failed to access socket path
```
ERROR   Failed to access socket path: /var/run/fail2ban/fail2ban.sock. Is fail2ban running?
```
fail2ban сейчас не работает. Причины две:

1. Еще не успел запуститься: команда выполнена сразу после `restart`. Это не поломка, подождать и повторить:
```
sleep 3
sudo fail2ban-client status sshd
```

2. Упал при старте: в статусе `failed`. Смотреть причину:
```
sudo systemctl status fail2ban --no-pager
sudo journalctl -u fail2ban -n 30 --no-pager
```

### Have not found any log file for sshd jail
Нет файла из `logpath`. На свежих системах логи SSH часто есть только в journald.
```
ls -l /var/log/auth.log
```

Если файла нет, в `jail.local` заменить строку
```ini
logpath = /var/log/auth.log
```
на
```ini
backend = systemd
```

Затем перезапустить:
```
sudo fail2ban-client -t && sudo systemctl restart fail2ban
sleep 3
sudo fail2ban-client status sshd
```

Если ругается на модуль systemd:
```
sudo apt install python3-systemd
```

### забанило самого себя
Зайти через веб-консоль (KVM) хостера или с другого IP, например с мобильного интернета, и снять бан:
```
sudo fail2ban-client set sshd unbanip МОЙ_IP
```
Потом добавить IP в `ignoreip`.

## полезные команды
```
# список забаненных и статистика
sudo fail2ban-client status sshd

# забанить вручную
sudo fail2ban-client set sshd banip IP

# смотреть баны в реальном времени
sudo tail -f /var/log/fail2ban.log
```
