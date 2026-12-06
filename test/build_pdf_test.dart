import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../tool/build_pdf.dart';

void main() {
  test('renders the committed cv.json into a PDF', () async {
    final json =
        jsonDecode(File('assets/data/cv.json').readAsStringSync())
            as Map<String, dynamic>;

    final bytes = await buildCvPdf(json);

    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    expect(bytes.length, greaterThan(1000));
  });

  test('falls back to defaults when fields and colours are missing', () async {
    final bytes = await buildCvPdf({
      'profile': {'name': 'Ada Lovelace'},
      'theme': {'primary': 'not-a-colour'},
      'skills': [],
    });

    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });

  test('contacts expose the real address for ATS parsers', () {
    expect(
      atsContactText({
        'display': 'Oscar Correa',
        'url': 'https://www.linkedin.com/in/oscardcdavid',
      }),
      'www.linkedin.com/in/oscardcdavid',
    );
    expect(
      atsContactText({'display': 'Me', 'url': 'mailto:a@b.co'}),
      'a@b.co',
    );
    expect(atsContactText({'display': 'Only display'}), 'Only display');
  });
}
