import 'dart:js_interop';

import 'package:flutter/material.dart';

/// Opens a link in a new tab without pulling in a plugin dependency.
@JS('window.open')
external void _openTab(JSString url, JSString target);

const _primary = Color(0xFF02569B);
const _ink = Color(0xFF0F172A);
const _muted = Color(0xFF475569);
const _line = Color(0xFFE2E8F0);

const _bodyText = TextStyle(fontSize: 15.5, height: 1.65, color: _muted);

const _skills = <String>[
  'Flutter',
  'Dart',
  'Kotlin',
  'Swift',
  'Clean Architecture',
  'MVVM',
  'BLoC',
  'REST APIs',
  'Node.js',
  '.NET',
  'AWS',
  'Keycloak',
  'Stripe',
  'Twilio',
  'OpenAI API',
  'Git',
  'Scrum / Kanban',
];

const _expertise = <(IconData, String, String)>[
  (
    Icons.lock_outline,
    'Authentication',
    'Secure login with Keycloak (OAuth2 / OIDC).',
  ),
  (Icons.credit_card, 'Payments', 'Payment gateway integrations with Stripe.'),
  (Icons.bolt_outlined, 'Real-time', 'Voice, video and messaging with Twilio.'),
  (Icons.auto_awesome_outlined, 'AI', 'Integrations with the OpenAI API.'),
  (Icons.cloud_outlined, 'Infrastructure', 'Services deployed on AWS.'),
  (
    Icons.architecture_outlined,
    'Architecture',
    'Clean Architecture, MVVM and BLoC shipping in production apps.',
  ),
];

const _projects = <_Project>[
  _Project(
    'Pagui',
    'Buy-now-pay-later fintech connecting merchants and customers over WhatsApp. '
        'Angular + Next.js BFF, secure HttpOnly sessions and CSRF protection.',
    [('Website', 'https://pagui.co/')],
  ),
  _Project(
    'Smarty Kids',
    'Bilingual learning app for kids. Published on the App Store and Google Play.',
    [
      ('App Store', 'https://apps.apple.com/us/app/smarty-kids/id6502463192'),
      (
        'Google Play',
        'https://play.google.com/store/apps/details?id=com.catuny.smarty_kids',
      ),
    ],
  ),
  _Project(
    'Sniffle',
    'Telemedicine platform for patients and providers. Published on the App Store '
        'and Google Play.',
  ),
  _Project(
    'painter',
    'Flutter widget to draw with your finger.',
    [('GitHub', 'https://github.com/oscardcd/painter')],
  ),
  _Project(
    'pokebattle',
    'Angular app consuming an API with state management.',
    [('GitHub', 'https://github.com/oscardcd/pokebattle')],
  ),
  _Project(
    'MyCupBoard',
    'Flutter practice challenge focused on UI and architecture.',
    [('GitHub', 'https://github.com/oscardcd/MyCupBoard')],
  ),
  _Project(
    'catch_all_app',
    'Flutter app consuming the PokéAPI.',
    [('GitHub', 'https://github.com/oscardcd/catch_all_app')],
  ),
];

void main() => runApp(const CvApp());

class CvApp extends StatelessWidget {
  const CvApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Óscar Correa — Senior Flutter Developer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _primary),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        fontFamily: 'Roboto',
        textSelectionTheme: const TextSelectionThemeData(cursorColor: _primary),
      ),
      home: const CvPage(),
    );
  }
}

class CvPage extends StatelessWidget {
  const CvPage({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 700;
    return Scaffold(
      body: SelectionArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 56, 24, 64),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _Header(),
                    const _Section(
                      title: 'About',
                      child: Text(
                        'Flutter developer specialized in building scalable, secure '
                        'and high-performance mobile applications. I combine Clean '
                        'Architecture with cloud and third-party integrations to take '
                        'real products from idea to production — currently in the '
                        'healthcare and fintech space.',
                        style: _bodyText,
                      ),
                    ),
                    _Section(
                      title: 'Skills',
                      initiallyExpanded: wide,
                      child: const _Skills(),
                    ),
                    _Section(
                      title: 'Expertise',
                      initiallyExpanded: wide,
                      child: const _Expertise(),
                    ),
                    _Section(
                      title: 'Selected projects',
                      initiallyExpanded: wide,
                      child: const _Projects(),
                    ),
                    const _Section(title: 'Contact', child: _Contact()),
                    const _Footer(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 620;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: _line),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(19),
                child: Image.asset(
                  'assets/photo.jpg',
                  width: 92,
                  height: 92,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.high,
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Óscar Correa',
                    style: TextStyle(
                      fontSize: wide ? 40 : 32,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -1,
                      color: _ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Senior Flutter Developer',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: _primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _Meta(icon: Icons.place_outlined, text: 'Medellín, Colombia'),
            _Meta(icon: Icons.public, text: 'Remote · US & EU overlap'),
            _Meta(icon: Icons.work_outline, text: '3+ years in production'),
          ],
        ),
        const SizedBox(height: 18),
        const Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _ContactButton(
              icon: Icons.mail_outline,
              label: 'Email',
              url: 'mailto:Oscardcd17@gmail.com',
            ),
            _ContactButton(
              icon: Icons.link,
              label: 'LinkedIn',
              url: 'https://www.linkedin.com/in/oscardcdavid',
            ),
            _ContactButton(
              icon: Icons.code,
              label: 'GitHub',
              url: 'https://github.com/oscardcd',
            ),
          ],
        ),
        const SizedBox(height: 28),
        Container(height: 1, color: _line),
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
        Icon(icon, size: 15, color: _muted),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontSize: 13, color: _muted)),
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
        foregroundColor: _ink,
        backgroundColor: Colors.white,
        side: const BorderSide(color: _line),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _Section extends StatefulWidget {
  const _Section({
    required this.title,
    required this.child,
    this.initiallyExpanded = true,
  });

  final String title;
  final Widget child;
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
        Semantics(
          button: true,
          expanded: _expanded,
          label: widget.title,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.only(top: 34, bottom: 14),
              child: Row(
                children: [
                  Text(
                    widget.title.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.8,
                      color: _muted,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Container(height: 1, color: _line)),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: _expanded ? 0 : -0.25,
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    child: const Icon(
                      Icons.expand_more,
                      size: 20,
                      color: _muted,
                    ),
                  ),
                ],
              ),
            ),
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
  const _Skills();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final skill in _skills)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: _line),
            ),
            child: Text(
              skill,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: _ink,
              ),
            ),
          ),
      ],
    );
  }
}

class _Expertise extends StatelessWidget {
  const _Expertise();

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
            for (final item in _expertise)
              SizedBox(
                width: width,
                child: _ExpertiseCard(
                  icon: item.$1,
                  title: item.$2,
                  text: item.$3,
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
        border: Border.all(color: _line),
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
            child: Icon(icon, size: 18, color: _primary),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: _ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(text, style: const TextStyle(fontSize: 13, height: 1.5, color: _muted)),
        ],
      ),
    );
  }
}

class _Project {
  const _Project(this.name, this.desc, [this.links = const []]);

  final String name;
  final String desc;
  final List<(String, String)> links;
}

class _Projects extends StatelessWidget {
  const _Projects();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final project in _projects)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: _ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    project.desc,
                    style: const TextStyle(fontSize: 13, height: 1.5, color: _muted),
                  ),
                  if (project.links.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final link in project.links)
                            _LinkChip(label: link.$1, url: link.$2),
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
        foregroundColor: _primary,
        side: const BorderSide(color: _line),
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
  const _Contact();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: Text(
            'Open to remote mobile roles and freelance work. '
            'The fastest way to reach me is email.',
            style: _bodyText,
          ),
        ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 48),
      child: Column(
        children: [
          Container(height: 1, color: _line),
          const SizedBox(height: 18),
          const Text(
            '"Clean code today, scalable apps tomorrow."',
            style: TextStyle(
              fontSize: 13,
              fontStyle: FontStyle.italic,
              color: _muted,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            '© 2026 Óscar Correa',
            style: TextStyle(fontSize: 12, color: _muted),
          ),
        ],
      ),
    );
  }
}
