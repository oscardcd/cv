# Flutter CV — online résumé template

A CV/resume site built with Flutter Web that you can deploy to GitHub Pages in
minutes: **edit one JSON file, push to `main`, and the deploy runs itself.**

> Demo: <https://oscardcd.github.io/cv/>

## Use this template

1. Click **Use this template** → **Create a new repository**
   (make it **public** — GitHub Pages on the free plan requires a public repo).
2. Edit [`cv.md`](cv.md) with your own content and colours.
3. Replace `assets/photo.jpg` with your photo (square, 512×512 works well).
4. Push to `main`. The workflow builds the app and publishes it to
   `https://<your-user>.github.io/<your-repo>/`.
5. **Once per repo:** enable Pages — **Settings → Pages → Source: GitHub
   Actions** — or from the CLI:

   ```bash
   gh api -X POST repos/<your-user>/<your-repo>/pages -f build_type=workflow
   ```

   GitHub's workflow token cannot do this for you, so the first run fails with
   an explicit message until it is done. After that, every push deploys.

No code changes are needed anywhere else: the page title, meta/OG tags and
`manifest.json` are generated from the JSON during the build.

## Edit your data

Everything lives in [`cv.md`](cv.md): a front matter block for the structured
bits and plain markdown for the rest. `assets/data/cv.json` is **generated**
from it (`dart run tool/build_cv.dart`) — never edit it by hand.
`web/cv.pdf` is generated too (`dart run tool/build_pdf.dart`) and backs the
**Download PDF** button in the header.

```markdown
---
name: Your Name
title: Your Role
photo: assets/photo.jpg
favicon: "🚀"          # tab icon: any emoji, or a path/URL to .svg/.png/.ico
chips:                 # small chips under the name
  - icon: place
    text: City, Country
contacts:              # header buttons + Contact rows
  - label: Email
    icon: mail
    display: you@example.com
    url: mailto:you@example.com
theme:                 # any "#RRGGBB" or "#AARRGGBB" hex
  primary: "#02569B"
  ink: "#0F172A"
  muted: "#475569"
  line: "#E2E8F0"
  background: "#F8FAFC"
contact_note: Sentence above the contact list.
quote: Footer quote.
copyright: © 2026 Your Name
---

## About
Free text — wrapped lines become one paragraph, blank lines split paragraphs.

## Skills
- Flutter
- Dart

## Expertise
### Authentication · lock
Secure login with Keycloak.

## Projects
### Your Project
One line description.

[Website](https://example.com)
```

Rules of thumb:

- `## About`, `## Skills`, `## Expertise`, `## Projects` are the sections.
- In *Expertise* and *Projects*, each `###` block is one card; the part after
  `·` is the icon key. In *Projects*, links are plain markdown links.
- `icon` values map to Material icons in
  [`lib/models/cv_data.dart`](lib/models/cv_data.dart) (`place`, `public`,
  `work`, `mail`, `link`, `code`, `whatsapp`, `lock`, `payment`, `bolt`, `ai`,
  `cloud`, `architecture`) — add your own key there if you need another icon.
- Theme keys you omit keep their defaults; an unreadable colour falls back to
  the default palette instead of breaking the build.

### Palette examples

Copy any row into the `theme:` block of `cv.md` (keys you skip keep the
default). All of them are light, so they work with the shipped `Colors.white`
cards and buttons.

| Palette | `primary` | `ink` | `muted` | `line` | `background` |
| --- | --- | --- | --- | --- | --- |
| **Cobalt** (default) | `#02569B` | `#0F172A` | `#475569` | `#E2E8F0` | `#F8FAFC` |
| **Graphite & Amber** (warm) | `#B45309` | `#1C1917` | `#57534E` | `#E7E5E4` | `#FAFAF9` |
| **Emerald** (health) | `#047857` | `#0F172A` | `#475569` | `#DDEAE3` | `#F7FBF8` |
| **Burgundy** (fintech) | `#9F1239` | `#1F1115` | `#5B5257` | `#EDE2E5` | `#FDF8F8` |
| **Violet** (product) | `#6D28D9` | `#111827` | `#4B5563` | `#E5E7EB` | `#FAFAFF` |
| **Cyan** (tech) | `#0891B2` | `#0F172A` | `#475569` | `#E2E8F0` | `#F8FAFC` |
| **Mono** (print-like) | `#111827` | `#111827` | `#6B7280` | `#E5E7EB` | `#FFFFFF` |

```yaml
theme:
  primary: "#B45309"
  ink: "#1C1917"
  muted: "#57534E"
  line: "#E7E5E4"
  background: "#FAFAF9"
```

A **dark** palette needs one more role (`surface`) because cards and outlined
buttons still paint `Colors.white`; without it the text on those surfaces would
be unreadable.
- `favicon` accepts an emoji (inlined as SVG, no binary file needed) or a
  path/URL to an image; it is applied by `tool/apply_identity.dart`, which CI
  runs on every deploy.
- `mailto:` opens the mail client; `https://wa.me/<phone-with-country-code>`
  opens WhatsApp.

## Custom domain

1. **Settings → Variables → Actions**: add `CUSTOM_DOMAIN` = `cv.example.com`
   and `BASE_HREF` = `/` (the app must be served from the domain root).
2. **Settings → Pages → Custom domain**: set the same domain and enable
   *Enforce HTTPS* once the certificate is issued.
3. In your DNS provider (Cloudflare: proxy **off** while the certificate is
   issued):

   | Type | Name | Value |
   | --- | --- | --- |
   | A | `@` | `185.199.108.153`, `185.199.109.153`, `185.199.110.153`, `185.199.111.153` |
   | AAAA | `@` | `2606:50c0:8000::153`, `2606:50c0:8001::153`, `2606:50c0:8002::153`, `2606:50c0:8003::153` |
   | CNAME | `www` | `<your-user>.github.io` |

## Local development

```bash
flutter pub get
dart run tool/build_cv.dart              # cv.md -> assets/data/cv.json
dart run tool/build_pdf.dart             # cv.json -> web/cv.pdf (download button)
dart run tool/apply_identity.dart        # sync title/meta with cv.json (optional)
flutter run -d chrome
```

Release build (substitute your repo name):

```bash
flutter build web --release --base-href /<your-repo>/
```

## How it works

- `cv.md` → `assets/data/cv.json` ([`tool/build_cv.dart`](tool/build_cv.dart))
  → parsed into entities by
  [`lib/data/cv_repository.dart`](lib/data/cv_repository.dart) +
  [`lib/models/cv_data.dart`](lib/models/cv_data.dart); the UI is a plain
  `FutureBuilder` on top of it.
- Sections collapse on tap and can be reordered by dragging the handle on the
  right; the order is stored per browser in `localStorage`.
- [`tool/build_pdf.dart`](tool/build_pdf.dart) renders the same JSON into
  `web/cv.pdf` with the `pdf` package (dev-only), so the header button serves a
  real file — no runtime dependency and no browser print dialog.
- [`tool/apply_identity.dart`](tool/apply_identity.dart) rewrites `<title>`,
  meta/OG tags and `manifest.json` from the JSON (runs in CI).
- [`deploy.yml`](.github/workflows/deploy.yml): rebuilds the JSON from `cv.md`
  (and fails if the committed copy is stale), checks that Pages is enabled,
  runs `flutter analyze` + `flutter test` as a gate, then builds and deploys to
  Pages on every push to `main`. The `--base-href` follows the repository name,
  so forks work without edits.

## Requirements

- Flutter 3.44.8 (stable) — the workflow pins the version on purpose so a new
  Flutter deprecation cannot break your deploy; bump it when you want to.
- Public repository for Pages on the GitHub free plan.
- The app ships no third-party packages (links and storage use
  `dart:js_interop`); the build tool uses the official `yaml` package as a
  dev-only dependency to read `cv.md`.

## License

MIT — see [LICENSE](LICENSE).
