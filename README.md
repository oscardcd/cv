# Flutter CV — online résumé template

A CV/resume site built with Flutter Web that you can deploy to GitHub Pages in
minutes: **edit one JSON file, push to `main`, and the deploy runs itself.**

> Demo: <https://oscardcd.github.io/cv/>

## Use this template

1. Click **Use this template** → **Create a new repository**
   (make it **public** — GitHub Pages on the free plan requires a public repo).
2. Edit [`assets/data/cv.json`](assets/data/cv.json) with your own data.
3. Replace `assets/photo.jpg` with your photo (square, 512×512 works well).
4. Push to `main`. The workflow builds the app and publishes it to
   `https://<your-user>.github.io/<your-repo>/`.
5. First run only: if Pages was not enabled automatically, go to
   **Settings → Pages → Source: GitHub Actions** and re-run the workflow.

No code changes are needed anywhere else: the page title, meta/OG tags and
`manifest.json` are generated from the JSON during the build.

## Edit your data

Everything the page shows comes from `assets/data/cv.json`:

| Key | Type | What it is |
| --- | --- | --- |
| `profile.name` | string | Your name (header + page title) |
| `profile.title` | string | Role/headline under your name |
| `profile.photo` | string | Asset path, e.g. `assets/photo.jpg` |
| `profile.summary` | string | The *About* text (also used for the meta description) |
| `profile.meta` | array | Small chips: `{ "icon": "place", "text": "City, Country" }` |
| `contacts` | array | `{ "label", "display", "icon", "url" }` — buttons in the header and rows in *Contact* |
| `skills` | array of strings | Skill chips |
| `expertise` | array | `{ "icon", "title", "description" }` cards |
| `projects` | array | `{ "name", "description", "links": [{ "label", "url" }] }` |
| `contactNote` | string | Sentence above the contact list |
| `quote` | string | Footer quote |
| `copyright` | string | Footer line |

`icon` values are string keys mapped to Material icons in
[`lib/models/cv_data.dart`](lib/models/cv_data.dart) (`place`, `public`, `work`,
`mail`, `link`, `code`, `whatsapp`, `lock`, `payment`, `bolt`, `ai`, `cloud`,
`architecture`). Add your own key there if you need another icon.

Tip: a `mailto:` URL opens the mail client, `https://wa.me/<phone-with-country-code>`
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
dart run tool/apply_identity.dart        # sync title/meta with cv.json (optional)
flutter run -d chrome
```

Release build (substitute your repo name):

```bash
flutter build web --release --base-href /<your-repo>/
```

## How it works

- `assets/data/cv.json` → parsed into entities by
  [`lib/data/cv_repository.dart`](lib/data/cv_repository.dart) +
  [`lib/models/cv_data.dart`](lib/models/cv_data.dart); the UI is a plain
  `FutureBuilder` on top of it.
- Sections collapse on tap and can be reordered by dragging the handle on the
  right; the order is stored per browser in `localStorage`.
- [`tool/apply_identity.dart`](tool/apply_identity.dart) rewrites `<title>`,
  meta/OG tags and `manifest.json` from the JSON (runs in CI).
- [`deploy.yml`](.github/workflows/deploy.yml): `flutter analyze` +
  `flutter test` gate, then build and deploy to Pages on every push to `main`.
  The `--base-href` follows the repository name, so forks work without edits.

## Requirements

- Flutter 3.x (stable channel).
- Public repository for Pages on the GitHub free plan.
- No third-party packages: links and storage use `dart:js_interop`.

## License

MIT — see [LICENSE](LICENSE).
