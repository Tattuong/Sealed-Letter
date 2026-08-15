import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../core/constants/iap_constants.dart';
import '../core/services/storage_service.dart';
import '../models/letter.dart';
import '../theme/letter_theme.dart';
import 'shop_provider.dart';

class DeskProvider extends ChangeNotifier {
  static const _lettersKey = 'slt_letters';
  static const _onboardingKey = 'slt_onboarding_done';
  static const _seededKey = 'slt_seeded';

  final ShopProvider shop;
  final _rng = math.Random();

  List<Letter> _letters = [];
  bool _onboardingComplete = false;
  bool _initialized = false;

  DeskProvider(this.shop);

  List<Letter> get letters => _letters;
  bool get onboardingComplete => _onboardingComplete;
  bool get isInitialized => _initialized;

  bool waxUnlocked(WaxKind kind) => kind.isFree || shop.hasFullWax;

  Future<void> init() async {
    if (_initialized) return;
    _onboardingComplete = await StorageService.instance.getBool(_onboardingKey) ?? false;
    final raw = await StorageService.instance.getDataList(_lettersKey);
    if (raw != null) {
      _letters = [for (final m in raw) Letter.fromJson(m)];
    }
    final seeded = await StorageService.instance.getBool(_seededKey) ?? false;
    if (!seeded && _letters.isEmpty) {
      _letters = _samples();
      await StorageService.instance.saveBool(_seededKey, true);
      await _save();
    }
    await _ensureTimedSeals();
    _initialized = true;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _onboardingComplete = true;
    await StorageService.instance.saveBool(_onboardingKey, true);
    notifyListeners();
  }

  Future<void> upsert(Letter letter) async {
    final i = _letters.indexWhere((l) => l.id == letter.id);
    if (i >= 0) {
      _letters = [for (var n = 0; n < _letters.length; n++) n == i ? letter : _letters[n]];
    } else {
      _letters = [..._letters, letter];
    }
    await _save();
    notifyListeners();
    if (letter.sealed) {
      shop.rewardForSeal();
    }
  }

  Future<void> delete(String id) async {
    _letters = [for (final l in _letters) if (l.id != id) l];
    await _save();
    notifyListeners();
  }

  Future<void> markOpened(String id) async {
    final i = _letters.indexWhere((l) => l.id == id);
    if (i < 0 || _letters[i].isOpened) return;
    _letters = [
      for (var n = 0; n < _letters.length; n++)
        n == i ? _letters[n].copyWith(openedAt: DateTime.now()) : _letters[n],
    ];
    await _save();
    notifyListeners();
  }

  Future<void> togglePin(String id) async {
    final i = _letters.indexWhere((l) => l.id == id);
    if (i < 0) return;
    _letters = [
      for (var n = 0; n < _letters.length; n++)
        n == i ? _letters[n].copyWith(pinned: !_letters[n].pinned) : _letters[n],
    ];
    await _save();
    notifyListeners();
  }

  static const prompts = [
    'Write to the person you miss.',
    'A letter you will not send.',
    'What you cannot say aloud.',
    'Keep a secret for a later self.',
    'Thank someone who will never read this.',
  ];

  String get todayPrompt => prompts[DateTime.now().difference(DateTime(DateTime.now().year)).inDays % prompts.length];

  Letter draft({WaxKind wax = WaxKind.oxblood, String to = '', String body = ''}) {
    return Letter(
      id: 'l_${DateTime.now().microsecondsSinceEpoch}',
      to: to,
      from: '',
      body: body,
      createdAt: DateTime.now(),
      sealed: false,
      wax: waxUnlocked(wax) ? wax : WaxKind.oxblood,
      x: 0.16 + _rng.nextDouble() * 0.18,
      y: 0.22 + _rng.nextDouble() * 0.16,
      rotation: (_rng.nextDouble() - 0.5) * 0.16,
    );
  }

  Future<void> _ensureTimedSeals() async {
    var changed = false;
    final next = <Letter>[];
    for (final letter in _letters) {
      if (letter.id == 'sample_midnight' && letter.openAt == null) {
        changed = true;
        next.add(letter.copyWith(openAt: DateTime.now().add(const Duration(days: 1))));
      } else if (letter.id == 'sample_sea' && letter.openAt == null) {
        changed = true;
        next.add(letter.copyWith(openAt: DateTime.now().subtract(const Duration(hours: 2))));
      } else {
        next.add(letter);
      }
    }
    _letters = next;
    if (changed) await _save();
  }

  Future<void> _save() async {
    await StorageService.instance.saveDataList(
      _lettersKey,
      [for (final l in _letters) l.toJson()],
    );
  }

  List<Letter> _samples() {
    return [
      Letter(
        id: 'sample_midnight',
        to: 'Midnight',
        from: 'You',
        body: 'Keep this until winter.\nWhen the room is quiet, break the seal.',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        sealed: true,
        wax: WaxKind.oxblood,
        x: 0.14,
        y: 0.28,
        rotation: -0.08,
        openAt: DateTime.now().add(const Duration(days: 1)),
      ),
      Letter(
        id: 'sample_sea',
        to: 'The sea',
        from: 'The desk',
        body: 'I folded the tide into paper.\nDo not answer. Only keep.',
        createdAt: DateTime.now().subtract(const Duration(days: 6)),
        sealed: true,
        wax: WaxKind.oxblood,
        x: 0.46,
        y: 0.42,
        rotation: 0.12,
        openAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      Letter(
        id: 'sample_draft',
        to: 'Unsent',
        from: '',
        body: 'A sentence I was not ready to seal.',
        createdAt: DateTime.now().subtract(const Duration(hours: 8)),
        sealed: false,
        wax: WaxKind.oxblood,
        x: 0.22,
        y: 0.54,
        rotation: 0.04,
      ),
    ];
  }
}

extension SealReward on ShopProvider {
  Future<void> rewardForSeal() => rewardForLevelComplete(IapConstants.sealReward);
}
