import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';

import '../core/storage/local_store.dart';

/// Asks for a Play Store review through the official in-app review flow.
///
/// Google throttles how often the dialog can appear, so we add our own gate:
/// at most once every [_minInterval], only after a positive action (the caller
/// decides when), and never in debug builds or on platforms without the API.
class ReviewPrompt {
  ReviewPrompt({required LocalStore store}) : _store = store;

  static const Duration _minInterval = Duration(days: 90);

  final LocalStore _store;

  Future<void> maybeRequest() async {
    if (kDebugMode || kIsWeb) return;
    try {
      final last = _store.lastReviewPromptAt;
      if (last != null &&
          DateTime.now().difference(last) < _minInterval) {
        return;
      }
      final inAppReview = InAppReview.instance;
      if (!await inAppReview.isAvailable()) return;
      await _store.setLastReviewPromptAt(DateTime.now());
      await inAppReview.requestReview();
    } catch (_) {
      // Review prompts are best-effort; never surface an error to the user.
    }
  }
}
