# AGENTS.md

## Overview
The catalog of Musica plugins: `entries/<id>.json`, one per plugin, checked by
`tools/check.py` and published as `index.json` on GitHub Pages
(`.github/workflows/publish.yml`), which Musica reads, with a zip of each
plugin kept here. Community plugins' files live in `plugins/<id>/`; Musica's
own (and any kept elsewhere) are a release zip in their own repository,
named by the entry's `download` and `sha256`. Format and rules: `README.md`.

## Checking
```sh
python3 tools/check.py                 # every entry, downloads included
python3 tools/check.py --offline       # fields only
python3 tools/check.py --index site/index.json
```

## Conventions
- `tools/check.py` is shared with the other catalog (`musica-org/plugins`,
  `musica-org/themes`): keep both copies the same. It reads the kind from
  `catalog.json`.
- Python 3.9+, standard library only.
- Read `CONTRIBUTING.md`, especially "AI usage", before every commit, and
  follow it: conventional commits, signed by the agent with its own name.
- Never add entries for demo or test plugins.
