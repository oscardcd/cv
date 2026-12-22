// Builds web/cv.pdf from assets/data/cv.json so the page can offer a download.
// Pure Dart on purpose: no Flutter/dart:ui imports, so `dart run` works.
//
// Usage: dart run tool/build_pdf.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

const jsonPath = 'assets/data/cv.json';
const outputPath = 'web/cv.pdf';

Future<void> main() async {
  final json = jsonDecode(File(jsonPath).readAsStringSync());
  if (json is! Map<String, dynamic>) {
    stderr.writeln('build_pdf: $jsonPath is not a JSON object.');
    exit(1);
  }

  // No photo in the PDF: the resume checklist forbids it. The web keeps it.
  final bytes = await buildCvPdf(json);
  File(outputPath)
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes);
  stdout.writeln('build_pdf: wrote $outputPath');
}

/// Renders the CV into PDF bytes. Tolerant by design: missing keys and
/// unreadable colours fall back to defaults instead of crashing the build.
Future<Uint8List> buildCvPdf(
  Map<String, dynamic> json, {
  Uint8List? photo,
}) async {
  final palette = _palette(json['theme']);
  final profile = _map(json['profile']);
  final contacts = _maps(json['contacts']);
  final skills = _strings(json['skills']);
  final expertise = _maps(json['expertise']);
  final experience = _maps(json['experience']);
  final education = _maps(json['education']);
  final projects = _maps(json['projects']);

  final body = pw.TextStyle(
    fontSize: 8.9,
    lineSpacing: 2.1,
    color: palette.muted,
  );
  final small = pw.TextStyle(
    fontSize: 8.4,
    lineSpacing: 2,
    color: palette.muted,
  );

  final doc = pw.Document(
    title: _text(profile['name']),
    author: _text(profile['name']),
    subject: _text(profile['title']),
  );

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(34, 26, 34, 22),
      footer: (context) => pw.Container(
        margin: const pw.EdgeInsets.only(top: 10),
        padding: const pw.EdgeInsets.only(top: 5),
        decoration: pw.BoxDecoration(
          border: pw.Border(top: pw.BorderSide(color: palette.line, width: .6)),
        ),
        child: pw.Row(
          children: [
            pw.Expanded(
              child: pw.Text(
                [
                  _text(json['quote']),
                  _text(json['copyright']),
                ].where((s) => s.isNotEmpty).join('   ·   '),
                style: small,
              ),
            ),
            pw.Text(
              '${context.pageNumber}/${context.pagesCount}',
              style: small,
            ),
          ],
        ),
      ),
      build: (context) => [
        _header(profile, contacts, palette, photo),
        if (_text(profile['summary']).isNotEmpty)
          _section(
            'Professional Summary',
            pw.Text(_text(profile['summary']), style: body),
            palette,
          ),
        if (skills.isNotEmpty)
          _section(
            'Technical Skills',
            pw.Text(skills.join(', '), style: body),
            palette,
          ),
        if (projects.isNotEmpty)
          _section(
            'Projects',
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                for (final project in projects)
                  _project(project, palette, body),
              ],
            ),
            palette,
          ),
        if (experience.isNotEmpty)
          _section(
            'Experience',
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                for (final job in experience) _job(job, palette, body),
              ],
            ),
            palette,
          ),
        if (education.isNotEmpty)
          _section(
            'Education',
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                for (final item in education) _job(item, palette, body),
              ],
            ),
            palette,
          ),
        if (expertise.isNotEmpty)
          _section(
            'Core Competencies',
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                for (final item in expertise)
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 5),
                    child: pw.RichText(
                      text: pw.TextSpan(
                        children: [
                          pw.TextSpan(
                            text: '${_text(item['title'])}   ',
                            style: body.copyWith(
                              fontWeight: pw.FontWeight.bold,
                              color: palette.ink,
                            ),
                          ),
                          pw.TextSpan(text: _text(item['description'])),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            palette,
          ),
      ],
    ),
  );

  return doc.save();
}

pw.Widget _header(
  Map<String, dynamic> profile,
  List<Map<String, dynamic>> contacts,
  _Palette palette,
  Uint8List? photo,
) {
  final meta = [
    for (final item in _maps(profile['meta']))
      if (_text(item['text']).isNotEmpty) _text(item['text']),
  ];

  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          if (photo != null)
            pw.Container(
              width: 62,
              height: 62,
              margin: const pw.EdgeInsets.only(right: 14),
              child: pw.ClipRRect(
                horizontalRadius: 6,
                verticalRadius: 6,
                child: pw.Image(pw.MemoryImage(photo), fit: pw.BoxFit.cover),
              ),
            ),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  _text(profile['name']),
                  style: pw.TextStyle(
                    fontSize: 22,
                    fontWeight: pw.FontWeight.bold,
                    color: palette.ink,
                  ),
                ),
                pw.SizedBox(height: 3),
                pw.Text(
                  _text(profile['title']),
                  style: pw.TextStyle(
                    fontSize: 11.5,
                    fontWeight: pw.FontWeight.bold,
                    color: palette.primary,
                  ),
                ),
                if (meta.isNotEmpty) ...[
                  pw.SizedBox(height: 4),
                  pw.Text(
                    meta.join('  ·  '),
                    style: pw.TextStyle(fontSize: 8.6, color: palette.muted),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      if (contacts.isNotEmpty) ...[
        pw.SizedBox(height: 8),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            for (final contact in contacts)
              pw.Row(
                mainAxisSize: pw.MainAxisSize.min,
                children: [
                  pw.Text(
                    '${_text(contact['label'])}: ',
                    style: pw.TextStyle(
                      fontSize: 8.6,
                      fontWeight: pw.FontWeight.bold,
                      color: palette.ink,
                    ),
                  ),
                  _link(
                    _text(contact['url']),
                    atsContactText(contact),
                    palette,
                    fontSize: 8.6,
                  ),
                ],
              ),
          ],
        ),
      ],
      pw.SizedBox(height: 12),
      pw.Divider(color: palette.line, thickness: .8, height: 1),
    ],
  );
}

pw.Widget _job(
  Map<String, dynamic> job,
  _Palette palette,
  pw.TextStyle body,
) {
  final bullets = _strings(job['bullets']);
  final role = _text(job['role']);
  final company = _text(job['company']);
  final period = _text(job['period']);
  final location = _text(job['location']);
  // ASCII only: the base-14 Helvetica has no Unicode support, and em dashes
  // and bullet glyphs would vanish from the text layer ATS parsers read.
  final title = [role, company].where((part) => part.isNotEmpty).join(' - ');

  return pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 5),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              child: pw.Text(
                title,
                style: body.copyWith(
                  fontWeight: pw.FontWeight.bold,
                  color: palette.ink,
                ),
              ),
            ),
            if (period.isNotEmpty)
              pw.Text(
                period,
                style: body.copyWith(fontSize: 8.8, color: palette.muted),
              ),
          ],
        ),
        if (location.isNotEmpty)
          pw.Text(location, style: body.copyWith(fontSize: 8.8)),
        for (final bullet in bullets)
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 2),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('-  ', style: body),
                pw.Expanded(child: pw.Text(bullet, style: body)),
              ],
            ),
          ),
      ],
    ),
  );
}

pw.Widget _project(
  Map<String, dynamic> project,
  _Palette palette,
  pw.TextStyle body,
) {
  final links = _maps(project['links']);
  return pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 5),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          _text(project['name']),
          style: body.copyWith(
            fontWeight: pw.FontWeight.bold,
            color: palette.ink,
          ),
        ),
        if (_text(project['description']).isNotEmpty)
          pw.Text(_text(project['description']), style: body),
        for (final bullet in _strings(project['bullets']))
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 2),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('-  ', style: body),
                pw.Expanded(child: pw.Text(bullet, style: body)),
              ],
            ),
          ),
        if (links.isNotEmpty)
          pw.Wrap(
            spacing: 12,
            children: [
              for (final link in links)
                _link(
                  _text(link['url']),
                  '${_text(link['label'])}: ${_atsUrl(_text(link['url']))}',
                  palette,
                  fontSize: 8.6,
                ),
            ],
          ),
      ],
    ),
  );
}

pw.Widget _link(
  String url,
  String label,
  _Palette palette, {
  required double fontSize,
}) {
  final style = pw.TextStyle(
    fontSize: fontSize,
    color: palette.primary,
    decoration: pw.TextDecoration.underline,
  );
  if (url.isEmpty || !url.contains(':')) {
    return pw.Text(label, style: style);
  }
  return pw.UrlLink(
    destination: url,
    child: pw.Text(label, style: style),
  );
}

pw.Widget _section(String title, pw.Widget child, _Palette palette) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.SizedBox(height: 8),
      pw.Text(
        title.toUpperCase(),
        style: pw.TextStyle(
          fontSize: 8.6,
          letterSpacing: 1.2,
          fontWeight: pw.FontWeight.bold,
          color: palette.primary,
        ),
      ),
      pw.SizedBox(height: 5),
      child,
    ],
  );
}

class _Palette {
  const _Palette(this.primary, this.ink, this.muted, this.line);

  final PdfColor primary;
  final PdfColor ink;
  final PdfColor muted;
  final PdfColor line;
}

/// Same defaults as `CvTheme` in lib/models/cv_data.dart, duplicated because
/// this tool must stay free of Flutter imports.
_Palette _palette(Object? value) {
  final json = value is Map<String, dynamic>
      ? value
      : const <String, dynamic>{};

  PdfColor color(String key, int fallback) {
    final raw = json[key];
    if (raw is! String) return PdfColor.fromInt(fallback);
    final hex = raw.trim().replaceFirst('#', '');
    if (hex.length != 6) return PdfColor.fromInt(fallback);
    final parsed = int.tryParse(hex, radix: 16);
    return PdfColor.fromInt(parsed ?? fallback);
  }

  return _Palette(
    color('primary', 0x02569B),
    color('ink', 0x0F172A),
    color('muted', 0x475569),
    color('line', 0xE2E8F0),
  );
}

Map<String, dynamic> _map(Object? value) =>
    value is Map<String, dynamic> ? value : const {};

List<Map<String, dynamic>> _maps(Object? value) => [
  if (value is List)
    for (final item in value)
      if (item is Map<String, dynamic>) item,
];

List<String> _strings(Object? value) => [
  if (value is List)
    for (final item in value)
      if (item != null && item.toString().isNotEmpty) item.toString(),
];

/// ATS screeners read the text layer, not the link annotation, so contacts
/// show the real address instead of a display name.
String atsContactText(Map<String, dynamic> contact) {
  final url = _text(contact['url']).trim();
  if (url.isEmpty) return _text(contact['display']).trim();
  if (url.startsWith('mailto:')) return url.substring(7);
  if (url.startsWith('tel:')) {
    final display = _text(contact['display']).trim();
    return display.isEmpty ? url.substring(4) : display;
  }
  return _atsUrl(url);
}

String _atsUrl(String url) => url
    .replaceFirst(RegExp(r'^https?://'), '')
    .replaceFirst(RegExp(r'/+$'), '');

/// The built-in PDF fonts only cover Latin-1, so typographic characters are
/// mapped to ASCII and anything else is dropped (a missing glyph would render
/// as a blank hole instead).
String _text(Object? value) {
  if (value is! String) return '';
  return value
      .replaceAll('—', '-')
      .replaceAll('–', '-')
      .replaceAll(RegExp('[\u2018\u2019]'), "'")
      .replaceAll(RegExp('[\u201C\u201D]'), '"')
      .replaceAll('…', '...')
      .replaceAll(RegExp(r'[^\x00-\xFF]'), '');
}
