# Maintained Retail fixes

Branch: `fixes/retail-local-patches`

Base: upstream `master` at `1b6a2e6f6d7021c0aa2017dff34180050fc935be`.
Installed package: `Details.20261015.15339.172` (Retail interface 120105).

## Changes

1. Upstream now clears old anchors in `frames/window_switch.lua` before positioning the shared
   switch window against another meter window. Addresses the reported anchor
   family connection error, including the tutorial and segment paths.
2. `frames/window_breakdown_midnight/section_players.lua`: check both selected
   identity values and row identity values for secrecy before branching on or
   comparing them. Addresses the reported secret-string comparison error.
3. `plugins/Details_EncounterDetails/frames_summary.lua`: collect all group-player
   damage-taken rows and sort the local summary array descending. The old code
   called `RefreshWindow` with an empty table just to sort its actor container.
   Retail's Blizzard-meter path treats that table as a window and attempts to
   call the missing `GetMode` method. Removing the early loop break also avoids
   assuming that the source container has already been sorted group-first.
   Interrupts and dispels now also aggregate directly instead of calling
   `atributo_misc:RefreshWindow` with an empty instance. Their loops filter group
   players individually, so an earlier NPC does not truncate the results.

## Validation and limits

- These three source files match the user's locally patched addon files.
- `git diff --check` passes.
- The user previously confirmed that the restricted-value breakdown fix worked
  after a reload; data access also depended on leaving the instance.
- The anchor fix and the new Encounter Summary fix still require explicit
  in-game regression confirmation. No automated WoW runtime test was performed.
- The summary fix does not recover data missing from the combat container, or
  establish that every feature of the old Encounter Details plugin works under
  Midnight's combat-data restrictions.
- Regression checks: open the switch menu on different windows; open breakdowns
  after combat and after leaving an instance; open Encounter Summary after a
  boss fight; confirm damage-taken rows are descending and include group members
  even when NPCs appear earlier in the source actor list.

## Maintaining and installing

Keep all local changes, including these notes, on `fixes/retail-local-patches`.
Keep the fork's `master` clean: it mirrors `Tercioo/Details-Damage-Meter:master`
and must not receive local fixes. Git remotes are `origin` for our fork and
`upstream` for Tercioo's repository.

When updating (on request, not on an automatic schedule):

```sh
git fetch upstream
git switch master
git merge --ff-only upstream/master
git push origin master
git switch fixes/retail-local-patches
git merge master
# Review conflicts and validate the fixes before publishing.
git push origin fixes/retail-local-patches
```

If `master` cannot fast-forward, investigate the divergence instead of resetting
or force-pushing. Merge our updated `master` into the fixes branch as needed;
never merge the fixes branch into `master`. Retest the cases above.

Do not replace the whole live AddOns directory with this raw
source checkout: `.pkgmeta` moves the bundled plugin directories during packaging.
For these fixes, the installed paths are:

| Source path | Installed path under Interface/AddOns |
| --- | --- |
| frames/window_switch.lua | Details/frames/window_switch.lua |
| frames/window_breakdown_midnight/section_players.lua | Details/frames/window_breakdown_midnight/section_players.lua |
| plugins/Details_EncounterDetails/frames_summary.lua | Details_EncounterDetails/frames_summary.lua |

Retain backups before deployment. CurseForge updates can overwrite local fixes.
No saved variables, account information, characters, or personal macros are
included in this branch.
