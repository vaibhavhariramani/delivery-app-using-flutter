// Applies a brand (name, store IDs, colours, icon) and, optionally, a
// private Firebase config to this app.
//
//   dart run tool/brand/apply_brand.dart                      # default brand in brand/
//   dart run tool/brand/apply_brand.dart --brand ../my-brand  # your own brand folder
//   dart run tool/brand/apply_brand.dart --brand ../my-brand --firebase ../my-secrets --icons
//
// A brand folder holds brand.json (see brand/brand.json and BRANDING.md) and,
// optionally, the icon it names. It contains nothing secret, so it can live
// in a public repo.
//
// --firebase points at a folder with any of firebase_options.dart,
// google-services.json and GoogleService-Info.plist. They are copied to the
// git-ignored places Flutter reads them from and are never committed.
//
// --icons regenerates launcher icons from the brand's icon with
// flutter_launcher_icons.
//
// Safe to run repeatedly and in any order: every step rewrites a value in
// place rather than appending.
import 'dart:convert';
import 'dart:io';

const String _defaultBrandDir = 'brand';
const String _generatedDart = 'lib/brand/brand_config.dart';
const String _iconTarget = 'assets/icons/app_icon_master.png';

final RegExp _appIdPattern = RegExp(r'^[a-zA-Z][a-zA-Z0-9_]*(\.[a-zA-Z][a-zA-Z0-9_]*)+$');
final RegExp _colorPattern = RegExp(r'^#[0-9a-fA-F]{6}$');

void main(List<String> args) {
  final Map<String, String?> options = _parseArgs(args);
  final String brandDir = options['brand'] ?? _defaultBrandDir;
  final String? firebaseDir = options['firebase'];
  final bool icons = options.containsKey('icons');

  if (!File('pubspec.yaml').existsSync()) {
    _fail('Run this from the app root (the folder with pubspec.yaml).');
  }
  final Brand brand = Brand.load(brandDir);
  final String oldName = _currentAppName();

  _android(brand);
  _ios(brand, oldName);
  _web(brand);
  _dart(brand);
  _icon(brand, brandDir, regenerate: icons);
  if (firebaseDir != null) _firebase(firebaseDir);

  stdout.writeln('Applied brand "${brand.appName}" (${brand.androidApplicationId}).');
  if (firebaseDir == null && !File('lib/firebase_options.dart').existsSync()) {
    stdout.writeln('Note: lib/firebase_options.dart is missing. Run `flutterfire configure` '
        'or pass --firebase <dir> before building.');
  }
}

class Brand {
  final String appName;
  final String shortName;
  final String description;
  final String operatorName;
  final String androidApplicationId;
  final String iosBundleId;
  final String primaryColor;
  final String primaryColorDark;
  final String accentColor;
  final String privacyPolicyUrl;
  final String? icon;

  Brand._(Map<String, dynamic> j)
      : appName = _str(j, 'appName'),
        shortName = (j['shortName'] as String?) ?? _str(j, 'appName'),
        description = (j['description'] as String?) ?? '',
        operatorName = (j['operatorName'] as String?) ?? _str(j, 'appName'),
        androidApplicationId = _id(j, 'androidApplicationId'),
        iosBundleId = _id(j, 'iosBundleId'),
        primaryColor = _color(j, 'primaryColor'),
        primaryColorDark = _color(j, 'primaryColorDark'),
        accentColor = _color(j, 'accentColor'),
        privacyPolicyUrl = (j['privacyPolicyUrl'] as String?) ?? '',
        icon = j['icon'] as String?;

  static Brand load(String dir) {
    final File file = File('$dir/brand.json');
    if (!file.existsSync()) _fail('No brand.json in "$dir".');
    try {
      return Brand._(jsonDecode(file.readAsStringSync()) as Map<String, dynamic>);
    } on FormatException catch (e) {
      _fail('${file.path} is not valid JSON: ${e.message}');
    }
  }

  static String _str(Map<String, dynamic> j, String key) {
    final Object? v = j[key];
    if (v is! String || v.trim().isEmpty) _fail('brand.json: "$key" is required.');
    return v.trim();
  }

  static String _id(Map<String, dynamic> j, String key) {
    final String v = _str(j, key);
    if (!_appIdPattern.hasMatch(v)) {
      _fail('brand.json: "$key" must look like com.example.app (got "$v").');
    }
    return v;
  }

  static String _color(Map<String, dynamic> j, String key) {
    final String v = _str(j, key);
    if (!_colorPattern.hasMatch(v)) _fail('brand.json: "$key" must be #RRGGBB (got "$v").');
    return v.toUpperCase();
  }
}

// ---------------------------------------------------------------- Android --

void _android(Brand b) {
  _edit('android/app/build.gradle', (String s) => s
      .replaceAll(RegExp(r'namespace "[^"]*"'), 'namespace "${b.androidApplicationId}"')
      .replaceAll(RegExp(r'applicationId "[^"]*"'), 'applicationId "${b.androidApplicationId}"'));

  _edit('android/app/src/main/AndroidManifest.xml',
      (String s) => s.replaceFirst(RegExp(r'android:label="[^"]*"'), 'android:label="${_xml(b.appName)}"'));

  // MainActivity's package must match the namespace, so move it.
  final Directory kotlinRoot = Directory('android/app/src/main/kotlin');
  final List<File> activities = kotlinRoot
      .listSync(recursive: true)
      .whereType<File>()
      .where((File f) => f.path.endsWith('MainActivity.kt'))
      .toList();
  if (activities.length != 1) _fail('Expected exactly one MainActivity.kt under ${kotlinRoot.path}.');
  final File current = activities.single;
  final String targetPath =
      '${kotlinRoot.path}/${b.androidApplicationId.replaceAll('.', '/')}/MainActivity.kt';
  final String body = current
      .readAsStringSync()
      .replaceFirst(RegExp(r'^package .*$', multiLine: true), 'package ${b.androidApplicationId}');
  if (_norm(current.path) != _norm(targetPath)) {
    File(targetPath)
      ..createSync(recursive: true)
      ..writeAsStringSync(body);
    current.deleteSync();
    _pruneEmptyDirs(current.parent, kotlinRoot);
  } else {
    current.writeAsStringSync(body);
  }
}

// -------------------------------------------------------------------- iOS --

void _ios(Brand b, String oldName) {
  _edit('ios/Runner.xcodeproj/project.pbxproj', (String s) => s
      .replaceAllMapped(RegExp(r'PRODUCT_BUNDLE_IDENTIFIER = ([^;]+);'), (Match m) {
    final bool tests = m.group(1)!.endsWith('.RunnerTests');
    return 'PRODUCT_BUNDLE_IDENTIFIER = ${b.iosBundleId}${tests ? '.RunnerTests' : ''};';
  }));

  _edit('ios/Runner/Info.plist', (String s) {
    s = s.replaceFirstMapped(
        RegExp(r'(<key>CFBundleDisplayName</key>\s*<string>)[^<]*(</string>)'),
        (Match m) => '${m.group(1)}${_xml(b.appName)}${m.group(2)}');
    // Permission prompts start with the app name ("X uses your location...").
    if (oldName.isNotEmpty && oldName != b.appName) {
      s = s.replaceAll('<string>${_xml(oldName)} ', '<string>${_xml(b.appName)} ');
    }
    return s;
  });
}

// -------------------------------------------------------------------- Web --

void _web(Brand b) {
  final File manifest = File('web/manifest.json');
  if (manifest.existsSync()) {
    final Map<String, dynamic> j = jsonDecode(manifest.readAsStringSync()) as Map<String, dynamic>;
    j['name'] = b.appName;
    j['short_name'] = b.shortName;
    if (b.description.isNotEmpty) j['description'] = b.description;
    j['background_color'] = b.primaryColor;
    j['theme_color'] = b.primaryColor;
    manifest.writeAsStringSync('${const JsonEncoder.withIndent('    ').convert(j)}\n');
  }
  _edit('web/index.html', (String s) {
    s = s.replaceFirst(RegExp(r'<title>[^<]*</title>'), '<title>${_xml(b.appName)}</title>');
    s = s.replaceFirst(RegExp(r'(name="apple-mobile-web-app-title" content=")[^"]*'),
        'name="apple-mobile-web-app-title" content="${_xml(b.appName)}');
    if (b.description.isNotEmpty) {
      s = s.replaceFirst(RegExp(r'(name="description" content=")[^"]*'),
          'name="description" content="${_xml(b.description)}');
    }
    return s;
  }, optional: true);
}

// ------------------------------------------------------------------- Dart --

void _dart(Brand b) {
  String color(String hex) => 'Color(0xFF${hex.substring(1)})';
  File(_generatedDart)
    ..createSync(recursive: true)
    ..writeAsStringSync('''
// GENERATED by tool/brand/apply_brand.dart from brand.json. Do not edit by
// hand: change the brand file and run the script again.
import 'package:flutter/painting.dart';

class BrandConfig {
  BrandConfig._();

  static const String appName = ${_dartString(b.appName)};
  static const String shortName = ${_dartString(b.shortName)};
  static const String description = ${_dartString(b.description)};

  /// Who runs the service; used in the rider terms.
  static const String operatorName = ${_dartString(b.operatorName)};

  /// Shown as a link in the app when set. Both app stores require one.
  static const String privacyPolicyUrl = ${_dartString(b.privacyPolicyUrl)};

  static const Color primary = ${color(b.primaryColor)};
  static const Color primaryDark = ${color(b.primaryColorDark)};
  static const Color accent = ${color(b.accentColor)};
}
''');
}

// ------------------------------------------------------------------- Icon --

void _icon(Brand b, String brandDir, {required bool regenerate}) {
  if (b.icon != null) {
    final File src = File('$brandDir/${b.icon}');
    if (!src.existsSync()) _fail('Brand icon "${src.path}" not found.');
    if (_norm(src.absolute.path) != _norm(File(_iconTarget).absolute.path)) {
      src.copySync(_iconTarget);
    }
  }
  _edit('pubspec.yaml', (String s) => s
      .replaceAll(RegExp(r'background_color: "#[0-9A-Fa-f]{6}"'), 'background_color: "${b.primaryColor}"')
      .replaceAll(RegExp(r'theme_color: "#[0-9A-Fa-f]{6}"'), 'theme_color: "${b.primaryColor}"'));
  if (regenerate) {
    final ProcessResult r = Process.runSync('dart', <String>['run', 'flutter_launcher_icons'],
        runInShell: true);
    stdout.write(r.stdout);
    if (r.exitCode != 0) _fail('flutter_launcher_icons failed:\n${r.stderr}');
  }
}

// --------------------------------------------------------------- Firebase --

void _firebase(String dir) {
  const Map<String, String> targets = <String, String>{
    'firebase_options.dart': 'lib/firebase_options.dart',
    'google-services.json': 'android/app/google-services.json',
    'GoogleService-Info.plist': 'ios/Runner/GoogleService-Info.plist',
  };
  int copied = 0;
  targets.forEach((String name, String target) {
    final File src = File('$dir/$name');
    if (src.existsSync()) {
      src.copySync(target);
      copied++;
    }
  });
  if (copied == 0) _fail('No Firebase config files found in "$dir".');
  stdout.writeln('Copied $copied Firebase config file(s) from $dir (git-ignored, not committed).');
}

// ---------------------------------------------------------------- helpers --

String _currentAppName() {
  final File f = File('android/app/src/main/AndroidManifest.xml');
  final Match? m = RegExp(r'android:label="([^"]*)"').firstMatch(f.readAsStringSync());
  return m == null ? '' : _unxml(m.group(1)!);
}

void _edit(String path, String Function(String) change, {bool optional = false}) {
  final File f = File(path);
  if (!f.existsSync()) {
    if (optional) return;
    _fail('Missing $path.');
  }
  final String before = f.readAsStringSync();
  final String after = change(before);
  if (after != before) f.writeAsStringSync(after);
}

void _pruneEmptyDirs(Directory dir, Directory stopAt) {
  Directory d = dir;
  while (_norm(d.path) != _norm(stopAt.path) && d.listSync().isEmpty) {
    final Directory parent = d.parent;
    d.deleteSync();
    d = parent;
  }
}

String _norm(String p) => p.replaceAll('\\', '/');

String _xml(String s) =>
    s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');

String _unxml(String s) =>
    s.replaceAll('&quot;', '"').replaceAll('&lt;', '<').replaceAll('&gt;', '>').replaceAll('&amp;', '&');

String _dartString(String s) =>
    "'${s.replaceAll(r'\', r'\\').replaceAll("'", r"\'").replaceAll(r'$', r'\$')}'";

Map<String, String?> _parseArgs(List<String> args) {
  final Map<String, String?> out = <String, String?>{};
  for (int i = 0; i < args.length; i++) {
    switch (args[i]) {
      case '--brand':
      case '--firebase':
        if (i + 1 >= args.length) _fail('${args[i]} needs a folder.');
        out[args[i].substring(2)] = args[++i];
      case '--icons':
        out['icons'] = null;
      case '-h':
      case '--help':
        stdout.writeln('Usage: dart run tool/brand/apply_brand.dart '
            '[--brand <dir>] [--firebase <dir>] [--icons]');
        exit(0);
      default:
        _fail('Unknown option ${args[i]}. Use --help.');
    }
  }
  return out;
}

Never _fail(String message) {
  stderr.writeln('apply_brand: $message');
  exit(1);
}
