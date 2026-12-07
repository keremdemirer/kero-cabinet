# Kero Cabinet user guide

[Back to project overview](../README.md)

**A parametric cabinet builder for SketchUp.** Enter dimensions and a bay layout to create an editable cabinet component.

Version: **v0.27.0 (early development)**. The original project reports use in SketchUp 2025. Automated tests use a mock SketchUp API; they are not runtime integration tests.

## Features

- Width, height, depth, panel and back thickness, toe kick, and front gaps
- Full-height sides with top/bottom between them, or full-width top/bottom with sides between them
- Optional face frame and inset or overlay fronts
- 1-6 vertical bays with relative width weights
- Door, drawer (1-8 drawers), and open-shelf bays
- Separate named SketchUp instances sharing stock component definitions
- Edit existing cabinets using their saved parameters
- Full-width back panel applied outside the case
- English interface, validation errors, generated part/material names, documentation, and tests

The plugin includes a simple native cut list: use **Cut list from selection...** or **Cut list from all Kero objects...** in its menu. Both include only Kero-owned wood parts and independent worktops, merge matching material and blank sizes, and offer CSV and printing. The Print button opens a browser print view; use Print / Save as PDF there. Hardware is excluded; hidden parts are included. Selected groups are searched recursively. Each placed instance is counted, including linked copies. Sizes use actual geometry and parent scales; skewed geometry is rejected. This report does not include edge banding or physical grain metadata. Reports are snapshots; reopen after editing the model.

For external output, the project targets **CutList v4.1.12** for the current workflow. Scale-aware measurement and sheet classification have been checked with that extension's original code using mock SketchUp geometry. Full SketchUp UI/PDF output still needs runtime verification. OpenCutList is a different extension and has not been validated for this shared-stock workflow.

## Installation

1. Download the RBZ from the `kero-cabinet-rbz` artifact of a successful GitHub Actions run, or build it locally.
2. In SketchUp, open **Extensions > Extension Manager > Install Extension**.
3. Select `Kero_Cabinet_v0.27.0.rbz` and restart SketchUp.
4. Choose **Extensions > Kero Cabinet > Create new cabinet...**.

To edit a cabinet, select its component and choose **Kero Cabinet | Edit parameters** from the context menu, or **Edit selected cabinet...** from the extension menu.

## Modular system

Select **Design mode > Modular system - 12 x 12 Gridfinity standard** in **Create new cabinet...**. The existing **Freeform cabinet** mode retains its independent dimensions, layouts, materials and hardware settings. Switching between the two modes in a new panel preserves the two layout drafts until Apply; reopening uses the last applied mode. Converting an existing freeform cabinet to Modular intentionally replaces its freeform layout with the fixed modular profile.

The current modular compatibility profile uses only 12 mm sheet stock, including its guides. It is fixed:

| Property | Value |
| --- | --- |
| External case width / depth / height | 582 / 552 / 376 mm |
| Case sides, top, bottom, back | 12 mm |
| Case joints | Full-footprint top and bottom, sides and back between them |
| Drawer front, sides, back and bottom | 12 mm |
| Front construction | Frameless, inset, one structural drawer front |
| Clear drawer width / depth | 506 / 506 mm |
| Gridfinity nominal footprint | 12 x 12 cells, 504 x 504 mm |
| Footprint edge clearance | 1 mm on every side |
| Fixed vertical guide stock | 12 mm; every strip 518 x 36 mm |
| Channel pitch / count / opening | 50 mm / 7 / 14 mm |
| Box-to-guide clearance | 2 mm per side |
| Projecting bottom edge clearance / bearing | 2 mm / 10 mm per side |
| Separate base height | 98 mm |
| Separate torsion box height | 98 mm |

**7U / 50 mm migration:** Earlier modular profiles used 40 mm drawer steps and up to 8U or 9U. Regenerating an old module, opening its parameter editor and applying, or running the explicit migration command adopts the new 50 mm / 7U standard. Remaining drawers keep their U counts and starting channel numbers; their physical height and spacing change to the new pitch. Entire drawers extending above channel 7 are removed automatically, including a drawer taller than 7U. Drawers are not shortened or repacked during migration. The editor explains removed draft drawers; model-wide migration reports the number to remove before its existing confirmation and reports the result afterward. Linked families are rebuilt once and removal totals include each placed family instance. Corrupt or overlapping old metadata still fails preflight rather than being silently repaired. Removed drawers' open states are discarded; surviving drawers keep their own open/closed state even after their assembly names are renumbered. Placement transforms remain fixed, and the whole model migration is one undo operation. An old 386 mm 9U case becomes 376 mm; an older 346 mm case becomes 376 mm. Reposition stacked objects as needed. Updating plugin files alone does not change geometry.

**Drawer positions:** The preview shows each drawer once as a proportional block, with its front height in millimetres. Empty space is shown separately; the diagram reads top to bottom like the cabinet. Channel 1 is the lowest channel. Choose a height of 1-7 U for each drawer (1U = 50 mm); the starting position is managed by the up/down buttons. The panel shows used/available U, disables heights exceeding the 7U total and disables Add drawer when full. Height changes reflow drawers from the bottom in their current order, so 3U + 2U + 1U + 1U fits without stale overlaps. Invalid edits retain the previous valid layout. A 2-step drawer occupies its starting channel and the next channel; occupied ranges cannot overlap or extend above channel 7. All seven physical channels are present even in an empty case. Use the up/down buttons to move a drawer one channel into empty space or swap it with its adjacent neighbor, including neighbors of different heights. Drawer cards read top to bottom like the preview. Remove a drawer row to leave empty space. Matching drawers have identical cut sizes in all matching module cases; their physical positions may differ.

All 14 modular guide strips use the same 518 x 36 x 12 mm blank. The uppermost guides stop 2 mm below the top panel; the channel grid and drawer clearances are unchanged. Regenerate existing modules to update their guide blanks. The lowest channel rests on the structural floor. Other channels are formed between fixed vertical guide segments. Channel bottoms are 12 + 50 x (channel - 1) mm above the case bottom. Visible fronts start 1 mm above their drawer bottom, are 50 x steps - 2 mm high, and use 2 mm gaps between adjacent drawers. Drawer walls provide 50 x steps - 15 mm of clear internal height above the bottom. Each drawer card shows inside height (50 x drawer U - 15 mm), maximum item height kept 2 mm below the rim, and maximum Gridfinity height units with a 5 mm baseplate and 3.8 mm stacking lip allowance. These are conservative below-rim capacities, not permission to project items into the gap above the drawer walls. For example, a 2U drawer has 85 mm inside height, an 83 mm item limit and room for a 10U Gridfinity bin under these assumptions. Printed profiles vary. The 50 mm cabinet step is not a Gridfinity height unit; check bin, baseplate and top clearance against the chosen drawer height. Gridfinity profiles, printable baseplates and bins are not generated by Modular v1.

**Separate objects:** Choose Module, Toe kick, Casters or Torsion box in **Create** and use **Apply to model**. Each is created independently at the active model context origin. Move/copy modules side by side, stack them or plan a single wall-mounted case. There is no upper/lower module type. Sheet parts participate in native cut lists, sheet layouts and saved-price calculations; caster hardware is excluded. Sticker-friendly Part names use labels such as 1U Drawer Side, 2U Drawer Back and 2U Drawer Front. Common bottoms use Drawer Bottom, fixed guide strips use Drawer Guide, and identical case pieces use Case Side or Case Top/Bottom. Quantities and blank-size grouping remain unchanged. HTML, print and CSV share these labels; existing module reports derive U from saved layout data without regenerating geometry.

**Torsion/toe kick footprint:** Select Torsion box or Toe kick, then set Modules side by side and Modules front to back (whole numbers 1-8). These are horizontal counts, not stack height. A 2 x 3 grid creates one 1164 x 1656 x 98 mm object at the origin; place a torsion box above the modules or a toe kick beneath them. Toe kicks include a recessed front and a butt-jointed support grid at module boundaries, with maximum 600 mm support spacing in both directions. Cases stay fixed. Large skins remain single rectangular blanks; sheet reports mark them unfitted if the chosen stock cannot hold them.

**Quick bench assembly:** In a new object panel, choose a sheet toe kick or caster set under **Quick bench assembly**, then click **Create two-module stack**. It creates three independently editable root components in one undo operation: base at Z = 0, module at Z = 98, and module at Z = 474. The overall top is Z = 850 mm. No worktop or torsion box is added automatically. Place a separate torsion box wherever needed, including on top; it is not restricted to use as a base. A separately added worktop adds its actual thickness to the total height. Module heights stay fixed at 376 mm; there is no automatic 850 mm adjustment. The two modules initially use the displayed drawer layout but are independent. Use linked copies when shared edits are wanted.

The 98 mm caster set uses a representative envelope for ZET 1102 MEB 075 F4: 75 mm wheel diameter, 25 mm wheel width and 65 x 65 mm mounting plate. It adds no mounting deck; the module floor meets the plate at Z = 98 mm. The sheet toe kick uses four butt-jointed panels and a recessed front; it has the same height. The separate 98 mm torsion box uses 12 mm skins and webs with a 74 mm internal web height. Older 60 mm torsion objects adopt 98 mm only when regenerated or explicitly migrated; check their placement. These objects do not include physical fasteners, mounting holes, reinforcement design, wall hangers, stacking connectors or anti-tip/drawer retainers. Actual caster mountings, loads and wall/stack fixings require project-specific detailing. Automated geometry checks do not establish a structural load rating.

Existing modular objects change to the all-12-mm profile only when regenerated or explicitly migrated. This widens their footprint from 570 to 582 mm; check adjacent placements. Fronts and bottoms become 12 mm wider, while clear drawer interiors remain 506 x 506 mm. Regenerate matching modules together; older 6 mm-guide fronts/bottoms do not belong to the new compatibility profile. Existing models stay in Freeform mode unless explicitly changed. Regeneration and the migration command preserve saved modular layouts, placements and interior-view settings. Native SketchUp visual verification remains pending for this release.

## Updates from GitHub

Install v0.27.0 once using the RBZ. Future releases can be installed from
**Extensions > Kero Cabinet > Check for updates...**, without downloading or
installing another RBZ manually. The plugin reloads automatically after an update. Apply or cancel any open cabinet
editor changes before starting: editors close during reload. The model is not
regenerated automatically.

The public `keremdemirer/kero-cabinet` repository requires no token or Git installation.
The plugin checks `main` in the background at startup and offers newer versions.
Disable startup checks under **Update settings...**. Startup network errors stay
quiet; manual checks display errors. Updates always require your confirmation.

Downloads use SketchUp native asynchronous HTTPS, one fixed repository revision,
and SHA-256 verification. Requests time out after 40 seconds. Ruby TLS is used
only outside the native SketchUp transport environment.
Only the three plugin Ruby files listed in `update.json` can be replaced.
Files are staged before replacement; handled installation failures restore the
previous files. Live reload preserves the module and existing menu callbacks. Do not close SketchUp while installation is in progress.
The plugin directory must be writable. Symlink installations are not supported.
The updater does not change existing cabinet geometry or save your open model.
If live reload fails, it reports the failure and requests a SketchUp restart.
Reload plugin now can also load locally installed files without a restart.
Extension Manager version metadata may remain stale until SketchUp restarts;
the cabinet editor and update checks use the active code version.

For each release, increase the version in both Ruby entry files, run
`python3 scripts/update_manifest.py`, test, and commit all files together.
Only version increases are offered; ordinary commits at the same version are
not installed automatically. This is a source updater for this unsigned extension;
it does not preserve Extension Warehouse signatures. Runtime testing in SketchUp
is still required. Future additional plugin assets require an updater migration.

Internal shelves behind inset doors start behind the door back with the configured gap. Their rear edges remain aligned with the case; open shelves keep their original depth.

### First upgrade to live reload

The updater running before v0.9.0 still asks for a restart. After installing this
version using the old updater or Extension Manager, apply/close Kero Cabinet
editors, then run this once in **Window > Ruby Console** to activate without a
SketchUp restart:

```ruby
load File.join(Sketchup.find_support_file('Plugins'), 'kero_cabinet/updater.rb'); KeroCabinet::Updater.reload_plugin
```

Future in-plugin updates reload automatically. **Reload plugin now...** is under
Kero Cabinet after a fresh launch, or appears as **Kero Cabinet | Reload plugin
now...** directly in Extensions for a live-upgraded session. Existing cabinet
geometry changes only when you edit and regenerate it. Live reload tests use a
mock SketchUp API; real runtime validation on the user's installation is needed.

### Update connection troubleshooting

Internet access in a browser does not prove that SketchUp can reach GitHub.
From v0.6.1 the updater uses SketchUp's native HTTP transport and reports the
actual failure category. Check application firewall/proxy/VPN settings when
SketchUp cannot reach `api.github.com`. Certificate checks are never disabled.
If an older updater cannot download this fix, install the current RBZ once via
Extension Manager and restart SketchUp before checking again. Native HTTP tests
use mocks; a runtime check on the affected SketchUp installation is still needed.

## Linked cabinet copies

Select a Kero Cabinet and choose **Create linked copy** from its context menu or
Kero Cabinet menu. A new copy is placed beside it with a 100 mm separation.
It shares the original cabinet definition. Editing either cabinet through the
plugin and choosing Apply to model regenerates the whole linked family,
including its integrated worktop, material settings and internal layout.
Each instance keeps its own placement/transform. Copies do not automatically
move apart when the cabinet width changes; reposition them as needed.

The editor shows the linked-family count. Stored settings are read from the
shared definition and refreshed on all family instances after applying. Reopen
other open editors after changing a linked family to avoid applying stale values.
Standalone worktops are separate objects and do not follow linked edits.

Choose **Make independent** to detach only the selected cabinet. Existing ordinary
copies are isolated before starting a new linked family and continue to edit
independently. Linked status is stored in the model and survives reopen/reload.
Native SketchUp copies of an already-linked cabinet also share that family unless
made independent. Material stock definitions remain shared even after a cabinet
is made independent; its cabinet parameters and assembly geometry are separate.

## Cabinet editor

The editor is organized into five tabs:

- **Size & fronts**: cabinet name, overall dimensions, inset/overlay placement,
  and face-frame enablement. Frame dimensions are under an expandable detail.
- **Layout**: left-to-right bays and mixed drawer/door/shelf sections.
- **Build**: material thicknesses, top/bottom/back construction, and drawer hardware.
- **Base**: No base, Timber toe kick, or Casters and the selected support settings.
- **Worktop**: optional per-cabinet worktop, thickness, material, and overhangs.

Worktop fields remain hidden until enabled; timber dimensions hide when supports
are off or toe height is zero. Long explanations and top-panel placement diagrams
are expandable. A persistent footer shows dimensions, bay count and front style.
Invalid numeric inputs automatically reveal their tab/details and receive focus.
Tabs support keyboard arrows and Home/End. All existing saved parameters are
preserved; existing cabinets default to Timber toe kick.

Grouping references: [CabinetSense cabinet properties](https://sites.google.com/a/cabinetsensesoftware.com/cabinetsense-wiki/component-glossary/base-cabinet)
and [SketchThis feature help](https://app.sketchthis.net/help/). No third-party
code, branding, icons or proprietary visual assets are copied. The editor is
custom to Kero Cabinet.

## Per-cabinet worktops

In the cabinet editor, enable **Worktop > Create worktop for this cabinet**.
Default stock is **30 mm MDF**, with zero overhangs. Material name, thickness,
and front/rear/left/right overhangs are independently editable. The option is
**off by default**, including older cabinets, to avoid duplicating existing tops.

The top is a part inside the cabinet assembly. Editing and regenerating the
cabinet recalculates its width, outside depth (including overlay fronts), and
position. Overall height includes the enabled worktop. Case height equals Overall height
minus worktop thickness, and the worktop upper face stays at Overall height. Overhangs add outside the case/front footprint. It does not replace
the structural top panel. Neighboring cabinets should normally keep shared-side
overhangs at zero to avoid overlapping tops.

MDF tops share the standard **30 mm Sheet** stock definition and material with
same-thickness cabinet parts. Worktop is a part role, not separate stock. CutList counts their instances with their actual sizes.
Disable the checkbox and regenerate to remove the integrated top. Existing
manually modeled or independent worktops are not automatically removed. The
shared-worktop command rejects selections already containing integrated tops.

## Independent worktops

Select one or more adjacent Kero Cabinet components at the same top height and
choose **Create worktop from selection...**. The command is under Kero Cabinet,
or directly in Extensions as **Kero Cabinet | Create worktop from selection...**
for a live-upgraded session without a retained submenu.

The worktop spans the complete selected run, including front projections. Set its
name, independent material name (default **MDF**), thickness (default **30 mm**),
and front/rear/left/right overhangs (default zero). It sits on the cabinet tops;
its thickness is additional to the selected run height because this is a separate worktop command. Integrated per-cabinet tops are instead included in Overall height. It is a separate scaled component,
using **30 mm Sheet** stock for MDF, shared with same-thickness cabinet parts.
Custom materials keep names such as **30 mm Plywood Worktop Sheet** and remain
separate. All these names are recognized by CutList's default Sheet words.

Select the resulting top and choose **Edit selected worktop...** to change these
settings. Cabinet geometry is unaffected. Existing manually modeled tops are not
removed or converted. The top stores its original footprint independently; if
cabinet dimensions/positions change, recreate the top from the new selection.

This first version supports straight runs of adjacent, unrotated, unscaled
components with matching top heights, depths and front/rear alignment. Different
heights (such as a lower center section) need separate worktops. Gaps, overlaps,
rotations and mixed depths are rejected rather than silently bridged. L-shaped
runs, automatic seams and maximum commercial sheet sizes are not implemented;
check available stock and divide long runs into suitable selected groups.

## Shared stock components and CutList v4.1.12

Every stock thickness/type has one owned component definition and one material:
for example **18 mm Sheet**, **12 mm Sheet**, **6 mm Sheet**, and
**50 x 100 mm Timber**. Parts are scaled instances of these definitions. Parts
of equal sheet thickness share stock regardless of their cabinet role; this
assumes they are the same real material. Separate species/finish choices are
not yet implemented. Face-frame members are grouped as dimensional timber.

Instance names and `kero_cabinet/part_name` attributes retain Left side, Shelf,
Drawer bottom and other part identities in the model. CutList 4.1.12 uses the
**definition name** for its Description column, so its descriptions show the
stock name, not the per-instance part role. Its material column also shows the
stock name. Dimensions and quantities still distinguish different pieces.

The default Sheet Material Words contain `sheet`, so these parts classify as
Sheet Goods; Timber has no sheet keyword and remains in the board group. Keep
Layout by Material enabled and choose actual sheet sizes under Sheets. With
By Sub-Assembly, separate cabinets retain their assembly groupings. Compact
combines matching stock-name/dimension/material items according to CutList rules.

Editing regenerates the cabinet and removes only unused former part definitions
from that cabinet. Shared definitions still used by any instance are retained.
No global purge runs; unrelated definitions and materials are not deleted.
Older unused KC definitions left by earlier editing sessions are not globally
purged. Existing cabinets migrate only when edited and regenerated.

Do not manually edit a stock definition: all its instances share its geometry.
Use Kero Cabinet parameters. Scaling preserves the original part bounds, but no
new manufacturing operations, grain rules or machining details are added.

Optional test against a locally installed CutList, without modifying it:

```bash
CUTLIST_PLUGIN_DIR="/path/to/SketchUp/Plugins/sr_cutlist" ruby test/cutlist_integration_test.rb
```

This loads the original parts measurement implementation and extracts the original
classification method; it does not automate CutList's full UI/export pipeline.

## Stacked horizontal sections

In a vertical bay, choose **Mixed layout** to place different contents
above one another. The default is one bottom drawer and an upper door section,
with height weights **1:3**. Each bay supports **2-6** sections displayed top to
bottom to match the cabinet. Stored section order remains bottom to top. Each section can contain drawers, doors, or open shelves. Use **Up/Down**
to reorder them and **Add section above** to extend the layout.

Height weights divide the available internal height. Horizontal divider panels
use case material and thickness at boundaries involving doors or open shelves.
Adjacent drawer-only sections have no separating panel and no horizontal
face-frame rail. Their fronts retain the configured front gap, and boxes use the
reclaimed space with normal slide clearances. Wood guides continue across each
uninterrupted drawer run, without duplicate guide/backing pieces at section
boundaries. Section ratios, drawer counts and organizer settings remain separate.
Frame rails remain at boundaries with doors/open shelves. Front clearances, shelf setbacks, and drawer boxes respect each section's
bounds. Sections too short for their contents are rejected with an English error.
Existing single-type bays remain unchanged until Mixed layout is selected.

The Cabinet layout editor uses direct Doors / Drawers / Open shelves / Mixed layout
buttons. Mixed bays show a top-to-bottom schematic, height percentages alongside
ratios, and quick Drawer + doors / Equal split / 3 sections presets. Presets replace
the selected bay's section layout when clicked. Width ratios are shown only when
there is more than one bay. Move and remove buttons have explicit accessible labels.

Numeric inputs show their limits and reject empty or out-of-range values before
submission. Error messages identify the field and entered value. Toe kick height
is **0-250 mm**, upright timber height **20-200 mm**, and timber thickness
**10-100 mm**. Defaults are **100, 100, and 50 mm**, respectively. Mouse-wheel
scrolling blurs focused number inputs to avoid accidental value changes.

## Top, bottom, and back construction

In **Top / Bottom / Back construction**, select **Full panel** or **Support rails**
independently for the top and back. Defaults remain full panels for existing models.
Rails use the case material and thickness, with a default width of **100 mm**.

Top rails are horizontal at the front and rear. Back rails are vertical at the
upper and lower rear edges, between the side panels. When both are selected,
the upper rear rails meet as an L without overlapping. Side panels automatically
extend to the cabinet top and the top-arrangement selector is locked.
The bottom panel remains solid and is selected independently: **Between sides**
or **Full width**. With Full width, sides start on the bottom panel, one panel
thickness higher, preserving the overall cabinet height. Legacy bottom choices
are preserved when older cabinets are edited. Internal dividers and shelves stop before the back rails.
With back rails there is no external back panel; the side depth uses the full
requested depth. Oversized rails that cannot fit are rejected.

## Drawer construction

**Drawer box thickness** controls the sides and front/back box members;
**Drawer bottom thickness** controls the bottom independently. Both default to
**12 mm**. For metal slides, the bottom fits between the four box members. Wood runners use the under-mounted, projecting bottom described below. Stock changes preserve
the outer box dimensions and side clearances for the selected runner profile. Visible drawer
fronts still use the existing Door/front thickness setting. Bottom stock that
cannot fit inside the box is rejected. These settings apply to all drawer bays.

### Wood runners and single-front drawers

Select **Build > Drawer sliding system > Wood runners - single-front drawer**.
This optional system uses no metal slides and creates exactly five moving panels:
two sides, one back, one bottom and one front. The visible front is the structural
front wall, using **Door/front thickness**. No extra box-front rail is created.
Sides butt against its back face; the bottom also meets that face. Set front and
box thicknesses to the same value if using the same sheet stock for both.

The bottom sits underneath the side/back walls and projects past both side walls.
**Box-to-guide clearance per side** defaults to 2 mm (adjustable 1-5 mm).
**Bottom side clearance** is independently 1 mm per side through the narrower of
the case and face-frame openings. Outer box width equals opening width minus
twice (guide thickness + box clearance). Bottom width equals opening width minus
twice bottom side clearance. **Calculated bottom overhang** is read-only:
guide thickness + box clearance - bottom side clearance. At defaults this is
6 + 2 - 1 = 7 mm, leaving the same 5 mm bearing in the 6 mm guide. The box is
6 mm wider than v0.23.1 at its default settings; bottom width stays unchanged.
Older saved overhang values are recalculated on regeneration using the new
box-clearance default of 2 mm unless another explicit box clearance is saved. **Drawer bottom thickness** must be at
least 6 mm in this system; it remains independent of runner stock and defaults to
the existing 12 mm. Load capacity is not calculated.

Vertical guide pieces are mounted flat against the side/divider walls, with
**Vertical guide thickness** defaulting to 6 mm. They cover the height of the
drawer section, split into separate blanks above/below each projecting bottom.
Each channel height is **Drawer bottom thickness + Extra channel height**.
The extra height defaults to 2 mm and can be set from 1 to 2 mm: a 12 mm bottom
therefore receives a 14 mm channel by default, or 13 mm with 1 mm extra.
The bottom rests on the lower piece; all extra height is above the bottom.

**Minimum guide segment height** defaults to 20 mm. This setting uses the saved
`wood_runner_width` key from v0.23.0 but now means vertical height, not horizontal
projection. Pieces must meet this minimum below the first channel, between
channels and above the last. This minimum is not added below every moving box.
Upper drawer bottoms align with their front lower edges. In Fit available height,
box walls and organizer interiors grow into the reclaimed space; a saved Limit
height cap still applies. For **overlay wood drawers**, the first bottom above a real cabinet floor or
section divider sits directly on that panel. There is no added support-height
offset or lower guide segment: the structural panel is the bearing surface.
The overlay front keeps its lower covering projection and existing front gap;
it still covers the case-panel edge. With default 18 mm case stock this is the
normal case-edge cover, not an extra empty support space.

In those openings the bottom face-frame rail is capped at the case-floor height.
Mixed door/drawer bays receive separate bottom frame rail pieces so door bays
keep their full rail height. A horizontal frame rail immediately below an overlay
wood drawer section is similarly trimmed to the divider top. Metal slides and
inset-front support/frame clearances retain their prior behavior. Guides/backing
start at the physical floor/divider top behind the frame. The first overlay
channel therefore has the floor below it and a vertical guide above it; channel
height remains bottom thickness plus 1-2 mm. No extra shim stock is introduced.

Layout-only drawer section boundaries
introduce no new support-height offset. Insufficient segment spacing is rejected. Drawer walls
clear the inner guide faces by the independently selected box clearance, at least
1 mm. Guide thickness minus
side clearance must leave at least 2 mm of bottom bearing (default 5 mm).

With a face frame, guides align to the narrower clear opening. Separate full-depth
backing pieces fill any distance to the case walls, keeping guides attached to
solid backing instead of floating inward. Their exact setback thickness is
reported as separate sheet stock; choose suitable stock or laminated packing
when fabricating. Without a setback they are omitted. Guides and backing stop
behind the front/frame and use the shared **Wood / side-mount rear clearance**
(default 10 mm). The drawer walls sit on the bottom, not in the guide channels.
Height-limited boxes stay on the lower guide edge. There is 4 mm above the box.
No grooves are cut into the case itself.

**Wood runner settings** is expandable and only appears with this system.
Defaults are starting dimensions for fitting, not measured manufacturing
clearances. Fit a sample to actual sheet thickness and finish before cutting all
parts. Mounting screws, glue joints, reinforcement, travel stops and anti-tip
retainers are not generated. Provide suitable attachment and removable stops
separately; drawers can otherwise be pulled completely free. This is a removable,
partial-extension design, without soft close or a rated commercial runner stroke.
Interior view opens these drawers to 45% of box depth as a visual preview; this
percentage is not a physical travel stop or a load rating.

Supports are named **fixed wood guide** and remain still when opening drawers.
They use ordinary sheet stock/material, so the native cut list, sheet layout and
pricing include the vertical guide segments, frame backing and widened bottom. Cut lists count
one front per drawer. Organizers use the actual inside width and the deeper
single-front interior. Mixed sections, linked copies, model migration and both
faces of a double-sided cabinet use the same construction. Existing cabinets
retain their metal-slide selection until explicitly changed.

### Drawer box height

**Drawer construction > Drawer box height** applies to all drawers:

- **Fit available height** (default): use the available front/cavity height after
  hardware clearances; there is no fixed 125 mm cap.
- **Limit height**: cap box height at **Maximum box height**, initially 125 mm.
  Smaller openings still shrink the box to fit. A cap below the hardware/stock
  minimum is rejected with an explanatory error.

Visible fronts, width, depth, slide selection and bottom recess stay unchanged.
Existing cabinets without these settings use Fit when edited and regenerated;
select Limit / 125 mm to preserve their previous short-box height behavior.

### Shallow drawers and side-mount slide profiles

Choose **Drawer hardware** under Drawer construction. The default Easy-close
profile uses a 47.7 mm minimum box height and 13.5 mm side clearance (3832EC
reference). Low-profile uses a 35.1 mm minimum box height and 13.0 mm side
clearance (2132C reference). These rounded minimum heights come from manufacturer
minimum drawer-height requirements, not merely slide-body dimensions.

The old fixed 100 mm section / 85 mm front / 60 mm box limits no longer apply
to drawers. Box height fills available space by default. Optional Limit height caps it at a
selected maximum (125 mm initially). Kero Cabinet reserves 4 mm above and below the box and at least
10 mm usable above its bottom. These are application allowances, not manufacturer
specifications. Sections still need room for front/frame margins and dividers.
Errors report the available front/opening and required height.

Profiles cover minimum height and side space only. They do not certify hardware
compatibility: slide length increments, maximum width, loads, mounting brackets,
setbacks, fasteners and holes must follow the exact product data. Undermount uses the separate TANDEM reference described below. See [Hardware references](../HARDWARE.md).

### Undermount hardware

Select **Drawer hardware > Undermount - Blum TANDEM 563H reference**. Side-mount
profiles remain in their own option group. Existing models retain their selected
side-mount profile unless changed.

- Supported side stock: **12-16 mm** (16 mm manufacturer maximum; 12 mm is the
  lower bound supported by this reference implementation).
- Inner box width: **runner opening width minus 42 mm**. Outer width adds twice
  the selected side thickness. In face-frame cabinets, use the clear face-frame
  opening; mounting blocks/brackets still need separate design.
- Bottom recess: **13 mm**. Front/back box members are raised by the same amount,
  leaving the underside open. This is simplified stock geometry, not exact
  manufacturer rear-notch machining.
- Reserve **14 mm below and 6 mm above** the box. Minimum box height is computed
  as recess + bottom thickness + 10 mm usable interior; it is a plugin allowance,
  not a published minimum drawer height.
- Drawer length choices: **229, 305, 381, 457, 533 mm**, default **Auto - longest fitting**. Saved manual choices remain fixed. Check enough
  depth remains behind the placed box front: length + 24 mm, or +37 mm for 229.
  This is a conservative depth fit check; bracket ranges require product review.

This profile is based on the [Blum 563H/563 installation sheet](https://d2.blum.com/services/BEC003/tdm563h_ma_dok_bus_%24sen-us_%24aof_%24v4.pdf).
Hook holes, locking devices, exact rear notches, grooves, runner models and drilling
are **not generated**. Prepare them with the manufacturer template before making
a production drawer. The generated box is not a complete hardware-ready cut plan.

## Migrate a model after an update

After installing a new version, close Kero Cabinet panels, exit component/group
editing and choose **Kero Cabinet > Migrate all to current version...**. This is
an explicit command; updating plugin files does not regenerate the model automatically.
The command reports the number of cabinet instances and independent worktops before
starting. It includes objects inside nested groups/components, even when hidden.
Shared container definitions are scanned once; unused definitions are not targets.

All saved configurations and generated layouts are checked before changing the
model. Invalid settings, unsupported independent-worktop stock or locked targets
(including locked containers) stop the whole migration with an object-specific
message. Unlock or correct the reported objects, then retry.

Cabinets are regenerated from their saved parameters. Each linked family is
rebuilt once; ordinary copies retain independent parameters. Placement transforms,
opening poses and selection are preserved. Independent worktops retain their
instance placement, tags, visibility and scale while refreshing their stock and
version. Integrated worktops and organizers regenerate with their cabinet.
New geometry rules can change part dimensions even when input parameters stay
the same. Manually edited generated parts are replaced, just as with Apply to model.

The migration is one SketchUp undo operation. A runtime failure aborts the complete
operation rather than leaving a partially updated batch. Automated tests verify
operation boundaries and abort handling with mocks; native undo/rollback still
requires runtime validation in SketchUp. There is no global purge.

The same command can be invoked from **Window > Ruby Console**:

```ruby
KeroCabinet.migrate_all_command
```

## Sheet settings and stock layout

Both **Cut list from selection...** and **Cut list from all Kero objects...** first
open a separate **Sheet settings** screen. Enter sheet width/length, saw kerf,
edge trim per side and whether 90-degree rotation is allowed. Defaults are
2100 x 2800 mm, 3 mm kerf, 10 mm trim and rotation enabled. Last successful
settings are remembered. Cancel closes the prompt without creating a report or
changing the model. Prices and setup values already saved through price autosave
or Save prices remain saved. **Change sheet settings...** reopens it from an existing report.

The Sheet layout header includes a Usage by thickness table: requested part count,
net area in square metres, sheet count, waste and not-fitted count for each thickness.
Different materials remain packed separately, and their sheet counts are summed.
Net area includes requested oversized parts; sheet counts and waste include only
fitted parts. This summary is also included in browser print/PDF output.

The report retains the cut-list table and adds sheet counts, waste percentages
and numbered SVG placements per material/thickness. Stock marked **Sheet** is
packed separately for every material and actual thickness. Timber/non-sheet stock
stays in the part list but does not contribute to sheet totals. One stock size is
used for all groups in a report. Part labels refer to numbered table rows; **R**
means rotated. Sheet count is based on actual rectangles, not total area alone.

The deterministic guillotine heuristic tries two ordering and two splitting
strategies, reserves kerf between parts and trim around the sheet, and chooses
the result using the fewest sheets. It does not guarantee an optimal minimum.
Waste includes trim, kerf and remaining offcuts. Oversized parts are explicitly
listed as not fitted and excluded from the count, which is marked **INCOMPLETE**.
Correct stock/settings before treating that result as a complete buying list.
Reports above 10000 sheet pieces require a smaller selected-object batch.

Cut-list dimensions are sorted blank dimensions. With rotation off, part Length
aligns to sheet Length; this does not recover physical grain direction. Layouts
are blank placement plans, not CNC toolpaths or edge-banding/half-lap machining
instructions. The model is not regenerated or changed by reporting.

**Print...** opens the full part table and sheet diagrams in the browser for
printing or saving PDF. **Save CSV...** continues to export the part table.
The report is a snapshot taken when its Cut list command started; reopen it after
model edits. Browser printing still requires runtime verification in SketchUp.

Bay cards now have **Up / Down** buttons. Moving a card changes its left-to-right
bay position, carrying its dimensions, contents, mixed sections and organizers.
On double-sided cabinets this changes only the active Front/Rear layout. The
first/last unavailable moves are disabled.

## Shared MDF sheet stock and diagram labels

Standard cabinet **18 mm Sheet** and **18 mm MDF Worktop Sheet** represent the
same purchased stock in this project. From v0.25.2, default MDF worktops of any
thickness use the same generic Sheet stock as equal-thickness cabinet parts.
Native cut lists also normalize older MDF Worktop Sheet names immediately, so
existing models can share packing, sheet counts and pricing without regeneration.
Different blank sizes remain separate cut-list rows but enter one material packing
group. Matching blanks combine quantities; their original part names remain listed.

MDF worktop/generic sheet price aliases share one field per thickness, size and
currency. Existing generic sheet rates take priority if both old rates differ;
if only the old MDF worktop rate exists, it is reused. Readable saved price keys
are normalized when loaded and written in canonical form on the next save.
Named custom worktop stock such as Plywood or Oak remains separate, as do distinct
thicknesses, sheet sizes and currencies. This rule identifies generic cabinet
Sheet stock with default MDF; use an explicit custom worktop material for a
physically different species or finish.

Each diagram heading includes its actual thickness, for example
**Sheet 1 - 18 mm - 20 pieces**. Print / Save as PDF includes the same heading.
Regenerating or migrating old objects also consolidates their model stock
definitions; native reporting already combines their stock identities immediately.

## Remembered sheet prices

The separate Sheet settings screen includes **Sheet prices** for every sheet
material/thickness in the report, plus a **TRY / EUR / USD** currency selector.
Enter the price of one whole sheet. Prices use up to two decimals; a dot or comma
is accepted as the decimal separator, without thousands separators. Blank means
**Not priced**; an explicit `0` means free stock. Negative/non-numeric prices are
rejected. Values are calculated in integer cents to avoid monetary rounding drift.

From v0.24.0, prices and setup values are written to a separate local JSON file,
not the SketchUp native preference cache. Writes use a temporary file in the same
folder, flush it to disk, replace the saved file and read it back. An error is
shown if saving fails. A corrupt existing file is reported rather than silently
replaced with empty prices. Tests save real files and reopen them in a fresh Ruby
process with no native preference state; this does not replace native UI testing.

- macOS: `~/Library/Application Support/Kero Cabinet/sheet-preferences.json`
- Windows: `%APPDATA%/Kero Cabinet/sheet-preferences.json`
- Other Ruby test hosts: `$XDG_DATA_HOME/Kero Cabinet/sheet-preferences.json`, or
  `~/.local/share/Kero Cabinet/sheet-preferences.json` when that variable is unset.

This file is outside the plugin installation directory and is shared across
SketchUp versions for the same user. It can be backed up separately. Readable
Base64 or JSON records from older native preferences are imported when saving;
unreadable or previously lost records require re-entry. Old native preferences
are retained. The file contains plain JSON, not encrypted data.

Finish editing a price (leave its field) to save automatically, or click
**Save prices** explicitly. A successful write displays **Prices saved on this
computer**. Saving prices also remembers the active sheet dimensions, currency,
kerf, edge trim and rotation. No packing calculation or report generation is
needed. **Generate cut list and layout** also saves a valid setup. **Cancel**
closes setup without generating a report; successfully saved prices remain.
Invalid prices or inaccessible storage produce an error instead of a saved status.

Profiles are keyed by material, thickness, sheet dimensions and currency.
Swapping sheet width and length preserves the same stock price; changing physical
size or currency loads its own rate or a blank. The form shows the active size
and currency to distinguish profiles. There is no currency conversion. Previously
saved profiles not used in the current report are retained. Switching profiles
keeps pending edits until the next successful save/generation. Clearing a price
and leaving the field deletes that saved profile. Stock dimensions are normalized
to 0.001 mm. Each save re-reads the catalog so an older report's initial snapshot
does not restore a deleted price or replace newer inactive profiles.

The thickness summary includes **Sheet cost**, and a **Sheet costs** table breaks
out each material/thickness, sheet count, unit price and amount. Cost is the fitted
whole-sheet count multiplied by its entered unit price. Different material rates
are summed rather than averaged. Missing rates or oversized/unfitted parts mark
the known subtotal **INCOMPLETE**, rather than treating missing prices as zero.
Both tables are included in Print / Save as PDF. CSV continues to export the
original part table. Timber, hardware, machining, tax and delivery are not added
separately; enter an all-in unit price when appropriate.

## Double-sided cabinets

Enable **Layout > Cabinet access > Double-sided cabinet**. Choose **Edit layout:
Front / Rear** to configure each face independently, including bays, mixed sections,
drawer counts and per-drawer organizers. Rear bays run left to right when viewed
from behind the cabinet. Switching faces preserves the other face's settings;
disabling double-sided access retains the rear layout for later use.

Both faces share case width/height, material thicknesses, front style, face-frame
settings, drawer hardware, base and worktop. **Front share of usable depth (%)**
sets 10-90% of the depth remaining after both overlay fronts and a case-stock
center partition. Default is 50/50. Drawer boxes are separate, terminate before
the partition and use their normal rear clearance/nominal runner-length rules.
Insufficient per-face depth is rejected; increase overall depth or adjust the share.
The outer sides, top and bottom are shared, with one base/support system and one
optional worktop. There is no exterior back panel in this mode: the center partition
replaces the back controls. Timber bases include fascia on both access sides.

Rear parts have a **Rear** prefix in component names and cut lists. Interior view
lists front and rear targets separately, sliding rear drawers outward from the
back. Linked copies and model migration preserve both face layouts.

Minimum total cabinet height is now **100 mm**. This does not remove stock, base,
worktop or hardware clearance requirements. For shallow custom cabinets choose
**No base**, disable the worktop/frame if needed, and use a suitable drawer count
or open layout. A 100 mm toe kick cannot fit inside a 100 mm total cabinet.

## Interior inspection

Select a cabinet and open **Kero Cabinet > Interior view...**, the matching
right-click command, or **Interior view...** in its parameter editor. Apply pending
parameter edits first; the live panel uses the saved cabinet layout.
Each door section and individual drawer has an **Open** switch.

Drawers slide forward as one assembly: applied front, box, divider panels and
Gridfinity previews move together. Preview travel is 90% of the actual box depth for metal slides and 45% for wood runners.
Doors swing outward by 90 degrees about their outer rear hinge edges; a single
leaf is left-hinged and paired leaves open from opposite edges. Fronts remain
visible. This is an open/closed pose, not an animation, commercial hinge model or
hardware stroke/collision simulation. Inspect neighboring clearances separately.

**Open all** and **Close all** operate on the selected cabinet. Closing restores
saved closed transforms exactly; repeated toggles do not accumulate movement.
Changes are undoable, persist in the model and survive regeneration. Targets follow
bay, section and drawer positions. Linked copies share the pose; ordinary copies
are isolated when changing it. Old hidden-front states migrate to opening poses
when the panel is next used. The panel closes during plugin reload.

Close all before measuring overall cabinet bounds, creating a worktop from a
selection or exporting a closed assembly. Opening changes part placement, not
stock dimensions; no front geometry is hidden or deleted by the new opening mode.

## Drawer organizers

Under **Layout > Drawer organizers**, choose an organizer independently for each
drawer. Drawer 1 is the bottom drawer. **Apply to all drawers in this section**
copies the current settings; later edits remain independent. Mixed-layout drawer
sections support the same controls. Existing cabinets default to no organizers.
Linked cabinet families share organizer settings along with their other parameters.

**Panel dividers** support Front-to-back, Side-to-side and Grid layouts. Default
stock is 6 mm Plywood, independent of drawer-box stock. Ratios such as `1 2 1`
describe clear compartment sizes after reserving divider thickness. Each axis
accepts 1-12 ratios. Default perimeter clearance is 1 mm per edge. Height `0`
automatically leaves 10 mm above the dividers; a positive height sets a custom
value and must leave at least 2 mm above. Dividers rest on the actual inside
bottom surface, including an undermount bottom recess, and do not cut channels
into the drawer. Grid dividers have complementary half-height notches at nominal
stock thickness. Fit the slots to the measured sheet before fabrication; no
extra machining tolerance is added. CutList measures the full blank dimensions,
not the notch paths, using material names such as **6 mm Plywood Sheet**.
Identical divider profiles share definitions; different notch layouts require
separate profiles even when their sheet material is the same.

**Gridfinity** is a layout planner using a 42 mm grid. It fits complete cells into
the real drawer interior after edge clearance and supports Center or Front left
alignment. **Update fit preview** reports cell counts, interior dimensions,
left/right/front/back edge gaps and maximum bin height units. Add bins with a
column, row, width/depth in cells and height in 7 mm units. Column 1 / row 1 is
front left. Out-of-grid, overlapping and over-height bins are rejected.
The top view labels each bin and shows the front at the top. Cabinet generation
creates a baseplate envelope, grid lines and hollow bin envelopes for planning.
Edge gaps are reported; printable fillers are not generated in this release.

Gridfinity previews use `42n - 0.5 mm` bin footprints, a 3.8 mm lip allowance and
a conservative, fully additive 5 mm baseplate allowance for height checks.
Actual mating feet nest into sockets, so the preview is not an exact assembled
product height. There are no mating profiles, magnets, screw holes, stacking
features or printable STL exports. Select a real baseplate/bin profile and check
its fit separately. Preview components/material are **Gridfinity Preview Hardware**,
so CutList classifies them as hardware instead of wood or sheet goods.
The grid reference is the [community Gridfinity specification](https://github.com/gridfinity-unofficial/specification).

Fit preview runs the same layout calculations as model generation without changing
the model. Refresh it after changing dimensions, stock, hardware or organizer settings.

## Base options

Choose **Base > Base type**:

- **No base**: no toe kick fascia, timber or casters; the bottom panel starts at floor level.
- **Toe kick**: timber support frame when enabled, or a four-sided sheet-stock plinth when the timber frame is off. This remains the default base type.
- **Casters**: four representative corner casters replace the fascia and timber frame.

Overall height includes the selected base and any enabled worktop. Changing base type
keeps the overall height and adjusts the available case height. Settings for inactive
base types are retained so switching back restores their previous values.

Caster defaults are 100 mm mounting height, 75 mm wheel diameter, 30 mm plate-edge
inset and brakes on the front two casters. Mounting height means plate-to-floor;
it is separate from wheel diameter. Plates sit under the bottom panel. Oversized
plates/insets that cannot fit are rejected. The geometry is representative, with
76 mm minimum plate length and 60 mm plate width; it does not generate manufacturer
holes, swivel motion or a certified support layout. Confirm actual product dimensions,
load capacity and bottom-panel mounting strength before fabrication. Additional
casters for large or heavily loaded cabinets are not generated automatically.

Caster components and material are named **Caster Hardware**, allowing CutList's
default hardware keyword to classify them separately from wood and sheet goods.

## Sheet-stock toe kick without timber

Choose **Base > Toe kick**, then turn off **Create timber support frame**.
From v0.25.3 this makes a closed four-sided plinth using the cabinet material and
Case panel thickness, rather than leaving only a front fascia. Full-width front
and rear panels enclose the two side panels and internal front-to-back supports
with butt joints. Every part reaches from the floor to the cabinet bottom.

Supports follow bay boundaries and add intermediate panels so support center
spacing is at most 600 mm. Front/rear bay boundaries are combined on double-sided
cabinets; nearby positions merge to avoid overlapping panels. The entire plinth
is generated once beneath the shared case. It is recessed at the front, and at
both access faces for double-sided cabinets. Height remains part of Overall height.

All panels/supports are normal sheet-stock cut-list parts and participate in sheet
layout and pricing. Timber dimension settings are inactive in this mode. Zero toe
height, No base and Casters do not generate this sheet plinth. Existing cabinets
with the timber frame disabled get the enclosed plinth when edited/regenerated or
explicitly migrated; the default enabled timber frame keeps its original behavior.

## Toe kick timber support frame

Enabled by default with **50 x 100 mm timber, 100 mm upright**. Full-width front
and rear rails enclose side and cross rails using square butt joints. The frame
starts directly behind the full-width toe kick front panel and reaches the rear
of the case. Each bay boundary has a cross rail; spans over 600 mm receive extra
cross rails. Every timber member is a separate component.

At the default 100 mm toe height, the frame rests on the floor and its top
contacts the case bottom. Taller toe spaces receive vertical timber legs under
the front/rear rails. A positive toe height below the upright timber height is
rejected; lower the timber height or disable the support frame. At zero toe
height, neither a toe kick front nor a support frame is created. The **Toe kick** card groups toe height, timber thickness, upright timber height,
and the support-frame toggle. The front panel spans the full cabinet width.
Existing cabinets receive the new defaults when edited. Existing toe heights
below 100 mm need one of these adjustments before regeneration.

## Dimensions

All design inputs are in **millimetres**.

- **Width:** Overall case width.
- **Height:** Total height including the selected base and enabled worktop.
- **Depth:** 250-5000 mm. Overall outside depth including the back and overlay fronts. Overlay front thickness is reserved within the input depth when a bay contains doors or drawers. All-open layouts reserve no front thickness.
- **Back panel:** Applied outside the case, within the requested depth. Case depth equals `depth - back thickness - overlay projection`.
- **Full-height sides:** Top and bottom widths equal `overall width - 2 * panel thickness`.

## Existing models

From v0.10.0, regenerating a cabinet replaces per-part definitions with shared
stock definitions and applies stock-based material names.

From v0.4.1, the saved depth value includes the back panel. Editing and regenerating an older cabinet with the same depth shortens its case by the back thickness. To preserve its previous physical depth, increase the input by that thickness before regenerating.

Stored configuration keys and enum values remain compatible. Existing user-entered cabinet names are preserved; rename them in the editor if desired. Regenerating a cabinet replaces its generated parts with English names. Old unused component definitions or materials already stored in a SketchUp model are not purged.

## Limitations

- No hinge holes or runner machining. Organizer half-lap profiles are modeled; other manufacturing joinery is not generated.
- Drawer boxes use simple rectangular panels.
- Not every dimension combination or manufacturing tolerance has been verified in SketchUp.
- Runtime UI and full CutList export require manual testing in SketchUp. OpenCutList has not been validated.

## Earlier-version geometry changes

From v0.6.4, overlay front thickness is also included in the saved depth value. Regenerating an older overlay cabinet with the same input shortens the case by the front thickness. Increase the input by the front thickness only if you want to preserve the old physical depth.

### Drawer depth fitting (v0.8.1)

Undermount Auto selects the longest supported nominal length fitting the available
space, retaining required rear allowance. Supported lengths currently stop at
533 mm; a deeper cabinet can therefore retain unused space. Select Auto on older
cabinets whose saved length is fixed at 457 mm or another manual value.
Side-mount boxes use available depth minus the adjustable Side-mount rear
clearance (3-50 mm, default 10). The drawer box starts directly against the back
of its applied front in both inset and overlay configurations. Face-frame boxes
use the narrower of the frame and case openings for both runner families, preventing frame collisions
when the box reaches forward. Existing face-frame side-mount boxes may become
narrower when regenerated; boxes also clear horizontal frame rails vertically.
Organizers are recalculated from the new interior. Exact commercial
slide lengths, brackets and mounting details still need product-specific review.

Overlay stacked sections use the same gap-centered front grid as uniform drawer banks. With matching cabinet height, toe height, and gap, a bottom section weighted 1 of a total 4 aligns with the bottom front of four equal drawers. Inset sections retain divider/face-frame allowances and do not guarantee the same front-edge alignment.

From v0.12.1, regenerating a cabinet with its integrated worktop enabled includes that top within the saved Overall height. To preserve the taller physical height generated by v0.12.0, increase the saved height by the worktop thickness before regeneration. Independent worktops are unchanged.


## Torsion box worktops

In Worktop, enable Create worktop and select Torsion box. Enter the total box height, including both skins. Overall Height includes the worktop: a 900 mm cabinet with a 100 mm torsion box leaves 800 mm for the cabinet including its base. The editor shows the calculated height.

Choose one sheet material under Build for the whole cabinet. Choose thickness separately for the top skin, bottom skin, and frame/grid. Thickness suggestions include 18 and 30 mm; custom values are accepted. Maximum grid spacing controls the clear cells. The closed perimeter and depth ribs are continuous; cross ribs are separate butt-jointed pieces. Every skin, frame and rib is an individual cut-list part. These are geometry settings, not a structural load rating or a glue/fastener specification.

For an open cabinet top below the worktop, select Top construction: Support rails. The worktop does not automatically remove the cabinet top. Both faces of double-sided cabinets use the same reduced cabinet height. Existing solid worktops retain their saved settings.


## One sheet material per cabinet

Build > Cabinet material controls all sheet parts: case, back, fronts, drawer boxes, removable dividers and integrated worktops, including torsion box skins and grids. Thickness settings stay independent. Timber frames, toe-kick timber, casters and hardware keep their existing stock types.

Applying parameters to an older cabinet converts its sheet parts to the selected material (MDF by default). Existing geometry stays as modeled until regenerated. Reports immediately combine equivalent legacy MDF Sheet and generic Sheet names at the same thickness, including their packing and saved prices. Other named materials remain distinct. Independent worktops spanning several cabinets retain their own material setting.


## Cut-list report order

Sheet settings, usage by thickness and sheet costs appear above the Parts table.
Placement diagrams follow the part list. Print / Save as PDF uses the same order;
summary tables appear once. CSV continues to export only the part table.
