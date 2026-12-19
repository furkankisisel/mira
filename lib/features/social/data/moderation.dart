import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../config/constants.dart';

/// What keeps the rooms safe: blocked people, reported notes, a word filter
/// and the rules a person accepts before writing anything others can see.
class Moderation extends ChangeNotifier {
  Moderation._() {
    _ready = load();
  }

  // Changes wait for the first load, so it cannot overwrite them.
  late final Future<void> _ready;
  static final Moderation instance = Moderation._();

  static const _blockedKey = 'social_blocked_uids';
  static const _hiddenKey = 'social_hidden_posts';
  static const _rulesKey = 'social_rules_accepted';

  Set<String> _blocked = {};
  Set<String> _hidden = {};

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _blocked = {...?prefs.getStringList(_blockedKey)};
    _hidden = {...?prefs.getStringList(_hiddenKey)};
    notifyListeners();
  }

  bool isBlocked(String uid) => _blocked.contains(uid);

  bool isHidden(String postId) => _hidden.contains(postId);

  Future<void> setBlocked(String uid, bool blocked) async {
    await _ready;
    blocked ? _blocked.add(uid) : _blocked.remove(uid);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_blockedKey, _blocked.toList());
  }

  Future<void> hidePost(String postId) async {
    await _ready;
    _hidden.add(postId);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_hiddenKey, _hidden.toList());
  }

  Future<bool> rulesAccepted() async =>
      (await SharedPreferences.getInstance()).getBool(_rulesKey) ?? false;

  Future<void> acceptRules() async =>
      (await SharedPreferences.getInstance()).setBool(_rulesKey, true);

  /// Sends a report to the developer. False when it could not be delivered.
  Future<bool> report({
    required String reporterEmail,
    required String roomId,
    required String authorUid,
    required String authorName,
    String postId = '',
    String content = '',
    http.Client? client,
  }) async {
    final post = client?.post ?? http.post;
    try {
      final response = await post(
        Uri.parse('${AppConstants.backendBaseUrl}/sendBugReport'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': reporterEmail.isEmpty ? 'unknown' : reporterEmail,
          'message': '[CONTENT REPORT]\nroom: $roomId\nuser: $authorUid '
              '($authorName)\npost: $postId\ntext: $content',
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Report error: $e');
      return false;
    }
  }

  static const _badWords = {
    'amk', 'aq', 'amına', 'amina', 'orospu', 'piç', 'siktir', 'sikeyim',
    'sikerim', 'yarrak', 'yarak', 'göt', 'ibne', 'kahpe', 'pezevenk', //
    'fuck', 'fucking', 'fucker', 'motherfucker', 'shit', 'bitch', 'cunt',
    'asshole', 'dick', 'pussy', 'whore', 'slut', 'nigger', 'faggot', 'retard',
  };

  /// [text] with offensive words replaced by stars.
  static String clean(String text) =>
      text.replaceAllMapped(RegExp(r'\p{L}+', unicode: true), (m) {
        final word = m[0]!;
        final english = word.toLowerCase();
        final turkish =
            word.replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase();
        return _badWords.contains(english) || _badWords.contains(turkish)
            ? '*' * word.length
            : word;
      });
}
