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
}
