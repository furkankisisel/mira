import 'dart:io';
import 'dart:ui' as ui;

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/language_manager.dart';
import '../config/constants.dart';

/// What helps Mira grow: counting what people do (Firebase Analytics),
/// asking for a store rating at a happy moment and sharing.
class GrowthService {
  GrowthService._();
  static final GrowthService instance = GrowthService._();

  static const storeLink =
      'https://play.google.com/store/apps/details?id=com.koralabs.mira';

  static const _firstOpenKey = 'growth_first_open';
  static const _opensKey = 'growth_opens';
  static const _askedKey = 'growth_review_asked';
  static const _askedCountKey = 'growth_review_count';

  FirebaseAnalytics? get _analytics {
    try {
      return FirebaseAnalytics.instance;
    } catch (_) {
      return null;
    }
  }

  /// Counts this start of the app. Call once at start-up.
  Future<void> countOpen() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!prefs.containsKey(_firstOpenKey)) {
        await prefs.setInt(
            _firstOpenKey, DateTime.now().millisecondsSinceEpoch);
      }
      await prefs.setInt(_opensKey, (prefs.getInt(_opensKey) ?? 0) + 1);
    } catch (e) {
      debugPrint('[Growth] countOpen: $e');
    }
  }

  /// Logs [name] with [params]. Never throws.
  Future<void> log(String name, [Map<String, Object>? params]) async {
    try {
      await _analytics?.logEvent(name: name, parameters: params);
    } catch (e) {
      debugPrint('[Growth] log $name: $e');
    }
  }

  /// Asks for a store rating after something went well, but only for people
  /// who have used Mira for a while, at most three times and three months
  /// apart. The store decides itself whether the dialog really shows.
  Future<void> maybeAskForReview(String moment) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now();
      final first = DateTime.fromMillisecondsSinceEpoch(
          prefs.getInt(_firstOpenKey) ?? now.millisecondsSinceEpoch);
      final opens = prefs.getInt(_opensKey) ?? 0;
      final asked = prefs.getInt(_askedKey);
      final count = prefs.getInt(_askedCountKey) ?? 0;
      if (!shouldAskForReview(
        now: now,
        firstOpen: first,
        opens: opens,
        lastAsked:
            asked == null ? null : DateTime.fromMillisecondsSinceEpoch(asked),
        timesAsked: count,
      )) {
        return;
      }
      final review = InAppReview.instance;
      if (!await review.isAvailable()) return;
      await prefs.setInt(_askedKey, now.millisecondsSinceEpoch);
      await prefs.setInt(_askedCountKey, count + 1);
      await log('review_prompt', {'moment': moment});
      await review.requestReview();
    } catch (e) {
      debugPrint('[Growth] review: $e');
    }
  }

  /// Shares what [boundary] shows as a picture, with [text] and the store
  /// link.
  Future<void> sharePicture({
    required GlobalKey boundary,
    required String text,
    required String what,
  }) async {
    try {
      final box =
          boundary.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      final files = <XFile>[];
      if (box != null) {
        final image = await box.toImage(pixelRatio: 3);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        if (png != null) {
          final dir = await getTemporaryDirectory();
          final file = File('${dir.path}/mira_$what.png');
          await file.writeAsBytes(png.buffer.asUint8List());
          files.add(XFile(file.path, mimeType: 'image/png'));
        }
      }
      await SharePlus.instance.share(ShareParams(
        text: '$text\n$storeLink',
        files: files.isEmpty ? null : files,
      ));
      await log('share', {'what': what});
    } catch (e) {
      debugPrint('[Growth] share: $e');
    }
  }

  /// Shares the invite code of a room with the store link.
  Future<void> shareInvite({required String roomName, required String code}) {
    final tr = LanguageManager.isTr;
    final gift = !AppConstants.subscriptionsEnabled
        ? ''
        : tr
            ? '\nKatılınca 3 gün Premium hediye.'
            : '\nYou get 3 days of Premium for joining.';
    final text = tr
        ? 'Mira\'da "$roomName" odama katıl, alışkanlıklarımızı birlikte '
            'takip edelim. Uygulamada Odalar > Odaya katıl, kod: $code$gift'
        : 'Join my room "$roomName" on Mira and let\'s keep our habits '
            'together. In the app: Rooms > Join a room, code: $code$gift';
    log('invite_share');
    return SharePlus.instance.share(ShareParams(text: '$text\n$storeLink'));
  }
}

/// Whether now is a good time to ask for a rating; see
/// [GrowthService.maybeAskForReview].
@visibleForTesting
bool shouldAskForReview({
  required DateTime now,
  required DateTime firstOpen,
  required int opens,
  required DateTime? lastAsked,
  required int timesAsked,
}) {
  if (timesAsked >= 3) return false;
  if (now.difference(firstOpen).inDays < 3) return false;
  if (opens < 5) return false;
  if (lastAsked != null && now.difference(lastAsked).inDays < 90) {
    return false;
  }
  return true;
}
