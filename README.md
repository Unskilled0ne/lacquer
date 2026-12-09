> **Moved.** This guard is now `lacquer` in [appsec-gates](https://github.com/Unskilled0ne/appsec-gates), alongside the other application-security guards and an AST scanner. This repository is archived.

# lacquer

**Jinja2 template autoescaping on — reflected XSS in one line of template proven blocked both ways in CI.**

Rendering data into HTML with autoescaping **off** reflects `<script>` straight
into the page — a stored or reflected XSS in one line of template code. Jinja2
does **not** autoescape by default when you build an `Environment` yourself
(unlike Flask's preconfigured one), so this is a common real-world gap. `lacquer`
shows the live `<script>` with escaping off, then shows autoescaping neutralizing
it against the real Jinja2 engine — on every push.

```
render_unsafe("<p>Hello {{ name }}</p>", name="<script>alert(…)</script>")
    ─► <p>Hello <script>alert(…)</script></p>        → XSS (the risk)
render_safe(  same template + value)
    ─► <p>Hello &lt;script&gt;alert(…)&lt;/script&gt;</p>  → ESCAPED
render_safe(  '<a title="{{ t }}">x</a>', t='" onmouseover="…')
    ─► the quote is escaped, no attribute break        → ESCAPED (attribute context)
render_safe(  "<p>Hello {{ name }}</p>", name="Alice")
    ─► <p>Hello Alice</p>                              → OK
```

## How it works

[`lacquer.py`](lacquer.py):

- **`render_safe`** — a Jinja2 `Environment(autoescape=True)`; every `{{ value }}`
  is HTML-escaped, so markup in data becomes inert text.
- **`render_unsafe`** — `Environment(autoescape=False)`, included only to
  demonstrate the XSS in the tests.

In a real template loader prefer `select_autoescape([...])` so `.html`/`.xml`
templates are escaped and, say, plain-text emails are not.

## Run it

Requires Docker. The suite installs the pinned `Jinja2` and runs against the real
engine; no host ports are published.

```bash
bash tests/run_autoescape.sh
```

Expected tail:

```
 lacquer autoescaping: 7 passed, 0 failed
```

## Layout

```
lacquer.py            render_safe (autoescape on) + render_unsafe (the demo)
requirements.txt      Jinja2 pinned
tests/test_lacquer.py the two-way proof (unescaped reflects live script, then escaped; attribute + benign cases)
tests/run_autoescape.sh runs it in a pinned Python image against real Jinja2
.github/workflows/    CI: the autoescaping proof + shellcheck
```

## Limits (what this does and does not prove)

- **Autoescaping is HTML-context by default — other contexts need more.** Data
  placed in a `<script>` block, a URL attribute (`href`), inline CSS, or an
  event handler isn't made safe by HTML-escaping; avoid those sinks, and
  URL-validate links (companion `tether` repo).
- **Never defeat it with `|safe` / `Markup` on untrusted data.** Marking a value
  safe re-opens the hole. Only mark HTML you produced or sanitized (companion
  `launder` nh3 repo).
- **Don't render user-controlled *templates*.** Autoescaping protects data in a
  trusted template; letting users supply the template string is SSTI, a different
  bug (companion `inert` repo).
- **`render_unsafe` is a teaching device** that must never ship.

## License

MIT — see [LICENSE](LICENSE).
