import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/app_localizations.dart';
import '../../profile/auth_repository.dart';
import '../data/room_service.dart';
import '../domain/room_model.dart';
import 'create_room_dialog.dart';
import 'join_room_dialog.dart';
import 'room_detail_screen.dart';
import 'widgets/room_card.dart';
import 'widgets/room_game_ui.dart';
import 'widgets/room_today.dart';
import 'widgets/room_world.dart';
import '../../auth/apple_sign_in_button.dart';

void _createRoom(BuildContext context) => showDialog<void>(
    context: context, builder: (_) => const CreateRoomDialog());

void _joinRoom(BuildContext context) =>
    showDialog<void>(context: context, builder: (_) => const JoinRoomDialog());

/// The rooms the user belongs to.
class SocialHubScreen extends StatelessWidget {
  const SocialHubScreen({super.key, this.showAppBar = true});
  final bool showAppBar;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: AuthRepository.instance,
        builder: (context, _) => _build(context),
      );

  Future<void> _signIn(BuildContext context) async {
    final account = await AuthRepository.instance.signIn();
    if (account != null || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).signInFailed)),
    );
  }

  Widget _build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final isGuest = user == null || user.isAnonymous;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: showAppBar
          ? AppBar(
              title: Text(
                l10n.socialRoomsTitle,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, letterSpacing: -0.3),
              ),
              actions: [
                if (!isGuest)
                  IconButton(
                    tooltip: l10n.createRoomTitle,
                    icon: const Icon(Icons.add_rounded),
                    onPressed: () => showFabOptions(context),
                  ),
              ],
            )
          : null,
      body: isGuest
          ? RoomMessage(
              title: l10n.socialFeaturesTitle,
              message: l10n.socialFeaturesGuestMessage,
              // The world closest to the place of the theme.
              world: RoomWorld.at(context),
              actions: [
                if (offersAppleSignIn) ...[
                  const AppleSignInButton(),
                  const SizedBox(height: 10),
                ],
                GameButton(
                  label: l10n.signInWithGoogle,
                  onTap: () => _signIn(context),
                ),
              ],
            )
          : const _RoomList(),
    );
  }

  /// Sheet for creating or joining a room.
  static void showFabOptions(BuildContext context) {
    HapticFeedback.lightImpact();
    final l10n = AppLocalizations.of(context);
    showGameSheet<void>(
      context,
      title: l10n.socialRoomsTitle,
      children: (ctx) => [
        GameTile(
          icon: Icons.landscape_rounded,
          title: l10n.createRoomTitle,
          subtitle: l10n.createRoomSubtitle,
          onTap: () {
            Navigator.pop(ctx);
            _createRoom(context);
          },
        ),
        const SizedBox(height: 10),
        GameTile(
          icon: Icons.vpn_key_rounded,
          title: l10n.joinRoomTitle,
          subtitle: l10n.joinRoomSubtitle,
          onTap: () {
            Navigator.pop(ctx);
            _joinRoom(context);
          },
        ),
      ],
    );
  }
}

class _RoomList extends StatefulWidget {
  const _RoomList();

  @override
  State<_RoomList> createState() => _RoomListState();
}

class _RoomListState extends State<_RoomList> {
  final _rooms = RoomService.instance.streamMyRooms();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final myUid = FirebaseAuth.instance.currentUser?.uid;

    return StreamBuilder<List<Room>>(
      stream: _rooms,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final rooms = snap.data ?? const <Room>[];
        final create = GameButton(
          icon: Icons.add_rounded,
          label: l10n.createRoomTitle,
          onTap: () => _createRoom(context),
        );
        final join = GameButton(
          icon: Icons.vpn_key_outlined,
          label: l10n.joinRoomTitle,
          quiet: true,
          onTap: () => _joinRoom(context),
        );
        if (rooms.isEmpty) {
          return RoomMessage(
            title: l10n.noRoomsJoinedTitle,
            message: l10n.noRoomsJoinedMessage,
            actions: [create, join],
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
          children: [
            for (final room in rooms)
              Padding(
                key: ValueKey(room.id),
                padding: const EdgeInsets.only(bottom: 16),
                child: RoomTodayBuilder(
                  roomId: room.id,
                  builder: (context, today) => RoomCard(
                    room: room,
                    today: today,
                    myUid: myUid,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => RoomDetailScreen(room: room),
                        ),
                      );
                    },
                  ),
                ),
              ),
            Row(
              children: [
                Expanded(child: create),
                const SizedBox(width: 10),
                Expanded(child: join),
              ],
            ),
          ],
        );
      },
    );
  }
}
