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
    expect(data.experience.length, 6);
    expect(data.experience.first.company, 'Paguí');
    expect(data.experience.first.bullets, isNotEmpty);
    expect(data.education.single.company, 'SENA');
    expect(data.projects.map((p) => p.name), contains('Pagui'));
    expect(data.projects.map((p) => p.name), contains('Smarty Kids'));
    expect(data.projects.first.bullets, isNotEmpty);

    final labels = data.contacts.map((c) => c.label);
    expect(labels, containsAll(['Email', 'Phone', 'LinkedIn', 'GitHub']));

    final phone = data.contacts.firstWhere((c) => c.label == 'Phone');
    expect(phone.url, 'tel:+573207922066');

    expect(data.quote, isNotEmpty);
    expect(data.copyright, isNotEmpty);
  });
}
