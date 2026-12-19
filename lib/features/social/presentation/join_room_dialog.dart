import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/room_service.dart';
import 'widgets/moderation_actions.dart';
import '../../../l10n/app_localizations.dart';
import 'widgets/room_game_ui.dart';

/// Modern, tactile dialog for joining a room via a 6-character invite code.
class JoinRoomDialog extends StatefulWidget {
  const JoinRoomDialog({super.key});

  @override
  State<JoinRoomDialog> createState() => _JoinRoomDialogState();
}

class _JoinRoomDialogState extends State<JoinRoomDialog> {
  final _codeCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _pasteFromClipboard() async {
    HapticFeedback.lightImpact();
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text =
        data?.text?.trim().toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '') ??
            '';
    if (text.isNotEmpty) {
      final code = text.length > 6 ? text.substring(0, 6) : text;
      _codeCtrl.text = code;
      setState(() => _error = null);
    }
  }

  Future<void> _join() async {
    final code = _codeCtrl.text.trim().toUpperCase();
    if (code.length != 6) {
      setState(
          () => _error = AppLocalizations.of(context).invalidCodeLengthError);
      return;
    }
    if (!await ensureRoomRules(context) || !mounted) return;
    HapticFeedback.lightImpact();
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final roomName = await RoomService.instance.joinRoom(code);
      if (roomName == null) {
        if (mounted) {
          setState(() {
            _loading = false;
            _error = AppLocalizations.of(context).roomNotFoundError;
          });
        }
        return;
      }
      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            content: Text(
                AppLocalizations.of(context).joinRoomSuccessSnackbar(roomName)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = '${AppLocalizations.of(context).errorPrefix}$e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final l10n = AppLocalizations.of(context);

    return Dialog(
      backgroundColor: theme.scaffoldBackgroundColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.joinRoomTitle,
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -.3),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.joinRoomCodeMessage,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            _CodeField(
              controller: _codeCtrl,
              hasError: _error != null,
              onChanged: () => setState(() => _error = null),
              onSubmitted: _join,
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  _error!,
                  style: theme.textTheme.bodyMedium?.copyWith(color: cs.error),
                ),
              ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _pasteFromClipboard,
                icon: const Icon(Icons.content_paste_rounded, size: 18),
                label: Text(isTr ? 'Kodu yapıştır' : 'Paste code'),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                TextButton(
                  onPressed: _loading ? null : () => Navigator.pop(context),
                  child: Text(l10n.cancelButton),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: GameButton(
                    label: l10n.joinButton,
                    busy: _loading,
                    onTap: _codeCtrl.text.length == 6 ? _join : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Six boxes drawn over one invisible text field.
class _CodeField extends StatelessWidget {
  const _CodeField({
    required this.controller,
    required this.hasError,
    required this.onChanged,
    required this.onSubmitted,
  });
  final TextEditingController controller;
  final bool hasError;
  final VoidCallback onChanged;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final text = controller.text;
    return SizedBox(
      height: 56,
      child: Stack(
        children: [
          ExcludeSemantics(
            child: Row(
              children: [
                for (var i = 0; i < 6; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: cs.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: hasError
                              ? cs.error
                              : i == text.length
                                  ? cs.primary
                                  : cs.onSurface.withValues(alpha: .12),
                          width: i == text.length ? 2 : 1,
                        ),
                      ),
                      child: Text(
                        i < text.length ? text[i] : '',
                        textScaler: TextScaler.noScaling,
                        style: theme.textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Positioned.fill(
            child: TextField(
              controller: controller,
              autofocus: true,
              showCursor: false,
              maxLength: 6,
              expands: true,
              maxLines: null,
              minLines: null,
              keyboardType: TextInputType.visiblePassword,
              textInputAction: TextInputAction.done,
              textCapitalization: TextCapitalization.characters,
              style: const TextStyle(color: Colors.transparent),
              decoration: const InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                counterText: '',
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
                UpperCaseTextFormatter(),
              ],
              onChanged: (_) => onChanged(),
              onSubmitted: (_) => onSubmitted(),
            ),
          ),
        ],
      ),
    );
  }
}

/// Forces text input to uppercase.
class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}
