# CV — Óscar Correa

Online CV built with Flutter Web and deployed to GitHub Pages.

**Live:** https://oscardcd.github.io/cv/

## Stack

- Flutter 3.44 (web, release)
- Single-page layout, no third-party packages
- Deploy: GitHub Actions → GitHub Pages on every push to `main`

## Local

```bash
flutter pub get
flutter run -d chrome --web-port 8080
```

## Build

```bash
flutter build web --release --base-href /cv/
```

`--base-href /cv/` is required because the site is served from a subpath.

## Edit content

All text and links live in `assets/data/cv.json` (profile, contacts, skills,
expertise, projects, footer). The JSON is parsed into entities in
`lib/models/cv_data.dart` by `lib/data/cv_repository.dart`; no code changes are
needed to update the CV.

Icons in the JSON are string keys resolved through the `_icons` map in
`lib/models/cv_data.dart` — add a key there if you need a new icon.

Sections can be reordered by dragging the handle on the right of each header;
the order is stored in `localStorage` (`cv.sectionOrder`).
