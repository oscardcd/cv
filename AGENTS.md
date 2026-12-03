# AGENTS.md — working rules for this repo

Read this before editing. The goal: keep the pipeline intact and every change
tested.

## Architecture — do not break the layers

```
cv.md  ──tool/build_cv.dart──►  assets/data/cv.json  ──CvRepository──►  CvData  ──►  lib/main.dart
(authored)      (parser)             (generated)          (load only)    (models)      (widgets)
```

| Layer | File | Owns | Must NOT do |
| --- | --- | --- | --- |
| Source of truth | `cv.md` | Content + theme | — |
| Build tool | `tool/build_cv.dart`, `tool/apply_identity.dart` | Markdown/YAML → JSON, HTML/manifest rewrite | Flutter/runtime imports |
| Generated output | `assets/data/cv.json` | — | **Never hand-edit**; regenerate it |
| Repository | `lib/data/cv_repository.dart` | Load asset, decode JSON | Parsing rules, UI |
| Models | `lib/models/cv_data.dart` | Tolerant parsing, defaults, icon map | Widgets, IO |
| Storage | `lib/data/local_storage.dart` | `localStorage` via `dart:js_interop` | Plugins, business logic |
| UI | `lib/main.dart` | Widgets, layout | File IO, JSON parsing, data fetches |

Rules:

- **No runtime dependencies.** Links and storage use `dart:js_interop`. Dev-only
  deps are allowed only when a build tool genuinely needs them (`yaml` is the
  precedent) and must stay `dev_dependencies`.
- **No new state-management** library. State is `setState` + `FutureBuilder`.
- **Parsing stays tolerant.** Missing keys, wrong types and invalid colours fall
  back to defaults — the build must never crash on user data. Preserve that when
  touching `cv_data.dart` or the tools.
- **One icon map.** New icon key = entry in `_icons` (`cv_data.dart`) + a line in
  README's icon list. Nothing else.
- **Theme roles keep defaults.** A new role needs a default in `CvTheme` and a
  note in README.
- **Pure functions in tools.** Parsers/rewriters are top-level and side-effect
  free so tests can import them (`test/cv_markdown_test.dart`,
  `test/apply_identity_test.dart`).
- **`main()` stays thin.** No work at import time.

## Tests — required, not optional

Gate (same as CI in `.github/workflows/deploy.yml`):

```bash
dart run tool/build_cv.dart     # if cv.md changed
flutter analyze
flutter test
```

- Any new non-trivial logic — a branch, a loop, a parser, colour/validation,
  storage — ships with a test in the layer it belongs to:
  - `test/cv_markdown_test.dart` → `tool/build_cv.dart`
  - `test/cv_data_test.dart` → JSON→entities mapping and defaults
  - `test/apply_identity_test.dart` → HTML/manifest rewriting
  - widget tests in `test/` → UI behaviour added to `main.dart`
- Bug fix: write the failing test first, then fix.
- Never merge with `flutter analyze` or `flutter test` red.

## Change flow

1. Branch from `main` (never commit to `main` directly).
2. Make the change; regenerate `cv.json` if `cv.md` changed and commit it —
   local dev reads the committed file.
3. Run the gate above.
4. Open a PR to `main`; CI must be green before merge.

## PR checklist

- [ ] `dart run tool/build_cv.dart` run and `assets/data/cv.json` committed (if `cv.md` changed)
- [ ] `flutter analyze` clean
- [ ] `flutter test` green, new logic covered
- [ ] README updated when a key, icon, theme role or behaviour changes
- [ ] No new runtime dependency, no hand-edited generated file
