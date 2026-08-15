import 'package:intl/intl.dart';

import '../theme/letter_theme.dart';

enum SealUntil { now, tonight, tomorrow, week }

extension SealUntilX on SealUntil {
  String get labelKey => switch (this) {
        SealUntil.now => 'sealNow',
        SealUntil.tonight => 'sealTonight',
        SealUntil.tomorrow => 'sealTomorrow',
        SealUntil.week => 'sealWeek',
      };

  DateTime? get openAt {
    final now = DateTime.now();
    switch (this) {
      case SealUntil.now:
        return null;
      case SealUntil.tonight:
        var dusk = DateTime(now.year, now.month, now.day, 21);
        if (!dusk.isAfter(now)) dusk = dusk.add(const Duration(days: 1));
        return dusk;
      case SealUntil.tomorrow:
        return DateTime(now.year, now.month, now.day, 8).add(const Duration(days: 1));
      case SealUntil.week:
        return now.add(const Duration(days: 7));
    }
  }
}

class Letter {
  final String id;
  final String to;
  final String from;
  final String body;
  final DateTime createdAt;
  final bool sealed;
  final WaxKind wax;
  final double x;
  final double y;
  final double rotation;
  final DateTime? openAt;
  final DateTime? openedAt;
  final bool pinned;

  const Letter({
    required this.id,
    required this.to,
    required this.from,
    required this.body,
    required this.createdAt,
    required this.sealed,
    required this.wax,
    required this.x,
    required this.y,
    required this.rotation,
    this.openAt,
    this.openedAt,
    this.pinned = false,
  });

  String get monogram {
    final t = to.trim();
    if (t.isEmpty) return 'S';
    return t[0].toUpperCase();
  }

  bool get isOpened => openedAt != null;

  bool get isLocked => sealed && !isOpened && openAt != null && openAt!.isAfter(DateTime.now());

  bool get isDue => sealed && !isOpened && openAt != null && !openAt!.isAfter(DateTime.now());

  String? get untilLabel {
    if (openAt == null) return null;
    return DateFormat.MMMd().format(openAt!);
  }

  Letter copyWith({
    String? to,
    String? from,
    String? body,
    bool? sealed,
    WaxKind? wax,
    double? x,
    double? y,
    double? rotation,
    DateTime? openAt,
    bool clearOpenAt = false,
    DateTime? openedAt,
    bool clearOpenedAt = false,
    bool? pinned,
  }) {
    return Letter(
      id: id,
      to: to ?? this.to,
      from: from ?? this.from,
      body: body ?? this.body,
      createdAt: createdAt,
      sealed: sealed ?? this.sealed,
      wax: wax ?? this.wax,
      x: x ?? this.x,
      y: y ?? this.y,
      rotation: rotation ?? this.rotation,
      openAt: clearOpenAt ? null : (openAt ?? this.openAt),
      openedAt: clearOpenedAt ? null : (openedAt ?? this.openedAt),
      pinned: pinned ?? this.pinned,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'to': to,
        'from': from,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
        'sealed': sealed,
        'wax': wax.name,
        'x': x,
        'y': y,
        'rotation': rotation,
        if (openAt != null) 'openAt': openAt!.toIso8601String(),
        if (openedAt != null) 'openedAt': openedAt!.toIso8601String(),
        'pinned': pinned,
      };

  factory Letter.fromJson(Map<String, dynamic> json) {
    return Letter(
      id: json['id'] as String,
      to: json['to'] as String? ?? '',
      from: json['from'] as String? ?? '',
      body: json['body'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      sealed: json['sealed'] as bool? ?? true,
      wax: WaxKind.values.firstWhere(
        (w) => w.name == json['wax'],
        orElse: () => WaxKind.oxblood,
      ),
      x: (json['x'] as num?)?.toDouble() ?? 0.2,
      y: (json['y'] as num?)?.toDouble() ?? 0.3,
      rotation: (json['rotation'] as num?)?.toDouble() ?? 0,
      openAt: DateTime.tryParse(json['openAt'] as String? ?? ''),
      openedAt: DateTime.tryParse(json['openedAt'] as String? ?? ''),
      pinned: json['pinned'] as bool? ?? false,
    );
  }
}
