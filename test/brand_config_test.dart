import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_bazaar_delivery/brand/brand_config.dart';

/// lib/brand/brand_config.dart is generated from brand/brand.json; this
/// fails if someone edits one without re-running the brand script.
void main() {
  test('generated BrandConfig matches brand/brand.json', () {
    final Map<String, dynamic> brand =
        jsonDecode(File('brand/brand.json').readAsStringSync()) as Map<String, dynamic>;
    String hex(int argb) => '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

    expect(BrandConfig.appName, brand['appName']);
    expect(hex(BrandConfig.primary.toARGB32()), (brand['primaryColor'] as String).toUpperCase());
    expect(hex(BrandConfig.accent.toARGB32()), (brand['accentColor'] as String).toUpperCase());
    expect(File('android/app/build.gradle').readAsStringSync(),
        contains('applicationId "${brand['androidApplicationId']}"'));
  });
}
