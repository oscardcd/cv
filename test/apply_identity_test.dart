import 'package:flutter_test/flutter_test.dart';

import '../tool/apply_identity.dart';

void main() {
  const head = '''
<head>
  <meta name="description" content="stale">
  <meta name="apple-mobile-web-app-title" content="stale">
  <meta property="og:title" content="stale">
  <meta property="og:url" content="https://stale.example/">
  <title>stale</title>
</head>''';

  test('rewriteHtml updates title, description and og tags', () {
    final out = rewriteHtml(
      head,
      name: 'Ada Lovelace',
      title: 'Ada Lovelace — Engineer',
      description: 'Builds things.',
      siteUrl: 'https://ada.github.io/cv/',
    );

    expect(out, contains('<title>Ada Lovelace — Engineer</title>'));
    expect(out, contains('name="description" content="Builds things."'));
    expect(
      out,
      contains('name="apple-mobile-web-app-title" content="Ada Lovelace"'),
    );
    expect(
      out,
      contains('property="og:url" content="https://ada.github.io/cv/"'),
    );
    expect(out, isNot(contains('stale')));
  });

  test('rewriteHtml is idempotent', () {
    String apply(String html) => rewriteHtml(
      html,
      name: 'Ada & Co',
      title: 'Ada & Co — Engineer',
      description: 'A & B',
      siteUrl: 'https://ada.github.io/cv/',
    );

    final once = apply(head);
    expect(apply(once), once);
    expect(once, contains('content="A &amp; B"'));
  });

  test('rewriteHtml leaves pages without the tag untouched', () {
    const html = '<head><title>x</title></head>';
    final out = rewriteHtml(
      html,
      name: 'Ada',
      title: 'Ada',
      description: 'desc',
    );
    expect(out, '<head><title>Ada</title></head>');
  });

  test('rewriteManifest sets identity and keeps the icons', () {
    final manifest = <String, dynamic>{
      'name': 'stale',
      'short_name': 'stale',
      'description': 'stale',
      'icons': [
        {'src': 'icons/Icon-192.png', 'sizes': '192x192'},
      ],
    };

    final out = rewriteManifest(
      manifest,
      name: 'Ada Lovelace',
      title: 'Ada Lovelace — Engineer',
      description: 'Builds things.',
    );

    expect(out['name'], 'Ada Lovelace — Engineer');
    expect(out['short_name'], 'Ada Lovelace');
    expect(out['description'], 'Builds things.');
    expect(out['icons'], manifest['icons']);
  });

  test('turns an emoji favicon into an inline SVG', () {
    final out = rewriteHtml(
      '<head>\n  <link rel="icon" type="image/png" href="favicon.png">\n</head>',
      name: 'Ada',
      title: 'Ada',
      description: 'Builds things.',
      favicon: '🚀',
    );

    expect(out, contains('type="image/svg+xml"'));
    expect(out, isNot(contains('favicon.png')));
    final href = out.split('href="')[1].split('"').first;
    expect(
      Uri.decodeComponent(href),
      contains('<text y=".9em" font-size="90">🚀</text>'),
    );
  });

  test('accepts an icon file path and inserts the link when missing', () {
    final out = rewriteHtml(
      '<head></head>',
      name: 'Ada',
      title: 'Ada',
      description: 'Builds things.',
      favicon: 'icons/rocket.svg',
    );

    expect(out, contains('<link rel="icon" href="icons/rocket.svg">'));
  });
}
