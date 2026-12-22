import 'dart:js_interop';

import 'package:flutter/material.dart';

import 'data/cv_repository.dart';
import 'data/local_storage.dart';
import 'models/cv_data.dart';

/// Opens a link in a new tab without pulling in a plugin dependency.
@JS('window.open')
external void _openTab(JSString url, JSString target);

@JS('document')
external _Document get _document;

@JS('Document')
extension type _Document._(JSObject _) implements JSObject {
  external _Anchor createElement(String tag);
  external _Element get body;
}

@JS('HTMLAnchorElement')
extension type _Anchor._(JSObject _) implements JSObject {
  external set href(String value);
  external set download(String value);
  external void click();
  external void remove();
}

@JS('HTMLElement')
extension type _Element._(JSObject _) implements JSObject {
  external void appendChild(JSObject child);
}

/// Downloads the PDF that `tool/build_pdf.dart` leaves in `web/cv.pdf`.
/// A detached `<a download>` click is ignored by some browsers, so it is
/// attached for the click and removed right after.
void _downloadPdf(String name) {
  final slug = name.trim().replaceAll(RegExp(r'\s+'), '-');
  final anchor = _document.createElement('a')
    ..href = 'cv.pdf'
    ..download = '${slug.isEmpty ? 'cv' : slug}-CV.pdf';
  _document.body.appendChild(anchor);
  anchor.click();
  anchor.remove();
}

/// Palette from the `theme` block of cv.md, applied once the JSON is loaded.
CvTheme _theme = const CvTheme();

TextStyle get _bodyText =>
    TextStyle(fontSize: 15.5, height: 1.65, color: _theme.muted);

ThemeData _themeData(CvTheme theme) => ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(seedColor: theme.primary),
  scaffoldBackgroundColor: theme.background,
  fontFamily: 'Roboto',
  textSelectionTheme: TextSelectionThemeData(cursorColor: theme.primary),
);

void main() => runApp(const CvApp());

class CvApp extends StatelessWidget {
  const CvApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Óscar Correa — Senior Flutter Developer',
      debugShowCheckedModeBanner: false,
      theme: _themeData(_theme),
      home: const _CvLoader(),
    );
  }
}

/// Loads the CV from `assets/data/cv.json` before rendering the page.
class _CvLoader extends StatefulWidget {
  const _CvLoader();

  @override
  State<_CvLoader> createState() => _CvLoaderState();
}

class _CvLoaderState extends State<_CvLoader> {
  final Future<CvData> _future = const CvRepository().load();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<CvData>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _ErrorView(message: '${snapshot.error}');
        }
        final data = snapshot.data;
        if (data == null) {
          return const _LoadingView();
        }
        _theme = data.theme;
        return Theme(
          data: _themeData(_theme),
          child: CvPage(data: data),
        );
      },
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: _theme.primary,
              ),
            ),
            SizedBox(height: 16),
            Text(
              'Loading CV…',
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 1.4,
                color: _theme.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, color: _theme.muted),
              const SizedBox(height: 12),
              Text(
                'Could not load the CV data.',
                style: TextStyle(fontSize: 15, color: _theme.ink),
              ),
              const SizedBox(height: 6),
              SelectableText(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: _theme.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CvPage extends StatefulWidget {
  const CvPage({super.key, required this.data});

  final CvData data;

  @override
  State<CvPage> createState() => _CvPageState();
}

class _CvPageState extends State<CvPage> {
  /// Default section order; also the whitelist for a stored order.
  static const _defaultOrder = [
    'about',
    'skills',
    'projects',
    'experience',
    'education',
    'contact',
  ];
  static const _orderKey = 'cv.sectionOrder.v2';

  late final List<String> _order = _loadOrder();

  List<String> _loadOrder() {
    final stored = readStoredValue(_orderKey)?.split(',') ?? const <String>[];
    final known = stored.where(_defaultOrder.contains).toList();
    // Unknown or missing ids fall back to the default order.
    return [...known, ..._defaultOrder.where((id) => !known.contains(id))];
  }

  void _reorder(int oldIndex, int newIndex) {
    setState(() => _order.insert(newIndex, _order.removeAt(oldIndex)));
    writeStoredValue(_orderKey, _order.join(','));
  }

  Widget _section(String id, int index, bool wide) {
    final data = widget.data;
    return switch (id) {
      'about' => _Section(
        key: ValueKey(id),
        title: 'About',
        dragIndex: index,
        child: Text(data.profile.summary, style: _bodyText),
      ),
      'skills' => _Section(
        key: ValueKey(id),
        title: 'Skills',
        dragIndex: index,
        initiallyExpanded: wide,
        child: _Skills(skills: data.skills),
      ),
      'expertise' => _Section(
        key: ValueKey(id),
        title: 'Expertise',
        dragIndex: index,
        initiallyExpanded: wide,
        child: _Expertise(items: data.expertise),
      ),
      'experience' => _Section(
        key: ValueKey(id),
        title: 'Experience',
        dragIndex: index,
        initiallyExpanded: wide,
        child: _Experience(items: data.experience),
      ),
      'education' => _Section(
        key: ValueKey(id),
        title: 'Education',
        dragIndex: index,
        initiallyExpanded: wide,
        child: _Experience(items: data.education),
      ),
      'projects' => _Section(
        key: ValueKey(id),
        title: 'Projects',
        dragIndex: index,
        initiallyExpanded: wide,
        child: _Projects(projects: data.projects),
      ),
      _ => _Section(
        key: ValueKey(id),
        title: 'Contact',
        dragIndex: index,
        child: _Contact(contacts: data.contacts, note: data.contactNote),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 700;
    final data = widget.data;
    return Scaffold(
      body: SelectionArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 56, 24, 0),
                  sliver: SliverToBoxAdapter(
                    child: _Header(
                      profile: data.profile,
                      contacts: data.contacts,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverReorderableList(
                    itemCount: _order.length,
                    onReorderItem: _reorder,
                    itemBuilder: (context, index) =>
                        _section(_order[index], index, wide),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 64),
                  sliver: SliverToBoxAdapter(
                    child: _Footer(
                      quote: data.quote,
                      copyright: data.copyright,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.profile, required this.contacts});

  final Profile profile;
  final List<Contact> contacts;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 620;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // No photo: the resume checklist forbids it (template keeps the asset).
            if (profile.photo.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: _theme.line),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(19),
                  child: Image.asset(
                    profile.photo,
                    width: 92,
                    height: 92,
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),
              const SizedBox(width: 20),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.name,
                    style: TextStyle(
                      fontSize: wide ? 40 : 32,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -1,
                      color: _theme.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    profile.title,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: _theme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final meta in profile.meta)
              _Meta(icon: meta.icon, text: meta.text),
          ],
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final contact in contacts)
              _ContactButton(
                icon: contact.icon,
                label: contact.label,
                url: contact.url,
              ),
            _DownloadButton(name: profile.name),
          ],
        ),
        const SizedBox(height: 28),
        Container(height: 1, color: _theme.line),
      ],
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: _theme.muted),
        const SizedBox(width: 6),
        Text(text, style: TextStyle(fontSize: 13, color: _theme.muted)),
      ],
    );
  }
}

class _ContactButton extends StatelessWidget {
  const _ContactButton({
    required this.icon,
    required this.label,
    required this.url,
  });

  final IconData icon;
  final String label;
  final String url;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => _openTab(url.toJS, '_blank'.toJS),
      icon: Icon(icon, size: 17),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: _theme.ink,
        backgroundColor: Colors.white,
        side: BorderSide(color: _theme.line),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _DownloadButton extends StatelessWidget {
  const _DownloadButton({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: () => _downloadPdf(name),
      icon: const Icon(Icons.file_download_outlined, size: 17),
      label: const Text('Download PDF'),
      style: FilledButton.styleFrom(
        backgroundColor: _theme.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _Section extends StatefulWidget {
  const _Section({
    super.key,
    required this.title,
    required this.child,
    required this.dragIndex,
    this.initiallyExpanded = true,
  });

  final String title;
  final Widget child;
  final int dragIndex;
  final bool initiallyExpanded;

  @override
  State<_Section> createState() => _SectionState();
}

class _SectionState extends State<_Section> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 30, bottom: 12),
          child: Row(
            children: [
              // Tappable area hugs the label so the hit box stays compact.
              Semantics(
                button: true,
                expanded: _expanded,
                label: widget.title,
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => setState(() => _expanded = !_expanded),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.title.toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.8,
                            color: _theme.muted,
                          ),
                        ),
                        const SizedBox(width: 4),
                        AnimatedRotation(
                          turns: _expanded ? 0 : -0.25,
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOut,
                          child: Icon(
                            Icons.expand_more,
                            size: 20,
                            color: _theme.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: Container(height: 1, color: _theme.line)),
              const SizedBox(width: 8),
              SelectionContainer.disabled(
                child: Tooltip(
                  message: 'Drag to reorder',
                  child: ReorderableDragStartListener(
                    index: widget.dragIndex,
                    child: Padding(
                      padding: EdgeInsets.only(left: 6),
                      child: Icon(
                        Icons.drag_indicator,
                        size: 18,
                        color: _theme.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeInOutCubic,
          alignment: Alignment.topCenter,
          child: _expanded
              ? widget.child
              : const SizedBox(width: double.infinity, height: 0),
        ),
      ],
    );
  }
}

class _Skills extends StatelessWidget {
  const _Skills({required this.skills});

  final List<String> skills;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final skill in skills)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: _theme.line),
            ),
            child: Text(
              skill,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: _theme.ink,
              ),
            ),
          ),
      ],
    );
  }
}

class _Expertise extends StatelessWidget {
  const _Expertise({required this.items});

  final List<ExpertiseItem> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth < 560
            ? 1
            : (constraints.maxWidth < 820 ? 2 : 3);
        const gap = 14.0;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final item in items)
              SizedBox(
                width: width,
                child: _ExpertiseCard(
                  icon: item.icon,
                  title: item.title,
                  text: item.description,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ExpertiseCard extends StatelessWidget {
  const _ExpertiseCard({
    required this.icon,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _theme.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F1F8),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 18, color: _theme.primary),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: _theme.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            text,
            style: TextStyle(fontSize: 13, height: 1.5, color: _theme.muted),
          ),
        ],
      ),
    );
  }
}

class _Experience extends StatelessWidget {
  const _Experience({required this.items});

  final List<Experience> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final job in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _theme.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    [job.role, job.company]
                        .where((part) => part.isNotEmpty)
                        .join(' · '),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: _theme.ink,
                    ),
                  ),
                  if (job.period.isNotEmpty || job.location.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        [job.period, job.location]
                            .where((part) => part.isNotEmpty)
                            .join(' · '),
                        style: TextStyle(
                          fontSize: 12.5,
                          color: _theme.muted.withValues(alpha: .85),
                        ),
                      ),
                    ),
                  for (final bullet in job.bullets)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '•  ',
                            style: TextStyle(
                              fontSize: 13.5,
                              height: 1.5,
                              color: _theme.primary,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              bullet,
                              style: TextStyle(
                                fontSize: 13.5,
                                height: 1.5,
                                color: _theme.muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Projects extends StatelessWidget {
  const _Projects({required this.projects});

  final List<Project> projects;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final project in projects)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _theme.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.name,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: _theme.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    project.description,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: _theme.muted,
                    ),
                  ),
                  for (final bullet in project.bullets)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '•  ',
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.5,
                              color: _theme.primary,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              bullet,
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.5,
                                color: _theme.muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (project.links.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final link in project.links)
                            _LinkChip(label: link.label, url: link.url),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _LinkChip extends StatelessWidget {
  const _LinkChip({required this.label, required this.url});

  final String label;
  final String url;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => _openTab(url.toJS, '_blank'.toJS),
      icon: const Icon(Icons.open_in_new, size: 13),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: _theme.primary,
        side: BorderSide(color: _theme.line),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        minimumSize: const Size(0, 32),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}

class _Contact extends StatelessWidget {
  const _Contact({required this.contacts, required this.note});

  final List<Contact> contacts;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(note, style: _bodyText),
        const SizedBox(height: 16),
        for (final contact in contacts)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _ContactRow(contact: contact),
          ),
      ],
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.contact});

  final Contact contact;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: _theme.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _openTab(contact.url.toJS, '_blank'.toJS),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              Icon(contact.icon, size: 17, color: _theme.primary),
              const SizedBox(width: 12),
              SizedBox(
                width: 92,
                child: Text(
                  contact.label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _theme.ink,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  contact.display,
                  style: TextStyle(fontSize: 13, color: _theme.muted),
                ),
              ),
              Icon(Icons.open_in_new, size: 15, color: _theme.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.quote, required this.copyright});

  final String quote;
  final String copyright;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 48),
      child: Column(
        children: [
          Container(height: 1, color: _theme.line),
          const SizedBox(height: 18),
          Text(
            '"$quote"',
            style: TextStyle(
              fontSize: 13,
              fontStyle: FontStyle.italic,
              color: _theme.muted,
            ),
          ),
          const SizedBox(height: 6),
          Text(copyright, style: TextStyle(fontSize: 12, color: _theme.muted)),
        ],
      ),
    );
  }
}
