import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../l10n/app_localizations.dart';
import '../../../ui/widgets/wizard_base_widgets.dart';
import '../../../ui/widgets/wizard_scenes.dart';
import '../../../design_system/nature/nature.dart';
import '../../habit/domain/habit_model.dart';
import '../../habit/domain/habit_repository.dart';
import '../../habit/presentation/simple_habit_wizard_screen.dart';
import '../data/vision_model.dart';
import '../data/vision_repository.dart';
import '../../../design_system/nature/nature_form.dart';
import '../../onboarding/presentation/onboarding_story_widgets.dart';
import '../../../design_system/components/nature_date_picker.dart';

/// Vizyon / Hedef oluşturma wizard'ı
/// 1. Hedefin adı (İsteğe bağlı: bitiş tarihi, açıklama, emoji/renk)
/// 2. "Bu hedef için küçük adım ekle" (Yeni alışkanlık oluştur, Mevcut bağla, Şimdilik atla)
/// 3. Önizleme & Kaydet
class VisionWizardScreen extends StatefulWidget {
  const VisionWizardScreen({
    super.key,
    required this.repo,
    this.initialVision,
  });

  final VisionRepository repo;
  final Vision? initialVision;

  @override
  State<VisionWizardScreen> createState() => _VisionWizardScreenState();
}

class _VisionWizardScreenState extends State<VisionWizardScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Wizard data
  final _titleCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();

  String _selectedEmoji = '🎯';
  Color _selectedColor = const Color(0xFF9C8BC4);
  String? _imagePath;
  bool _useImage = false;

  late final DateTime _startDate =
      widget.initialVision?.startDate ?? DateTime.now();
  DateTime? _endDate;
  final List<String> _linkedHabitIds = [];

  static const int _totalPages = 3;

  static const List<Color> _colors = [
    Color(0xFF9C8BC4),
    Color(0xFF7F8FC2),
    Color(0xFFD790A6),
    Color(0xFFCB7556),
    Color(0xFFDE9A5A),
    Color(0xFFE0B04C),
    Color(0xFF6F9069),
    Color(0xFF6FA39A),
    Color(0xFF86B4BA),
    Color(0xFF6C97BF),
  ];

  static const _emojis = [
    '🎯', '🏔️', '🏡', '✈️', '🎓', '💼', //
    '💪', '❤️', '💰', '🎨', '🌍', '🚀',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialVision != null) {
      final v = widget.initialVision!;
      _titleCtrl.text = v.title;
      _descriptionCtrl.text = v.description ?? '';
      _selectedEmoji = v.emoji ?? '🎯';
      _selectedColor = Color(v.colorValue);
      _imagePath = v.coverImage;
      _useImage = v.coverImage != null;
      _endDate = v.endDate;
      _linkedHabitIds.addAll(v.linkedHabitIds);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _totalPages - 1) {
      _pageController.animateToPage(
        _currentPage + 1,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.animateToPage(
        _currentPage - 1,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _saveVision() async {
    final id = widget.initialVision?.id ??
        'vision_${DateTime.now().millisecondsSinceEpoch}';

    final vision = Vision(
      id: id,
      title: _titleCtrl.text.trim(),
      description: _descriptionCtrl.text.trim().isNotEmpty
          ? _descriptionCtrl.text.trim()
          : null,
      emoji: _selectedEmoji,
      colorValue: _selectedColor.value,
      coverImage: _useImage ? _imagePath : null,
      linkedHabitIds: _linkedHabitIds,
      createdAt: widget.initialVision?.createdAt ?? DateTime.now(),
      startDate: _startDate,
      endDate: _endDate,
      // Editing keeps the steps and the place on the board.
      tasks: widget.initialVision?.tasks ?? const [],
      posX: widget.initialVision?.posX ?? .1,
      posY: widget.initialVision?.posY ?? .1,
      scale: widget.initialVision?.scale ?? 1,
    );

    // Habits taken off the goal are no longer part of it.
    for (final hid in widget.initialVision?.linkedHabitIds ?? const <String>[]) {
      if (_linkedHabitIds.contains(hid)) continue;
      final h = HabitRepository.instance.findById(hid);
      if (h != null && h.linkedVisionId == id) {
        h.linkedVisionId = null;
        await HabitRepository.instance.updateHabit(h);
      }
    }

    // Also update habits with linkedVisionId
    for (final hid in _linkedHabitIds) {
      final h = HabitRepository.instance.findById(hid);
      if (h != null && h.linkedVisionId != id) {
        h.linkedVisionId = id;
        await HabitRepository.instance.updateHabit(h);
      }
    }

    if (widget.initialVision != null) {
      await widget.repo.update(vision);
    } else {
      await widget.repo.add(vision);
    }

    if (mounted) {
      Navigator.pop(context, vision);
    }
  }

  Future<void> _pickImage([ImageSource source = ImageSource.gallery]) async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (image != null) {
        setState(() {
          _imagePath = image.path;
          _useImage = true;
        });
      }
    } catch (_) {}
  }

  bool get _isTr => Localizations.localeOf(context).languageCode == 'tr';

  bool get _hasImage => _useImage && (_imagePath ?? '').isNotEmpty;

  Widget _photo(String path) => path.startsWith('assets/')
      ? Image.asset(path, fit: BoxFit.cover)
      : Image.file(File(path), fit: BoxFit.cover);

  Widget _buildPhotoSection() {
    final p = NaturePalette(context);
    Widget source(IconData icon, String label, ImageSource source) => Expanded(
          child: Material(
            color: p.card,
            borderRadius: BorderRadius.circular(22),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _pickImage(source),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
                child: Column(
                  children: [
                    Icon(icon, size: 28, color: p.text(_selectedColor)),
                    const SizedBox(height: 8),
                    Text(label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 15,
                            height: 1.25,
                            fontWeight: FontWeight.w500,
                            color: p.ink)),
                  ],
                ),
              ),
            ),
          ),
        );

    return FormSection(
      title: _isTr ? 'Bir fotoğraf' : 'A photo',
      trailing: _hasImage
          ? TextButton(
              onPressed: () => setState(() {
                _imagePath = null;
                _useImage = false;
              }),
              child: Text(_isTr ? 'Kaldır' : 'Remove',
                  style: TextStyle(fontSize: 15, color: p.muted)),
            )
          : null,
      child: _hasImage
          ? ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: SizedBox(height: 200, child: _photo(_imagePath!)),
            )
          : Row(
              children: [
                source(
                    Icons.photo_camera_outlined,
                    _isTr ? 'Fotoğraf çek' : 'Take a photo',
                    ImageSource.camera),
                const SizedBox(width: 12),
                source(
                    Icons.photo_library_outlined,
                    _isTr ? 'Galeriden yükle' : 'Upload from gallery',
                    ImageSource.gallery),
              ],
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WizardScaffold(
      currentStep: _currentPage,
      totalSteps: _totalPages,
      color: _selectedColor,
      scene: SummitScene(
        color: _selectedColor,
        emoji: _selectedEmoji,
        steps: _totalPages,
        lights: _linkedHabitIds.length,
      ),
      onBack: _previousPage,
      onClose: () => Navigator.pop(context),
      child: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (index) {
          FocusManager.instance.primaryFocus?.unfocus();
          setState(() {
            _currentPage = index;
          });
        },
        children: [
          // 0: Hedefin Adı ve İsteğe Bağlı Detaylar
          _buildNameAndDetailsPage(),

          // 1: Bu Hedef İçin Küçük Adım Ekle
          _buildAddSmallStepPage(),

          // 2: Önizleme & Kaydet
          _buildPreviewPage(),
        ],
      ),
    );
  }

  // ─── Step 1: Hedef Adı ve İsteğe Bağlı Detaylar ───

  Widget _buildNameAndDetailsPage() {
    final l10n = AppLocalizations.of(context);
    final isValid = _titleCtrl.text.trim().isNotEmpty;

    return WizardPage(
      title: _isTr ? 'Hayaline bir isim ver' : l10n.nameYourVision,
      subtitle: _isTr
          ? 'Her gün görmek isteyeceğin bir şey olsun'
          : l10n.nameYourVisionSubtitle,
      bottomWidget: WizardNavigationButtons(
        onNext: _nextPage,
        isNextEnabled: isValid,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LineField(
            controller: _titleCtrl,
            hint: l10n.myBigGoal,
            color: _selectedColor,
            large: true,
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 10),
          LineField(
            controller: _descriptionCtrl,
            hint: l10n.descriptionHintOptional,
            color: _selectedColor,
            maxLines: 3,
          ),
          _buildPhotoSection(),
          FormSection(
            title: _isTr ? 'Simge ve renk' : 'Symbol and colour',
            child: Column(
              children: [
                EmojiChoice(
                  emojis: _emojis,
                  selected: _selectedEmoji,
                  color: _selectedColor,
                  onSelected: (emoji) => setState(() => _selectedEmoji = emoji),
                ),
                const SizedBox(height: 14),
                ColorChoice(
                  colors: _colors,
                  selected: _selectedColor,
                  onSelected: (color) => setState(() => _selectedColor = color),
                ),
              ],
            ),
          ),
          FormSection(
            title: l10n.endDate,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoicePill(
                  label: l10n.durationIndefinite,
                  color: _selectedColor,
                  selected: _endDate == null,
                  onTap: () => setState(() => _endDate = null),
                ),
                ChoicePill(
                  icon: Icons.calendar_today_rounded,
                  label: _endDate == null
                      ? (_isTr ? 'Tarih seç' : 'Pick a date')
                      : MaterialLocalizations.of(context)
                          .formatMediumDate(_endDate!),
                  color: _selectedColor,
                  selected: _endDate != null,
                  onTap: () async {
                    final picked = await pickNatureDate(
                      context: context,
                      initialDate:
                          _endDate ?? _startDate.add(const Duration(days: 30)),
                      firstDate: _startDate,
                      lastDate:
                          DateTime.now().add(const Duration(days: 365 * 3)),
                    );
                    if (picked != null) setState(() => _endDate = picked);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Step 2: Bu Hedef İçin Küçük Adım Ekle ───

  Future<void> _createHabit() async {
      HapticFeedback.lightImpact();
      final habit = await Navigator.of(context).push<Habit>(
        MaterialPageRoute(builder: (_) => const SimpleHabitWizardScreen()),
      );
      if (habit != null) {
        // Ensure saved in repo
        if (HabitRepository.instance.findById(habit.id) == null) {
          await HabitRepository.instance.addHabit(habit);
        }
        setState(() {
          if (!_linkedHabitIds.contains(habit.id)) {
            _linkedHabitIds.add(habit.id);
          }
        });
      }
    }

  Widget _buildAddSmallStepPage() {
    final l10n = AppLocalizations.of(context);
    final p = NaturePalette(context);
    final allHabits = HabitRepository.instance.habits;
    final selectedHabits =
        allHabits.where((h) => _linkedHabitIds.contains(h.id)).toList();

    Widget way(IconData icon, String title, String detail, VoidCallback onTap) =>
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 16, 18),
            child: Row(
              children: [
                Icon(icon, size: 26, color: p.text(_selectedColor)),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: FormText.option(p)),
                      const SizedBox(height: 2),
                      Text(detail, style: FormText.detail(p)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, size: 22, color: p.muted),
              ],
            ),
          ),
        );

    return WizardPage(
      title: l10n.addSmallStep,
      subtitle: l10n.addSmallStepSubtitle,
      bottomWidget: WizardNavigationButtons(
        onNext: _nextPage,
        nextLabel: _linkedHabitIds.isEmpty ? l10n.skipForNow : l10n.wizardNext,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: p.card,
            clipBehavior: Clip.antiAlias,
            borderRadius: BorderRadius.circular(24),
            child: Column(
              children: [
                way(Icons.add_rounded, l10n.createNewHabit,
                    l10n.createNewHabitSubtitle, _createHabit),
                Divider(
                    height: 1,
                    thickness: 1,
                    indent: 20,
                    endIndent: 20,
                    color: p.line),
                way(
                    Icons.link_rounded,
                    l10n.linkExistingHabit,
                    l10n.linkExistingHabitSubtitle,
                    () => _openLinkExistingHabitsSheet(context, allHabits)),
              ],
            ),
          ),
          if (selectedHabits.isNotEmpty)
            FormSection(
              title: l10n.linkedHabits,
              child: Column(
                children: [
                  for (final habit in selectedHabits)
                    Row(
                      children: [
                        Text(habit.emoji ?? '🎯',
                            style: const TextStyle(fontSize: 22)),
                        const SizedBox(width: 14),
                        Expanded(
                            child:
                                Text(habit.title, style: FormText.option(p))),
                        IconButton(
                          tooltip: l10n.delete,
                          icon: Icon(Icons.close_rounded,
                              size: 22, color: p.muted),
                          onPressed: () => setState(
                              () => _linkedHabitIds.remove(habit.id)),
                        ),
                      ],
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _openLinkExistingHabitsSheet(BuildContext context, List<Habit> habits) {
    final l10n = AppLocalizations.of(context);
    final p = NaturePalette(context);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: p.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.selectHabitsToLink,
                  style: TextStyle(
                    fontSize: 22,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -.5,
                    color: p.ink,
                  ),
                ),
                const SizedBox(height: 8),
                if (habits.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child:
                        Text(l10n.emptyHabitTitle, style: FormText.detail(p)),
                  )
                else
                  ConstrainedBox(
                    constraints: BoxConstraints(
                        maxHeight: MediaQuery.sizeOf(ctx).height * .5),
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final habit in habits)
                          Semantics(
                            button: true,
                            selected: _linkedHabitIds.contains(habit.id),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () {
                                HapticFeedback.selectionClick();
                                if (!_linkedHabitIds.remove(habit.id)) {
                                  _linkedHabitIds.add(habit.id);
                                }
                                setSheetState(() {});
                                setState(() {});
                              },
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                child: Row(
                                  children: [
                                    Text(habit.emoji ?? '🎯',
                                        style: const TextStyle(fontSize: 24)),
                                    const SizedBox(width: 16),
                                    Expanded(
                                        child: Text(habit.title,
                                            style: FormText.option(p))),
                                    const SizedBox(width: 12),
                                    ChoiceRing(
                                      selected:
                                          _linkedHabitIds.contains(habit.id),
                                      color: _selectedColor,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                OnboardingAction(
                    label: l10n.wizardFinish,
                    onPressed: () => Navigator.pop(ctx)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── Step 3: Önizleme & Kaydet ───

  void _goTo(int page) => _pageController.animateToPage(
        page,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );

  Widget _buildPreviewPage() {
    final l10n = AppLocalizations.of(context);
    final words = MaterialLocalizations.of(context);
    final description = _descriptionCtrl.text.trim();
    final habits = HabitRepository.instance.habits
        .where((habit) => _linkedHabitIds.contains(habit.id))
        .map((habit) => habit.title)
        .join(', ');

    return WizardPage(
      title: _titleCtrl.text.trim(),
      subtitle:
          description.isEmpty ? l10n.simpleHabitPreviewSubtitle : description,
      bottomWidget: WizardNavigationButtons(
        onNext: _saveVision,
        nextLabel: l10n.save,
        isLastStep: true,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_hasImage) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: SizedBox(height: 200, child: _photo(_imagePath!)),
            ),
            const SizedBox(height: 16),
          ],
          FactList(
            facts: [
              (l10n.startsOn, words.formatFullDate(_startDate), null),
              (
                l10n.endDate,
                _endDate == null
                    ? l10n.durationIndefinite
                    : words.formatFullDate(_endDate!),
                () => _goTo(0)
              ),
              (
                l10n.linkedHabits,
                habits.isEmpty ? (_isTr ? 'Henüz yok' : 'None yet') : habits,
                () => _goTo(1)
              ),
            ],
          ),
        ],
      ),
    );
  }
}
