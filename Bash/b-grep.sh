### rg / grep

### search where
```
rg                                  grep                                      # what
----------------------------------- ----------------------------------------- ------------------------------
rg "text"                           grep -r "text" .                          # recursive
rg -L "text" ~/.config              grep -R "text" ~/.config                  # recursive + follow symlinks
rg -g "*.md" "text"                 grep -r --include="*.md" "text" .         # only these files
rg -g '!*.log' "text"               grep -r --exclude="*.log" "text" .        # skip these files
rg -g '!dist' "text"                grep -r --exclude-dir=dist "text" .       # skip dir
```

### match
```
rg                                  grep                                      # what
----------------------------------- ----------------------------------------- ------------------------------
rg -i "text" file                   grep -i "text" file                       # case insensitive
rg -w "cat" file                    grep -w "cat" file                        # whole word
rg -x "done" file                   grep -x "done" file                       # whole line
rg -v "#" file                      grep -v "#" file                          # invert (lines without match)
rg -e "foo" -e "bar" file           grep -e "foo" -e "bar" file               # several patterns
rg -f patterns.txt file             grep -f patterns.txt file                 # patterns from file
rg "foo|bar" file                   grep -E "foo|bar" file                    # extended regex (| + ? {})
rg -F "a.b*c" file                  grep -F "a.b*c" file                      # fixed string, no regex
rg -P "\d{3}" file                  grep -P "\d{3}" file                      # perl regex (\d, lookahead)
```

### output
```
rg                                  grep                                      # what
----------------------------------- ----------------------------------------- ------------------------------
rg -n "text" file                   grep -n "text" file                       # line number (rg: default in terminal)
rg -l "text"                        grep -rl "text" .                         # only files with match
rg --files-without-match "text"     grep -rL "text" .                         # only files without match
rg -c "text"                        grep -rc "text" . | grep -v ':0$'         # count per file, no :0
rg -o "[0-9]+" file                 grep -o "[0-9]\+" file                    # only matched part
rg -I "text"                        grep -rh "text" .                         # no file names
rg -H "text" file                   grep -H "text" file                       # always file names
rg -m 1 "text" file                 grep -m 1 "text" file                     # stop after N matches
rg -q "text" file && echo found     grep -q "text" file && echo found         # quiet, only exit status
rg --no-messages "text" *           grep -s "text" *                          # no "No such file" errors
rg --color=auto "text" file         grep --color=auto "text" file             # highlight
```

### context
```
rg                                  grep                                      # what
----------------------------------- ----------------------------------------- ------------------------------
rg -A 2 "text" file                 grep -A 2 "text" file                     # N lines after
rg -B 2 "text" file                 grep -B 2 "text" file                     # N lines before
rg -C 1 "text"                      grep -r -C 1 "text" .                     # N lines before and after
```

### regex
```
rg                                  grep                                      # what
----------------------------------- ----------------------------------------- ------------------------------
rg "^#" file                        grep "^#" file                            # ^ - start of line
rg "done$" file                     grep "done$" file                         # $ - end of line
rg "c.t" file                       grep "c.t" file                           # . - any character
rg "[0-9]" file                     grep "[0-9]" file                         # [a-z] - range
rg "[^a-z]" file                    grep "[^a-z]" file                        # [^a-z] - not in range
rg "\bun" file                      grep "\<un" file                          # word starts with
rg "ing\b" file                     grep "ing\>" file                         # word ends with
rg "ab*c" file                      grep "ab*c" file                          # * - 0 or more
rg "cat|dog" file                   grep -E "cat|dog" file                    # a or b
```

### ( ) - group
```
rg                                  grep                                      # what
----------------------------------- ----------------------------------------- ------------------------------
rg "(cat|dog)s" file                grep -E "(cat|dog)s" file                 # cats or dogs
rg "^(GET|POST) /" file             grep -E "^(GET|POST) /" file              # line starts with GET / or POST /
rg "(ab)+" file                     grep -E "(ab)+" file                      # ab, abab, ababab
rg "colou?r(ed)?" file              grep -E "colou?r(ed)?" file               # optional part
rg -P "\b(\w+) \1\b" file           grep -P "\b(\w+) \1\b" file               # repeated word: the the
```

### ( ) - literal, find the brackets themselves
```
rg                                  grep                                      # what
----------------------------------- ----------------------------------------- ------------------------------
rg "foo\(" file                     grep "foo(" file                          # literal (
rg -F "foo()" file                  grep -F "foo()" file                      # literal, no escaping
```

```
                                    group        literal
----------------------------------- ------------ ------------
rg, grep -E, grep -P                ( )          \( \)
grep (no flags)                     \( \)        ( )

# always quote the pattern, or the shell will parse ( ) itself
```

### [ ] vs ( )
```
[ ] - ONE char from the set         ( ) - several chars as one unit
----------------------------------- -----------------------------------------
[abc] = [cba]  order not important  (abc) != (cba)  order important
[ab]   or between chars, no |       (cat|dog)  or between words, with |
[a-z]  range                        (a-z)  no range, literal text a-z
[^0-9] not in set                   no negation
[ab]+  repeat any char of the set   (ab)+  repeat the whole group
works in grep without -E            needs grep -E or \( \)
```

```
rg                                  grep                                      # what
----------------------------------- ----------------------------------------- ------------------------------
rg "[cat]" file                     grep "[cat]" file                         # one char: c or a or t
rg "(cat)" file                     grep -E "(cat)" file                      # the sequence cat
rg "gr[ae]y" file                   grep "gr[ae]y" file                       # gray or grey
rg "gr(a|e)y" file                  grep -E "gr(a|e)y" file                   # same, but longer
rg "[ab]+" file                     grep -E "[ab]+" file                      # a, b, abba, bbb
rg "(ab)+" file                     grep -E "(ab)+" file                      # ab, abab
rg "[cat|dog]" file                 grep "[cat|dog]" file                     # mistake: one char of c a t | d o g
```

### examples
```
rg                                  grep                                      # what
----------------------------------- ----------------------------------------- ------------------------------
rg -n "text"                        grep -rn "text" .                         # recursive with line numbers
rg -li "text"                       grep -rli "text" .                        # file names, case insensitive
ps aux | rg -v rg | rg nginx        ps aux | grep -v grep | grep nginx        # filter command output
rg -v "^$" file                     grep -v "^$" file                         # remove empty lines
rg -v '^#|^$' file                  grep -v "^#" file | grep -v "^$"          # config without comments
```
