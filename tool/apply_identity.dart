// Copies the identity (name, role, summary) from assets/data/cv.json into
// web/index.html and web/manifest.json, so a fork only edits the JSON.
//
// Usage: dart run tool/apply_identity.dart [--site-url https://user.github.io/repo/]
import 'dart:convert';
import 'dart:io';

const dataPath = 'assets/data/cv.json';
const indexPath = 'web/index.html';
const manifestPath = 'web/manifest.json';

void main(List<String> args) {
  final siteUrl = _option(args, '--site-url');
  final data =
      jsonDecode(File(dataPath).readAsStringSync()) as Map<String, dynamic>;
  final profile = data['profile'] as Map<String, dynamic>? ?? const {};
  final name = (profile['name'] as String? ?? '').trim();
  final role = (profile['title'] as String? ?? '').trim();
  final summary = (profile['summary'] as String? ?? '').trim();
  final favicon = (data['favicon'] as String? ?? '').trim();
  if (name.isEmpty) {
    stderr.writeln('apply_identity: cv.json has no profile.name.');
    exit(1);
  }

  final title = [name, role].where((part) => part.isNotEmpty).join(' — ');
  final description = _shorten(summary);

  final index = rewriteHtml(
    File(indexPath).readAsStringSync(),
    name: name,
    title: title,
    description: description,
    siteUrl: siteUrl,
    favicon: favicon.isEmpty ? null : favicon,
  );
  File(indexPath).writeAsStringSync(index);

  final manifestFile = File(manifestPath);
  final manifest =
      jsonDecode(manifestFile.readAsStringSync()) as Map<String, dynamic>;
  final updated = rewriteManifest(
    manifest,
    name: name,
    title: title,
    description: description,
  );
  manifestFile.writeAsStringSync(
    '${const JsonEncoder.withIndent('    ').convert(updated)}\n',
  );

  stdout.writeln('apply_identity: applied "$title" to index.html + manifest.');
}

/// Rewrites `<title>` and the description/OG/twitter meta tags of the page.
String rewriteHtml(
  String html, {
  required String name,
  required String title,
  required String description,
  String? siteUrl,
  String? favicon,
}) {
  var out = html.replaceFirst(
    RegExp(r'<title>[\s\S]*?</title>'),
    '<title>${_escape(title)}</title>',
  );
  out = _setMeta(out, 'description', description);
  out = _setMeta(out, 'apple-mobile-web-app-title', name);
  out = _setMeta(out, 'og:title', title);
  out = _setMeta(out, 'og:description', description);
  out = _setMeta(out, 'twitter:title', title);
  out = _setMeta(out, 'twitter:description', description);
  if (siteUrl != null && siteUrl.isNotEmpty) {
    out = _setMeta(out, 'og:url', siteUrl);
  }
  if (favicon != null && favicon.isNotEmpty) {
    out = _setIcon(out, favicon);
  }
  return out;
}

/// `favicon` is either an emoji (turned into an inline SVG) or a file/URL.
String iconHref(String value) {
  final path = value.contains('/') || value.contains('.');
  if (path) return value;
  final svg =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">'
      '<text y=".9em" font-size="90">${_escape(value)}</text></svg>';
  return 'data:image/svg+xml,${Uri.encodeComponent(svg)}';
}

/// Points the tab icon at [value], replacing the existing `<link rel="icon">`.
String _setIcon(String html, String value) {
  final href = iconHref(value);
  final isFile = value.contains('/') || value.contains('.');
  final tag = isFile
      ? '<link rel="icon" href="$href">'
      : '<link rel="icon" type="image/svg+xml" href="$href">';
  final link = RegExp(r'<link\s+rel="(?:shortcut )?icon"[^>]*>');
  if (link.hasMatch(html)) return html.replaceFirst(link, tag);
  return html.replaceFirst('</head>', '  $tag\n</head>');
}

/// Keeps icons, colours and display mode; only the human-readable bits change.
Map<String, dynamic> rewriteManifest(
  Map<String, dynamic> manifest, {
  required String name,
  required String title,
  required String description,
}) {
  return {
    ...manifest,
    'name': title,
    'short_name': _shortName(name),
    'description': description,
  };
}

/// Replaces the `content` attribute of one meta tag, if the page has it.
String _setMeta(String html, String key, String value) {
  final tag = RegExp(
    '<meta\\s+(?:name|property)="${RegExp.escape(key)}"[^>]*>',
  );
  final match = tag.firstMatch(html);
  if (match == null) return html;
  final original = match[0]!;
  final content = RegExp('content="[^"]*"');
  final updated = content.hasMatch(original)
      ? original.replaceFirst(content, 'content="${_escape(value)}"')
      : original.replaceFirst('>', ' content="${_escape(value)}">');
  return html.replaceRange(match.start, match.end, updated);
}

String _shortName(String name) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  return words.take(2).join(' ');
}

String _shorten(String text, {int max = 160}) {
  final flat = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (flat.length <= max) return flat;
  return '${flat.substring(0, max - 1).trimRight()}…';
}

/// Escapes for HTML text/attribute values without double-escaping entities.
String _escape(String value) {
  return value
      .replaceAllMapped(
        RegExp(r'&(?!(?:amp|lt|gt|quot|#\d+);)'),
        (_) => '&amp;',
      )
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;');
}

String? _option(List<String> args, String flag) {
  final index = args.indexOf(flag);
  if (index == -1 || index + 1 >= args.length) return null;
  return args[index + 1];
}
