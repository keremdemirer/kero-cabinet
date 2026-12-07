# Changelog

## 0.27.1

- Change the fixed modular profile to 60 mm drawer steps and 6U capacity: 582 x 552 x 386 mm cases, with 506 x 506 mm drawer interiors and twelve identical 518 x 46 x 12 mm guides. Two cases over a 98 mm base total 870 mm before any worktop.
- Update all drawer geometry, front labels, capacity checks, preview, Gridfinity height guidance and quick-stack placement.
- Upgrade both 40 mm and 50 mm legacy profiles on explicit regeneration/migration, removing whole drawers extending above channel 6 while preserving remaining U counts, start levels, order, placement and open states.

## 0.27.0

- Adopt 50 mm drawer steps and a 7U modular capacity. Cases are 582 x 552 x 376 mm; two cases over a 98 mm base total 850 mm before any added worktop. Preserve the 506 x 506 mm drawer interior and 12 x 12 Gridfinity footprint.
- Use fourteen identical 518 x 36 x 12 mm guide strips per case, with unchanged 14 mm channels and a 2 mm top gap. Update front sizes, box heights, cut-list labels and live Gridfinity height guidance for the new step.
- Upgrade earlier 40 mm modular profiles during explicit regeneration/migration. Preserve surviving drawers' U sizes, starting channels and order; remove whole drawers extending above channel 7. Do not truncate drawers or repack legacy layouts.
- Report planned removals in migration confirmation/result messages, count linked occurrences, preserve placement and surviving open/closed states, and keep one-step undo. Invalid overlapping legacy metadata still blocks preflight. Plugin updates alone do not regenerate or remove model geometry.

## 0.26.8

- Show each modular drawer's inside height, maximum item height below the rim with 2 mm clearance, and maximum Gridfinity height units assuming a 5 mm baseplate and 3.8 mm stacking lip. Keep 40 mm drawer units distinct from 7 mm Gridfinity units; update the guidance when drawer height changes.

## 0.26.7

- Increase modular cases to 9U and 386 mm external height, with nine 40 mm channels and a 9U validated capacity. Preserve 582 x 552 mm footprints and 506 x 506 mm drawer interiors. A two-case stack over 98 mm supports is now 870 mm.
- Existing 8U layouts preserve drawer sizes and start levels on regeneration; cases grow 40 mm and transforms remain fixed. Reposition stacked modules and tops after migration.

- Standardize all modular drawer guides to 518 x 26 x 12 mm, leaving a 2 mm gap below the top panel. Preserve channel positions and drawer dimensions; native cut lists combine all 18 guides per module into one blank-size row. Existing geometry adopts this when regenerated or explicitly migrated.

## 0.26.6

- Apply horizontal module-grid sizing to 98 mm sheet toe kicks, with longitudinal supports and non-overlapping transverse ties at module boundaries. Keep support spacing below 600 mm in both directions.

- Allow one 98 mm torsion box to span a horizontal grid of 1-8 modules in each direction. A 2 x 3 footprint is 1164 x 1656 mm; cases remain fixed at 582 x 552 x 346 mm. Preserve the 12 mm skins/webs and independent placement.

## 0.26.5

- Make the separate modular torsion box 98 mm high, matching toe kick and caster height, with 12 mm skins/webs and 74 mm internal web height. Its placement remains independent.
- Preserve fixed 346 mm, 8U modules. Additional worktops add their own height; do not automatically fit assemblies to 850 mm.
- Update the quick stack helper to create a 98 mm base and two modules at 790 mm total without automatically adding a worktop. Regenerating older torsion objects adopts the new 98 mm height.

## 0.26.4

- Use concise modular cut-list labels such as 1U Drawer Side, 2U Drawer Back and Drawer Guide in HTML, print and CSV. Group shared drawer bottoms and case top/bottom labels without changing quantities, blank sizes or interior-view assembly names. Existing modular objects use saved layout metadata for labels without regeneration.

- Use 12 mm stock for all modular sheet parts, including vertical drawer guides. Enlarge the module, base and worktop width to 582 mm while retaining 552 mm depth, 346 mm case height, eight 40 mm steps and 506 x 506 mm clear drawer interiors for 12 x 12 Gridfinity.
- Widen drawer fronts/bottoms by 12 mm and preserve 2 mm side clearance with 10 mm bottom bearing. Combine all modular sheet pieces under the same 12 mm material in cut lists and sheet packing.
- Regenerating or migrating older modular objects adopts the new profile; neighboring placements need checking after the 12 mm footprint increase.

## 0.26.3

- Show used and available modular U capacity; disable drawer heights exceeding the 8U total and disable Add drawer when full.
- Reflow drawer positions in their current order after height changes, preventing stale channel overlaps in layouts such as 4U + 2U + 1U + 1U. Reject invalid edits without changing the valid draft and recover older overlapping drafts when their heights fit.

## 0.26.2

- Extend Modular top and bottom panels across the complete 570 x 552 mm footprint. Capture the back between the sides and both caps, preserving the inside rear plane and Gridfinity drawer clearance.

## 0.26.1

- Simplify modular drawer cards to one height-in-U dropdown; use up/down arrows for position and neighboring drawer swaps, with cards shown top to bottom.
- Use full-width top and bottom panels in Modular cases, with the sides captured between them. Preserve exterior size, drawer clearance and channel positions.
- Replace repeated per-channel preview rows with one proportional block per drawer, explicit front heights in millimetres, top/bottom labels and clearly marked empty space.

## 0.26.0

- Add an optional Modular mode alongside existing Freeform cabinets: independent 570 x 552 x 346 mm cases, 12 mm stock, frameless inset single-front drawers and 6 mm vertical wood guides.
- Provide 506 x 506 mm clear drawer interiors for a 12 x 12 Gridfinity grid with 1 mm edge clearance. Gridfinity printed profiles/baseplates are not generated.
- Generate all eight 40 mm-pitch channels, including empty positions. Select starting channel and drawer height steps, move drawers up/down, and reject overlapping occupied ranges.
- Create separate 98 mm sheet toe kicks or representative ZET 75 mm caster sets and 60 mm torsion worktops. A quick bench action places a base, two independent modules and a top at 850 mm total height in one undo operation.
- Keep shared sheet stock, native cut lists, linked-copy editing, explicit migration and sliding interior view working with modular objects. Existing freeform geometry and behavior stay opt-in and unchanged.
- Add modular geometry, Gridfinity fit, occupancy, saved editor state, reporting and migration checks. Native SketchUp visual verification is pending.

## 0.25.4

- Move sheet usage and cost summaries above the cut-list Parts table, with placement diagrams after the parts.
- Use the same order in print/PDF output without duplicating summaries. CSV part export is unchanged.


## 0.25.3

- Build a closed four-sided sheet-stock toe kick when the timber support frame is disabled, using cabinet material and case thickness.
- Add full-height front-to-back support panels at bay boundaries and a maximum 600 mm center spacing; merge nearby front/rear boundaries on double-sided cabinets.
- Count all plinth parts in cut lists, sheet layouts and pricing. Preserve total height, default timber-frame behavior, No base, Casters and zero-toe behavior.
- Existing cabinets adopt the new sheet plinth when regenerated or explicitly migrated.


## 0.25.2

- Choose one cabinet sheet material in Build for casework, fronts, drawer boxes, dividers and integrated worktops. Keep individual thickness settings; timber/hardware remain separate.
- Combine equivalent MDF divider, generic Sheet and Worktop Sheet names in cut lists, sheet packing and saved prices without regenerating old models.


## 0.25.1

- Swing interior-view doors around their outward hinge face so adjacent leaves do not overlap at 90 degrees.
- Cover repeated open/close cycles and adjacent doors on front/rear faces, with inset/overlay fronts and framed/frameless cases.


## 0.25.0

- Add per-cabinet torsion box worktops with separate skin/grid materials and thicknesses, total height and maximum grid spacing.
- Subtract the full torsion box height from overall cabinet height on both single- and double-sided cabinets.
- Generate skins, a closed perimeter and non-overlapping butt-jointed grid parts for cut lists and sheet layouts.


## 0.24.1

- Treat default MDF worktops and generic cabinet sheet stock of equal thickness as the same purchased material, with shared definitions for newly generated parts.
- Normalize legacy MDF Worktop Sheet names in native cut lists, price fields and sheet layouts without requiring model regeneration. Preserve part identities and keep named custom materials separate.
- Reuse legacy worktop prices when no generic sheet rate exists; prefer the generic rate when both differ.
- Add material thickness to every sheet diagram heading, including print/PDF output.


## 0.24.0

- Store sheet prices and setup in a durable per-user JSON file outside the plugin directory instead of relying on SketchUp native preference persistence.
- Save through a same-directory temporary file with flush, disk sync, replacement and readback verification. Preserve existing data and show an error for failed writes or corrupt saved files.
- Add price-field autosave, an explicit Save prices button, confirmed save status and an active stock-size/currency profile label. Saved prices survive Cancel and do not require report generation.
- Import readable legacy native records and re-read the current catalog before saving to avoid overwriting newer/deleted inactive profiles from an old prompt snapshot.
- Add real-file, fresh-process persistence tests, failed-write/corruption checks and autosave/reopen coverage. Native SketchUp restart/UI verification remains separate.


## 0.23.5

- Seat the first overlay wood drawer directly on the structural cabinet floor or section divider, removing its extra support-height offset and lower guide pair.
- Preserve the overlay front projection and front gaps; the case panel itself carries the drawer bottom without added shims.
- Trim the bottom frame rail only beneath affected drawer bays and trim a frame rail beneath a floor-seated drawer section to the divider top, preventing opening collisions while retaining door-bay frame height.
- Update guide counts and cut lists; retain inset-front and metal-slide support behavior. Regenerate or explicitly migrate existing cabinets to apply the change.


## 0.23.4

- Align upper wood-runner drawer bottoms with the lower edges of their single structural fronts, removing the repeated 20 mm bottom offset.
- Apply minimum vertical guide height only to fixed guide segments. Retain necessary first-drawer floor/divider support and face-frame clearance.
- Extend guides/backing down to the physical cavity floor behind frame rails and recover available box/organizer height in Fit mode. Saved height caps still apply.
- Preserve channel height, side clearances, section boundaries and metal-slide geometry. Regenerate or explicitly migrate existing cabinets to apply the new geometry.


## 0.23.3

- Omit horizontal divider panels and matching face-frame rails between adjacent drawer-only layout sections, for all sliding systems.
- Reclaim divider/frame allowances while retaining the configured visible front gap and independent section ratios and contents.
- Continue vertical wood guides across consecutive drawer sections without duplicate backing or artificial guide seams.
- Preserve dividers at door/open-shelf boundaries and reflect removed parts in cut lists. Existing cabinets adopt this geometry when regenerated or explicitly migrated.


## 0.23.2

- Set wood drawer box-to-guide clearance to 2 mm per side by default instead of the former indirect 5 mm gap.
- Add an independent 1-5 mm box-clearance setting and calculate bottom overhang automatically. With 6 mm guides and 1 mm bottom edge clearance, overhang is 7 mm and bottom bearing remains 5 mm.
- Recalculate older saved wood overhangs on regeneration, preserving bottom/channel fit while widening the box interior. Metal-slide drawers are unchanged.


## 0.23.1

- Replace horizontal wood ledges with 6 mm vertical guide segments forming channels for the projecting drawer bottom.
- Make channel height follow drawer bottom thickness plus configurable 1-2 mm clearance, default 2 mm (12 mm bottom -> 14 mm channel).
- Fill face-frame setbacks with separately counted backing stock; keep guide segments fixed during opening.
- Reuse the former support-width setting as minimum vertical segment height and validate segment spacing, side-wall clearance and bottom bearing.
- Preserve the single structural front and include guide/backing blanks in cut lists and sheet estimates. Existing wood-runner cabinets adopt this geometry when regenerated or explicitly migrated.


## 0.23.0

- Add optional wood runners using 6 mm horizontal sheet ledges by default, with adjustable support width, bottom overhang and side clearance.
- Use a projecting bottom under the side/back walls and a single structural front, with no duplicate box-front panel in this mode.
- Keep ledges fixed during interior inspection and limit wood-runner preview travel to 45% of box depth.
- Include supports and widened bottoms in cut lists, sheet layouts and material costs; preserve organizers, linked families, mixed sections and double-sided layouts.
- Preserve existing metal-slide defaults and saved configurations. Runner attachments, physical stops and anti-tip retainers are not generated.


## v0.22.1 - 2026-10-31
- Encode sheet settings and price catalogs before writing native preferences, avoiding JSON quote re-evaluation failures observed in SketchUp.
- Verify write success with immediate readback instead of silently claiming prices were remembered.
- Read valid legacy records when modern records do not exist and retain legacy values.
- Reproduce the quote-sensitive preference backend in regression tests and verify nested price records round-trip.

## v0.22.0 - 2026-10-31
- Add per-material/thickness sheet prices and TRY/EUR/USD selection to the separate stock-settings screen.
- Remember rates by material, thickness, physical stock size and currency, preserving inactive profiles and pending edits on successful generation.
- Add unit-price and whole-sheet cost tables plus thickness-level cost totals to reports and Print/PDF output.
- Use integer-cent arithmetic, accept decimal dot/comma, distinguish blank from explicit zero and mark missing/unfitted costs incomplete.
- Verify price persistence, stock/currency isolation, exact costs and printable report totals.

## v0.21.1 - 2026-10-31
- Add a Usage by thickness summary above sheet layouts, including materials, requested parts, net square metres, sheets, waste and not-fitted counts.
- Preserve separate material packing and explicitly distinguish requested area from fitted-only sheet counts.
- Include the summary in browser print/PDF output and verify cross-material totals and oversized parts.

## v0.21.0 - 2026-10-31
- Ask for sheet width/length, kerf, edge trim and rotation in a separate screen before generating either cut-list scope.
- Pack sheet parts by material/thickness with deterministic guillotine heuristics, preserving kerf/trim and flagging oversized pieces as incomplete.
- Show sheet counts, waste and numbered placement diagrams in reports and browser print/PDF views; retain CSV part export.
- Remember successful settings and allow changing stock settings from the report.
- Add Bay Up/Down controls that reorder complete active-face layouts without losing organizers or affecting the opposite face.
- Verify packing invariants, settings/report/print callback flow and editor serialization.

## v0.20.0 - 2026-10-31
- Add double-sided cabinets with independently editable front/rear layouts and separate drawer boxes.
- Share the outer case, base and worktop; separate both faces with a case-stock center partition and adjustable 10-90% front depth share.
- Mirror rear geometry, namespace its parts, preserve organizers/linked families and open rear drawers in the outward direction.
- Lower minimum overall height to 100 mm while retaining stock/base/hardware checks and validating shelf space in shallow layouts.
- Verify dimensions, box separation, front/rear editor state, opening poses and shallow custom cabinets.

## v0.19.1 - 2026-10-29
- Raise cabinet depth to 5000 mm for deep sheet-goods storage layouts.
- Match editor validation and allow integrated/independent worktops up to 5000 mm deep.
- Verify long case panels, dividers, shelves and worktops preserve requested outside dimensions.

## v0.19.0 - 2026-10-29

- Add native cut lists for selected objects or all reachable Kero objects, with grouped stock sizes, preview, printing and CSV export.
- Count linked and nested occurrences independently, preserve transformed dimensions, exclude hardware and reject skewed parts.

## v0.18.0 - 2026-10-29
- Add Migrate all to current version with model-wide scanning of cabinets and independent worktops, including nested containers.
- Preflight every configuration/layout and reject locked or invalid targets before modifying the model.
- Regenerate each linked family once, preserve independent-copy behavior, placements, opening poses and selection.
- Refresh independent worktop stock/version in place without losing instance placement or visibility.
- Use one undo operation with whole-batch abort handling; leave model migration explicit after plugin updates.

## v0.17.1 - 2026-10-29
- Replace hidden-front inspection with physical opening poses: slide complete drawer assemblies forward and swing doors outward.
- Move divider panels and Gridfinity previews with their drawer, using a 90% box-depth preview stroke and 90-degree door swings.
- Restore saved closed transforms exactly, avoiding cumulative drift across repeated toggles and regeneration.
- Convert legacy hidden-front states, preserve linked-family behavior and isolate ordinary copies with pose metadata intact.
- Rename switches to Open and actions to Open all / Close all; document approximate hardware travel and clearance limits.

## v0.17.0 - 2026-10-29
- Add a live Interior view panel with per-door-section and per-drawer Show interior switches.
- Hide selected fronts without moving or deleting geometry; include Show all interiors and Show all fronts actions.
- Preserve view state through regeneration, share it within linked families and isolate ordinary copies.
- Expose the panel in the menu, context menu and cabinet editor, with undoable model changes and reload cleanup.
- Document saved-layout behavior and restoring fronts before exports that omit hidden objects.

## v0.16.1 - 2026-10-29
- Seat every drawer box directly against the rear face of its applied drawer front.
- Remove artificial front gaps and face-frame depth setbacks for side-mount and undermount drawers, including inset and overlay layouts.
- Size both runner families from the clear face-frame opening so forward boxes clear the stiles and horizontal frame rails.
- Recalculate drawer depths and organizers while preserving rear hardware allowances and nominal undermount lengths.
- Verify mating faces, frame clearance, stacked drawers and organizer bounds across frame/front/hardware combinations.

## v0.16.0 - 2026-10-29
- Add independent per-drawer None, Panel dividers and Gridfinity organizers, including stacked sections and linked cabinets.
- Generate removable sheet dividers with weighted compartments, independent stock/height and complementary half-lap grid profiles.
- Plan 42 mm Gridfinity layouts and bins using actual interior dimensions, with alignment, edge-gap reporting and collision/height checks.
- Add model-free fit previews, top views and copy-to-section controls; reject stale preview responses.
- Keep Gridfinity envelopes separate from sheet goods using Hardware classification; no printable mating profiles or STL export.
- Verify organizer geometry, hardware/stock combinations, CutList measurements and editor serialization.

## v0.15.0 - 2026-10-29
- Split Base and Worktop into separate editor tabs.
- Add No base, Timber toe kick and Casters base modes, preserving legacy timber defaults.
- Include the selected base and optional worktop within overall height.
- Add four representative casters with mounting height, wheel diameter, plate inset and front-brake settings.
- Classify caster components as Hardware and verify geometry, linked edits, editor serialization and CutList classification.

## v0.14.0 - 2026-10-29
- Add Create linked copy and Make independent commands with context-menu support.
- Regenerate linked cabinet families from either instance while preserving placement transforms.
- Store shared configuration on the family definition and refresh instance metadata after edits.
- Show a linked-family disclosure in the editor and verify isolation from ordinary copies and detachment.

## v0.13.0 - 2026-10-29
- Reorganize the editor into Size & fronts, Layout, Build, and Base & top tabs.
- Add a persistent dimensions/layout summary, progressive details, conditional worktop/timber fields, and a simpler Apply to model action.
- Reveal hidden invalid fields automatically and support keyboard tab navigation.
- Preserve all saved defaults and verify editor navigation, validation, serialization and layout summaries.

## v0.12.1 - 2026-10-28
- Include integrated worktop thickness within Overall height.
- Shorten case panels, backs, dividers, fronts and interior layouts consistently, and validate available case height after the deduction.
- Preserve independent-worktop behavior and test multiple top thicknesses/construction modes.

## v0.12.0 - 2026-10-28
- Add optional per-cabinet worktops with 30 mm MDF defaults and separate material/thickness/overhang controls.
- Regenerate integrated tops with their cabinet dimensions and preserve shared Worktop Sheet stock definitions.
- Default to disabled on existing cabinets and prevent shared-worktop creation over already integrated tops.
- Verify integrated size changes, overlay depth, material reuse and removal when disabled.

## v0.11.0 - 2026-10-28
- Create independent worktops from adjacent same-height cabinet selections, with 30 mm default thickness, separate material naming and four overhang settings.
- Edit worktop settings without changing the cabinets and reuse separate Worktop Sheet stock definitions.
- Reject mixed-height/depth, rotated, gapped and overlapping runs.
- Verify worktop geometry, stock reuse and original CutList measurement/classification.

## v0.10.0 - 2026-10-28
- Share owned stock component definitions across scaled part instances and cabinets, with thickness-based Sheet materials and dimensional Timber materials.
- Preserve per-instance role names and real geometry, and classify sheets using default CutList material words.
- Remove only unused candidate definitions from an edited cabinet, retaining shared or unrelated definitions.
- Verify geometry regressions and integrate against original installed CutList v4.1.12 measurement/classification code.
- Document stock-name descriptions in CutList and the remaining full-UI export verification step.

## v0.9.0 - 2026-10-28
- Reload installed plugin code automatically after updates without restarting SketchUp.
- Close cabinet editors with update consent, preserve live module/menu callbacks, and avoid duplicate menu registration.
- Add a manual reload command, first-upgrade console activation, and explicit restart fallback on reload failure.
- Verify repeat reloads, unchanged mock model state, old-core transition and failure reporting.

## v0.8.4 - 2026-10-28
- Use a shared gap-centered front grid for overlay stacked section boundaries and uniform drawer fronts.
- Align a 1:3 bottom drawer/upper door layout with the bottom of a four-drawer bank.
- Preserve inset divider allowances and test overlay alignment across frame, back, bottom and gap settings.

## v0.8.3 - 2026-10-28
- Clip each drawer box to its own front interval and section cavity before applying hardware clearances.
- Prevent overlay boxes from shifting into adjacent drawers when Fit available height is selected.
- Verify per-drawer intervals and separation for 2/4 drawers, both height modes, frame choices and three hardware profiles.

## v0.8.2 - 2026-10-28
- Add Fit available height (default) and Limit height drawer box modes with a configurable cap, initially 125 mm.
- Preserve front dimensions and hardware clearances while allowing taller boxes.
- Reject limits below hardware/stock minimums and verify both modes with side-mount/undermount, inset/overlay and face-frame combinations.

## v0.8.1 - 2026-10-28
- Add Auto - longest fitting nominal undermount length while preserving saved manual lengths.
- Replace fixed side-mount rear allowance with adjustable 3-50 mm clearance, default 10 mm.
- Remove unnecessary fixed front setback and preserve required front clearance.
- Test longest-fit selection, manual overrides and rear-clearance dimensions.

## v0.8.0 - 2026-10-28
- Separate side-mount and undermount hardware choices and add a Blum TANDEM 563H geometry reference.
- Compute inner box width from opening minus 42 mm, recess the bottom 13 mm, and reserve 14/6 mm lower/upper clearance.
- Support 12-16 mm sides and selectable nominal drawer lengths with depth validation.
- Document that hook bores, exact notches, grooves and locking hardware are not generated.
- Verify geometry across face-frame choices, stock thicknesses and five nominal drawer lengths.

## v0.7.0 - 2026-10-28
- Replace fixed drawer height limits with selectable side-mount height/side-space profiles referenced to Accuride 2132C and 3832EC.
- Adapt shallow box height to front and cavity space, retaining clearance and bottom-stock checks.
- Add available/required height diagnostics and document manufacturer figures separately from plugin allowances.
- Test sub-60 mm boxes, differing profile minimums, stacked shallow drawers, and invalid hardware choices.

## v0.6.4 - 2026-10-28
- Include overlay fronts within the requested overall depth and shorten the case, internal parts, and toe frame consistently.
- Reserve no front thickness for all-open layouts, including open-only stacked sections.
- Clarify the Overall depth label and verify bounding-box depth across front thicknesses and back modes.

## v0.6.3 - 2026-10-28
- Simplify the cabinet layout editor with direct content buttons, compact section controls, and a schematic preview.
- Show normalized height and width percentages alongside relative ratios.
- Add Drawer + doors, Equal split, and 3 sections presets; hide width ratios for a single bay.
- Disable unavailable removal/movement controls and keep sections visually ordered top to bottom.

## v0.6.2 - 2026-10-28
- Display stacked sections top to bottom to match their physical cabinet positions.
- Move Add section above above the section list, preserving saved geometry order and movement controls.

## v0.6.1 - 2026-10-28
- Dispatch updater downloads through SketchUp native asynchronous HTTP on the UI thread, avoiding reliance on embedded Ruby TLS configuration.
- Retain request objects, time out stalled requests, and ignore late callbacks after completion.
- Report actual SSL, DNS, timeout, HTTP, and invalid-response errors instead of one generic connection message.
- Add mocked native transport and worker/timer integration tests.

## v0.6.0 - 2026-10-28
- Add 2-6 bottom-to-top horizontal sections inside each vertical bay, mixing drawers, doors, and shelves with height weights and reorder controls.
- Generate horizontal divider panels and optional face-frame rails, with section-specific drawer and shelf bounds.
- Add clear numeric field names, submitted values in errors, front-end range/empty checks, and mouse-wheel protection.
- Cover stacked construction combinations, independent neighboring bays, invalid sections, and the reported numeric input values.

## v0.5.1 - 2026-10-28
- Add independent Between sides / Full width bottom construction, including with top/back support rails.
- Raise side-panel starts onto a full-width bottom without changing total height.
- Group top, bottom, and back settings in one card and preserve legacy bottom arrangements.
- Verify 32 combinations of top, back, bottom, panel arrangement, and face-frame settings.

## v0.5.0 - 2026-10-28
- Add independent full-panel/support-rail options for the top and back, with 100 mm rails using case material and thickness.
- Force full-height sides for rail construction and join upper rear rails without overlap.
- Preserve requested depth with internal back rails and retain the solid bottom.
- Add separate drawer box and bottom thickness settings, both defaulting to 12 mm.
- Preserve drawer outer sizes and runner clearances, and cover construction combinations and stock changes in regression tests.

## v0.4.2 - 2026-10-28
- Extend the toe kick front across the full cabinet width to cover the support frame ends.
- Group toe kick height and timber support-frame settings in one Toe kick card.
- Verify full-width coverage and floor-to-case panel height across geometry scenarios.

## v0.4.1 - 2026-10-28
- Include the externally applied back panel within the requested overall depth.
- Shorten case panels, shelves, drawer boxes, and the toe frame accordingly.
- Clarify the depth label and document changed depth semantics for existing cabinets.
- Check overall depth with 3, 6, and 24 mm backs across 27 geometry configurations.

## v0.4.0 - 2026-10-28
- Add a toe kick timber support frame, enabled by default with 50 x 100 mm stock, 100 mm upright.
- Use butt-jointed perimeter and cross rails behind the toe kick front, plus legs for taller toe spaces.
- Add adjustable stock dimensions and a support-frame toggle, and merge defaults when editing older cabinets.
- Verify butt joints, non-overlap, floor contact, and disabled/zero-height cases across 25 geometry configurations.

## v0.3.1 - 2026-10-28
- Recess shelves behind inset doors by the front thickness plus the configured gap.
- Keep shelf rear edges aligned with the case and preserve open-shelf depth.
- Cover frameless and face-frame cases, including thick inset doors, in 20 geometry configurations.

## v0.3.0 - 2026-10-28
- Add public GitHub update checks, startup preferences, verified downloads, and in-place installation with rollback on handled failures.
- Add updater regression tests and a release manifest checked by CI.
- Require a restart after updates; no repeated manual RBZ installation is needed.

## English translation
- Translate all repository documentation, plugin labels, settings, menus, validation errors, and generated part/material names into English.
- Translate geometry test lookups and add an English text regression guard.
- Expand test helper method syntax for compatibility with Ruby 2.6.
- Preserve v0.2.2 geometry, saved parameter keys, and enum values.

## v0.2.2 - 2026-10-28
- Apply the full-width back panel outside the rear of the case.
- Align top, bottom, and shelf rear edges with the side panels.
- Adjust drawer box depth for the external back panel.

## v0.2.1 - 2026-10-28
- Fix downward extrusion caused by reversed ground-plane face normals.

## v0.2.0 - 2026-10-28
- Add full-height side and full-width top/bottom construction options.
- Generate individual parts as separate SketchUp components.
- Focus on OpenCutList use instead of built-in cut list generation.

## v0.1.0
- Introduce parametric casework, bays, doors, drawers, face frames, and a SketchUp HtmlDialog interface.
