import 'dart:convert';
import 'dart:io';

import 'package:cv/models/cv_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('assets/data/cv.json maps to the expected entities', () {
    final raw = File('assets/data/cv.json').readAsStringSync();
    final data = CvData.fromJson(jsonDecode(raw) as Map<String, dynamic>);

    expect(data.profile.name, isNotEmpty);
    expect(data.profile.meta, isNotEmpty);
    expect(data.skills, isNotEmpty);
    expect(data.expertise.length, greaterThanOrEqualTo(5));
    expect(data.experience.length, 2);
    expect(data.experience.first.company, 'Paguí');
    expect(data.experience.first.bullets, isNotEmpty);
    expect(data.projects.map((p) => p.name), contains('Pagui'));
    expect(data.projects.map((p) => p.name), contains('Smarty Kids'));

    final labels = data.contacts.map((c) => c.label);
    expect(labels, containsAll(['Email', 'LinkedIn', 'WhatsApp']));

    final whatsapp = data.contacts.firstWhere((c) => c.label == 'WhatsApp');
    expect(whatsapp.url, 'https://wa.me/573207922066');

    expect(data.quote, isNotEmpty);
    expect(data.copyright, isNotEmpty);
  });
}
