import 'package:flutter/material.dart';
import 'dart:io' as io;
import 'dart:ui' as ui;
import '../../habit/domain/habit_repository.dart';
import '../data/vision_model.dart';
import '../../../design_system/theme/theme_variations.dart';
import '../data/vision_repository.dart';
import 'vision_wizard_screen.dart';
import 'vision_cards.dart';
import 'vision_share.dart';
import '../../../design_system/nature/nature.dart';
import '../../../design_system/nature/nature_form.dart';
import '../../../design_system/nature/nature_page.dart';
import '../../../design_system/nature/nature_sheet.dart';
import '../../habit/presentation/widgets/today_scenes.dart';
import '../../../l10n/app_localizations.dart';
import '../data/freeform_text_repository.dart';
import '../data/freeform_text_model.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/freeform_image_repository.dart';
import '../data/freeform_image_model.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import '../data/vision_template_repository.dart';
import '../../../ui/premium_gate.dart';
import '../../../design_system/components/primary_gradient_button.dart';
import 'package:flutter/services.dart';

class VisionScreen extends StatefulWidget {
  const VisionScreen({
    super.key,
    required this.variant,
    this.freeformNotifier,
    this.roundCornersNotifier,
    this.showTextNotifier,
    this.showProgressNotifier,
    this.boardBoundaryKey,
  });

  final ThemeVariant variant;
  final ValueNotifier<bool>? freeformNotifier;
  final ValueNotifier<bool>? roundCornersNotifier;
  final ValueNotifier<bool>? showTextNotifier;
  final ValueNotifier<bool>? showProgressNotifier;
  // Optional: a key for capturing the freeform board as image from outside
  final GlobalKey? boardBoundaryKey;

  @override
  State<VisionScreen> createState() => _VisionScreenState();
}

class _VisionScreenState extends State<VisionScreen> {
  final _repo = VisionRepository.instance;
  final _textRepo = FreeformTextRepository.instance;
  final _imageRepo = FreeformImageRepository.instance;
  bool _freeform = false;
  VoidCallback? _notifierListener;
  bool _roundCorners = true;
  bool _showText = true;
  bool _showProgress = false;

  @override
  void initState() {
    super.initState();
    _repo.initialize();
    _textRepo.initialize();
    _imageRepo.initialize();
    HabitRepository.instance.initialize();
    if (widget.freeformNotifier != null) {
      _freeform = widget.freeformNotifier!.value;
      _notifierListener = () {
        if (mounted) setState(() => _freeform = widget.freeformNotifier!.value);
      };
      widget.freeformNotifier!.addListener(_notifierListener!);
    }
    widget.roundCornersNotifier?.addListener(_onSettingsChanged);
    widget.showTextNotifier?.addListener(_onSettingsChanged);
    widget.showProgressNotifier?.addListener(_onSettingsChanged);
    _roundCorners = widget.roundCornersNotifier?.value ?? true;
    _showText = widget.showTextNotifier?.value ?? true;
    _showProgress = widget.showProgressNotifier?.value ?? false;
  }

  @override
  void didUpdateWidget(covariant VisionScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.freeformNotifier != widget.freeformNotifier) {
      if (oldWidget.freeformNotifier != null && _notifierListener != null) {
        oldWidget.freeformNotifier!.removeListener(_notifierListener!);
      }
      if (widget.freeformNotifier != null) {
        _freeform = widget.freeformNotifier!.value;
        _notifierListener = () {
          if (mounted) {
            setState(() => _freeform = widget.freeformNotifier!.value);
          }
        };
        widget.freeformNotifier!.addListener(_notifierListener!);
      }
    }
    if (oldWidget.roundCornersNotifier != widget.roundCornersNotifier ||
        oldWidget.showTextNotifier != widget.showTextNotifier ||
        oldWidget.showProgressNotifier != widget.showProgressNotifier) {
      oldWidget.roundCornersNotifier?.removeListener(_onSettingsChanged);
      oldWidget.showTextNotifier?.removeListener(_onSettingsChanged);
      oldWidget.showProgressNotifier?.removeListener(_onSettingsChanged);
      widget.roundCornersNotifier?.addListener(_onSettingsChanged);
      widget.showTextNotifier?.addListener(_onSettingsChanged);
      widget.showProgressNotifier?.addListener(_onSettingsChanged);
      _roundCorners = widget.roundCornersNotifier?.value ?? _roundCorners;
      _showText = widget.showTextNotifier?.value ?? _showText;
      _showProgress = widget.showProgressNotifier?.value ?? _showProgress;
    }
  }

  @override
  void dispose() {
    if (widget.freeformNotifier != null && _notifierListener != null) {
      widget.freeformNotifier!.removeListener(_notifierListener!);
    }
    widget.roundCornersNotifier?.removeListener(_onSettingsChanged);
    widget.showTextNotifier?.removeListener(_onSettingsChanged);
    widget.showProgressNotifier?.removeListener(_onSettingsChanged);
    super.dispose();
  }

  void _onSettingsChanged() {
    setState(() {
      _roundCorners = widget.roundCornersNotifier?.value ?? _roundCorners;
      _showText = widget.showTextNotifier?.value ?? _showText;
      _showProgress = widget.showProgressNotifier?.value ?? _showProgress;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<List<Vision>>(
        stream: _repo.stream,
        initialData: _repo.all(),
        builder: (context, snapshot) {
          final visions = snapshot.data ?? const <Vision>[];
          return ListenableBuilder(
            listenable: Listenable.merge(
                [HabitRepository.instance, VisionScene.chosen]),
            builder: (context, _) => AnimatedSwitcher(
              duration: growTime(context, 240),
              child: _freeform
                  ? KeyedSubtree(
                      key: const ValueKey('vision_freeform_view'),
                      child: _boardPage(visions))
                  : KeyedSubtree(
                      key: const ValueKey('vision_board_view'),
                      child: _cardsPage(visions)),
            ),
          );
        },
      ),
    );
  }

  bool get _isTr => AppLocalizations.of(context).localeName.startsWith('tr');

  void _setFreeform(bool value) {
    if (value == _freeform) return;
    HapticFeedback.selectionClick();
    setState(() => _freeform = value);
    widget.freeformNotifier?.value = value;
  }

  Widget _tabs(Color color) => TextTabs(
        labels: _isTr ? const ['Kartlar', 'Pano'] : const ['Cards', 'Board'],
        selected: _freeform ? 1 : 0,
        onSelected: (i) => _setFreeform(i == 1),
        color: color,
      );

  Widget _cardsPage(List<Vision> visions) {
    final p = NaturePalette(context);
    final isTr = _isTr;
    final average = visions.isEmpty
        ? 0.0
        : visions.map(_repo.progressOf).reduce((a, b) => a + b) /
            visions.length;
    final shown = visions.isEmpty
        ? null
        : visions
            .firstWhere((v) => v.id == VisionScene.chosen.value,
                orElse: () => runningVisions(visions).firstOrNull ??
                    visions.first)
            .id;
    return ScenePage(
      sky: GoalSky.sky(context),
      darkSky: true,
      sceneHeight: 300,
      bottom: 48,
      children: [
        GoalSky(
          goals: visions,
          onAdd: _handleFabPress,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 36, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  visions.isEmpty
                      ? (isTr ? 'Bir hayalin var mı?' : 'Got a dream?')
                      : isTr
                          ? '${visions.length} hedefin var'
                          : '${visions.length} ${visions.length == 1 ? 'goal' : 'goals'}',
                  style: const TextStyle(
                      fontSize: 30,
                      height: 1.15,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -.8,
                      color: GoalSky.ink),
                ),
                const SizedBox(height: 6),
                Text(
                  visions.isEmpty
                      ? (isTr
                          ? 'Gökyüzüne ilk yıldızı sen koy.'
                          : 'Put the first star in the sky.')
                      : isTr
                          ? 'Ortalama %${(average * 100).round()} yol aldın. Her yıldız bir hedef.'
                          : '${(average * 100).round()}% along on average. Every star is a goal.',
                  style: TextStyle(
                      fontSize: 15,
                      height: 1.35,
                      color: GoalSky.ink.withValues(alpha: .78)),
                ),
                if (visions.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () => shareVisionBoard(context, visions),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: GoalSky.ink,
                      side: BorderSide(
                          color: GoalSky.ink.withValues(alpha: .45)),
                      shape: const StadiumBorder(),
                      minimumSize: const Size(0, 44),
                    ),
                    icon: const Icon(Icons.ios_share_rounded, size: 18),
                    label: Text(isTr ? 'Panonu paylaş' : 'Share your board'),
                  ),
                  const SizedBox(height: 32),
                ] else
                  const SizedBox(height: 92),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
          child: _tabs(p.accent),
        ),
        if (visions.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(AppLocalizations.of(context).visionEmptyDescription,
                    style: FormText.detail(p)),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _handleFabPress,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                    shape: const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(isTr ? 'İlk hedefini koy' : 'Set your first goal',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
        for (final v in visions)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: GoalCard(
              key: ValueKey(v.id),
              goal: v,
              onToday: v.id == shown,
              onOpen: () => _openVision(v),
              onMenu: () => _menuFor(v),
              onShowToday: () => _showOnToday(v),
              onHabits: () => _pickHabits(v),
              onSteps: () => _manageTasks(v),
            ),
          ),
      ],
    );
  }

  Future<void> _showOnToday(Vision v) async {
    await VisionScene.show(v.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(_isTr
            ? '${v.title} artık Bugün sayfasında.'
            : '${v.title} is now on your Today page.'),
      ));
  }

  Widget _boardPage(List<Vision> visions) {
    final p = NaturePalette(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: GoalSky.sky(context),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SceneBar(
                    ink: GoalSky.ink,
                    title: Text(
                      _isTr ? 'Hedef panon' : 'Your goal board',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -.3,
                          color: GoalSky.ink),
                    ),
                    action: IconButton(
                      tooltip: AppLocalizations.of(context).add,
                      onPressed: _showCreateActions,
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 4, 8, 0),
                    child: Row(
                      children: [
                        Expanded(child: _tabs(GoalSky.ink)),
                        if (visions.isNotEmpty)
                          IconButton(
                            tooltip:
                                _isTr ? 'Panonu paylaş' : 'Share your board',
                            onPressed: () => shareVisionBoard(context, visions),
                            icon: const Icon(Icons.ios_share_rounded,
                                color: GoalSky.ink),
                          ),
                        IconButton(
                          tooltip: AppLocalizations.of(context)
                              .visionSettingsTooltip,
                          onPressed: () => _showFreeformSettings(context),
                          icon: const Icon(Icons.tune_rounded,
                              color: GoalSky.ink),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ColoredBox(
              color: p.background,
              child: StreamBuilder<List<FreeformImage>>(
                stream: _imageRepo.stream,
                initialData: _imageRepo.all(),
                builder: (context, imgSnap) {
                  final images = imgSnap.data ?? const [];
                  return StreamBuilder<List<FreeformText>>(
                    stream: _textRepo.stream,
                    initialData: _textRepo.all(),
                    builder: (context, textSnap) {
                      final texts = textSnap.data ?? const [];
                      // Only the board, so a picture of it leaves out the bars.
                      return RepaintBoundary(
                        key: widget.boardBoundaryKey,
                        child: SizedBox.expand(
                          child: _FreeformBoard(
                            visions: visions,
                            images: images,
                            texts: texts,
                            onMenu: _menuFor,
                            onTap: _openVision,
                            onLink: _pickHabits,
                            onChanged: (id, x, y, scale) => _repo.updateLayout(
                                id: id, posX: x, posY: y, scale: scale),
                            onImageChanged: (id, x, y, scale) =>
                                _imageRepo.updateLayout(
                                    id: id, posX: x, posY: y, scale: scale),
                            onTextChanged: (id, x, y, scale) =>
                                _textRepo.updateLayout(
                                    id: id, posX: x, posY: y, scale: scale),
                            onTextMenu: _showTextBottomSheet,
                            onImageMenu: _showImageBottomSheet,
                            roundCorners: _roundCorners,
                            showText: _showText,
                            showProgress: _showProgress,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openVision(Vision v) {
    showGoalSummary(
      context,
      v,
      onEdit: () => _editVision(v),
      onDelete: () => _deleteVision(v),
    );
  }

  void _menuFor(Vision v) => _showVisionBottomSheet(v);

  void _showFreeformSettings(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 16, bottom: 8),
                  child: Text(
                    l10n.visionSettingsTooltip,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                SwitchListTile(
                  title: Text(l10n.roundCorners),
                  value: _roundCorners,
                  onChanged: (val) {
                    setState(() => _roundCorners = val);
                    widget.roundCornersNotifier?.value = val;
                    setModalState(() {});
                  },
                ),
                SwitchListTile(
                  title: Text(l10n.showText),
                  value: _showText,
                  onChanged: (val) {
                    setState(() => _showText = val);
                    widget.showTextNotifier?.value = val;
                    setModalState(() {});
                  },
                ),
                SwitchListTile(
                  title: Text(l10n.showProgress),
                  value: _showProgress,
                  onChanged: (val) {
                    setState(() => _showProgress = val);
                    widget.showProgressNotifier?.value = val;
                    setModalState(() {});
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Quick add task dialog for board view
  Future<void> _showQuickAddTask(Vision v) => showGoalSteps(context, v);

  Future<void> _openCreate() async {
    final created = await Navigator.of(context).push<Vision>(
      MaterialPageRoute(builder: (_) => VisionWizardScreen(repo: _repo)),
    );
    if (created != null) {
      // Already added in create screen; stream updates will refresh UI.
    }
  }

  void _handleFabPress() {
    requirePremium(context, source: 'vision').then((ok) {
      if (!ok) return;
      _openCreate();
    });
  }

  void _showCreateActions() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.dashboard_customize_outlined),
              title: Text(AppLocalizations.of(context).visionCreateTitle),
              onTap: () {
                Navigator.pop(ctx);
                requirePremium(context, source: 'vision').then((ok) {
                  if (!ok) return;
                  _openCreate();
                });
              },
            ),
            if (_freeform)
              ListTile(
                leading: const Icon(Icons.text_fields_outlined),
                title: Text(AppLocalizations.of(context).addText),
                onTap: () async {
                  Navigator.pop(ctx);
                  final ok = await requirePremium(context, source: 'vision');
                  if (!ok) return;
                  await _openCreateTextSticker();
                },
              ),
            if (_freeform)
              ListTile(
                leading: const Icon(Icons.image_outlined),
                title: Text(AppLocalizations.of(context).addImage),
                onTap: () async {
                  Navigator.pop(ctx);
                  final ok = await requirePremium(context, source: 'vision');
                  if (!ok) return;
                  await _openCreateImageSticker();
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _openCreateImageSticker() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? file = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 88,
      );
      if (file == null) return;
      final id = DateTime.now().microsecondsSinceEpoch.toString();
      final img = FreeformImage(
        id: id,
        path: file.path,
        posX: 0.5,
        posY: 0.5,
        scale: 1.0,
        createdAt: DateTime.now(),
      );
      await FreeformImageRepository.instance.add(img);
    } catch (_) {
      // ignore
    }
  }

  Future<void> _openCreateTextSticker() async {
    String text = '';
    String font = 'Poppins';
    Color color = Colors.white;
    bool plateEnabled = false;
    Color plateColor = Colors.black;
    bool outlineEnabled = false;
    Color outlineColor = Colors.white;
    final theme = Theme.of(context);
    final fonts = const [
      'Poppins',
      'Lato',
      'Merriweather',
      'Pacifico',
      'Roboto',
    ];
    final colors = <Color>[
      Colors.white,
      Colors.black,
      theme.colorScheme.primary,
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.amber,
      Colors.purple,
      Colors.pink,
    ];

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final kb = MediaQuery.of(ctx).viewInsets.bottom;
        return FractionallySizedBox(
          heightFactor: 0.9,
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.only(bottom: kb),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: StatefulBuilder(
                  builder: (ctx, setState) => Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        autofocus: true,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context).textLabel,
                        ),
                        onChanged: (v) => text = v,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        AppLocalizations.of(context).colorLabel,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final c in colors)
                            GestureDetector(
                              onTap: () => setState(() => color = c),
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: c,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: color == c
                                        ? theme.colorScheme.onSurface
                                        : Colors.black12,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        title: Text(
                          AppLocalizations.of(context).backgroundPlate,
                        ),
                        value: plateEnabled == true,
                        onChanged: (v) => setState(() => plateEnabled = v),
                      ),
                      if (plateEnabled) ...[
                        Text(
                          AppLocalizations.of(context).plateColor,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final c in colors)
                              GestureDetector(
                                onTap: () => setState(() => plateColor = c),
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: c,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: plateColor == c
                                          ? theme.colorScheme.onSurface
                                          : Colors.black12,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],
                      SwitchListTile(
                        title: Text(AppLocalizations.of(context).outline),
                        value: outlineEnabled == true,
                        onChanged: (v) => setState(() => outlineEnabled = v),
                      ),
                      if (outlineEnabled) ...[
                        Text(
                          AppLocalizations.of(context).outlineColor,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final c in colors)
                              GestureDetector(
                                onTap: () => setState(() => outlineColor = c),
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: c,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: outlineColor == c
                                          ? theme.colorScheme.onSurface
                                          : Colors.black12,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],
                      Text(
                        AppLocalizations.of(context).font,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      DropdownButton<String>(
                        value: font,
                        items: [
                          for (final f in fonts)
                            DropdownMenuItem(
                              value: f,
                              child: Text(f, style: GoogleFonts.getFont(f)),
                            ),
                        ],
                        onChanged: (v) => setState(() => font = v ?? font),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: Text(AppLocalizations.of(context).cancel),
                          ),
                          const SizedBox(width: 8),
                          PrimaryGradientButton(
                            onPressed: () async {
                              if (text.trim().isEmpty) return;
                              final id = DateTime.now()
                                  .microsecondsSinceEpoch
                                  .toString();
                              final sticker = FreeformText(
                                id: id,
                                text: text.trim(),
                                colorValue: color.toARGB32(),
                                fontFamily: font,
                                posX: 0.5,
                                posY: 0.5,
                                scale: 1.0,
                                createdAt: DateTime.now(),
                                plateEnabled: plateEnabled,
                                plateColorValue: plateColor.toARGB32(),
                                outlineEnabled: outlineEnabled,
                                outlineColorValue: outlineColor.toARGB32(),
                              );
                              await FreeformTextRepository.instance.add(
                                sticker,
                              );
                              if (mounted) Navigator.pop(ctx);
                            },
                            child: Text(AppLocalizations.of(context).add),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showVisionBottomSheet(Vision v) {
    final l10n = AppLocalizations.of(context);
    final isTr = _isTr;
    final p = NaturePalette(context);
    showNatureSheet<void>(
      context,
      title: v.title,
      builder: (sheet, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetAction(
            icon: Icons.star_outline_rounded,
            label: isTr ? 'Bugün\'de göster' : 'Show on Today',
            onTap: () => _showOnToday(v),
          ),
          SheetAction(
            icon: Icons.edit_outlined,
            label: l10n.edit,
            onTap: () => _editVision(v),
          ),
          SheetAction(
            icon: Icons.link_rounded,
            label: isTr ? 'Alışkanlık bağla' : 'Link habits',
            onTap: () => _pickHabits(v),
          ),
          SheetAction(
            icon: Icons.checklist_rounded,
            label: isTr ? 'Adımlar' : 'Steps',
            onTap: () => _manageTasks(v),
          ),
          if (_freeform) ...[
            SheetAction(
              icon: Icons.flip_to_front_rounded,
              label: l10n.bringForward,
              onTap: () => _repo.bringForward(v.id),
            ),
            SheetAction(
              icon: Icons.flip_to_back_rounded,
              label: l10n.sendBackward,
              onTap: () => _repo.sendBackward(v.id),
            ),
          ],
          SheetAction(
            icon: Icons.ios_share_rounded,
            label: l10n.shareVision,
            onTap: () async {
              try {
                final link = VisionTemplateRepository.instance
                    .toShareLink(_repo.exportAsTemplate(v));
                await SharePlus.instance
                    .share(ShareParams(text: link, subject: l10n.vision));
              } catch (_) {}
            },
          ),
          SheetAction(
            icon: Icons.delete_outline_rounded,
            label: l10n.delete,
            color: p.clay,
            onTap: () => _deleteVision(v),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteVision(Vision v) async {
    final l10n = AppLocalizations.of(context);
    final linked = goalHabits(v);
    var deleteHabits = false;
    final ok = await showNatureSheet<bool>(
      context,
      title: l10n.deleteVisionTitle,
      detail: l10n.deleteVisionMessage,
      action: l10n.delete,
      onAction: () => true,
      builder: (sheet, setState) => linked.isEmpty
          ? const SizedBox.shrink()
          : NatureSwitch(
              value: deleteHabits,
              label: l10n.alsoDeleteLinkedHabits,
              onChanged: (value) => setState(() => deleteHabits = value),
            ),
    );
    if (ok == true) {
      await _repo.removeWithCascade(v.id, deleteLinkedHabits: deleteHabits);
    }
  }

  /// The steps of a goal.
  Future<void> _manageTasks(Vision v) => showGoalSteps(context, v);

  void _showTextBottomSheet(FreeformText t) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.arrow_upward_outlined),
              title: Text(AppLocalizations.of(context).bringForward),
              onTap: () async {
                Navigator.pop(ctx);
                await _textRepo.bringForward(t.id);
              },
            ),
            ListTile(
              leading: const Icon(Icons.arrow_downward_outlined),
              title: Text(AppLocalizations.of(context).sendBackward),
              onTap: () async {
                Navigator.pop(ctx);
                await _textRepo.sendBackward(t.id);
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text(AppLocalizations.of(context).edit),
              onTap: () {
                Navigator.pop(ctx);
                _editTextSticker(t);
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_outline, color: Colors.red[600]),
              title: Text(
                AppLocalizations.of(context).delete,
                style: TextStyle(color: Colors.red[600]),
              ),
              onTap: () async {
                Navigator.pop(ctx);
                await _textRepo.remove(t.id);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showImageBottomSheet(FreeformImage img) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.arrow_upward_outlined),
              title: Text(AppLocalizations.of(context).bringForward),
              onTap: () async {
                Navigator.pop(ctx);
                await _imageRepo.bringForward(img.id);
              },
            ),
            ListTile(
              leading: const Icon(Icons.arrow_downward_outlined),
              title: Text(AppLocalizations.of(context).sendBackward),
              onTap: () async {
                Navigator.pop(ctx);
                await _imageRepo.sendBackward(img.id);
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(Icons.delete_outline, color: Colors.red[600]),
              title: Text(
                AppLocalizations.of(context).delete,
                style: TextStyle(color: Colors.red[600]),
              ),
              onTap: () async {
                Navigator.pop(ctx);
                await _imageRepo.remove(img.id);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _editTextSticker(FreeformText t) async {
    String text = t.text;
    int colorValue = t.colorValue;
    String font = t.fontFamily;
    bool plateEnabled = t.plateEnabled;
    int plateColorValue = t.plateColorValue;
    bool outlineEnabled = t.outlineEnabled;
    int outlineColorValue = t.outlineColorValue;
    final theme = Theme.of(context);
    final colors = <Color>[
      Colors.white,
      Colors.black,
      theme.colorScheme.primary,
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.amber,
      Colors.purple,
      Colors.pink,
    ];
    final fonts = const [
      'Poppins',
      'Lato',
      'Merriweather',
      'Pacifico',
      'Roboto',
    ];
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final kb = MediaQuery.of(ctx).viewInsets.bottom;
        return FractionallySizedBox(
          heightFactor: 0.9,
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.only(bottom: kb),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: StatefulBuilder(
                  builder: (ctx, setState) => Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: TextEditingController(text: text),
                        autofocus: true,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context).textLabel,
                        ),
                        onChanged: (v) => text = v,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        AppLocalizations.of(context).colorLabel,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final c in colors)
                            GestureDetector(
                              onTap: () =>
                                  setState(() => colorValue = c.toARGB32()),
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: c,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Color(colorValue) == c
                                        ? theme.colorScheme.onSurface
                                        : Colors.black12,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        title: Text(
                          AppLocalizations.of(context).backgroundPlate,
                        ),
                        value: plateEnabled == true,
                        onChanged: (v) => setState(() => plateEnabled = v),
                      ),
                      if (plateEnabled) ...[
                        Text(
                          AppLocalizations.of(context).plateColor,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final c in colors)
                              GestureDetector(
                                onTap: () => setState(
                                  () => plateColorValue = c.toARGB32(),
                                ),
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: c,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Color(plateColorValue) == c
                                          ? theme.colorScheme.onSurface
                                          : Colors.black12,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],
                      SwitchListTile(
                        title: Text(AppLocalizations.of(context).outline),
                        value: outlineEnabled == true,
                        onChanged: (v) => setState(() => outlineEnabled = v),
                      ),
                      if (outlineEnabled) ...[
                        Text(
                          AppLocalizations.of(context).outlineColor,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final c in colors)
                              GestureDetector(
                                onTap: () => setState(
                                  () => outlineColorValue = c.toARGB32(),
                                ),
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: c,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Color(outlineColorValue) == c
                                          ? theme.colorScheme.onSurface
                                          : Colors.black12,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],
                      Text(
                        AppLocalizations.of(context).font,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      DropdownButton<String>(
                        value: fonts.contains(font) ? font : fonts.first,
                        items: [
                          for (final f in fonts)
                            DropdownMenuItem(
                              value: f,
                              child: Text(f, style: GoogleFonts.getFont(f)),
                            ),
                        ],
                        onChanged: (v) => setState(() => font = v ?? font),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: Text(AppLocalizations.of(context).cancel),
                          ),
                          const SizedBox(width: 8),
                          PrimaryGradientButton(
                            onPressed: () async {
                              if (text.trim().isEmpty) return;
                              await _textRepo.update(
                                t.copyWith(
                                  text: text.trim(),
                                  colorValue: colorValue,
                                  fontFamily: font,
                                  plateEnabled: plateEnabled,
                                  plateColorValue: plateColorValue,
                                  outlineEnabled: outlineEnabled,
                                  outlineColorValue: outlineColorValue,
                                ),
                              );
                              if (mounted) Navigator.pop(ctx);
                            },
                            child: Text(AppLocalizations.of(context).save),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _editVision(Vision v) async {
    final now =
        _repo.visions.firstWhere((x) => x.id == v.id, orElse: () => v);
    await Navigator.of(context).push<Vision>(
      MaterialPageRoute(
        builder: (_) => VisionWizardScreen(repo: _repo, initialVision: now),
      ),
    );
  }

  Future<void> _pickHabits(Vision v) => showGoalHabits(context, v);

}

class _FreeformBoard extends StatefulWidget {
  final List<Vision> visions;
  final List<FreeformImage> images;
  final List<FreeformText> texts;
  final void Function(Vision) onTap;
  final void Function(Vision) onMenu;
  final void Function(Vision) onLink;
  final void Function(String id, double x, double y, double scale) onChanged;
  final void Function(String id, double x, double y, double scale)
      onImageChanged;
  final void Function(String id, double x, double y, double scale)
      onTextChanged;
  final void Function(FreeformText) onTextMenu;
  final void Function(FreeformImage) onImageMenu;
  final bool roundCorners;
  final bool showText;
  final bool showProgress;
  const _FreeformBoard({
    required this.visions,
    required this.images,
    required this.texts,
    required this.onTap,
    required this.onMenu,
    required this.onLink,
    required this.onChanged,
    required this.onImageChanged,
    required this.onTextChanged,
    required this.onTextMenu,
    required this.onImageMenu,
    required this.roundCorners,
    required this.showText,
    required this.showProgress,
  });

  @override
  State<_FreeformBoard> createState() => _FreeformBoardState();
}

class _FreeformBoardState extends State<_FreeformBoard> {
  Size? _size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        _size = Size(constraints.maxWidth, constraints.maxHeight);
        // Render in reverse so index 0 is painted last (on top).
        return Container(
          color: theme.scaffoldBackgroundColor,
          child: Stack(
            children: [
              for (final v in widget.visions.reversed)
                _DraggableVision(
                  key: ValueKey(
                    '${v.id}_${v.createdAt.millisecondsSinceEpoch}',
                  ),
                  vision: v,
                  size: _size!,
                  onTap: () => widget.onTap(v),
                  onLongPress: () => widget.onMenu(v),
                  onLink: () => widget.onLink(v),
                  onChanged: (x, y, s) => widget.onChanged(v.id, x, y, s),
                  roundCorners: widget.roundCorners,
                  showText: widget.showText,
                  showProgress: widget.showProgress,
                ),
              // Render freeform images above visions, below texts
              for (final im in widget.images.reversed)
                _DraggableImageSticker(
                  image: im,
                  size: _size!,
                  onLongPress: () => widget.onImageMenu(im),
                  onChanged: (x, y, s) => widget.onImageChanged(im.id, x, y, s),
                ),
              // Render text stickers above visions
              for (final t in widget.texts.reversed)
                _DraggableTextSticker(
                  text: t,
                  size: _size!,
                  onLongPress: () => widget.onTextMenu(t),
                  onChanged: (x, y, s) => widget.onTextChanged(t.id, x, y, s),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _DraggableVision extends StatefulWidget {
  final Vision vision;
  final Size size;
  final VoidCallback onLongPress;
  final VoidCallback onTap;
  final VoidCallback onLink;
  final void Function(double x, double y, double scale) onChanged;
  final bool roundCorners;
  final bool showText;
  final bool showProgress;
  const _DraggableVision({
    super.key,
    required this.vision,
    required this.size,
    required this.onLongPress,
    required this.onTap,
    required this.onLink,
    required this.onChanged,
    required this.roundCorners,
    required this.showText,
    required this.showProgress,
  });

  @override
  State<_DraggableVision> createState() => _DraggableVisionState();
}

class _DraggableVisionState extends State<_DraggableVision> {
  late double _x;
  late double _y;
  late double _scale;
  Offset? _dragStart;
  double? _startScale;
  double? _startX;
  double? _startY;
  double _aspect = 1.0; // width/height for cover images

  bool get _hasImage =>
      widget.vision.coverImage != null && widget.vision.coverImage!.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _x = widget.vision.posX;
    _y = widget.vision.posY;
    _scale = widget.vision.scale;
    if (_hasImage) {
      _loadAspect(widget.vision.coverImage!);
    }
  }

  Future<void> _loadAspect(String path) async {
    try {
      Uint8List bytes;
      final isFile =
          path.startsWith('/') || path.contains('\\') || path.contains(':\\');
      if (isFile) {
        bytes = await io.File(path).readAsBytes();
      } else {
        final bd = await rootBundle.load(path);
        bytes = bd.buffer.asUint8List();
      }
      final ui.Codec codec = await ui.instantiateImageCodec(bytes);
      final ui.FrameInfo frame = await codec.getNextFrame();
      final img = frame.image;
      if (img.height != 0) {
        if (mounted) setState(() => _aspect = img.width / img.height);
      }
      img.dispose();
    } catch (_) {
      // ignore decode errors; fallback to square
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.size.width;
    final h = widget.size.height;
    const baseSize = 160.0;
    final width = (baseSize * _scale).clamp(80.0, 480.0);
    final height = _hasImage ? (width / (_aspect == 0 ? 1.0 : _aspect)) : width;
    // Allow positioning beyond edges by not clamping to canvas size
    final left = _x * w;
    final top = _y * h;
    return Positioned(
      left: left,
      top: top,
      child: GestureDetector(
        onLongPress: widget.onLongPress,
        onTap: widget.onTap,
        onScaleStart: (d) {
          _dragStart = d.focalPoint;
          _startScale = _scale;
          _startX = _x;
          _startY = _y;
        },
        onScaleUpdate: (d) {
          setState(() {
            // Pan
            final delta = d.focalPoint - (_dragStart ?? d.focalPoint);
            final baseX = _startX ?? _x;
            final baseY = _startY ?? _y;
            final nx = (baseX * w + delta.dx) / w;
            final ny = (baseY * h + delta.dy) / h;
            _x = nx;
            _y = ny;
            // Scale
            final s = (_startScale ?? _scale) * d.scale;
            _scale = s.clamp(0.5, 3.0);
          });
        },
        onScaleEnd: (d) {
          widget.onChanged(_x, _y, _scale);
          _dragStart = null;
          _startScale = null;
          _startX = null;
          _startY = null;
        },
        child: _FreeformCard(
          vision: widget.vision,
          width: width,
          height: height,
          roundCorners: widget.roundCorners,
          showText: widget.showText,
          showProgress: widget.showProgress,
          onLink: widget.onLink,
        ),
      ),
    );
  }
}

class _FreeformCard extends StatelessWidget {
  final Vision vision;
  final double width;
  final double height;
  final bool roundCorners;
  final bool showText;
  final bool showProgress;
  final VoidCallback onLink;
  const _FreeformCard({
    required this.vision,
    required this.width,
    required this.height,
    required this.roundCorners,
    required this.showText,
    required this.showProgress,
    required this.onLink,
  });

  @override
  Widget build(BuildContext context) {
    final color = Color(vision.colorValue);
    // Scale font sizes based on card width to prevent overflow
    final emojiFontSize = (width * 0.25).clamp(16.0, 40.0);
    final titleFontSize = (width * 0.1).clamp(10.0, 16.0);
    final spacing = (width * 0.05).clamp(4.0, 8.0);

    // Hide any date-related info on freeform cards
    return SizedBox(
      width: width,
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(roundCorners ? 24 : 0),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (vision.coverImage != null && vision.coverImage!.isNotEmpty)
              _CoverImage(path: vision.coverImage!)
            else
              DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                ),
              ),
            // Apply subtle gradient only when showing text so text is readable
            if (showText &&
                vision.coverImage != null &&
                vision.coverImage!.isNotEmpty)
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.1),
                      Colors.black.withValues(alpha: 0.3),
                    ],
                  ),
                ),
              ),
            // Link Habit Button (Top Right)
            Positioned(
              top: 8,
              right: 8,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onLink,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: EdgeInsets.all(width * 0.025),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Icon(
                        Icons.link,
                        size: width * 0.1,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Date badge and expired overlay removed per requirement
            if (showText)
              Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: width * 0.1),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (vision.coverImage == null ||
                          vision.coverImage!.isEmpty) ...[
                        Text(
                          vision.emoji ?? '🎯',
                          style: TextStyle(fontSize: emojiFontSize),
                        ),
                        SizedBox(height: spacing),
                      ],
                      Text(
                        vision.title,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: titleFontSize,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (!showText &&
                (vision.coverImage == null || vision.coverImage!.isEmpty))
              Center(
                child: Text(
                  vision.emoji ?? '🎯',
                  style: TextStyle(fontSize: emojiFontSize),
                ),
              ),
            if (showProgress)
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00000000), Color(0x80000000)],
                    ),
                  ),
                  child: _ProgressBar(vision: vision, color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DraggableTextSticker extends StatefulWidget {
  final FreeformText text;
  final Size size;
  final VoidCallback onLongPress;
  final void Function(double x, double y, double scale) onChanged;
  const _DraggableTextSticker({
    required this.text,
    required this.size,
    required this.onLongPress,
    required this.onChanged,
  });

  @override
  State<_DraggableTextSticker> createState() => _DraggableTextStickerState();
}

class _DraggableImageSticker extends StatefulWidget {
  final FreeformImage image;
  final Size size;
  final VoidCallback onLongPress;
  final void Function(double x, double y, double scale) onChanged;
  const _DraggableImageSticker({
    required this.image,
    required this.size,
    required this.onLongPress,
    required this.onChanged,
  });

  @override
  State<_DraggableImageSticker> createState() => _DraggableImageStickerState();
}

class _DraggableImageStickerState extends State<_DraggableImageSticker> {
  late double _x = widget.image.posX;
  late double _y = widget.image.posY;
  late double _scale = widget.image.scale;
  Offset? _dragStart;
  double? _baseX;
  double? _baseY;
  double? _startScale;
  double _aspect = 1.0; // width/height

  @override
  void initState() {
    super.initState();
    _loadAspect(widget.image.path);
  }

  @override
  void didUpdateWidget(covariant _DraggableImageSticker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.image.path != widget.image.path) {
      _loadAspect(widget.image.path);
    }
  }

  Future<void> _loadAspect(String path) async {
    try {
      Uint8List bytes;
      final isFile =
          path.startsWith('/') || path.contains('\\') || path.contains(':\\');
      if (isFile) {
        bytes = await io.File(path).readAsBytes();
      } else {
        final bd = await rootBundle.load(path);
        bytes = bd.buffer.asUint8List();
      }
      final ui.Codec codec = await ui.instantiateImageCodec(bytes);
      final ui.FrameInfo frame = await codec.getNextFrame();
      final img = frame.image;
      if (img.height != 0) {
        if (mounted) setState(() => _aspect = img.width / img.height);
      }
      img.dispose();
    } catch (_) {
      // ignore decode errors
    }
  }

  @override
  Widget build(BuildContext context) {
    // Base width scales; height follows aspect to preserve format
    const base = 160.0;
    final width = (base * _scale).clamp(64.0, 640.0);
    final safeAspect = _aspect == 0 ? 1.0 : _aspect;
    final height = width / safeAspect;
    // Permit positions beyond edges; no clamping to available area
    final aw = (widget.size.width - width);
    final ah = (widget.size.height - height);
    final left = _x * (aw == 0 ? widget.size.width : aw);
    final top = _y * (ah == 0 ? widget.size.height : ah);
    final isFile = widget.image.path.startsWith('/') ||
        widget.image.path.contains('\\') ||
        widget.image.path.contains(':\\');
    final child = DecoratedBox(
      decoration: const BoxDecoration(color: Colors.black12),
      child: isFile
          ? Image.file(io.File(widget.image.path), fit: BoxFit.contain)
          : Image.asset(widget.image.path, fit: BoxFit.contain),
    );

    return Positioned(
      left: left,
      top: top,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onLongPress: widget.onLongPress,
        onScaleStart: (d) {
          _dragStart = d.focalPoint;
          _baseX = _x;
          _baseY = _y;
          _startScale = _scale;
        },
        onScaleUpdate: (d) {
          final start = _dragStart ?? d.focalPoint;
          final delta = d.focalPoint - start;
          final nx = (_baseX ?? _x) +
              (widget.size.width > 0 ? delta.dx / widget.size.width : 0.0);
          final ny = (_baseY ?? _y) +
              (widget.size.height > 0 ? delta.dy / widget.size.height : 0.0);
          setState(() {
            _x = nx;
            _y = ny;
            _scale = ((_startScale ?? _scale) * d.scale).clamp(0.25, 5.0);
          });
        },
        onScaleEnd: (_) {
          widget.onChanged(_x, _y, _scale);
          _dragStart = null;
          _baseX = null;
          _baseY = null;
          _startScale = null;
        },
        child: SizedBox(width: width, height: height, child: child),
      ),
    );
  }
}

class _DraggableTextStickerState extends State<_DraggableTextSticker> {
  late double _x = widget.text.posX;
  late double _y = widget.text.posY;
  late double _scale = widget.text.scale;
  double? _startScale;
  Offset? _dragStart; // screen-space focal point at gesture start
  double? _baseX; // normalized position at gesture start
  double? _baseY;

  @override
  Widget build(BuildContext context) {
    final font = widget.text.fontFamily;
    final color = Color(widget.text.colorValue);
    final baseSize = 20.0; // base font size multiplier
    final textWidget = Text(
      widget.text.text,
      style: GoogleFonts.getFont(
        font,
        color: color,
        fontSize: baseSize * _scale,
        // Simple outline using shadows when enabled
        shadows: widget.text.outlineEnabled
            ? [
                Shadow(
                  offset: const Offset(0, 0),
                  blurRadius: 2,
                  color: Color(widget.text.outlineColorValue),
                ),
                Shadow(
                  offset: const Offset(0.5, 0.5),
                  blurRadius: 2,
                  color: Color(widget.text.outlineColorValue),
                ),
                Shadow(
                  offset: const Offset(-0.5, -0.5),
                  blurRadius: 2,
                  color: Color(widget.text.outlineColorValue),
                ),
              ]
            : null,
      ),
    );
    // Estimate size using TextPainter
    final tp = TextPainter(
      text: TextSpan(
        text: widget.text.text,
        style: GoogleFonts.getFont(font, fontSize: baseSize * _scale),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    // Visual chip size
    final chipWidth = tp.width + 16;
    final chipHeight = tp.height + 12;
    // Expand interactive hit area to make pinch easier
    final interactiveWidth = chipWidth + 24; // extra padding around chip
    final interactiveHeight = chipHeight + 24;
    final minInteractiveW = 80.0;
    final minInteractiveH = 60.0;
    final iw =
        interactiveWidth < minInteractiveW ? minInteractiveW : interactiveWidth;
    final ih = interactiveHeight < minInteractiveH
        ? minInteractiveH
        : interactiveHeight;
    // Available area for top-left of the interactive box
    // Remove clamping so the interactive area can go beyond edges
    final aw = (widget.size.width - iw);
    final ah = (widget.size.height - ih);
    final left = _x * (aw == 0 ? widget.size.width : aw);
    final top = _y * (ah == 0 ? widget.size.height : ah);

    return Positioned(
      left: left,
      top: top,
      child: GestureDetector(
        behavior: HitTestBehavior
            .opaque, // capture touches in transparent padding area
        onScaleStart: (d) {
          _dragStart = d.focalPoint;
          _baseX = _x;
          _baseY = _y;
          _startScale = _scale;
        },
        onScaleUpdate: (d) {
          // Accumulate pan from the gesture start, normalize by available area for more natural speed
          final start = _dragStart ?? d.focalPoint;
          final delta = d.focalPoint - start;
          final nx = (_baseX ?? _x) + (aw != 0 ? delta.dx / (aw.abs()) : 0.0);
          final ny = (_baseY ?? _y) + (ah != 0 ? delta.dy / (ah.abs()) : 0.0);
          setState(() {
            _x = nx;
            _y = ny;
            // Make scaling a bit more permissive for text stickers
            _scale = (_startScale! * d.scale).clamp(0.25, 5.0);
          });
        },
        onScaleEnd: (_) {
          widget.onChanged(_x, _y, _scale);
          _dragStart = null;
          _baseX = null;
          _baseY = null;
          _startScale = null;
        },
        onLongPress: widget.onLongPress,
        child: SizedBox(
          width: iw,
          height: ih,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: widget.text.plateEnabled
                    ? Color(widget.text.plateColorValue)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                // Show a rectangular border only when a plate is present
                border: widget.text.plateEnabled && widget.text.outlineEnabled
                    ? Border.all(
                        color: Color(
                          widget.text.outlineColorValue,
                        ).withValues(alpha: 0.8),
                        width: 1,
                      )
                    : null,
              ),
              child: textWidget,
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final Vision vision;
  final Color? color;
  const _ProgressBar({required this.vision, this.color});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<double>(
      future: VisionRepository.instance.calculateVisionProgress(vision.id),
      builder: (context, snapshot) {
        final progress = snapshot.data ?? 0.0;
        final percent = (progress * 100).toStringAsFixed(0);
        final isTr = Localizations.localeOf(context).languageCode == 'tr';
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
              backgroundColor: (color ?? Theme.of(context).colorScheme.primary)
                  .withValues(alpha: 0.3),
              valueColor: AlwaysStoppedAnimation<Color>(
                color ?? Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              isTr ? '%$percent' : '$percent%',
              style: TextStyle(
                  color: color, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        );
      },
    );
  }
}

// EmptyState removed: freeform mode renders even with no visions; board shows grid.

class _CoverImage extends StatelessWidget {
  final String path;
  const _CoverImage({required this.path});

  @override
  Widget build(BuildContext context) {
    // Heuristic: if path looks like a file path, use Image.file, else Image.asset
    final isFile =
        path.startsWith('/') || path.contains('\\') || path.contains(':\\');
    final Widget img = isFile
        ? Image.file(io.File(path), fit: BoxFit.cover)
        : Image.asset(path, fit: BoxFit.cover);
    return img;
  }
}

class _AnimatedScaleButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _AnimatedScaleButton({
    required this.child,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  State<_AnimatedScaleButton> createState() => _AnimatedScaleButtonState();
}

class _AnimatedScaleButtonState extends State<_AnimatedScaleButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 120),
        reverseDuration: const Duration(milliseconds: 150));
    _scale = Tween<double>(begin: 1.0, end: 0.90).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    HapticFeedback.selectionClick();
    _controller.forward();
  }

  void _handleTapUp(TapUpDetails details) async {
    HapticFeedback.lightImpact();
    await Future.delayed(const Duration(milliseconds: 60));
    if (mounted) {
      _controller.reverse();
    }
    widget.onTap();
  }

  void _handleTapCancel() => _controller.reverse();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      onLongPress: widget.onLongPress,
      behavior: HitTestBehavior.translucent,
      child: ScaleTransition(
        scale: _scale,
        child: widget.child,
      ),
    );
  }
}
