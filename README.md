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

All text and links live in `lib/main.dart` as top-level constants
(`_skills`, `_expertise`, `_projects`) plus the `_Header`/`_About` widgets.
