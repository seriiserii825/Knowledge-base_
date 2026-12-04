## arch
yay -S browserpass-chrome

# download browserpass-linux64-3.1.0.tar.gz
https://github.com/browserpass/browserpass-native/releases
https://github.com/browserpass/browserpass-native/releases/download/3.1.0/browserpass-linux64-3.1.0.tar.gz

# First, import the public key using any of these commands:
curl https://maximbaz.com/pgp_keys.asc | gpg --import
curl https://keybase.io/maximbaz/pgp_keys.asc | gpg --import
gpg --recv-keys 56C3E775E72B0C8B1C0C1BD0B5DB77409B11B601

# Unpack the archive.
# IMPORTANT: replace XXXX with OS name depending on the archive you downloaded, e.g. "linux64"
cd browserpass-XXXX
make BIN=browserpass-XXXX configure      # Configure the hosts json files
sudo make BIN=browserpass-XXXX install   # Install the app

# install app
go to
<!-- /usr/local/lib/browserpass/  -->
cd /usr/lib/browserpass
sudo make hosts-chrome-user
<!-- make hosts-vivaldi-user -->

# install browser extenstion
browserpass

# как browserpass находит запись для сайта

Это соглашение browserpass, а не pass: pass просто хранит файлы по путям.

- **сайт** — домен в пути: папка или имя файла. Записи текущего сайта показываются первыми
  - `docs.seriiburduja.org/serii` (папка = сайт, файл = логин)
  - `digital.altuofianco.com` (файл = сайт, логин внутри)
- **пароль** — первая строка файла
- **логин** — строка `login:` (или `username:` / `user:`) в файле; если её нет — имя файла

## логин = имя файла (удобно для нескольких аккаунтов на одном сайте)

pass insert docs.seriiburduja.org/serii
pass insert site.com/work
pass insert site.com/personal

## логин внутри файла (см. gpg-pass-login-in-file.md)

pass edit site.com
<!--
password
login: serii@example.com
-->

## сгенерировать пароль сразу в pass

pass generate docs.seriiburduja.org/anna 20

# HTTP Basic Auth (nginx auth_basic, 401)

browserpass перехватывает окно логина Chrome и открывает свой попап (`popup.html?authUrl=...`) вместо стандартного.
Выбрать запись — он подставит логин и пароль.

- закрыл попап, ничего не выбрав → страница `401 Authorization Required`
- выбрал запись, а попап открылся снова → сервер не принял логин/пароль (повторный 401): неверный пароль в pass
  или на сервере
