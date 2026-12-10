### ripgrep (rg)

rg - search in code on my machine (fast, skips .gitignore files)
grep - scripts and servers (rg may be not installed)

### grep -> rg
```
search in folder                        grep -rn "text" .                       rg "text"
only php                                grep -rn --include="*.php" "text" .     rg -t php "text"
by mask                                 grep -rn --include="*.vue" "text" .     rg -g "*.vue" "text"
skip dir                                grep -rn --exclude-dir=dist "text" .    rg -g '!dist' "text"
a or b                                  grep -rnE "a|b" .                       rg "a|b"
files without match                     grep -rL "text" .                       rg --files-without-match "text"
fixed string, no regex                  grep -rnF "add_action(" .               rg -F "add_action("
no line number                          grep -r "text" .                        rg -N "text"
no line number, no file name            grep -rh "text" .                       rg -NI "text"
```

### same flags
```
-i -v -w -l -c -o -F -P -A N -B N -C N
```

### careful
```
-r - replace in output, NOT recursive   rg -r "new" "old" (files are not changed)
     don't write rg -rn "text"          shows "n" instead of the found text
( ) { } - special chars, use -F         rg -F "add_action("
```

### not found? rg skips hidden files and .gitignore
```
--hidden - + hidden files (.env)        rg --hidden "text"
-u - + ignored files                    rg -u "text"
-uu - + ignored + hidden                rg -uu "text"
-uuu - + ignored + hidden + binary      rg -uuu "text"
--no-config - + dirs from config (see below)  rg --no-config -uuu "text"
```
.gitignore works only inside a git repo, for other folders use config

### config
```
# ~/.zshrc
export RIPGREP_CONFIG_PATH="$HOME/.config/ripgrep/config"

# ~/.config/ripgrep/config
--glob=!node_modules
--glob=!vendor
--glob=!dist
```
