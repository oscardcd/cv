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

const _projects = <(String, String, String)>[
  (
    'painter',
    'Flutter widget to draw with your finger.',
    'https://github.com/oscardcd/painter',
  ),
  (
    'pokebattle',
    'Angular app consuming an API with state management.',
    'https://github.com/oscardcd/pokebattle',
  ),
  (
    'MyCupBoard',
    'Flutter practice challenge focused on UI and architecture.',
    'https://github.com/oscardcd/MyCupBoard',
  ),
  (
    'catch_all_app',
    'Flutter app consuming the PokéAPI.',
    'https://github.com/oscardcd/catch_all_app',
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
                  children: const [
                    _Header(),
                    _Section(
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
                    _Section(title: 'Skills', child: _Skills()),
                    _Section(title: 'Expertise', child: _Expertise()),
                    _Section(title: 'Selected projects', child: _Projects()),
                    _Section(title: 'Contact', child: _Contact()),
                    _Footer(),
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
              width: 68,
              height: 68,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF02569B), Color(0xFF0175C2)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'OC',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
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

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 40, bottom: 18),
          child: Row(
            children: [
              Text(
                title.toUpperCase(),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.8,
                  color: _muted,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: Container(height: 1, color: _line)),
            ],
          ),
        ),
        child,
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

class _Projects extends StatelessWidget {
  const _Projects();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final project in _projects)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: _line),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => _openTab(project.$3.toJS, '_blank'.toJS),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              project.$1,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: _ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(project.$2, style: const TextStyle(fontSize: 13, color: _muted)),
                          ],
                        ),
                      ),
                      const Icon(Icons.open_in_new, size: 17, color: _muted),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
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
