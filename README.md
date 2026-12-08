# Musica plugins

The catalog of Lua plugins for [Musica](https://github.com/musica-org/musica): what Musica will show when you browse for plugins.

**Status:** the catalog is open for entries; browsing and installing from
inside Musica is coming. Until then, each entry's `homepage` says how to
install it by hand.

## How it works
- Each plugin lives in its author's own repository and is published there as
  a release `.zip`.
- This repository lists them: one file per plugin in `entries/`, saying what
  it is and where its zip is, with the zip's sha256. The checksum pins the
  exact zip that was reviewed: if the zip changes, the entry no longer
  matches and it isn't offered.
- On every change, CI checks the entries (`tools/check.py`) and publishes
  them as one `index.json` on GitHub Pages:
  `https://musica-org.github.io/plugins/index.json`. That's what Musica reads.
  It's fetched only when you open the browse page, never in the background.

## Adding your plugin
1. Publish the plugin as a `.zip` in a release of your repository (see
   [The zip](#the-zip)).
2. Fork this repository and add `entries/<id>.json` (see
   [The entry](#the-entry)).
3. Check it: `python3 tools/check.py entries/<id>.json` (Python 3.9+,
   nothing to install).
4. Open a pull request. CI runs the same check; then someone reviews it.

**Updating** is the same: publish a new release, then a pull request
changing `version`, `download` and `sha256`. **Removing** your plugin: a pull
request deleting its entry, or open an issue.

## The entry
```json
{
    "id": "my-plugin",
    "name": "My plugin",
    "author": "you",
    "description": "What it does, in a sentence or two.",
    "version": "1.0.0",
    "license": "MIT",
    "homepage": "https://github.com/you/my-plugin",
    "download": "https://github.com/you/my-plugin/releases/download/v1.0.0/my-plugin.zip",
    "sha256": "…",
    "musica": "0.3.0",
    "api": 1,
    "permissions": ["network"]
}
```

| Key | Required | |
|---|---|---|
| `id` | yes | Letters, digits, `.`, `-`, `_`. The entry's file name, and the folder it installs as. Keep it across versions. |
| `name` | yes | As shown in Musica. |
| `author` | yes | You. |
| `description` | yes | Up to 300 characters. |
| `version` | yes | Like `1.2.0`. |
| `license` | yes | An [SPDX id](https://spdx.org/licenses/): `MIT`, `GPL-3.0-or-later`, `CC-BY-4.0`, … |
| `homepage` | yes | Where people read about it and report problems. |
| `download` | yes | The release `.zip` (`https://`, up to 5 MB). |
| `sha256` | yes | The zip's checksum: `sha256sum my-plugin.zip`. |
| `musica` | yes | The oldest Musica version it works with. |
| `api` | yes | The plugin API it's written for, as in its `plugin.json`. |
| `permissions` | yes | What it may do, as in its `plugin.json`: any of `network`, `library`, `audio`; `[]` for none. |
| `screenshot` | no | An `https://` link to a picture of it. |

## The zip
The zip holds the plugin's folder, as it's dropped into Musica, named after
the id:

```
my-plugin.zip
  my-plugin/
    plugin.json
    main.lua
    …
```

Its `plugin.json` must say the same `id`, `version`, `api` and
`permissions` as the entry: people decide whether to install a plugin by
the permissions the catalog shows. The plugin format is Musica's
[`docs/plugins.md`](https://github.com/musica-org/musica/blob/master/docs/plugins.md).

## Rules
- **Open source.** The code is readable, under an open source license, and
  matches the repository the entry links to.
- **Honest permissions.** Ask only for what the plugin needs, and say in
  the description why (e.g. "fetches lyrics from lrclib.net").
- **No tracking, no ads, no surprises.** A plugin that uses the internet
  says where it connects. It never sends the library, listening history or
  anything personal anywhere without saying so up front, and never anything
  unrelated to what it does.
- **No obfuscated or minified code**, and nothing downloaded and run later:
  what's reviewed is what runs.
- Reviewers read the code of every new plugin and every update. A plugin
  that breaks these rules is removed.

## License
The catalog (the entries and the tools) is MIT: see [LICENSE](LICENSE). Each
plugin keeps its own license, named in its entry.
