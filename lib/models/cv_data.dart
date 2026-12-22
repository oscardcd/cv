import 'package:flutter/material.dart';

/// Maps the `icon` strings used in `assets/data/cv.json` to Material icons.
const _icons = <String, IconData>{
  'place': Icons.place_outlined,
  'public': Icons.public,
  'work': Icons.work_outline,
  'mail': Icons.mail_outline,
  'phone': Icons.phone_outlined,
  'link': Icons.link,
  'code': Icons.code,
  'whatsapp': Icons.chat_bubble_outline,
  'lock': Icons.lock_outline,
  'payment': Icons.credit_card,
  'bolt': Icons.bolt_outlined,
  'ai': Icons.auto_awesome_outlined,
  'cloud': Icons.cloud_outlined,
  'architecture': Icons.architecture_outlined,
};

IconData iconFor(Object? name) =>
    _icons[name is String ? name : ''] ?? Icons.circle_outlined;

List<T> _parseList<T>(
  Object? value,
  T Function(Map<String, dynamic>) fromJson,
) {
  if (value is! List) return const [];
  return [
    for (final item in value)
      if (item is Map<String, dynamic>) fromJson(item),
  ];
}

class CvData {
  const CvData({
    required this.theme,
    required this.profile,
    required this.contacts,
    required this.skills,
    required this.expertise,
    required this.experience,
    required this.education,
    required this.projects,
    required this.contactNote,
    required this.quote,
    required this.copyright,
  });

  final CvTheme theme;
  final Profile profile;
  final List<Contact> contacts;
  final List<String> skills;
  final List<ExpertiseItem> expertise;
  final List<Experience> experience;
  final List<Experience> education;
  final List<Project> projects;
  final String contactNote;
  final String quote;
  final String copyright;

  factory CvData.fromJson(Map<String, dynamic> json) {
    return CvData(
      theme: CvTheme.fromJson(
        json['theme'] as Map<String, dynamic>? ?? const {},
      ),
      profile: Profile.fromJson(
        json['profile'] as Map<String, dynamic>? ?? const {},
      ),
      contacts: _parseList(json['contacts'], Contact.fromJson),
      skills: [
        for (final skill in (json['skills'] as List<dynamic>? ?? const []))
          skill.toString(),
      ],
      expertise: _parseList(json['expertise'], ExpertiseItem.fromJson),
      experience: _parseList(json['experience'], Experience.fromJson),
      education: _parseList(json['education'], Experience.fromJson),
      projects: _parseList(json['projects'], Project.fromJson),
      contactNote: json['contactNote'] as String? ?? '',
      quote: json['quote'] as String? ?? '',
      copyright: json['copyright'] as String? ?? '',
    );
  }
}

class Profile {
  const Profile({
    required this.name,
    required this.title,
    required this.photo,
    required this.summary,
    required this.meta,
  });

  final String name;
  final String title;
  final String photo;
  final String summary;
  final List<MetaItem> meta;

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      name: json['name'] as String? ?? '',
      title: json['title'] as String? ?? '',
      photo: json['photo'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      meta: _parseList(json['meta'], MetaItem.fromJson),
    );
  }
}

class MetaItem {
  const MetaItem({required this.icon, required this.text});

  final IconData icon;
  final String text;

  factory MetaItem.fromJson(Map<String, dynamic> json) => MetaItem(
    icon: iconFor(json['icon']),
    text: json['text'] as String? ?? '',
  );
}

class Contact {
  const Contact({
    required this.label,
    required this.display,
    required this.icon,
    required this.url,
  });

  final String label;
  final String display;
  final IconData icon;
  final String url;

  factory Contact.fromJson(Map<String, dynamic> json) => Contact(
    label: json['label'] as String? ?? '',
    display: json['display'] as String? ?? '',
    icon: iconFor(json['icon']),
    url: json['url'] as String? ?? '',
  );
}

class ExpertiseItem {
  const ExpertiseItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  factory ExpertiseItem.fromJson(Map<String, dynamic> json) => ExpertiseItem(
    icon: iconFor(json['icon']),
    title: json['title'] as String? ?? '',
    description: json['description'] as String? ?? '',
  );
}

class Experience {
  const Experience({
    required this.role,
    required this.company,
    required this.period,
    required this.location,
    required this.bullets,
  });

  final String role;
  final String company;
  final String period;
  final String location;
  final List<String> bullets;

  factory Experience.fromJson(Map<String, dynamic> json) => Experience(
    role: json['role'] as String? ?? '',
    company: json['company'] as String? ?? '',
    period: json['period'] as String? ?? '',
    location: json['location'] as String? ?? '',
    bullets: [
      for (final bullet in (json['bullets'] as List<dynamic>? ?? const []))
        bullet.toString(),
    ],
  );
}

class Project {
  const Project({
    required this.name,
    required this.description,
    required this.bullets,
    required this.links,
  });

  final String name;
  final String description;
  final List<String> bullets;
  final List<ProjectLink> links;

  factory Project.fromJson(Map<String, dynamic> json) => Project(
    name: json['name'] as String? ?? '',
    description: json['description'] as String? ?? '',
    bullets: [
      for (final bullet in (json['bullets'] as List<dynamic>? ?? const []))
        bullet.toString(),
    ],
    links: _parseList(json['links'], ProjectLink.fromJson),
  );
}

class ProjectLink {
  const ProjectLink({required this.label, required this.url});

  final String label;
  final String url;

  factory ProjectLink.fromJson(Map<String, dynamic> json) => ProjectLink(
    label: json['label'] as String? ?? '',
    url: json['url'] as String? ?? '',
  );
}

/// Palette coming from the `theme` block of `cv.md` (stored in the JSON).
class CvTheme {
  const CvTheme({
    this.primary = const Color(0xFF02569B),
    this.ink = const Color(0xFF0F172A),
    this.muted = const Color(0xFF475569),
    this.line = const Color(0xFFE2E8F0),
    this.background = const Color(0xFFF8FAFC),
  });

  final Color primary;
  final Color ink;
  final Color muted;
  final Color line;
  final Color background;

  /// Accepts `#RRGGBB`, `RRGGBB`, `#AARRGGBB` and `AARRGGBB`; falls back to the
  /// default palette for anything unreadable.
  factory CvTheme.fromJson(Map<String, dynamic> json) => CvTheme(
    primary: _color(json['primary'], const Color(0xFF02569B)),
    ink: _color(json['ink'], const Color(0xFF0F172A)),
    muted: _color(json['muted'], const Color(0xFF475569)),
    line: _color(json['line'], const Color(0xFFE2E8F0)),
    background: _color(json['background'], const Color(0xFFF8FAFC)),
  );

  static Color _color(Object? value, Color fallback) {
    if (value is! String) return fallback;
    final hex = value.trim().replaceFirst('#', '').toUpperCase();
    if (hex.length == 6) return Color(int.parse('FF$hex', radix: 16));
    if (hex.length == 8) return Color(int.parse(hex, radix: 16));
    return fallback;
  }
}
