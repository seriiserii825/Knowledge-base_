## contact form 7 textarea rows / height

Size is set as `cols x rows` in the tag:

```
[textarea* your-message x4 placeholder "Messaggio"]
```

- `x4` → `rows="4"` (cols stays default 40)
- `40x4` → `cols="40" rows="4"`

If height doesn't change — theme CSS sets `height` / `min-height` on textarea (check DevTools → Computed → `height`). Override:

```css
.form-group textarea { height: auto; }
```
