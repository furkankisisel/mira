import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/room_service.dart';
import '../../../l10n/app_localizations.dart';
import 'widgets/room_game_ui.dart';
import 'widgets/room_scene.dart';
import 'widgets/room_today.dart';
import 'widgets/room_world.dart';

/// Creates a room and previews the landscape it will play in.
class CreateRoomDialog extends StatefulWidget {
  const CreateRoomDialog({super.key});

  @override
  State<CreateRoomDialog> createState() => _CreateRoomDialogState();
}

class _CreateRoomDialogState extends State<CreateRoomDialog> {
  final _nameCtrl = TextEditingController();
  String _selectedEmoji = '🏠';
  bool _loading = false;

  static const _emojis = [
    '🏠',
    '🎯',
    '🔥',
    '💪',
    '🌟',
    '🏆',
    '📚',
    '🧘',
    '🏃',
    '🎨',
    '🚀',
    '💡',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    HapticFeedback.lightImpact();
    setState(() => _loading = true);

    try {
      await RoomService.instance.createRoom(
        name: name,
        emoji: _selectedEmoji,
      );
      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            content:
                Text(AppLocalizations.of(context).createRoomSuccessSnackbar),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            content: Text('${AppLocalizations.of(context).errorPrefix}$e'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final l10n = AppLocalizations.of(context);
    final world = RoomWorld.forEmoji(_selectedEmoji);

    return Dialog(
      backgroundColor: theme.scaffoldBackgroundColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The symbol decides where the room climbs.
            SizedBox(
              height: 150,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                child: RoomScene(
                  key: ValueKey(world),
                  world: world,
                  today: RoomToday.empty,
                  myUid: null,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.createRoomTitle,
                    style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700, letterSpacing: -.3),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _nameCtrl,
                    decoration: gameField(context, l10n.roomNameHint),
                    textCapitalization: TextCapitalization.sentences,
                    maxLength: 30,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _create(),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isTr
                        ? 'Simgen rotanı belirler: ${world.title(isTr)}'
                        : 'Your symbol sets the route: ${world.title(isTr)}',
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: 10),
                  GridView.count(
                    crossAxisCount: 6,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    children: [
                      for (final emoji in _emojis)
                        Semantics(
                          button: true,
                          selected: emoji == _selectedEmoji,
                          child: GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _selectedEmoji = emoji);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: cs.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: emoji == _selectedEmoji
                                      ? cs.primary
                                      : cs.onSurface.withValues(alpha: .08),
                                  width: emoji == _selectedEmoji ? 2 : 1,
                                ),
                              ),
                              child: Text(emoji,
                                  style: const TextStyle(fontSize: 20)),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      TextButton(
                        onPressed:
                            _loading ? null : () => Navigator.pop(context),
                        child: Text(l10n.cancelButton),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: GameButton(
                          label: l10n.createButton,
                          busy: _loading,
                          onTap: _nameCtrl.text.trim().isEmpty ? null : _create,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
