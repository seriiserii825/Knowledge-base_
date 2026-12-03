# Несколько аккаунтов на одном git-хосте (Bitbucket, GitHub)

Сервис определяет аккаунт по SSH-ключу, а SSH выбирает ключ по имени хоста в `~/.ssh/config`. Если оба аккаунта на
одном хосте (`bitbucket.org`, `github.com`), для второго придумывается **алиас** — выдуманное имя хоста
(`bitbucket.org-b`, `github-bludelego`), за которым стоит настоящий `HostName` и свой `IdentityFile`. В URL репо
вместо настоящего хоста пишется алиас.

Отдельный хост (свой Gitea `git.bludelego.com`) — алиас не нужен, см. `g-ssh-multi-account.md`.

## Bitbucket

### Создание ключей

ssh-keygen -f ~/.ssh/sites-bludelego -C "bludelego@gmail.com"

### Добавление ssh
#### start ssh agent
eval `ssh-agent -s`

ssh-add ~/.ssh/sites-bludelego

### Копирование публичного ключа

xclip -sel clip < ~/.ssh/sites-bludelego.pub

### Добавление кода в  ~/.ssh/config file.

Host bitbucket.org
Hostname bitbucket.org
IdentityFile ~/.ssh/id_rsa

Host bitbucket.org-b
Hostname bitbucket.org
PreferredAuthentications publickey
IdentityFile ~/.ssh/sites-bludelego

## GitHub (Bludelego)

Основной SSH-доступ (`git@github.com:`) идёт под `seriiserii825` (ключ `id_rsa`), клиентские репо, где коллаборатор
`Bludelego` (например `Giocoda/soulbook-v2`), — через алиас `github-bludelego` со своим ключом.

> Чужие репо, где ты коллаборатор, не видны во вкладке Repositories профиля — там только свои. Искать через поиск в
> шапке, главную страницу или `gh api 'user/repos?affiliation=collaborator' --jq '.[].full_name'`.

### 1. Ключ и алиас

```bash
ssh-keygen -t ed25519 -C "Bludelego github" -f ~/.ssh/id_ed25519_github_bludelego -N ""

cat >> ~/.ssh/config <<'CFG'

# GitHub Bludelego (клиентские репо). Клонировать: git@github-bludelego:Owner/repo.git
Host github-bludelego
    HostName github.com
    User git
    IdentityFile ~/.ssh/id_ed25519_github_bludelego
    IdentitiesOnly yes
CFG
chmod 600 ~/.ssh/config
```

`IdentitiesOnly yes` запрещает ssh пробовать другие ключи — иначе он может предложить `id_rsa` и зайти под основным
аккаунтом.

### 2. Добавить ключ в аккаунт Bludelego

Через браузер под Bludelego: https://github.com/settings/ssh/new → вставить `cat ~/.ssh/id_ed25519_github_bludelego.pub`.

Или через `gh` (если он залогинен как Bludelego — токену нужен scope `admin:public_key`):

```bash
gh auth refresh -h github.com -s admin:public_key
gh ssh-key add ~/.ssh/id_ed25519_github_bludelego.pub -t "<имя машины>"
```

### 3. Проверить и клонировать

```bash
ssh -T git@github-bludelego        # Hi Bludelego! ...
ssh -T git@github.com              # Hi seriiserii825! ... (основной не задет)

git clone git@github-bludelego:Giocoda/soulbook-v2.git
```

Уже склонированный репо: `git remote set-url origin git@github-bludelego:Giocoda/soulbook-v2.git`.

### 4. Автор коммитов

Ключ отвечает только за то, **кто пушит**. Автор коммита берётся из `user.name`/`user.email` — глобально там
`seriiburduja@gmail.com`, поэтому в репо клиента выставить свои (без `--global`):

```bash
git config user.name "Bludelego"
git config user.email "29862119+Bludelego@users.noreply.github.com"
```

Это noreply-адрес GitHub: `<ID аккаунта>+<логин>@users.noreply.github.com`, ящика за ним нет, он только привязывает
коммиты к аккаунту и скрывает настоящую почту. Свой — https://github.com/settings/emails или
`gh api user --jq '"\(.id)+\(.login)@users.noreply.github.com"'`. Настоящий email тоже можно, если он добавлен в
аккаунт (Settings → Emails), иначе коммиты будут без аватарки и ссылки на профиль.

### Альтернатива: HTTPS через gh

Git настроен брать HTTPS-учётку из `gh` (`credential.https://github.com.helper = !/usr/bin/gh auth git-credential`),
поэтому `gh repo clone Owner/repo` / `https://github.com/...` работает под **активным** аккаунтом `gh`
(`gh auth status`, переключение — `gh auth switch`). Минус: стоит переключить активный аккаунт — и push в клиентский
репо пойдёт не под тем пользователем. SSH-алиас от этого не зависит.
