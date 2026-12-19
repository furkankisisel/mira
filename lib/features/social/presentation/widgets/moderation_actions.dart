import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../data/moderation.dart';

bool _isTr(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'tr';

/// Asks once for agreement to the room rules. True when they are accepted.
Future<bool> ensureRoomRules(BuildContext context) async {
  if (await Moderation.instance.rulesAccepted()) return true;
  if (!context.mounted) return false;
  final isTr = _isTr(context);
  final accepted = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(isTr ? 'Oda kuralları' : 'Room rules'),
      content: SingleChildScrollView(
        child: Text(isTr
            ? 'Odalarda hakaret, taciz, nefret söylemi, cinsel veya yasa dışı '
                'içerik paylaşmak yasaktır. Bunlara hiç tolerans gösterilmez.\n\n'
                'Uygunsuz bir içeriği şikayet edebilir, bir kişiyi '
                'engelleyebilirsin. Şikayetler 24 saat içinde incelenir; kurala '
                'uymayan içerik kaldırılır ve paylaşan kişi uygulamadan çıkarılır.'
            : 'Insults, harassment, hate speech, sexual or illegal content are '
                'not allowed in rooms. There is zero tolerance for them.\n\n'
                'You can report objectionable content and block a person. '
                'Reports are reviewed within 24 hours; content that breaks the '
                'rules is removed and its author is ejected from the app.'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(isTr ? 'Vazgeç' : 'Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(isTr ? 'Kabul ediyorum' : 'I agree'),
        ),
      ],
    ),
  );
  if (accepted != true) return false;
  await Moderation.instance.acceptRules();
  return true;
}

/// Report and block for something another person wrote, or for the person.
class ModerationMenu extends StatelessWidget {
  const ModerationMenu({
    super.key,
    required this.roomId,
    required this.authorUid,
    required this.authorName,
    this.postId = '',
    this.content = '',
  });

  final String roomId;
  final String authorUid;
  final String authorName;
  final String postId;
  final String content;

  Future<void> _report(BuildContext context) async {
    final isTr = _isTr(context);
    final messenger = ScaffoldMessenger.of(context);
    final sent = await Moderation.instance.report(
      reporterEmail: FirebaseAuth.instance.currentUser?.email ?? '',
      roomId: roomId,
      authorUid: authorUid,
      authorName: authorName,
      postId: postId,
      content: content,
    );
    if (sent && postId.isNotEmpty) await Moderation.instance.hidePost(postId);
    messenger.showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      content: Text(sent
          ? (isTr
              ? 'Şikayetin alındı. 24 saat içinde incelenecek.'
              : 'Report received. It will be reviewed within 24 hours.')
          : (isTr
              ? 'Şikayet gönderilemedi. Bağlantını kontrol et.'
              : 'The report could not be sent. Check your connection.')),
    ));
  }

  Future<void> _toggleBlock(BuildContext context, bool blocked) async {
    final isTr = _isTr(context);
    final messenger = ScaffoldMessenger.of(context);
    await Moderation.instance.setBlocked(authorUid, !blocked);
    messenger.showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      content: Text(blocked
          ? (isTr ? '$authorName engeli kaldırıldı' : '$authorName unblocked')
          : (isTr
              ? '$authorName engellendi. Notları ve dürtmeleri gizlenecek.'
              : '$authorName blocked. Their notes and nudges are hidden.')),
    ));
    // Blocking also tells the developer about the person.
    if (!blocked) {
      await Moderation.instance.report(
        reporterEmail: FirebaseAuth.instance.currentUser?.email ?? '',
        roomId: roomId,
        authorUid: authorUid,
        authorName: authorName,
        content: 'blocked by a member${content.isEmpty ? '' : ': $content'}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTr = _isTr(context);
    final blocked = Moderation.instance.isBlocked(authorUid);
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert_rounded, size: 20),
      tooltip: isTr ? 'Şikayet et veya engelle' : 'Report or block',
      onSelected: (value) => value == 'report'
          ? _report(context)
          : _toggleBlock(context, blocked),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'report',
          child: Text(isTr ? 'Şikayet et' : 'Report'),
        ),
        PopupMenuItem(
          value: 'block',
          child: Text(blocked
              ? (isTr ? 'Engeli kaldır' : 'Unblock')
              : (isTr ? 'Kullanıcıyı engelle' : 'Block user')),
        ),
      ],
    );
  }
}
