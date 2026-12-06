# Development and verification

[Project overview](../README.md) | [Contribution guidelines](../CONTRIBUTING.md)

## Project structure

```text
kero_cabinet.rb             # SketchUp extension registration
kero_cabinet/core.rb        # Parameters, interface, and geometry
kero_cabinet/updater.rb     # Public GitHub updates
update.json                # Version and file checksums
scripts/build.sh           # RBZ packaging
scripts/check_english.py   # English text regression guard
test/geometry_test.rb      # Mock SketchUp geometry tests
test/updater_test.rb       # Update verification and rollback tests
.github/workflows/ci.yml   # Tests and packaging
CHANGELOG.md               # Release notes
SOURCE_PROVENANCE.md       # Original file verification
```

## Local checks

Requires Ruby 2.6 or newer, Python 3, Node.js, zip, and unzip. CI uses Ruby 3.3.

```bash
python3 scripts/check_english.py
ruby -c kero_cabinet.rb
ruby -c kero_cabinet/core.rb
ruby test/construction_test.rb
ruby test/stack_test.rb
ruby test/shallow_drawer_test.rb
ruby test/undermount_test.rb
ruby test/drawer_height_test.rb
ruby test/drawer_front_test.rb
ruby test/wood_runner_test.rb
ruby test/modular_test.rb
ruby test/interior_view_test.rb
ruby test/migration_test.rb
ruby test/double_sided_test.rb
ruby test/native_cutlist_test.rb
ruby test/sheet_layout_test.rb
ruby test/sheet_dialog_test.rb
ruby test/sheet_price_test.rb
node test/sheet_setup_test.js
ruby test/reload_test.rb
ruby test/stock_test.rb
ruby test/worktop_test.rb
ruby test/base_test.rb
ruby test/organizer_test.rb
ruby test/linked_copy_test.rb
node test/editor_test.js
ruby test/updater_test.rb
python3 scripts/update_manifest.py --check
bash scripts/build.sh
```

Output: `dist/Kero_Cabinet_v0.26.4.rbz`.

CI checks English text, update checksums, Ruby syntax, geometry and interface behavior, and archive integrity on pushes and pull requests. Successful runs upload the installation package.


## Test boundaries

Run each Ruby test file in a separate process; the suites have independent SketchUp mocks. JavaScript tests exercise the embedded editor and sheet settings interface. Mock tests do not replace manual checks in SketchUp. The CI workflow is the authoritative list of required checks.

Documentation-only changes need the English guard, local link checks and manifest verification; they do not require a new plugin version.

## Publishing a plugin update

1. Update the version in `kero_cabinet.rb` and `kero_cabinet/core.rb`.
2. Document the behavior and migration implications in `CHANGELOG.md` and the user guide.
3. Run `python3 scripts/update_manifest.py` and all required checks.
4. Build the RBZ and verify the three packaged Ruby files.
5. Publish the source, version and manifest together. The in-plugin updater follows `main` and only offers higher versions.

Do not add runtime assets without extending the updater: it currently replaces only the three Ruby files listed in `update.json`.
