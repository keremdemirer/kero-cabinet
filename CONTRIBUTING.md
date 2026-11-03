# Contributing to Kero Cabinet

Thank you for helping improve parametric cabinet design in SketchUp. Start with an issue for a substantial change so its scope can be discussed before implementation.

## Report a bug

Use the [bug report form](https://github.com/keremdemirer/kero-cabinet/issues/new?template=bug_report.yml). Include the plugin version, SketchUp version, operating system, exact cabinet settings, reproduction steps and expected versus actual behavior. For cut-list issues, include sheet dimensions, kerf, trim, rotation and material thicknesses. Screenshots help; remove private model information before posting. Never include access tokens or other credentials.

## Request a feature

Describe the woodworking or design task, the current obstacle and a concrete example of the desired result. For hardware-related requests, link the exact manufacturer's technical sheet and identify the relevant model.

## Submit a pull request

- Keep repository content, interface labels, generated names, errors, comments and tests in English.
- Preserve saved cabinet parameters and explain any geometry or migration changes.
- Keep changes focused. Include meaningful regression coverage for behavior changes.
- Run the relevant checks in [Development](docs/DEVELOPMENT.md); run each Ruby test file separately.
- Describe the problem, resulting behavior, validation and any native SketchUp checks performed. Distinguish mocked tests from native verification.
- Do not modify version numbers or update checksums for a documentation-only change. Runtime releases must keep registration, active version and `update.json` consistent.

The project currently has no selected license. Do not add or change licensing as part of an unrelated pull request.
