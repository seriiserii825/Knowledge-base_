# sudoedit: редактировать системные файлы с плагинами

`sudo vim` запускается от root и читает `/root/.vimrc`, поэтому открывается без плагинов.
`sudoedit` открывает временную копию файла от своего пользователя, а после выхода записывает её обратно с правами root.

## настроить редактор

### bash
```bash
echo 'export EDITOR=vim' >> ~/.bashrc
source ~/.bashrc
```

### zsh
```zsh
echo 'export EDITOR=vim' >> ~/.zshrc
source ~/.zshrc
```

## использовать
```
sudoedit /etc/nginx/nginx.conf
sudo -e /etc/nginx/nginx.conf
```

## если открывается не vim
У `SUDO_EDITOR` наивысший приоритет.

### bash
```bash
echo 'export SUDO_EDITOR=vim' >> ~/.bashrc
source ~/.bashrc
```

### zsh
```zsh
echo 'export SUDO_EDITOR=vim' >> ~/.zshrc
source ~/.zshrc
```

## файл уже открыт обычным vim без прав на запись
```
:w !sudo tee % > /dev/null
```
