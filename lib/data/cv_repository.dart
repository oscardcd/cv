import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/cv_data.dart';

class CvRepository {
  const CvRepository({this.assetPath = 'assets/data/cv.json'});

  final String assetPath;

  Future<CvData> load() async {
    final raw = await rootBundle.loadString(assetPath);
    return CvData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}
