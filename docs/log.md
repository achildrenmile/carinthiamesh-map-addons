# Log

Changes to the add-on on map.carinthiamesh.com. Times in UTC.

## 2026-12-05

| Time | Change | Version |
|---|---|---|
| 10:42 | Add-on installed: `custom/` copied to the server, three lines added to `docker-compose.yml` (backup taken first), container recreated. Badge in the nodes list, rule by name only (list `OFF`). | v1 |
| 10:48 | Map view: dashed outline on markers, badge in popups. No restart. | v2 |
| 10:54 | Live view: outline on markers, note in tooltip, badge in node panel. No restart. | v3 |
| 13:28 | Rule widened: every fixed node located in Carinthia whose name does not start with `AT-<plate code>`, decided by coordinates. The script now loads the node list once per page load. | v4 |
| after 13:28 | Wording changed to "Nicht im Bezirksschema: bitte Namen anpassen". | v5 |
| 15:05 | Colours follow CoreScope's theme: amber on dark, darker orange (`#b45309`) on light, because amber was hard to see in light mode. | v6 |
| 15:11 | Warning sign ⚠ at the corner of marked markers, short badge "⚠ Name anpassen" in the nodes list (full text stays in popup, tooltip and panel), one line in the live view legend. | v7 |
| | Files moved into this repo. v5 is the first version kept here; older versions exist only as copies on the server. | |

Checked after each step on the live site: nodes list, map and live view in a fresh browser tab,
and `tools/check-rule.js` (18 nodes marked on 2026-12-05).

## Decisions

- **Loaded from outside instead of a fork.** CoreScope changes quickly; a fork touching
  `map.js` and `live.js` would need merge work at every update. The add-on needs none, at the
  price that a markup change upstream can silently switch the marks off.
- **Only Carinthia is checked.** Other regions on the map use other schemes (a federal state
  field, no district field, Vienna's district numbers). A map-wide rule would mark far more
  nodes than intended.
- **Only fixed nodes.** Companions move and are named freely.
- **Case does not matter, and neither does what follows the district code.** Only
  `AT-<district>` at the start counts.
- **Mark, do not hide.** See the README.

## Open

- Propose a configurable name rule upstream in CoreScope, so the add-on is no longer needed.
- Run `tools/check-rule.js` automatically after CoreScope updates.
- Cover the node detail page.
- Refine the outline of Carinthia.
