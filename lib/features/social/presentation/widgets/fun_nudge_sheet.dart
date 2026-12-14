import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/room_service.dart';
import 'room_game_ui.dart';

/// Quick, playful messages for another room member.
Future<void> showFunNudgeSheet({
  required BuildContext context,
  required String roomId,
  required String targetUid,
  required String targetName,
  String? targetAvatarUrl,
}) {
  final isTr = Localizations.localeOf(context).languageCode == 'tr';
  return showGameSheet<void>(
    context,
    title: isTr ? '$targetName için bir mesaj' : 'A message for $targetName',
    subtitle: isTr ? 'Dokunduğun mesaj hemen gider.' : 'One tap sends it.',
    children: (_) => [
      _FunNudgeContent(
        roomId: roomId,
        targetUid: targetUid,
        targetName: targetName,
      ),
    ],
  );
}

class _FunNudgeContent extends StatefulWidget {
  const _FunNudgeContent({
    required this.roomId,
    required this.targetUid,
    required this.targetName,
  });
  final String roomId;
  final String targetUid;
  final String targetName;

  @override
  State<_FunNudgeContent> createState() => _FunNudgeContentState();
}

class _FunNudgeContentState extends State<_FunNudgeContent> {
  final _customCtrl = TextEditingController();
  bool _isSending = false;

  static const _tr = [
    ('👑', 'Tahtını sallıyorum, dikkat et!'),
    ('⚡', 'Hadi biraz hızlan, yetişiyorum!'),
    ('🔥', 'Serini bozma, tempoyu koru!'),
    ('☕', 'Kahve molası bitti, göreve dön!'),
    ('🚀', 'Bugünkü hedefini tamamla, beraber zirveye!'),
  ];
  static const _en = [
    ('👑', 'Watch out, I am coming for your crown!'),
    ('⚡', 'Speed up a little, I am right behind you!'),
    ('🔥', 'Keep your streak alive!'),
    ('☕', 'Coffee break is over, back to your tasks!'),
    ('🚀', 'Finish today and we reach the summit together!'),
  ];

  Future<void> _send(String message) async {
    if (_isSending || message.trim().isEmpty) return;
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isSending = true);
    HapticFeedback.mediumImpact();

    var sent = true;
    try {
      await RoomService.instance.sendNudge(
        roomId: widget.roomId,
        toUid: widget.targetUid,
        toName: widget.targetName,
        message: message.trim(),
      );
    } catch (e) {
      debugPrint('Nudge error: $e');
      sent = false;
    }
    if (mounted) {
      if (sent) Navigator.pop(context);
      setState(() => _isSending = false);
    }
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(sent
            ? (isTr
                ? '${widget.targetName} dürtüldü'
                : '${widget.targetName} was nudged')
            : (isTr
                ? 'Gönderilemedi. Bağlantını kontrol et.'
                : 'Could not be sent. Check your connection.')),
      ),
    );
  }

  @override
  void dispose() {
    _customCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isTr = Localizations.localeOf(context).languageCode == 'tr';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (emoji, text) in isTr ? _tr : _en)
                InkWell(
                  onTap: () => _send('$text $emoji'),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        Text(emoji, style: const TextStyle(fontSize: 20)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(text,
                              style: theme.textTheme.bodyLarge
                                  ?.copyWith(fontSize: 15)),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _customCtrl,
          textCapitalization: TextCapitalization.sentences,
          maxLength: 120,
          decoration: gameField(
            context,
            isTr ? 'Kendi mesajını yaz' : 'Write your own message',
            suffix: IconButton(
              tooltip: isTr ? 'Gönder' : 'Send',
              icon: Icon(Icons.send_rounded,
                  size: 20, color: theme.colorScheme.primary),
              onPressed: () => _send(_customCtrl.text),
            ),
          ),
          onSubmitted: _send,
        ),
      ],
    );
  }
}
