// Builds assets/data/cv.json from cv.md (front matter + markdown body).
// The app only ever reads the JSON, so the page has a single source of truth
// that is easy to edit by hand.
//
// Usage: dart run tool/build_cv.dart [path/to/cv.md]
import 'dart:convert';
import 'dart:io';

import 'package:yaml/yaml.dart';

const outputPath = 'assets/data/cv.json';
const defaultSourcePath = 'cv.md';

void main(List<String> args) {
  final source = File(args.isEmpty ? defaultSourcePath : args.first);
  if (!source.existsSync()) {
    stderr.writeln('build_cv: ${source.path} not found.');
    exit(1);
  }

  final cv = parseCvMarkdown(source.readAsStringSync());
  File(outputPath)
    ..createSync(recursive: true)
    ..writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(cv)}\n');
  stdout.writeln('build_cv: wrote $outputPath from ${source.path}');
}

/// Converts the CV markdown into the JSON shape the app expects.
Map<String, dynamic> parseCvMarkdown(String source) {
  final front = RegExp(
    r'^---[ \t]*\r?\n([\s\S]*?)\r?\n---[ \t]*(?:\r?\n|$)',
  ).firstMatch(source);
  if (front == null) {
    throw const FormatException(
      'cv.md must start with a "---" front matter block.',
    );
  }

  final meta = _plain(loadYaml(front.group(1)!)) as Map<String, dynamic>;
  final sections = _sections(source.substring(front.end));

  return {
    'profile': {
      'name': _text(meta['name']),
      'title': _text(meta['title']),
      'photo': _text(meta['photo']),
      'summary': _prose(sections['about'] ?? ''),
      'meta': _chips(meta['chips']),
    },
    'contacts': _contacts(meta['contacts']),
    'skills': _list(sections['skills'] ?? ''),
    'expertise': _blocks(sections['expertise'] ?? '')
        .map(
          (block) => {
            'icon': block.icon,
            'title': block.title,
            'description': block.description,
          },
        )
        .toList(),
    'experience': _experience(sections['experience'] ?? ''),
    'education': _experience(sections['education'] ?? ''),
    'projects': _blocks(sections['projects'] ?? '')
        .map(
          (block) => {
            'name': block.title,
            'description': block.description,
            'bullets': block.bullets,
            'links': [
              for (final link in block.links)
                {'label': link.label, 'url': link.url},
            ],
          },
        )
        .toList(),
    'theme': _theme(meta['theme']),
    'favicon': _text(meta['favicon']),
    'contactNote': _text(meta['contact_note']),
    'quote': _text(meta['quote']),
    'copyright': _text(meta['copyright']),
  };
}

/// `## Heading` → { "heading": "raw section body" } (lower-cased keys).
Map<String, String> _sections(String body) {
  final out = <String, String>{};
  String? current;
  final buffer = StringBuffer();

  void flush() {
    if (current != null) out[current] = buffer.toString().trim();
    buffer.clear();
  }

  for (final line in const LineSplitter().convert(body)) {
    final heading = RegExp(r'^##\s+(.+)$').firstMatch(line);
    if (heading != null) {
      flush();
      current = heading.group(1)!.trim().toLowerCase();
    } else if (current != null) {
      buffer.writeln(line);
    }
  }
  flush();
  return out;
}

typedef _Block = ({
  String title,
  String icon,
  String description,
  List<({String label, String url})> links,
  List<String> bullets,
});

/// Splits a section into `### Title · icon` blocks.
List<_Block> _blocks(String section) {
  final blocks = <_Block>[];
  String? title;
  String icon = '';
  final lines = <String>[];

  void flush() {
    if (title == null) return;
    final links = <({String label, String url})>[];
    final prose = <String>[];
    final bullets = <String>[];
    for (final line in lines) {
      if (line.trimLeft().startsWith('-')) {
        bullets.add(
          line.trimLeft().replaceFirst(RegExp(r'^-\s*'), '').trim(),
        );
        continue;
      }
      final matches = _link.allMatches(line).toList();
      if (matches.isEmpty) {
        prose.add(line);
        continue;
      }
      for (final match in matches) {
        links.add((label: match.group(1)!.trim(), url: match.group(2)!.trim()));
      }
      // Keep whatever text surrounds the link, e.g. "Demo: [x](y)".
      final rest = line
          .replaceAll(_link, ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      if (rest.trim().isNotEmpty) prose.add(rest);
    }
    blocks.add((
      title: title,
      icon: icon,
      description: _prose(prose.join('\n')),
      links: links,
      bullets: bullets,
    ));
    lines.clear();
  }

  for (final line in const LineSplitter().convert(section)) {
    final heading = RegExp(r'^###\s+(.+)$').firstMatch(line);
    if (heading == null) {
      lines.add(line);
      continue;
    }
    flush();
    final parts = heading.group(1)!.split('·');
    title = parts.first.trim();
    icon = parts.length > 1 ? parts[1].trim() : '';
  }
  flush();
  return blocks;
}

/// Splits a section into `### Role · Company` blocks.
///
/// The first plain line under a heading is `period · location`; lines that
/// start with `-` are bullets. Kept tolerant: any of the parts may be absent.
List<Map<String, dynamic>> _experience(String section) {
  final jobs = <Map<String, dynamic>>[];
  String? role;
  var company = '';
  var period = '';
  var location = '';
  final bullets = <String>[];

  void flush() {
    if (role == null) return;
    jobs.add({
      'role': role,
      'company': company,
      'period': period,
      'location': location,
      'bullets': bullets.toList(),
    });
    bullets.clear();
  }

  for (final line in const LineSplitter().convert(section)) {
    final heading = RegExp(r'^###\s+(.+)$').firstMatch(line);
    if (heading != null) {
      flush();
      final parts = heading.group(1)!.split('·');
      role = parts.first.trim();
      company = parts.length > 1 ? parts[1].trim() : '';
      period = '';
      location = '';
      continue;
    }
    final text = line.trim();
    if (text.isEmpty) continue;
    if (text.startsWith('-')) {
      bullets.add(text.replaceFirst(RegExp(r'^-\s*'), '').trim());
    } else if (period.isEmpty && bullets.isEmpty) {
      final parts = text.split('·');
      period = parts.first.trim();
      location = parts.length > 1 ? parts[1].trim() : '';
    }
  }
  flush();
  return jobs;
}

final _link = RegExp(r'\[([^\]]+)\]\(([^)]+)\)');

List<String> _list(String section) => [
  for (final line in const LineSplitter().convert(section))
    if (line.trimLeft().startsWith('-'))
      line.trimLeft().replaceFirst(RegExp(r'^-\s*'), '').trim(),
];

/// Joins wrapped lines into paragraphs (blank lines separate paragraphs).
String _prose(String raw) {
  final paragraphs = <String>[];
  for (final chunk in raw.split(RegExp(r'\n\s*\n'))) {
    final text = chunk
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .join(' ');
    if (text.isNotEmpty) paragraphs.add(text);
  }
  return paragraphs.join('\n\n');
}

Map<String, String> _theme(Object? value) {
  final map = _plain(value);
  if (map is! Map<String, dynamic>) return {};
  return {
    for (final entry in map.entries)
      if (_text(entry.value).isNotEmpty) entry.key: _text(entry.value),
  };
}

List<Map<String, String>> _chips(Object? value) {
  final list = _plain(value);
  if (list is! List) return [];
  return [
    for (final item in list)
      if (item is Map<String, dynamic>)
        {'icon': _text(item['icon']), 'text': _text(item['text'])},
  ];
}

List<Map<String, String>> _contacts(Object? value) {
  final list = _plain(value);
  if (list is! List) return [];
  return [
    for (final item in list)
      if (item is Map<String, dynamic>)
        {
          'label': _text(item['label']),
          'display': _text(item['display']),
          'icon': _text(item['icon']),
          'url': _text(item['url']),
        },
  ];
}

String _text(Object? value) => value?.toString().trim() ?? '';

/// Turns YamlMap/YamlList into plain Dart collections.
Object? _plain(Object? value) {
  if (value is YamlMap || value is Map) {
    final map = value as Map;
    return <String, dynamic>{
      for (final entry in map.entries) '${entry.key}': _plain(entry.value),
    };
  }
  if (value is YamlList || value is List) {
    return [for (final item in (value as List)) _plain(item)];
  }
  return value;
}
