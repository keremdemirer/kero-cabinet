# Kero Cabinet - Parametric Cabinet Design for SketchUp

![Kero Cabinet: parametric cabinet design, cut lists, sheet layouts and material costs](docs/assets/kero-cabinet-banner.svg)

[![CI](https://github.com/keremdemirer/kero-cabinet/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/keremdemirer/kero-cabinet/actions/workflows/ci.yml)
![Version](https://img.shields.io/badge/version-0.26.6-355e49)
![Platform](https://img.shields.io/badge/platform-SketchUp_Desktop-526879)

**Build configurable cabinets in SketchUp, generate cut lists, plan sheet layouts and estimate sheet material costs.**

Kero Cabinet is a Ruby extension for parametric woodworking and workshop furniture design. Create drawer units, cupboards, open shelving or double-sided cabinets, then update them through saved parameters. Linked copies keep repeated cabinets in sync.

[**Get the RBZ**](https://github.com/keremdemirer/kero-cabinet/actions/workflows/ci.yml) | [User guide](docs/USER_GUIDE.md) | [Changelog](CHANGELOG.md) | [Report a bug](https://github.com/keremdemirer/kero-cabinet/issues/new?template=bug_report.yml)

## From cabinet layout to material estimate

| Design | Plan | Review |
| --- | --- | --- |
| Doors, drawers, shelves and mixed sections | Native cut lists with CSV export | Open doors and slide drawers out for inspection |
| Metal slides or wood runners with single-front drawers | Sheet layouts with kerf, edge trim and rotation settings | Check sheet usage and waste by thickness |
| Independent front/rear layouts on double-sided cabinets | Whole-sheet counts per material and thickness | Calculate costs using remembered sheet prices |
| Worktops, timber toe kicks, casters or no base | Panel dividers and Gridfinity layout previews | Edit linked cabinet families together |

All design dimensions use millimetres. Overall height includes the selected base and integrated worktop; overall depth includes the back and overlay fronts.

## Install in SketchUp

1. Open [GitHub Actions](https://github.com/keremdemirer/kero-cabinet/actions/workflows/ci.yml) and select a successful run for **main**. A GitHub sign-in is required to download workflow artifacts.
2. Under **Artifacts**, download **kero-cabinet-rbz** and extract the ZIP to get `Kero_Cabinet_v0.26.6.rbz`. Artifact downloads may expire; if none is available, [build the RBZ from source](docs/DEVELOPMENT.md). GitHub's **Download ZIP** contains source, not an installable extension.
3. In SketchUp Desktop, choose **Extensions > Extension Manager > Install Extension** and select the RBZ. Restart SketchUp after the first installation.
4. Open **Extensions > Kero Cabinet > Create new cabinet...**.

Already installed? Use **Kero Cabinet > Check for updates...**. Updates normally reload the plugin without restarting SketchUp. Apply or cancel open editor changes first. Existing model geometry changes only when you regenerate it or run the explicit migration command.

## Your first cabinet

1. Set overall dimensions and front style in **Size & fronts**.
2. In **Layout**, choose doors, drawers, open shelves or **Mixed layout** for stacked sections. Add bays for side-by-side contents.
3. Choose material thicknesses and drawer hardware under **Build**; set **Base** and **Worktop** options.
4. Choose **Apply to model**. Select the cabinet later and use **Kero Cabinet | Edit parameters** to revise it.

Use **Create linked copy** when multiple cabinets should share the same settings. Use **Make independent** when one needs its own design.

## Modular drawers for a 12 x 12 Gridfinity grid

Choose **Design mode > Modular system - 12 x 12 Gridfinity standard** in a new cabinet panel. Freeform cabinets keep all existing dimensions, layouts and hardware options.

- Independent **582 W x 552 D x 346 H mm** cases, made entirely from 12 mm sheet stock including the wood guides, with frameless inset fronts.
- **506 x 506 mm** clear drawer interiors: a 504 x 504 mm Gridfinity grid fits with 1 mm clearance on each edge.
- Eight identical wood-runner channels at **40 mm pitch**, including empty positions. Choose each drawer's starting channel and height in 1-8 steps; overlapping occupied channels are rejected.
- Separate **98 mm** sheet toe kick, caster set or torsion box. Place these objects where needed. **Create two-module stack** places a base and two cases at 790 mm total, without a worktop. Any separately added worktop increases the overall height; case heights stay fixed.

A module has no built-in upper/lower role; move/copy cases to arrange them. Matching drawer heights keep the same cut sizes at every valid channel. Gridfinity printable profiles/baseplates, wall hangers, stacking fasteners and drawer stops are not generated. [Modular setup and dimensions](docs/USER_GUIDE.md#modular-system).

## Cut lists, sheet layouts and pricing

Choose **Cut list from selection...** or **Cut list from all Kero objects...**. A separate setup screen asks for sheet size, saw kerf, edge trim, rotation and sheet prices. The report includes:

- Part quantities and blank dimensions, grouped by material and size.
- Numbered sheet placement diagrams and estimated whole-sheet counts.
- Usage, net area and waste by thickness.
- Sheet costs in TRY, EUR or USD, with prices saved per material, thickness, stock size and currency when a price edit finishes or **Save prices** is clicked. A local preferences file keeps them across restarts and plugin updates.

Export the part table as CSV or open **Print...** for the report and sheet diagrams, including browser Save as PDF. Hardware is excluded. Timber remains in the part list and is excluded from sheet totals. Missing prices or unfitted parts mark the estimate **INCOMPLETE**.

The packing heuristic does not guarantee the minimum possible sheet count. Layouts represent rectangular blanks, not CNC toolpaths; physical grain, edge banding and machining are not calculated. [See reporting details](docs/USER_GUIDE.md#sheet-settings-and-stock-layout).

## Drawers without metal slides

Choose **Build > Drawer sliding system > Wood runners - single-front drawer**.
Fixed vertical guide pieces use 6 mm sheet stock by default. Channels between
them are bottom thickness plus an adjustable 1-2 mm; a 12 mm bottom defaults to a
14 mm channel. Box walls have 2 mm clearance per guide face by default. Bottom overhang is
calculated automatically (7 mm with 6 mm guides and 1 mm bottom edge clearance),
preserving the bottom bearing. The
visible front is also the structural front wall, so there is no second box front.
The bottom sits underneath the side/back walls. Guide dimensions and fit are
adjustable; wood parts are included in cut lists, sheet layouts and material costs.
See [wood runner construction](docs/USER_GUIDE.md#wood-runners-and-single-front-drawers)
for defaults, mounting assumptions and partial-extension limits.

## Documentation

| Resource | What you will find |
| --- | --- |
| [User guide](docs/USER_GUIDE.md) | Editor settings, construction, organizers and double-sided layouts |
| [Drawer hardware references](HARDWARE.md) | Side-mount and undermount profile assumptions |
| [Updating existing models](docs/USER_GUIDE.md#migrate-a-model-after-an-update) | Explicit migration, linked families and older geometry changes |
| [Development](docs/DEVELOPMENT.md) | Source layout, local checks and RBZ packaging |
| [Contributing](CONTRIBUTING.md) | Bug reports, feature requests and pull requests |
| [Changelog](CHANGELOG.md) | Version history |
| [Source provenance](SOURCE_PROVENANCE.md) | Original source verification |

## Compatibility and project status

**Early development, currently v0.26.6.** The project is used with SketchUp Desktop 2025. Other SketchUp versions are not confirmed. It requires the desktop Ruby extension environment; SketchUp for Web cannot run this RBZ.

Automated checks cover geometry, editor behavior, updates and reports using mock SketchUp APIs. They are not a complete native SketchUp integration suite. Third-party **CutList v4.1.12** measurement/classification has separate mock-based checks; **OpenCutList** compatibility has not been validated.

Hardware profiles guide box clearances; they do not generate manufacturer drilling, hinge holes or a complete hardware-ready fabrication plan. Gridfinity support is a layout preview, not a printable model exporter. [Read the detailed limits](docs/USER_GUIDE.md#limitations).

## Support and contributions

Maintained by [Kerem Demirer](https://github.com/keremdemirer). Use [Issues](https://github.com/keremdemirer/kero-cabinet/issues) for reproducible bugs and feature requests. Include your SketchUp version, Kero Cabinet version and the relevant settings. Read [CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request.

## License

No license has been selected. Public source availability does not grant an open-source license.
