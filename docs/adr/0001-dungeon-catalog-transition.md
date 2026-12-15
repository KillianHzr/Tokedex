# Move players to the reworked dungeons with a one-way per-player toggle

Status: Accepted
Date: 2026-12-11

## Context

The dungeon rework replaces the whole catalog. Players hold progress in the current dungeons (wins, captured bosses, secrets, opened dungeons, expeditions history), and an expedition can be running when the rework ships. The app has to carry both catalogs for a while without confusing the Dungeons tab, and without letting two catalogs share one set of progress.

## Decision

- **One toggle per player, one way.** Each player moves from the Legacy Dungeons to the new dungeons by a toggle at the top of the Dungeons tab, after a confirmation. There is no way back. The tab shows a single catalog at a time. We chose this over showing both catalogs side by side.
- **Where a player starts.** A player with at least one win in a Legacy Dungeon starts on the Legacy Dungeons, with the toggle. A player with none starts on the new dungeons and never sees the toggle. The toggle is disabled while an expedition runs in a Legacy Dungeon.
- **Closing date.** The Legacy Dungeons close on a date written in the release and shown next to the toggle. After it the toggle disappears, everyone is on the new dungeons, and no one can start on the Legacy Dungeons. An expedition running on that date ends normally.
- **The new dungeons start from zero, with no compensation.** Nothing earned in the Legacy Dungeons opens or ticks anything in the new ones: not wins, not defeated or captured bosses, not secrets, not opened dungeons. Players keep everything they earned (Pokémon, Battle Forms, eggs, items, Keys). Conditions that look for a boss by species read the new dungeons only.
- **The Cinnabar Lab is a Legacy Dungeon.** The Lab is no longer shared by the two catalogs: the current one stays on the Legacy Dungeons only, frozen and closed with them, and the new dungeons get a Fusion Dungeon of their own. This revises the first plan, where the Lab crossed the transition as it was, like the challenges and the hideouts.
- **Legacy history rows are forgotten when the Legacy code is removed.** The Legacy code leaves in a release after the closing date. Decoding the saved expeditions history already drops the rows whose dungeon no longer exists, so no separate history is kept and the Legacy Dungeon names do not stay for display.
- **Deliberate departure from the 2026-11-25 decision to keep the whole history.** Killian, the owner, chose that day to keep every expedition in the history. This decision revises it knowingly: it is the owner's own choice, taken again with the cost in view, and not an oversight.

## Consequences

- Two catalogs coexist in the code only until the Legacy code is removed; the progress of each is never mixed.
- The switch is irreversible, so it needs a confirmation that names the closing date.
- The expeditions history loses its Legacy rows at removal. A contributor who finds old history missing on a later release should read this as intended.
- An expedition still running when the Legacy code is removed ends as an abandon: the loot of the floors crossed is kept, with no win and no Key given back.
