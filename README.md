# carinthiamesh-map-addons

Add-ons for the CarinthiaMesh map (https://map.carinthiamesh.com), which runs
[CoreScope](https://github.com/Kpa-clawbot/CoreScope). The add-ons are loaded from outside;
the CoreScope image itself stays unchanged.

## Naming scheme check (live since 2026-12-05)

Fixed nodes (repeater, room server) should be named `AT-<Bezirkskennzeichen>-<Name>`,
for example `AT-SP-Goldeck` (scheme: https://meshcore.at/#node-naming).

A node is marked if

- it is a repeater or room server located in Carinthia (coordinates inside the rough outline
  `POLY` in the script) and its name does not start with `AT-<Austrian plate code>`, or
- its name starts with `AT-` followed by one of the values in the list `OFF` at the top of the
  script. These are second name fields that are in use but are not district codes; they are
  matched by name so that nodes without coordinates are covered too.

Names with another country prefix (`SI-`, `IT-`, ...) are never marked. Upper and lower case
does not matter, and neither does what follows the district code.

Where the mark appears:

- Nodes list: short badge "⚠ Name anpassen".
- Map: dashed outline with a small ⚠ at the marker's corner; the popup carries the full badge
  "⚠ Nicht im Bezirksschema: bitte Namen anpassen".
- Live view: the same outline and ⚠ on the marker, the full text in the hover tooltip and in
  the node panel, and one line in the legend ("Gestrichelt — Name nicht im Bezirksschema").

Badges link to https://wiki.carinthiamesh.com/repeater-setup. Colours follow CoreScope's
theme: amber on dark, darker orange on light. Orange and not red on purpose: the mark is a
request, not a fault.

Not covered: the node detail page under Nodes; markers hidden inside a cluster bubble until
zoomed in.

## How it works

CoreScope has no plug-in interface, so the add-on is a single browser script that is loaded
after CoreScope's own scripts and changes nothing on the server side:

1. `start.sh` runs as the container's entrypoint. It appends one `<script>` tag to the
   `index.html` that ships in the image and then starts CoreScope's normal entrypoint. Because
   it patches whatever version is in the image, a CoreScope update does not remove it.
2. The script fetches the node list once (`/api/nodes?limit=5000`) and builds the set of
   off-scheme names: role repeater or room, coordinates inside `POLY`, name not matching
   `AT-<plate code>`, no other country prefix.
3. Nodes list and live node panel: a `MutationObserver` watches the page and adds the badge
   next to matching names.
4. Map and live markers: the script wraps Leaflet's `L.Marker.prototype.bindPopup`,
   `bindTooltip` and `_initIcon`. When CoreScope binds a popup or tooltip for a matching node,
   the badge or note is added and the marker icon gets the class `cm-off-schema`. Markers
   created before the node list has arrived are queued and updated afterwards.

Everything is wrapped in `try`/`catch`: if something does not fit, the mark is missing, but
CoreScope keeps working.

## Changing the rule

- Other second fields to mark by name: edit `OFF`.
- Another region: replace `POLY` (list of `[lon, lat]` points) and, outside Austria, `CODES`
  and the country prefix in `nameOk` and `foreign`.
- Wording and link: `LABEL`, `SHORT`, `LEGEND`, `TIP`, `URL`.

After a change run `node --check custom/schema-badge.js` and `tools/check-rule.js`, then copy
the file to the server.

## Files

| File | Purpose |
|---|---|
| `custom/schema-badge.js` | The add-on. Served as `/schema-badge.js`. |
| `custom/start.sh` | Container entrypoint wrapper: adds one script tag to the image's own `index.html`, then runs the normal entrypoint. |
| `docker-compose.snippet.yml` | The three lines added to the server's compose file. |
| `tools/check-rule.js` | Runs the rule against the public node list and checks that the page loads the script. |
| `docs/log.md` | What was changed, when, and why. |

## How it is installed

In the directory on the map server that holds CoreScope's `docker-compose.yml`:

1. Copy `custom/` there.
2. Add the lines from `docker-compose.snippet.yml` to the `corescope` service
   (back up `docker-compose.yml` first).
3. `docker compose up -d` (recreates the container, a few seconds of downtime).

Changing only `schema-badge.js` afterwards needs no restart: the file is served from disk
with `no-cache`. Write it in place (`cat new > custom/schema-badge.js`), do not replace the
file, because it is mounted as a single file.

Undo: restore the compose backup and run `docker compose up -d`.

No secrets belong in this repo. The server's own configuration is not kept here.

## Checking after a change or a CoreScope update

```
node tools/check-rule.js https://map.carinthiamesh.com 18
```

Prints the marked nodes and fails if the count differs from the expected one or the page no
longer loads the script. It does not check that the marks are drawn: the script hooks into
CoreScope's markup (`table.data-table`, Leaflet marker popups, tooltips with class
`live-tooltip`, `#nodeDetailContent`, `#roleLegendList`), so after a CoreScope update also look at the nodes
list, the map and the live view once.

## Known limits

- The outline of Carinthia is rough. A node standing right on the border can fall on either side.
- The script loads `/api/nodes?limit=5000` once per page load (about 1 MB).
- If CoreScope changes its markup, marks silently stop appearing. The map itself is not affected.

## Why a mark and not a block

The scheme only helps if most nodes follow it: the name then tells where a node stands. The
mark does not hide or block anything. It tells the operator what to change and links to the
instructions. Once the node advertises a matching name, the mark is gone.

## Contact

Michael Linder, OE8YML. Wrongly marked node or a question about the rule: open an issue here.

## Licence

MIT, see [LICENSE](LICENSE).
