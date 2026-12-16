import 'package:flutter/material.dart';
import 'package:mira/l10n/app_localizations.dart';

import '../config/constants.dart'; // constants.dart dosyasının güncel olduğundan emin olun
import '../models/mira_plan.dart';
import '../services/iap_service.dart';
import '../services/premium_manager.dart';
import '../services/growth_service.dart';
import '../core/language_manager.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';

import '../design_system/nature/biome.dart';
import '../design_system/nature/nature.dart';
import '../design_system/nature/nature_form.dart';
import '../design_system/nature/nature_page.dart';
import '../design_system/nature/nature_sheet.dart';
import '../features/rhythm/presentation/widgets/sky_painter.dart';
import 'premium_gate.dart' show premiumLeadFor;

/// Premium subscription plans screen.
class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key, this.source = 'direct'});

  /// Where the screen was opened from, for analytics.
  final String source;

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  bool _loading = true;
  String? _error;
  int _selectedPlanIndex = 0;
  MiraPlan? _monthlyPlan;
  MiraPlan? _yearlyPlan;
  final TextEditingController _promoCodeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    GrowthService.instance.log('paywall_open', {'source': widget.source});
    _premium = PremiumManager.instance.premiumStatusStream.listen((on) {
      if (on && mounted) Navigator.of(context).maybePop();
    });
    _loadPlans();
  }

  StreamSubscription<bool>? _premium;

  Future<void> _loadPlans() async {
    try {
      debugPrint('[SubscriptionScreen] Loading plans...');

      // Service init edilmemişse burada garantiye alalım
      Future<void> load() async {
        if (!IAPService.instance.isReady) {
          await IAPService.instance.init();
        }
        await IAPService.instance.loadProducts();
      }

      // The store sometimes never answers: give up after a while so the
      // page can offer to try again.
      await load().timeout(const Duration(seconds: 15));
      final plans = IAPService.instance.plans;

      debugPrint(
        '[SubscriptionScreen] Plans loaded: ${plans.length} plans available',
      );

      // --- GÜNCELLENEN KISIM BAŞLANGIÇ ---
      // Artık BasePlanId değil, doğrudan Ürün ID'sine (mira_month / mira_year) bakıyoruz.

      try {
        _monthlyPlan = plans.firstWhere(
          (p) => p.id == AppConstants.monthlyProductId, // mira_month
        );
      } catch (_) {
        debugPrint('[SubscriptionScreen] Aylık plan bulunamadı.');
        _monthlyPlan = null;
      }

      try {
        _yearlyPlan = plans.firstWhere(
          (p) => p.id == AppConstants.yearlyProductId, // mira_year
        );
      } catch (_) {
        debugPrint('[SubscriptionScreen] Yıllık plan bulunamadı.');
        _yearlyPlan = null;
      }
      // --- GÜNCELLENEN KISIM BİTİŞ ---

      // Varsayılan seçimi ayarla
      _selectedPlanIndex =
          (_monthlyPlan != null) ? 0 : ((_yearlyPlan != null) ? 0 : -1);

      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    } catch (e) {
      debugPrint('[SubscriptionScreen] Error loading plans: $e');
      if (mounted) {
        setState(() {
          _error = e is TimeoutException
              ? (LanguageManager.isTr
                  ? 'Mağazaya şu an ulaşılamıyor. İnternetini kontrol edip tekrar dener misin?'
                  : 'The store cannot be reached right now. Check your connection and try again?')
              : AppLocalizations.of(context).plansLoadError(e.toString());
          _loading = false;
        });
      }
    }
  }

  Future<void> _buyPlan(MiraPlan plan) async {
    GrowthService.instance.log('purchase_start', {
      'plan': plan.id,
      'source': widget.source,
    });
    try {
      debugPrint(
        '[SubscriptionScreen] User selected plan: ${plan.id} (${plan.label})',
      );

      // UI feedback
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).processingWait),
            duration: const Duration(seconds: 1),
          ),
        );
      }

      await IAPService.instance.buyPlan(plan);
    } catch (e) {
      debugPrint('[SubscriptionScreen] Error buying plan: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).failedToLoad(e.toString()),
            ),
          ),
        );
      }
    }
  }

  Future<void> _restorePurchases() async {
    try {
      await IAPService.instance.restorePurchases();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).checkingPurchases),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppLocalizations.of(context).restoreError}: $e'),
          ),
        );
      }
    }
  }

  Future<void> _applyPromoCode() async {
    final code = _promoCodeController.text.trim();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).enterPromoCode)),
      );
      return;
    }


    try {
      final success = await PremiumManager.instance.activatePromoCode(code);

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).promoCodeSuccess),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
          _promoCodeController.clear();
          // Go back after successful activation
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) Navigator.of(context).pop();
          });
        } else {
          final hasUsed = PremiumManager.instance.hasUsedPromoCode;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                hasUsed
                    ? AppLocalizations.of(context).promoCodeAlreadyUsed
                    : AppLocalizations.of(context).promoCodeInvalid,
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppLocalizations.of(context).errorPrefix}$e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _premium?.cancel();
    _promoCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final isTr = LanguageManager.isTr;
    final plans = _available;
    final picked = plans.isEmpty
        ? null
        : plans[_selectedPlanIndex.clamp(0, plans.length - 1)];
    final tone = _DawnScene.tone(context);
    return Scaffold(
      backgroundColor: p.background,
      body: Column(
        children: [
          Expanded(
            child: ScenePage(
              sky: tone.top,
              darkSky: true,
              sceneHeight: 320,
              children: [
                _DawnScene(lead: premiumLeadFor(widget.source)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _plansSection(p, plans, isTr),
                      FormSection(
                        title: isTr
                            ? 'Premium ile neler açılır?'
                            : 'What Premium opens',
                        child: _features(p, isTr),
                      ),
                      const SizedBox(height: 20),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 4,
                        children: [
                          TextButton(
                            onPressed: _restorePurchases,
                            child: Text(
                                AppLocalizations.of(context).restorePurchases),
                          ),
                          TextButton(
                            onPressed: _showPromoSheet,
                            child: Text(isTr
                                ? 'Promosyon kodum var'
                                : 'I have a promo code'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(
                24, 14, 24, MediaQuery.paddingOf(context).bottom + 12),
            decoration: BoxDecoration(
              color: p.card,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton(
                  onPressed: picked == null ? null : () => _buyPlan(picked),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    picked == null
                        ? (_loading
                            ? (isTr
                                ? 'Planlar yükleniyor'
                                : 'Loading the plans')
                            : (isTr
                                ? 'Planlar şu an yok'
                                : 'No plans right now'))
                        : isTr
                            ? '14 gün ücretsiz dene'
                            : 'Try 14 days free',
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  picked == null
                      ? AppLocalizations.of(context).trialInfo
                      : isTr
                          ? 'Sonra ${picked.formattedPrice} ${_isMonthly(picked) ? '/ ay' : '/ yıl'}. Deneme bitmeden istediğin zaman iptal edebilirsin.'
                          : 'Then ${picked.formattedPrice} ${_isMonthly(picked) ? 'a month' : 'a year'}. Cancel any time before the trial ends.',
                  textAlign: TextAlign.center,
                  style: FormText.detail(p).copyWith(fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<MiraPlan> get _available => [
        if (_yearlyPlan != null) _yearlyPlan!,
        if (_monthlyPlan != null) _monthlyPlan!,
      ];

  bool _isMonthly(MiraPlan plan) => plan.id == AppConstants.monthlyProductId;

  int? _yearlySaving() {
    final m = _monthlyPlan?.productDetails.rawPrice;
    final y = _yearlyPlan?.productDetails.rawPrice;
    if (m == null || y == null || m <= 0) return null;
    final saving = ((1 - y / (m * 12)) * 100).round();
    return saving >= 5 ? saving : null;
  }

  Widget _plansSection(NaturePalette p, List<MiraPlan> plans, bool isTr) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null || plans.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          children: [
            Text(
              _error ?? AppLocalizations.of(context).noPlansAvailable,
              textAlign: TextAlign.center,
              style: FormText.detail(p),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                setState(() {
                  _loading = true;
                  _error = null;
                });
                _loadPlans();
              },
              child: Text(isTr ? 'Tekrar dene' : 'Try again'),
            ),
          ],
        ),
      );
    }
    final saving = _yearlySaving();
    return Column(
      children: [
        for (final (i, plan) in plans.indexed) ...[
          if (i > 0) const SizedBox(height: 10),
          _PlanTile(
            selected: _selectedPlanIndex == i,
            title: _isMonthly(plan)
                ? (isTr ? 'Aylık' : 'Monthly')
                : (isTr ? 'Yıllık' : 'Yearly'),
            badge: !_isMonthly(plan) && saving != null
                ? (isTr ? '%$saving daha ucuz' : 'Save $saving%')
                : null,
            detail: _isMonthly(plan)
                ? (isTr ? 'İstediğin ay bırak' : 'Stop any month')
                : _perMonth(plan, isTr),
            price: plan.formattedPrice,
            per: _isMonthly(plan)
                ? (isTr ? '/ ay' : '/ month')
                : (isTr ? '/ yıl' : '/ year'),
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _selectedPlanIndex = i);
            },
          ),
        ],
      ],
    );
  }

  String _perMonth(MiraPlan plan, bool isTr) {
    final raw = plan.productDetails.rawPrice;
    final symbol = plan.productDetails.currencySymbol;
    if (raw <= 0) return isTr ? 'Bir yıl boyunca' : 'For a whole year';
    final month = (raw / 12).toStringAsFixed(2);
    return isTr ? 'Ayda yalnızca $symbol$month' : 'Only $symbol$month a month';
  }

  Widget _features(NaturePalette p, bool isTr) {
    final all = premiumFeatures(isTr);
    final first = all.indexWhere((f) => f.source == widget.source);
    final ordered = [
      if (first >= 0) all[first],
      for (final (i, f) in all.indexed)
        if (i != first) f,
    ];
    return Column(
      children: [
        for (final (i, f) in ordered.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i == 0 && first >= 0
                        ? p.sun.withValues(alpha: .3)
                        : p.card,
                  ),
                  child: Text(f.emoji, style: const TextStyle(fontSize: 20)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(f.title,
                          style: FormText.option(p)
                              .copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(f.detail, style: FormText.detail(p)),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _showPromoSheet() async {
    final isTr = LanguageManager.isTr;
    final l10n = AppLocalizations.of(context);
    if (PremiumManager.instance.hasUsedPromoCode) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.promoCodeActiveMessage)));
      return;
    }
    final apply = await showNatureSheet<bool>(
      context,
      title: l10n.promoCodeLabel,
      detail: isTr
          ? 'Sana verilen kodu yaz, Premium hemen açılsın.'
          : 'Type the code you were given to open Premium.',
      builder: (sheet, setState) => LineField(
        controller: _promoCodeController,
        hint: l10n.promoCodeHint,
        color: NaturePalette(context).accent,
        textInputAction: TextInputAction.done,
      ),
      action: l10n.applyCode,
      onAction: () => true,
    );
    if (apply == true && mounted) await _applyPromoCode();
  }
}

/// Something Premium opens, told in a sentence.
class PremiumFeature {
  const PremiumFeature(this.source, this.emoji, this.title, this.detail);
  final String source;
  final String emoji;
  final String title;
  final String detail;
}

List<PremiumFeature> premiumFeatures(bool tr) => [
      PremiumFeature(
          'rhythm',
          '🌗',
          tr ? 'Canlı Ritim' : 'Live Rhythm',
          tr
              ? 'Biyolojik saatini öğrenir; alışkanlıklarını odak, enerji, hafiflik ve dinginlik saatlerine yerleştirir.'
              : 'Learns your body clock and places habits in your focus, energy, light and calm hours.'),
      PremiumFeature(
          'habit',
          '🌱',
          tr ? 'Gelişmiş alışkanlıklar' : 'Advanced habits',
          tr
              ? 'Sayılı, süreli ve alt görevli alışkanlıklar; sınırsız liste ve hatırlatıcı.'
              : 'Count, time and step habits, with lists and reminders without limits.'),
      PremiumFeature(
          'vision',
          '✨',
          tr ? 'Sınırsız vizyon' : 'Unlimited goals',
          tr
              ? 'İstediğin kadar hedef ve sosyal medyada paylaşabileceğin vizyon panoları.'
              : 'As many goals as you like, and vision boards to post.'),
      PremiumFeature(
          'finance',
          '🪙',
          tr ? 'Bütçe ve analiz' : 'Budget and insight',
          tr
              ? 'Aylık bütçe, kategoriler ve paranın nereye gittiğini gösteren grafikler.'
              : 'Monthly budget, categories and charts of where the money goes.'),
      PremiumFeature(
          'theme',
          '🏞️',
          tr ? 'Bütün manzaralar' : 'Every landscape',
          tr
              ? 'Çöl, okyanus, orman ve daha fazlası; uygulama baştan sona o manzaraya bürünür.'
              : 'Desert, ocean, forest and more; the whole app takes on that place.'),
      PremiumFeature(
          'timer',
          '⏳',
          tr ? 'Odak zamanlayıcıları' : 'Focus timers',
          tr
              ? 'Pomodoro, geri sayım ve kilit ekranında canlı süre.'
              : 'Pomodoro, countdowns and a live timer on the lock screen.'),
      PremiumFeature(
          'backup',
          '☁️',
          tr ? 'Bulut yedeği' : 'Cloud backup',
          tr
              ? 'Verilerin Drive’da güvende; yeni telefona tek dokunuşla taşınır.'
              : 'Your data stays safe in Drive and moves to a new phone in one tap.'),
    ];

class _PlanTile extends StatelessWidget {
  const _PlanTile({
    required this.selected,
    required this.title,
    required this.detail,
    required this.price,
    required this.per,
    required this.onTap,
    this.badge,
  });
  final bool selected;
  final String title;
  final String detail;
  final String price;
  final String per;
  final String? badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final strong = p.text(p.sun);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: p.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
              color: selected ? strong : Colors.transparent, width: 2),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Row(
              children: [
                ChoiceRing(selected: selected, color: p.sun),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(title,
                              style: FormText.option(p)
                                  .copyWith(fontWeight: FontWeight.w600)),
                          if (badge != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 9, vertical: 3),
                              decoration: BoxDecoration(
                                color: strong,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(badge!,
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: inkOn(strong))),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(detail, style: FormText.detail(p)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(price,
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -.4,
                            color: p.ink)),
                    Text(per, style: FormText.detail(p).copyWith(fontSize: 13)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A sun coming up over the hills, its rays turning slowly: the morning
/// Premium opens.
class _DawnScene extends StatelessWidget {
  const _DawnScene({this.lead});
  final String? lead;

  static SkyTone tone(BuildContext context) => Biome.at(context).tone(6.4);

  @override
  Widget build(BuildContext context) {
    final isTr = LanguageManager.isTr;
    final sky = tone(context);
    const ink = Color(0xFFFFF8EC);
    return ClipPath(
      clipper: const ShoreClipper(),
      child: SizedBox(
        height: MediaQuery.paddingOf(context).top + 350,
        child: NatureClock(
          period: const Duration(seconds: 40),
          builder: (context, time) => CustomPaint(
            painter:
                _DawnPainter(tone: sky, place: Biome.at(context), time: time),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SceneBar(ink: ink, title: const SizedBox.shrink()),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Mira Premium',
                          style: TextStyle(
                              fontSize: 34,
                              height: 1.05,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -1,
                              color: ink)),
                      const SizedBox(height: 8),
                      Text(
                        lead ??
                            (isTr
                                ? 'Günün her saati, sana göre.'
                                : 'Every hour of the day, made for you.'),
                        style: TextStyle(
                            fontSize: 17,
                            height: 1.35,
                            color: ink.withValues(alpha: .88)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DawnPainter extends CustomPainter {
  _DawnPainter({required this.tone, required this.place, required this.time})
      : super(repaint: time);
  final SkyTone tone;
  final Biome place;
  final Animation<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(tone.top, const Color(0xFF3B2B55), .45)!,
            Color.lerp(tone.bottom, const Color(0xFFF2A65A), .55)!,
          ],
        ).createShader(rect),
    );
    final sun = Offset(w * .68, h * .8);
    final t = time.value * 2 * math.pi;
    // Rays turning slowly round the sun.
    final ray = Paint()..color = const Color(0xFFFFE3A3).withValues(alpha: .13);
    for (var i = 0; i < 14; i++) {
      final a = t + i * 2 * math.pi / 14;
      final path = Path()
        ..moveTo(sun.dx, sun.dy)
        ..lineTo(sun.dx + math.cos(a - .07) * w, sun.dy + math.sin(a - .07) * w)
        ..lineTo(sun.dx + math.cos(a + .07) * w, sun.dy + math.sin(a + .07) * w)
        ..close();
      canvas.drawPath(path, ray);
    }
    canvas.drawCircle(sun, 74,
        Paint()..color = const Color(0xFFFFD98A).withValues(alpha: .25));
    canvas.drawCircle(sun, 50, Paint()..color = const Color(0xFFFFD27A));
    // Sparks rising.
    final spark = Paint();
    for (var i = 0; i < 18; i++) {
      final seed = i * 37.0;
      final x = (seed * 13 % w);
      final rise = (time.value + i / 18) % 1;
      final y = h * .85 - rise * h * .6;
      spark.color = const Color(0xFFFFF1C9).withValues(alpha: (1 - rise) * .7);
      canvas.drawCircle(Offset(x, y), 1.2 + (i % 3) * .5, spark);
    }
    // Far and near hills.
    final far = Path()..moveTo(0, h);
    for (var x = 0.0; x <= w; x += 6) {
      far.lineTo(x, place.farLine(x / w, h * .8, h * .045, 2.1));
    }
    far
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
        far,
        Paint()
          ..color = Color.lerp(tone.hillBack, const Color(0xFF6A4A6E), .4)!);
    final near = Path()..moveTo(0, h);
    for (var x = 0.0; x <= w; x += 6) {
      near.lineTo(x, h * .9 + math.sin(x / w * 3 + .4) * h * .02);
    }
    near
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
        near,
        Paint()
          ..color = Color.lerp(tone.hillFront, const Color(0xFF3E3350), .5)!);
  }

  @override
  bool shouldRepaint(_DawnPainter old) => old.tone != tone;
}
