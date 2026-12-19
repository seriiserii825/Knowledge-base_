# SSH: ключи, config и доступ к GitHub с сервера

Команды одинаковы для bash и zsh. Вход на сервер с нуля по шагам: `02.vps-server-ssh-keys.md`.

## создать ключ
```
ssh-keygen -t ed25519 -f ~/.ssh/ИМЯ_КЛЮЧА -C "комментарий"
```
Без `-f` спросит имя файла, по умолчанию `id_ed25519`. Существующий ключ не перезаписывать.

## скопировать ключ на сервер
```
ssh-copy-id -i ~/.ssh/ИМЯ_КЛЮЧА.pub user@remote-host
```

Или вручную, если нет `ssh-copy-id`:
```
cat ~/.ssh/ИМЯ_КЛЮЧА.pub | ssh user@remote-host 'mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys'
```

Если ключ не принимается, проверить права на сервере:
```
chmod 700 ~/.ssh
chmod 600 ~/.ssh/authorized_keys ~/.ssh/config
```

## что лежит в ~/.ssh

| файл | зачем |
|---|---|
| `ИМЯ` (без `.pub`) | приватный ключ, никому не показывать |
| `ИМЯ.pub` | публичный ключ, его добавляют на сервер или в GitHub |
| `authorized_keys` | кому можно входить на этот сервер; удалишь свой ключ, потеряешь доступ |
| `config` | какой ключ для какого хоста использовать |
| `known_hosts` | отпечатки известных серверов |

## узнать, какой ключ для чего в GitHub
```
cat ~/.ssh/config

for k in ~/.ssh/*.pub; do
  echo "== $k"
  ssh -F /dev/null -i "${k%.pub}" -o IdentitiesOnly=yes -T git@github.com
done
```
`-F /dev/null` отключает config, чтобы проверялся именно этот ключ.

- `Hi ЛОГИН!`: ключ аккаунта, доступ ко всем репозиториям
- `Hi ЛОГИН/РЕПО!`: deploy key, доступ только к этому репозиторию
- `Permission denied`: в GitHub ключ не добавлен

## ключ аккаунта или deploy key

| | ключ аккаунта | deploy key |
|---|---|---|
| доступ | все репозитории, pull и push | один репозиторий, push только с `Allow write access` |
| где добавить | профиль → Settings → SSH and GPG keys | репозиторий → Settings → Deploy keys |
| если сервер взломают | доступ ко всем репозиториям | только к одному |

Один и тот же ключ нельзя добавить в два места: ни в два репозитория, ни в репозиторий и аккаунт.

## какой ключ берет GitHub: ~/.ssh/config
```
Host github.com
  HostName github.com
  User git
  IdentityFile ~/.ssh/id_ed25519_github
  IdentitiesOnly yes
```
Блок `Host github.com` должен быть один. Проверить, какой ключ используется:
```
ssh -T git@github.com
```

## ошибка: Repository not found при git clone
```
ERROR: Repository not found.
fatal: Could not read from remote repository.
```
Репозиторий есть, но приватный, а ключ к нему доступа не имеет. Часто в config для `github.com` указан deploy key от другого репозитория: `ssh -T git@github.com` отвечает `Hi ЛОГИН/ДРУГОЙ_РЕПО!`.

Поменять ключ в config на ключ аккаунта:
```
cp ~/.ssh/config ~/.ssh/config.bak
sed -i 's/СТАРЫЙ_КЛЮЧ/id_ed25519_github/' ~/.ssh/config
ssh -T git@github.com
```
Должно ответить `Hi ЛОГИН!`, без имени репозитория. Потом повторить `git clone`.

Если не помогло, проверить имя репозитория в адресе.

## коммиты с сервера
```
git config --global user.name "ИМЯ"
git config --global user.email "EMAIL"
git config --global pull.rebase true
```
Перед правкой `git pull`, после правки `git push`.

## настройки самого SSH-сервера
- запретить вход под root: `03.vps-disable-root.md`
- сменить порт: `04a.vps-server-change-port.md`
- 2FA: `03b.vps-ssh-2fa.md`
- баны за подбор пароля: `fail2ban.md`
