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

## 2026-12-06: repeater health add-on and Caddy config (local test, not installed)
- Michael asked for the map add-on and the Caddy configuration ("ja, mach das add-on und die caddy-konfig"), after deciding that the repeater health service runs on the target platform, not in our cluster.
- `custom/repeater-health.js`: badge with voltage and MCU temperature in nodes list, map popup, live tooltip and live panel; amber/red ring for low/critical; legend line; grey after 48 h; link to the history page of the service.
- `custom/Caddyfile`: CoreScope's default (`:80` → `localhost:3000`) plus `handle_path /health/*` → `repeater-health:8080`. Must be compared with the server's actual Caddyfile before use.
- `custom/start.sh` now adds one script tag per mounted add-on; `docker-compose.snippet.yml` lists the lines per add-on and the `repeater-health` service.
- Tested in a separate browser tab on the live map with the add-on injected and test values for four real repeater names (ok, low, critical, stale) answered by a stub instead of the service: list badges, map popup and ring, live ring, tooltip, panel and legend all shown. Nothing on the server was changed.
- Found during the test: the name cell in the nodes list is `nowrap` with hidden overflow, so a badge beside the name is cut off on narrow screens. The health badge therefore goes on its own line. The naming-scheme badge has the same limit; not changed.

