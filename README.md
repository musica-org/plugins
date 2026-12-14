# Musica plugins

The catalog of Lua plugins for [Musica](https://github.com/musica-org/musica): what Musica will show when you browse for plugins.

**Status:** the catalog is open for entries; browsing and installing from
inside Musica is coming. Until then, each entry's `homepage` says how to
install it by hand.

## How it works
- Community plugins live here: each in `plugins/<id>/`, the plugin's folder
  as it's dropped into Musica, with its entry in `entries/<id>.json` saying
  what it is (name, license, permissions, …). What's reviewed is what's
  here, and every change to it is a pull request.
- On every change, CI checks the entries (`tools/check.py`), packs each
  plugin's folder as a zip (the same files always make the same zip) and
  publishes them with one `index.json` on GitHub Pages:
  `https://musica-org.github.io/plugins/index.json`. That's what Musica reads.
  It's fetched when you open the browse page, and in the background when
  Musica starts and every 30 minutes, to tell you when a plugin you installed
  has an update. Options › updates in Musica turns the background checks off.
- A plugin can also stay in its own repository, published there as a release
  `.zip`: then its entry says where the zip is and gives its sha256, which
  pins the exact zip that was reviewed. Musica's own plugins are listed this
  way, from [musica-org/official-plugins](https://github.com/musica-org/official-plugins).

## Adding your plugin
The easy way: [Musica Plugin Publisher](https://github.com/musica-org/plugin-publisher)
checks your plugin and opens the pull request for you. By hand:

1. Fork this repository and copy your plugin's folder to `plugins/<id>/`
   (see [The plugin's folder](#the-plugins-folder)).
2. Add `entries/<id>.json` (see [The entry](#the-entry)), without
   `download` and `sha256`: they're filled in when it's published.
3. Check it: `python3 tools/check.py entries/<id>.json` (Python 3.9+,
   nothing to install).
4. Open a pull request. CI runs the same check; then someone reviews it. We usually review on weekends or on holiday weekdays.

**Updating** is the same: a pull request changing the files in
`plugins/<id>/` and `version` in the entry. **Removing** your plugin: a pull
request deleting its folder and entry, or open an issue.

## The entry
```json
{
    "id": "my-plugin",
    "name": "My plugin",
    "author": "you",
    "description": "What it does, in a sentence or two.",
    "version": "1.0.0",
    "license": "MIT",
    "homepage": "https://github.com/musica-org/plugins/tree/master/plugins/my-plugin",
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
| `homepage` | yes | Where people read about it and report problems: its folder here, or its own repository. |
| `download` | only if it's not here | Its release `.zip` (`https://`, up to 5 MB). Left out when its files are in `plugins/<id>/`. |
| `sha256` | only if it's not here | That zip's checksum: `sha256sum my-plugin.zip`. |
| `musica` | yes | The oldest Musica version it works with. |
| `api` | yes | The plugin API it's written for, as in its `plugin.json`. |
| `permissions` | yes | What it may do, as in its `plugin.json`: any of `network`, `library`, `audio`; `[]` for none. |
| `screenshot` | no | An `https://` link to a picture of it. |

## The plugin's folder
`plugins/<id>/` is the plugin's folder as it's dropped into Musica:

```
plugins/
  my-plugin/
    plugin.json
    main.lua
    icon.png      (optional)
    …
```

No hidden files (`.git`, `.DS_Store`, …), no links, up to 20 MB, and up to
5 MB once zipped. A plugin kept in its own repository is a release zip
holding that same folder (`my-plugin.zip` → `my-plugin/plugin.json`, …).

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
