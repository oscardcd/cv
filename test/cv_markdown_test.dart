import 'package:flutter_test/flutter_test.dart';

import '../tool/build_cv.dart';

const _sample = '''
---
name: Ada Lovelace
title: Engineer
photo: assets/photo.jpg
chips:
  - icon: place
    text: London
contacts:
  - label: Email
    icon: mail
    display: ada@example.com
    url: mailto:ada@example.com
theme:
  primary: "#123456"
  background: "#F8FAFC"
contact_note: Say hi.
quote: Keep it simple.
copyright: © 2026 Ada
---

## About

Analytical engines and
wrapped lines.

Second paragraph.

## Skills

- Math
- Writing

## Expertise

### Engines · architecture
Builds them.

### Notes
Plain blocks work too.

## Experience

### Engineer · Acme
Jan 2024 — Now · Remote

- Built engines.
- Wrote docs.

## Projects

### Engine
The analytical engine.

[Website](https://example.com)
[Code](https://github.com/ada/engine)
''';

void main() {
  test('maps front matter and body into the JSON the app reads', () {
    final cv = parseCvMarkdown(_sample);
    final profile = cv['profile'] as Map<String, dynamic>;

    expect(profile['name'], 'Ada Lovelace');
    expect(profile['title'], 'Engineer');
    expect(profile['photo'], 'assets/photo.jpg');
    expect(
      profile['summary'],
      'Analytical engines and wrapped lines.\n\nSecond paragraph.',
    );
    expect(profile['meta'], [
      {'icon': 'place', 'text': 'London'},
    ]);

    expect((cv['contacts'] as List).first, {
      'label': 'Email',
      'display': 'ada@example.com',
      'icon': 'mail',
      'url': 'mailto:ada@example.com',
    });
    expect(cv['skills'], ['Math', 'Writing']);

    final expertise = cv['expertise'] as List;
    expect(expertise.first, {
      'icon': 'architecture',
      'title': 'Engines',
      'description': 'Builds them.',
    });
    expect((expertise.last as Map)['icon'], '');
    expect((expertise.last as Map)['title'], 'Notes');

    final project = (cv['projects'] as List).first as Map<String, dynamic>;
    expect(project['name'], 'Engine');
    expect(project['description'], 'The analytical engine.');
    expect(project['links'], [
      {'label': 'Website', 'url': 'https://example.com'},
      {'label': 'Code', 'url': 'https://github.com/ada/engine'},
    ]);

    expect(cv['theme'], {'primary': '#123456', 'background': '#F8FAFC'});
    expect(cv['contactNote'], 'Say hi.');
    expect(cv['quote'], 'Keep it simple.');
    expect(cv['copyright'], '© 2026 Ada');
  });

  test('keeps links that share a line with text', () {
    final cv = parseCvMarkdown(
      '---\nname: Ada\n---\n\n## Projects\n\n### Demo\n'
      'Try it: [Live](https://example.com/demo) now.\n',
    );
    final project = (cv['projects'] as List).first as Map<String, dynamic>;
    expect(project['description'], 'Try it: now.');
    expect(project['links'], [
      {'label': 'Live', 'url': 'https://example.com/demo'},
    ]);
  });

  test('rejects a file without front matter', () {
    expect(() => parseCvMarkdown('# Just text'), throwsFormatException);
  });
}
