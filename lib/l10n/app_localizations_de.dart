// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get onboardingPlanLocal => 'Ein Startplan auf Basis deiner Antworten';

  @override
  String get onboardingPlanAi =>
      'Ein KI-gestützter Plan auf Basis deiner Antworten';

  @override
  String get onboardingPlanAdvice => 'Dein Leitfaden für die erste Woche';

  @override
  String get onboardingPlanReason => 'Warum wird dir das vorgeschlagen?';

  @override
  String get onboardingPlanChooseOne =>
      'Beginne in der ersten Woche mit einer Gewohnheit. Füge weitere hinzu, sobald du merkst, was zu dir passt.';

  @override
  String get onboardingPlanSaveError =>
      'Deine Gewohnheiten konnten nicht gespeichert werden. Deine Auswahl ist noch da; bitte versuche es erneut.';

  @override
  String get onboardingStoryWelcomeTitle =>
      'Ein bisschen mehr du.\nEin Rhythmus, der dir gehört.';

  @override
  String get onboardingStoryWelcomeBody =>
      'Lass uns dich kennenlernen. Verwandle deine Ziele mit Mira in kleine Gewohnheiten, plane deinen Tag und achte darauf, wie du dich fühlst.';

  @override
  String get onboardingStoryNote => '12 kurze Fragen · In deinem Tempo';

  @override
  String get onboardingStoryVisionTitle => 'Gib deinen Träumen Raum.';

  @override
  String get onboardingStoryVisionBody =>
      'Sammle die Ziele, die dich inspirieren, auf deinem Vision Board.';

  @override
  String get onboardingStoryRoutineTitle =>
      'Kleine Schritte, täglicher Fortschritt.';

  @override
  String get onboardingStoryRoutineBody =>
      'Lass deine Gewohnheiten und deinen Wochenplan Raum schaffen für das, was dir wichtig ist.';

  @override
  String get onboardingStoryBalanceTitle => 'Hör auf dich selbst.';

  @override
  String get onboardingStoryBalanceBody =>
      'Verfolge deine Stimmung und achte auf die Momente, die dir guttun.';

  @override
  String get onboardingStoryConnectionTitle => 'Gemeinsam wachsen.';

  @override
  String get onboardingStoryConnectionBody =>
      'Teilt eure Ziele in Räumen und motiviert euch gegenseitig.';

  @override
  String get onboardingStoryAnswerHint => 'Wie sehr trifft das auf dich zu?';

  @override
  String get onboardingStoryResult => 'Mein Profil entdecken';

  @override
  String get onboardingStoryLoading =>
      'Aus deinen Antworten werden persönliche Vorschläge …';

  @override
  String get onboardingStoryError =>
      'Wir konnten deine Vorschläge gerade nicht vorbereiten. Deine Antworten sind noch da; bitte versuche es erneut.';

  @override
  String get about => 'Über uns';

  @override
  String get account => 'Konto';

  @override
  String get achievements => 'Erfolge';

  @override
  String get active => 'Aktiv';

  @override
  String get activeDays => 'Aktive Tage';

  @override
  String get adFreeExperience => 'Werbefreie Nutzung';

  @override
  String get add => 'Hinzufügen';

  @override
  String get addDate => 'Datum hinzufügen';

  @override
  String get addEvent => 'Ereignis hinzufügen';

  @override
  String get addFabTooltip => 'Hinzufügen';

  @override
  String get addFirstTransaction => 'Erste Transaktion hinzufügen';

  @override
  String get addHabit => 'Gewohnheit hinzufügen';

  @override
  String get addHabitToRoomPrompt =>
      'Fügen Sie mit der +-Taste eine Gewohnheit zum Raum hinzu!';

  @override
  String get addImage => 'Bild hinzufügen';

  @override
  String get addMoodNoteHint =>
      'Füge eine Notiz hinzu, die dich an\ndieses Gefühl oder diesen Moment erinnert';

  @override
  String get addNew => 'Neu hinzufügen';

  @override
  String get addNewHabit => 'Neue Gewohnheit hinzufügen';

  @override
  String get addOptionHint => 'Option hinzufügen...';

  @override
  String get addOptionsToStart => 'Optionen zum Starten hinzufügen';

  @override
  String get addRoomButton => 'Raum hinzufügen';

  @override
  String get addSpecialDays => 'Spezielle Tage hinzufügen';

  @override
  String get addSubtask => 'Unteraufgabe hinzufügen';

  @override
  String get addTask => 'Aufgabe hinzufügen';

  @override
  String get addText => 'Text hinzufügen';

  @override
  String get addToList => 'Zur Liste hinzufügen';

  @override
  String addedToRoomSnackbar(Object title) {
    return '$title zum Raum hinzugefügt! 🎯';
  }

  @override
  String get advancedAnalysis => 'Erweiterte Analyse';

  @override
  String get advancedAnalysisAndReports => 'Detaillierte Analysen und Berichte';

  @override
  String get advancedHabit => 'Fortschrittliche Gewohnheit';

  @override
  String get advancedHabitSubtitle =>
      'Premium • Gewohnheit mit detaillierten Einstellungen erstellen';

  @override
  String get advancedHabitTitle => 'Erweiterte Gewohnheit';

  @override
  String get advancedHabitTypeDescription =>
      'Numerische Ziele, Timer und detaillierte Verfolgung.';

  @override
  String get advancedTimer => 'Erweiterter Timer';

  @override
  String get aiAssistantOnline => 'Online';

  @override
  String get aiAssistantTitle => 'Mira Assistent';

  @override
  String aiContextMessage(Object tip) {
    return 'Hallo! Mir ist aufgefallen, dass Sie sich für diesen Tipp interessieren:\n\n\"$tip\"\n\nMöchten Sie, dass ich Ihnen zeige, wie Sie dies in Mira umsetzen können?';
  }

  @override
  String aiHabitAddedMessage(int count) {
    return '$count Gewohnheiten per KI hinzugefügt';
  }

  @override
  String get aiInputHint =>
      'Beschreiben Sie die Gewohnheit, die Sie aufbauen möchten...';

  @override
  String get aiPoweredRecommendations => 'KI-gestützte Empfehlungen';

  @override
  String get aiPreviewTitle => 'KI-Vorschläge';

  @override
  String get aiQuickFinance => 'Budget-Tipps';

  @override
  String get aiQuickGamification => 'Was ist das XP-System?';

  @override
  String get aiQuickHabit => 'Neue Gewohnheit erstellen';

  @override
  String get aiQuickMood => 'Analysiere meine Stimmung';

  @override
  String get aiQuickMotivation => 'Gib mir Motivation';

  @override
  String get aiQuickProfile => 'Mein KI-Charakter';

  @override
  String get aiQuickTimer => 'Wie benutze ich den Timer?';

  @override
  String get aiQuickVision => 'Hilfe beim Vision Board';

  @override
  String get aiRetry => 'Erneut versuchen (Strengere Regeln)';

  @override
  String get aiShowMeHow => 'Ja, zeig mir wie';

  @override
  String get aiTip0 =>
      'Wussten Sie schon? Sie können ein Vision Board für Ihre langfristigen Ziele erstellen.';

  @override
  String get aiTip1 =>
      'Tipp: Nutzen Sie den Timer für konzentrierte Arbeitssitzungen.';

  @override
  String get aiTip2 =>
      'Verfolge täglich deine Stimmung, um Veränderungen im Laufe der Zeit zu sehen.';

  @override
  String get aiTip3 =>
      'Gewohnheiten festigen sich besser, wenn man sie jeden Tag zur gleichen Zeit ausführt.';

  @override
  String get aiTip4 =>
      'Unterteile große Visionen in kleinere, machbare Aufgaben.';

  @override
  String get aiTip5 =>
      'Verwende den Finanzen-Tab, um deine täglichen Ausgaben zu verfolgen.';

  @override
  String get aiTip6 =>
      'Brauchst du Hilfe? Tippe hier, um den KI-Assistenten zu fragen!';

  @override
  String get aiTip7 =>
      'Beständigkeit ist der Schlüssel! Unterbrechen Sie die Kette nicht.';

  @override
  String get aiWelcomeMessage =>
      'Hallo! Ich bin dein Mira-Assistent. Wie kann ich dir heute helfen? Du kannst mich zu Visionen, Gewohnheiten, Timern oder anderen Funktionen fragen.';

  @override
  String get allDataDeleted => 'Alle Daten gelöscht';

  @override
  String get allHabitsLabel => 'Alle Gewohnheiten';

  @override
  String get allLabel => 'Alle';

  @override
  String get alsoDeleteLinkedHabits => 'Auch verknüpfte Gewohnheiten löschen';

  @override
  String get amount => 'Menge';

  @override
  String get amountLabel => 'Betrag';

  @override
  String get analysis => 'Analyse';

  @override
  String get analysisTooltip => 'Analyse';

  @override
  String get analyzingHabit => '🔍 Deine Gewohnheit wird analysiert...';

  @override
  String get annualPlanDesc => 'Ununterbrochener Zugriff für 12 Monate';

  @override
  String get anythingElseToAdd => 'Möchtest du noch etwas hinzufügen?';

  @override
  String get appTitle => 'Mira';

  @override
  String get appearance => 'Erscheinungsbild';

  @override
  String get apply => 'Anwenden';

  @override
  String get applyCode => 'Code anwenden';

  @override
  String get applying => 'Wird angewendet...';

  @override
  String approxVisionDurationDays(Object days) {
    return 'Diese Vision dauert etwa $days Tage';
  }

  @override
  String get assetsReloadHint =>
      'Ein vollständiger Neustart der App kann erforderlich sein, um einige Assets zu laden.';

  @override
  String get atLeast => 'Mindestens';

  @override
  String get atMost => 'Höchstens';

  @override
  String get autoBackupSubtitle =>
      'Sichern Sie Ihre Daten alle 24 Stunden automatisch auf Google Drive.';

  @override
  String get autoBackupTitle => 'Automatische Sicherung';

  @override
  String get averageMood => 'Durchschnittliche Stimmung';

  @override
  String get back => 'Zurück';

  @override
  String get backgroundPlate => 'Hintergrundplatte';

  @override
  String get backupError => 'Fehler bei der Sicherung';

  @override
  String get backupFailed => 'Sicherung fehlgeschlagen';

  @override
  String get backupNow => 'Jetzt sichern';

  @override
  String get backupRestore => 'Sichern & Wiederherstellen';

  @override
  String backupSuccess(Object id) {
    return 'Gesichert: $id';
  }

  @override
  String get backupTitle => 'Sicherung';

  @override
  String get backupToDrive => 'Auf Drive sichern';

  @override
  String get badgeActive100dDesc => 'Sei an 100 verschiedenen Tagen aktiv';

  @override
  String get badgeActive100dTitle => '100 Tage aktiv';

  @override
  String get badgeActive30dDesc => 'Sei an 30 verschiedenen Tagen aktiv';

  @override
  String get badgeActive30dTitle => '30 Tage aktiv';

  @override
  String get badgeActive7dDesc => 'Sei an 7 verschiedenen Tagen aktiv';

  @override
  String get badgeActive7dTitle => '7 Tage aktiv';

  @override
  String get badgeCategoryActivity => 'Aktivität';

  @override
  String get badgeCategoryFinance => 'Finanzen';

  @override
  String get badgeCategoryHabit => 'Gewohnheit';

  @override
  String get badgeCategoryLevel => 'Level';

  @override
  String get badgeCategoryVision => 'Vision';

  @override
  String get badgeCategoryXp => 'XP';

  @override
  String get badgeFin100Desc => '100 Transaktionen protokollieren';

  @override
  String get badgeFin100Title => 'Finanzier 100';

  @override
  String get badgeFin10Desc => '10 Transaktionen protokollieren';

  @override
  String get badgeFin10Title => 'Finanzier 10';

  @override
  String get badgeFin250Desc => '250 Transaktionen protokollieren';

  @override
  String get badgeFin250Title => 'Finanzier 250';

  @override
  String get badgeFin50Desc => '50 Transaktionen protokollieren';

  @override
  String get badgeFin50Title => 'Finanzier 50';

  @override
  String get badgeHabit100Desc => 'Insgesamt 100 Gewohnheiten abschließen';

  @override
  String get badgeHabit100Title => 'Gewohnheit 100';

  @override
  String get badgeHabit10Desc => 'Insgesamt 10 Gewohnheiten abschließen';

  @override
  String get badgeHabit10Title => 'Gewohnheit 10';

  @override
  String get badgeHabit200Desc => 'Insgesamt 200 Gewohnheiten abschließen';

  @override
  String get badgeHabit200Title => 'Gewohnheit 200';

  @override
  String get badgeHabit50Desc => 'Insgesamt 50 Gewohnheiten abschließen';

  @override
  String get badgeHabit50Title => 'Gewohnheit 50';

  @override
  String get badgeLevel10Desc => 'Erreiche Level 10';

  @override
  String get badgeLevel10Title => 'Level 10';

  @override
  String get badgeLevel20Desc => 'Erreiche Level 20';

  @override
  String get badgeLevel20Title => 'Level 20';

  @override
  String get badgeLevel5Desc => 'Erreiche Level 5';

  @override
  String get badgeLevel5Title => 'Level 5';

  @override
  String get badgeVision10Desc => '10 Visionen erstellen';

  @override
  String get badgeVision10Title => 'Visions-Großmeister';

  @override
  String get badgeVision1Desc => 'Erstelle deine erste Vision';

  @override
  String get badgeVision1Title => 'Visionär';

  @override
  String get badgeVision5Desc => '5 Visionen erstellen';

  @override
  String get badgeVision5Title => 'Visions-Meister';

  @override
  String get badgeVisionHabits3Desc =>
      'Verknüpfen Sie 3 Gewohnheiten mit einer Vision';

  @override
  String get badgeVisionHabits3Title => 'Verbinder';

  @override
  String get badgeXp1000Desc => 'Verdiene insgesamt 1000 XP';

  @override
  String get badgeXp1000Title => '1000 XP';

  @override
  String get badgeXp500Desc => 'Verdiene insgesamt 500 XP';

  @override
  String get badgeXp500Title => '500 XP';

  @override
  String get badges => 'Abzeichen';

  @override
  String balanceParenthesis(Object balance) {
    return '(Guthaben: $balance)';
  }

  @override
  String get becomePremium => 'Premium werden';

  @override
  String get becomePremiumShort => 'Premium holen';

  @override
  String get between1And360 => 'Zwischen 1 und 360';

  @override
  String get billingHistory => 'Rechnungsverlauf';

  @override
  String get bio => 'Bio';

  @override
  String get bioHint => 'Eine kurze Biografie über dich selbst';

  @override
  String get breakLabel => 'PAUSE';

  @override
  String get breakTime => 'Pause';

  @override
  String get breakdownByCategory => 'Aufschlüsselung nach Kategorie';

  @override
  String get bringForward => 'Nach vorne bringen';

  @override
  String bugReportFailedError(Object error) {
    return 'Fehlerbericht konnte nicht gesendet werden: $error';
  }

  @override
  String bugReportFailedStatus(Object statusCode) {
    return 'Fehlerbericht konnte nicht gesendet werden: $statusCode';
  }

  @override
  String get bugReportSentSuccess =>
      'Ihr Fehlerbericht wurde erfolgreich gesendet. Vielen Dank!';

  @override
  String get buyPremium => 'Premium kaufen';

  @override
  String get calculatingLifeRhythm =>
      '🧠 Dein Lebensrhythmus wird berechnet...';

  @override
  String get canIGetRefund => 'Kann ich eine Rückerstattung erhalten?';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get cancelButton => 'Abbrechen';

  @override
  String get cancelEffect =>
      'Sie können die Premium-Funktionen weiterhin nutzen, bis Ihr Abonnement endet.';

  @override
  String get cancelInstructions =>
      'Google Play Store → Abonnements → Mira Plus → Kündigen';

  @override
  String get cannotOpenPlayStore => 'Play Store kann nicht geöffnet werden';

  @override
  String get category => 'Kategorie';

  @override
  String get categoryName => 'Kategoriename';

  @override
  String get characterDescBalancedMindful =>
      'Du bist ruhig, stabil und schätzt den inneren Frieden. Du zeichnest dich dadurch aus, das Gleichgewicht zu bewahren und dem Leben mit Achtsamkeit und Gelassenheit zu begegnen.';

  @override
  String get characterDescExplorer =>
      'Du bist neugierig, kreativ und liebst die Abwechslung. Du blühst auf, wenn du neue Dinge lernst und verschiedene Ansätze für die Herausforderungen des Lebens ausprobierst.';

  @override
  String get characterDescPlanner =>
      'Du bist organisiert, zielorientiert und liebst Struktur. Du verstehst es hervorragend, Träume in umsetzbare Pläne zu verwandeln und diese mit Disziplin zu verfolgen.';

  @override
  String get characterDescSocialConnector =>
      'Du bist herzlich, empathisch und ziehst Energie aus Beziehungen. Du findest Erfüllung darin, dich mit anderen zu verbinden und starke Gemeinschaften aufzubauen.';

  @override
  String get characterTypeBalancedMindful => 'Der achtsame Ausgeglichene';

  @override
  String get characterTypeExplorer => 'Der Entdecker';

  @override
  String get characterTypePlanner => 'Der Planer';

  @override
  String get characterTypeSocialConnector => 'Der soziale Verbinder';

  @override
  String get checkboxType => 'Kontrollkästchen';

  @override
  String get checkboxTypeDesc => 'Einfaches Häkchen';

  @override
  String get checkingPurchases => 'Käufe werden überprüft...';

  @override
  String get chooseBestCategory =>
      'Wählen Sie die beste Kategorie für Ihre Gewohnheit';

  @override
  String get chooseColor => 'Farbe wählen:';

  @override
  String get chooseEmoji => 'Emoji wählen:';

  @override
  String get choosePhoto => 'Foto wählen';

  @override
  String get choosePhotoDesc => 'Wählen Sie ein inspirierendes Foto';

  @override
  String get choosePhotoSubtitle => 'Wählen Sie ein Foto, das Sie motiviert';

  @override
  String get clear => 'Löschen';

  @override
  String get clearFilters => 'Filter löschen';

  @override
  String get clearHistory => 'Verlauf löschen';

  @override
  String get close => 'Schließen';

  @override
  String get closeButton => 'Schließen';

  @override
  String get cloudBackup => 'Cloud-Sicherung';

  @override
  String get coinFlipDescription => 'Entscheide zwischen zwei Optionen';

  @override
  String get coinFlipInstruction =>
      'Geben Sie zwei Optionen ein und werfen Sie die Münze!';

  @override
  String get coinFlipTitle => 'Münzwurf';

  @override
  String get colorLabel => 'Farbe';

  @override
  String get colorTheme => 'Farbdesign';

  @override
  String get completeAllSubtasksToFinish =>
      'Alles abschließen, um Gewohnheit zu beenden';

  @override
  String get completedSelectedDay => 'Abgeschlossen (ausgewählter Tag)';

  @override
  String get completedTableHeader => 'FERTIG';

  @override
  String get completionPercentLabel => 'Abgeschlossen %';

  @override
  String completionsCount(Object count) {
    return '$count Abschlüsse';
  }

  @override
  String get confirmDeleteAccount => 'Kontolöschung bestätigen';

  @override
  String get confirmHabits => 'Gewohnheiten bestätigen';

  @override
  String get continueAsGuest => 'Als Gast fortfahren';

  @override
  String get continueButton => 'Fortfahren';

  @override
  String get continueText => 'Fortfahren';

  @override
  String get copyButton => 'Kopieren';

  @override
  String get copyCodeTitle => 'Code kopieren';

  @override
  String costTokens(Object cost) {
    return 'Kosten: $cost Tokens';
  }

  @override
  String get cottonCandy => 'Zuckerwatte';

  @override
  String get cottonCandyDesc => 'Zuckerwatte - Pink & Blau';

  @override
  String get countdownConfigureTitle => 'Countdown konfigurieren';

  @override
  String get countdownLabel => 'COUNTDOWN';

  @override
  String get cozyJournal => 'Cozy Journal';

  @override
  String get cozyJournalDesc => 'Brauntöne & Zeitachse';

  @override
  String get crashReports => 'Absturzberichte';

  @override
  String get crashReportsSubtitle =>
      'Anonyme Berichte bei App-Abstürzen senden';

  @override
  String get create => 'Erstellen';

  @override
  String get createAdvancedHabit => 'Erweiterte Gewohnheit erstellen';

  @override
  String get createButton => 'Erstellen';

  @override
  String get createDailyTask => 'Tägliche Aufgabe erstellen';

  @override
  String get createFirstHabit => 'Erste Gewohnheit erstellen';

  @override
  String get createFirstReportPrompt =>
      'Klicken Sie auf +, um Ihren ersten Wochenbericht zu erstellen';

  @override
  String get createFirstVision => 'Erstelle deine erste Vision';

  @override
  String get createHabit => 'Gewohnheit erstellen';

  @override
  String get createHabitAction => 'Gewohnheit erstellen';

  @override
  String get createHabitTemplateTitle => 'Gewohnheitsvorlage erstellen';

  @override
  String get createHabitTitle => 'Gewohnheit erstellen';

  @override
  String get createList => 'Liste erstellen';

  @override
  String get createNewCategory => 'Neue Kategorie erstellen';

  @override
  String get createNewList => 'Neue Liste erstellen';

  @override
  String get createReport => 'Bericht erstellen';

  @override
  String get createRoomSubtitle =>
      'Erstellen Sie einen neuen Raum und laden Sie Ihre Freunde ein';

  @override
  String get createRoomSuccessSnackbar => 'Raum erstellt! 🎉';

  @override
  String get createRoomTitle => 'Raum erstellen';

  @override
  String get createVision => 'Vision erstellen';

  @override
  String get createVisionTemplateTitle => 'Visionsvorlage erstellen';

  @override
  String get createVisionWithAI => 'Vision mit KI erstellen';

  @override
  String get createWithAi => 'Mit KI erstellen';

  @override
  String get creatingBackup => 'Sicherung wird erstellt...';

  @override
  String get currentStreak => 'Aktuelle Serie';

  @override
  String get custom => 'Benutzerdefiniert';

  @override
  String get customCategories => 'Benutzerdefinierte Kategorien';

  @override
  String get customEmoji => 'Benutzerdefiniertes Emoji';

  @override
  String get customEmojiHint => 'Bsp.: ✨';

  @override
  String get customEmojiOptional => 'Benutzerdefiniertes Emoji (optional)';

  @override
  String get customEvent => 'Benutzerdefiniertes Ereignis';

  @override
  String get customFrequency => 'Benutzerdefiniert';

  @override
  String get customUnit => 'Eigene Einheit';

  @override
  String get customUnitHint => 'Bsp: Portion, Satz, km...';

  @override
  String get daily => 'Täglich';

  @override
  String get dailyCheck => 'Täglicher Check';

  @override
  String get dailyDesc => 'Jeden Tag';

  @override
  String get dailyHabitInfo => 'Diese Gewohnheit wird täglich wiederholt';

  @override
  String get dailyLimit => 'Tageslimit';

  @override
  String get dailyTask => 'Tägliche Aufgabe';

  @override
  String dailyTaskCreatedMessage(Object title) {
    return 'Tägliche Aufgabe erstellt: $title';
  }

  @override
  String get dailyTaskSubtitle =>
      'Fügen Sie eine Aufgabe speziell für heute hinzu';

  @override
  String get dailyTaskTitle => 'Tägliche Aufgabe';

  @override
  String get dailyTasksSection => 'Tägliche Aufgaben';

  @override
  String get darkTheme => 'Dunkles Design';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get date => 'Datum';

  @override
  String get dateRangeLabel => 'Zeitraum';

  @override
  String get dayFriShort => 'Fr';

  @override
  String get dayMonShort => 'Mo';

  @override
  String dayRangeShort(Object end, Object start) {
    return 'Tag $start–$end';
  }

  @override
  String get daySatShort => 'Sa';

  @override
  String dayShort(Object day) {
    return 'Tag $day';
  }

  @override
  String get daySunShort => 'So';

  @override
  String get dayThuShort => 'Do';

  @override
  String get dayTueShort => 'Di';

  @override
  String get dayWedShort => 'Mi';

  @override
  String get days => 'Tage';

  @override
  String daysAgo(Object days) {
    return 'vor $days Tagen';
  }

  @override
  String daysAverageShort(Object days) {
    return '${days}T Durschn.';
  }

  @override
  String daysCount(Object count) {
    return '$count Tage';
  }

  @override
  String get daysInterval => 'Tage';

  @override
  String get daysIntervalLabel => 'Tage';

  @override
  String daysLater(Object days) {
    return 'in $days Tagen';
  }

  @override
  String get daysLeft => 'Tage verbleibend';

  @override
  String get daysRemaining => 'Verbleibende Tage';

  @override
  String get daysSuffixShort => 'T';

  @override
  String get decisionEggDescription => 'Wähle eines der mystischen Eier';

  @override
  String get decisionEggTitle => 'Entscheidungsei';

  @override
  String get defaultUnit => 'Stück';

  @override
  String get delete => 'Löschen';

  @override
  String get deleteAccountFailed => 'Kontolöschung fehlgeschlagen';

  @override
  String get deleteAccountRequestSuccess =>
      'Ihre Anfrage zur Kontolöschung wurde erfolgreich entgegengenommen';

  @override
  String get deleteAccountSubtitle =>
      'Löschung Ihres Kontos und Ihrer Daten beantragen';

  @override
  String get deleteAccountWarning =>
      'Dieser Vorgang kann nicht rückgängig gemacht werden. Bitte bestätigen Sie die mit Ihrem Konto verknüpfte E-Mail-Adresse.';

  @override
  String get deleteAction => 'Löschen';

  @override
  String get deleteAllData => 'Alle Daten löschen';

  @override
  String get deleteAllDataConfirmContent =>
      'Sind Sie sicher, dass Sie alle Ihre App-Daten löschen möchten? Dieser Vorgang kann nicht rückgängig gemacht werden.';

  @override
  String get deleteButton => 'Löschen';

  @override
  String deleteCategoryConfirmNamed(Object name) {
    return 'Kategorie \"$name\" löschen?';
  }

  @override
  String get deleteCategoryTitle => 'Kategorie löschen';

  @override
  String get deleteCustomCategoryConfirm =>
      'Diese benutzerdefinierte Kategorie löschen?';

  @override
  String get deleteEntryConfirm =>
      'Sind Sie sicher, dass Sie diesen Eintrag löschen möchten?';

  @override
  String get deleteEvent => 'Ereignis löschen';

  @override
  String deleteHabitConfirm(Object title) {
    return 'Soll \'$title\' aus dem Raum gelöscht werden?';
  }

  @override
  String get deleteHabitTitle => 'Gewohnheit löschen';

  @override
  String get deleteListMessage =>
      'Sind Sie sicher, dass Sie diese Liste löschen möchten?';

  @override
  String get deleteListTitle => 'Liste löschen';

  @override
  String get deleteMyAccount => 'Mein Konto löschen';

  @override
  String get deleteRoomTitle => 'Raum löschen';

  @override
  String get deleteRoomWarning =>
      'Dieser Raum und sein gesamter Inhalt werden dauerhaft gelöscht. Möchten Sie fortfahren?';

  @override
  String get deleteTaskConfirm =>
      'Sind Sie sicher, dass Sie diese Aufgabe löschen möchten?';

  @override
  String get deleteTaskConfirmMessage =>
      'Sind Sie sicher, dass Sie diese Aufgabe löschen möchten?';

  @override
  String get deleteTaskConfirmTitle => 'Aufgabe löschen';

  @override
  String deleteTransactionConfirm(Object title) {
    return 'Datensatz \"$title\" löschen?';
  }

  @override
  String get deleteVisionMessage => 'Diese Vision löschen?';

  @override
  String get deleteVisionTitle => 'Vision löschen';

  @override
  String get descHint => 'Details zu deiner Gewohnheit (optional)';

  @override
  String get descriptionHintOptional => 'Beschreibung hinzufügen (optional)';

  @override
  String get descriptionLabel => 'Beschreibung';

  @override
  String get detailedCharts => 'Detaillierte Diagramme und Statistiken';

  @override
  String get determiningBestReminder =>
      '⏰ Beste Erinnerungszeit wird ermittelt...';

  @override
  String get determiningBestSettings =>
      'Wir ermitteln die besten Einstellungen für dich';

  @override
  String get diagnosticsData => 'Diagnosedaten';

  @override
  String get diagnosticsDataSubtitle => 'Anonyme Nutzungsstatistiken teilen';

  @override
  String get difficulty => 'Schwierigkeitsgrad';

  @override
  String get drinkWater => 'Wasser trinken';

  @override
  String get duration => 'Dauer';

  @override
  String get durationAutoLabel => 'Dauer (automatisch)';

  @override
  String get durationIndefinite => 'Unbefristet';

  @override
  String durationMonths(Object count) {
    return '$count Monate';
  }

  @override
  String get durationSelection => 'Dauerauswahl';

  @override
  String get durationType => 'Dauertyp';

  @override
  String get earthTheme => 'Erde';

  @override
  String get earthThemeDesc => 'Erdfarben';

  @override
  String get easy => 'Einfach';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get editButton => 'Bearbeiten';

  @override
  String get editCategory => 'Kategorie bearbeiten';

  @override
  String get editDeleteTooltip => 'Bearbeiten / Löschen';

  @override
  String get editEvent => 'Ereignis bearbeiten';

  @override
  String get editHabit => 'Gewohnheit bearbeiten';

  @override
  String get editListTitle => 'Liste bearbeiten';

  @override
  String get editOnlyPersonalHabits =>
      'Sie können nur Gewohnheiten bearbeiten, die Ihrer persönlichen Liste hinzugefügt wurden.';

  @override
  String get education => 'Bildung';

  @override
  String get eggRevealMessage => 'Das mystische Ei hat gesprochen! ✨';

  @override
  String get eggSelectMessage => 'Denk an eine Frage und tippe auf ein Ei 🥚';

  @override
  String get emojiAndColor => 'Emoji & Farbe';

  @override
  String get emojiCategoryAnimals => 'Tiere';

  @override
  String get emojiCategoryCare => 'Pflege';

  @override
  String get emojiCategoryFood => 'Essen';

  @override
  String get emojiCategoryHealth => 'Gesundheit';

  @override
  String get emojiCategoryLife => 'Leben';

  @override
  String get emojiCategoryNature => 'Natur';

  @override
  String get emojiCategoryPopular => 'Beliebt';

  @override
  String get emojiCategoryProductivity => 'Produktivität';

  @override
  String get emojiCategorySport => 'Sport';

  @override
  String get emojiLabel => 'Emoji';

  @override
  String get emotionBlessed => 'Gesegnet';

  @override
  String get emotionBored => 'Gelangweilt';

  @override
  String get emotionConfident => 'Zuversichtlich';

  @override
  String get emotionConfused => 'Verwirrt';

  @override
  String get emotionDescription =>
      'Eine Emotion ist eine kurzfristige Reaktion wie Freude,\nWut oder Trauer, ausgelöst durch ein Ereignis oder Erlebnis.';

  @override
  String get emotionDistracted => 'Abgelenkt';

  @override
  String get emotionEuphoric => 'Euphorisch';

  @override
  String get emotionGuilty => 'Schuldig';

  @override
  String get emotionHopeful => 'Hoffnungsvoll';

  @override
  String get emotionInsecure => 'Unsicher';

  @override
  String get emotionLonely => 'Einsam';

  @override
  String get emotionNumb => 'Taub';

  @override
  String get emotionOverwhelmed => 'Überwältigt';

  @override
  String get emotionProud => 'Stolz';

  @override
  String get emotionRegretful => 'Reuevoll';

  @override
  String get emotionUnstoppable => 'Unaufhaltsam';

  @override
  String get emptyHabitSubtitle =>
      'Erstelle deine erste Gewohnheit, um deinen Fortschritt zu verfolgen.';

  @override
  String get emptyHabitTitle => 'Starte deine Reise';

  @override
  String get enableNotifications => 'Benachrichtigungen aktivieren';

  @override
  String get enableReminder => 'Erinnerung aktivieren';

  @override
  String get endDate => 'Enddatum';

  @override
  String get endDateLabel => 'Ende';

  @override
  String get endDayOptionalLabel => 'Endtag (optional)';

  @override
  String get endTime => 'Endzeit';

  @override
  String get enterBothOptions => 'Bitte geben Sie beide Optionen ein';

  @override
  String get enterMonthlyPlanToComputeDailyLimit =>
      'Gib einen Monatsplan ein, um ein Tageslimit zu berechnen.';

  @override
  String get enterNameAndDesc =>
      'Gib den Namen und die Beschreibung deiner Gewohnheit ein';

  @override
  String get enterPromoCode => 'Bitte geben Sie einen Aktionscode ein';

  @override
  String get enterValueTitle => 'Wert eingeben';

  @override
  String get enterYourName => 'Gib deinen Namen ein';

  @override
  String get entries => 'Einträge';

  @override
  String get entryCountLabel => 'Anzahl der Einträge';

  @override
  String get entrySaved => 'Eintrag erfolgreich gespeichert!';

  @override
  String get errorPrefix => 'Fehler: ';

  @override
  String get eventDescription => 'Beschreibung';

  @override
  String get eventDetails => 'Ereignisdetails';

  @override
  String get eventTitle => 'Ereignistitel';

  @override
  String get every => 'Alle';

  @override
  String get everyDay => 'Jeden Tag';

  @override
  String get everyLabel => 'Alle';

  @override
  String everyNDays(Object days) {
    return 'Alle wie viele Tage?';
  }

  @override
  String everyNDaysInfo(Object days) {
    return 'Wird alle $days Tage wiederholt';
  }

  @override
  String get everyNDaysQuestion => 'Alle wie viele Tage?';

  @override
  String everyXDays(Object periodicDays) {
    return 'Alle $periodicDays Tage';
  }

  @override
  String get everyday => 'Jeden Tag';

  @override
  String get exact => 'Genau';

  @override
  String get exactAlarmPermission => 'Genaue Alarmberechtigung (Android 12+)';

  @override
  String examplePrefix(Object example) {
    return 'Beispiel: $example';
  }

  @override
  String get expenseDelta => 'Ausgaben Δ';

  @override
  String get expenseDistributionPie => 'Ausgabenverteilung (Kuchen)';

  @override
  String get expenseEditTitle => 'Ausgabe bearbeiten';

  @override
  String get expenseLabel => 'Ausgabe';

  @override
  String get expenseNewTitle => 'Neue Ausgabe';

  @override
  String failedToLoad(Object error) {
    return 'Fehler beim Laden: $error';
  }

  @override
  String get featureAdvancedFinance => 'Erweiterte Finanzfunktionen';

  @override
  String get featureAdvancedFinanceDesc =>
      'Monatliches Ausgabenbudget festlegen';

  @override
  String get featureAdvancedHabits => 'Detaillierte Gewohnheitserstellung';

  @override
  String get featureAdvancedHabitsDesc =>
      'Gewohnheiten mit Zahlen-, Zeit- und Teilaufgabenzielen';

  @override
  String get featureAiBioClock => 'Biologische Uhr';

  @override
  String get featureAiBioClockDesc =>
      'Optimales Timing basierend auf Ihrem biologischen Rhythmus';

  @override
  String get featureAiWeeklyReport => 'KI-gestützter Wochenbericht';

  @override
  String get featureAiWeeklyReportDesc =>
      'Detaillierte KI-Analyse Ihres Fortschritts';

  @override
  String get featureBackup => 'Sicherungsfunktion';

  @override
  String get featureBackupDesc =>
      'Manuelle oder automatische Sicherung auf Google Drive';

  @override
  String get featurePremiumThemes => 'Premium-Themes';

  @override
  String get featurePremiumThemesDesc => '4 zusätzliche Farbthemen';

  @override
  String get featureVisionCreation => 'Visionserstellung';

  @override
  String get featureVisionCreationDesc =>
      'Sammle deine Ziele auf einer visuellen Tafel';

  @override
  String get feelingMoreSpecific =>
      'Lassen Sie uns dieses Gefühl genauer beschreiben';

  @override
  String get filterTitle => 'Filter';

  @override
  String get filterTooltip => 'Filter';

  @override
  String get finalizingSettingsProgress =>
      '✨ Letzte Anpassungen werden vorgenommen...';

  @override
  String get finance => 'Finanzen';

  @override
  String get financeAddAiStatementOption => 'Auszug/Beleg mit KI hochladen';

  @override
  String get financeAddAiStatementSubtitle =>
      'Fügt Einträge automatisch aus Bild oder PDF hinzu';

  @override
  String get financeAddManualOption => 'Manuell hinzufügen';

  @override
  String financeAnalysisTitle(Object month) {
    return 'Finanzanalyse · $month';
  }

  @override
  String get financeLast7Days => 'Finanzen · Letzte 7 Tage';

  @override
  String get financeNet => 'Netto';

  @override
  String get finish => 'Fertig';

  @override
  String get fitness => 'Fitness';

  @override
  String get fixedDuration => 'Fest';

  @override
  String get flexiblePlan => 'Flexibler Plan, jederzeit kündbar';

  @override
  String get flipCoin => 'Münze werfen';

  @override
  String get focusLabel => 'FOKUS';

  @override
  String get focusedZen => 'Fokussiertes Zen';

  @override
  String get focusedZenDesc => 'Minimalistisch, ein einzelner Fokuspunkt';

  @override
  String get font => 'Schriftart';

  @override
  String get forestTheme => 'Wald';

  @override
  String get forestThemeDesc => 'Natürliches grünes Design';

  @override
  String get forever => 'Ewig';

  @override
  String get fortuneDisclaimer => 'Wahrsagerei dient nur der Unterhaltung';

  @override
  String fortuneEggSemantic(int index) {
    return 'Ei $index';
  }

  @override
  String get fortuneEggsSubtitle => 'Wählen Sie unten ein Ei aus';

  @override
  String get fortuneNoQuestion => 'Sie haben noch keine Frage gestellt';

  @override
  String get fortunePlay => 'Spielen';

  @override
  String get fortuneProceedToEggs => 'Weiter zu den Eiern';

  @override
  String get fortuneQuestionHint =>
      'Bsp: Sollte ich diese Woche etwas Neues ausprobieren?';

  @override
  String get fortuneQuestionPrompt => 'Stellen Sie Ihre Frage';

  @override
  String get fortuneResultTitle => 'Deine Antwort';

  @override
  String get fortuneSwipeInstruction =>
      'Nach links/rechts wischen zum Wechseln, tippen zum Enthüllen';

  @override
  String get fortuneTitle => 'Glückseier';

  @override
  String get freeTrial14Days => '14-tägige kostenlose Testversion';

  @override
  String get frequency => 'Häufigkeit';

  @override
  String get frequencyLabel => 'Häufigkeit';

  @override
  String get fridayShort => 'Fr';

  @override
  String get fullName => 'Vollständiger Name';

  @override
  String get fullScreen => 'Vollbild';

  @override
  String get gallery => 'Galerie';

  @override
  String get gamesDescription =>
      'Schwierigkeiten bei der Entscheidung? Lassen Sie sich von lustigen Spielen helfen!';

  @override
  String get gamesTitle => 'Spiele';

  @override
  String get general => 'Allgemein';

  @override
  String get generalNotifications => 'Allgemeine Benachrichtigungen';

  @override
  String get generalRoomStatsHeader => 'ALLGEMEINE RAUMSTATISTIKEN';

  @override
  String get generate => 'Generieren';

  @override
  String generatedAtDate(Object date) {
    return 'Erstellt: $date';
  }

  @override
  String get generating => 'Wird erstellt...';

  @override
  String get glasses => 'Gläser';

  @override
  String get goToPlayStore => 'Zum Play Store';

  @override
  String get goldenTheme => 'Golden';

  @override
  String get goldenThemeDesc => 'Warmes goldenes Design';

  @override
  String get goodMorning => 'Guten Morgen! ☀️';

  @override
  String get googleDrive => 'Google Drive';

  @override
  String get granted => 'Gewährt';

  @override
  String get greatDayAhead => 'Heute ist ein großartiger Tag, du schaffst das!';

  @override
  String get greetingAfternoon => 'Guten Tag';

  @override
  String get greetingEvening => 'Guten Abend';

  @override
  String get greetingMorning => 'Guten Morgen';

  @override
  String get guestAccount => 'Gastkonto';

  @override
  String get guidedJourney => 'Geführte Reise';

  @override
  String get guidedJourneyDesc => 'Geführter Ablauf Schritt für Schritt';

  @override
  String get habit => 'Gewohnheit';

  @override
  String habitAddError(Object error) {
    return 'Fehler beim Hinzufügen von Gewohnheiten: $error';
  }

  @override
  String habitAddSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Gewohnheiten hinzugefügt',
      one: '1 Gewohnheit hinzugefügt',
      zero: 'Keine Gewohnheiten hinzugefügt',
    );
    return '$_temp0';
  }

  @override
  String get habitBlock => 'Gewohnheit';

  @override
  String habitCreatedMessage(Object title) {
    return 'Gewohnheit erstellt: $title';
  }

  @override
  String habitDeletedMessage(Object title) {
    return 'Gewohnheit gelöscht';
  }

  @override
  String get habitDescription => 'Beschreibung';

  @override
  String get habitDescriptionHint => 'Kurze Beschreibung hinzufügen...';

  @override
  String get habitDetails => 'Gewohnheitsdetails';

  @override
  String get habitExplorerCreativeProject => 'Zeit für kreative Projekte';

  @override
  String get habitExplorerCreativeProjectDesc =>
      'Arbeite an einem kreativen Projekt, das deine Fantasie anregt.';

  @override
  String get habitExplorerExplorePlace => 'Einen neuen Ort erkunden';

  @override
  String get habitExplorerExplorePlaceDesc =>
      'Besuche ein neues Viertel, einen Park oder einen Ort in deiner Nähe.';

  @override
  String get habitExplorerLearnNewSkill => 'Etwas Neues lernen';

  @override
  String get habitExplorerLearnNewSkillDesc =>
      'Widme jede Woche Zeit dem Erlernen einer neuen Fähigkeit oder eines neuen Themas.';

  @override
  String get habitExplorerReadDiverse => 'Vielfältige Inhalte lesen';

  @override
  String get habitExplorerReadDiverseDesc =>
      'Lies Bücher, Artikel oder Inhalte aus verschiedenen Genres und Perspektiven.';

  @override
  String get habitExplorerTryNewActivity => 'Eine neue Aktivität ausprobieren';

  @override
  String get habitExplorerTryNewActivityDesc =>
      'Verlasse deine Komfortzone und mache eine neue Erfahrung.';

  @override
  String get habitMindfulBreathing => 'Tiefenatmungsübung';

  @override
  String get habitMindfulBreathingDesc =>
      'Praktiziere Techniken zur tiefen Atmung, um dich zu zentrieren.';

  @override
  String get habitMindfulGratitude => 'Dankbarkeitspraxis';

  @override
  String get habitMindfulGratitudeDesc =>
      'Schreibe drei Dinge auf, für die du heute dankbar bist.';

  @override
  String get habitMindfulJournaling => 'Reflektierendes Tagebuchschreiben';

  @override
  String get habitMindfulJournalingDesc =>
      'Halte deine Gedanken und Reflexionen zur Selbstwahrnehmung fest.';

  @override
  String get habitMindfulMeditation => 'Meditation';

  @override
  String get habitMindfulMeditationDesc =>
      'Praktiziere Achtsamkeitsmeditation für 10-15 Minuten.';

  @override
  String get habitMindfulNatureWalk => 'Naturspaziergang';

  @override
  String get habitMindfulNatureWalkDesc =>
      'Mache einen achtsamen Spaziergang in der Natur und achte auf deine Umgebung.';

  @override
  String get habitName => 'Gewohnheitsname';

  @override
  String get habitNameHint => 'Bsp: Wasser trinken, Buch lesen...';

  @override
  String get habitNameHintNumerical => 'Bsp: Wasser trinken, Seiten lesen...';

  @override
  String get habitNameHintTimer => 'Bsp: Meditation, Sport...';

  @override
  String get habitNamePlaceholder => 'Name der Gewohnheit';

  @override
  String get habitNotFound => 'Gewohnheit nicht gefunden.';

  @override
  String get habitOfThisVision => 'Gewohnheit dieser Vision';

  @override
  String get habitPlannerGoalSetting => 'Monatliche Zielsetzung';

  @override
  String get habitPlannerGoalSettingDesc =>
      'Setzen Sie sich spezifische, messbare Ziele für den kommenden Monat.';

  @override
  String get habitPlannerMorningRoutine => 'Morgenroutine';

  @override
  String get habitPlannerMorningRoutineDesc =>
      'Beginnen Sie jeden Tag mit einer strukturierten Morgenroutine, um die Weichen für Produktivität zu stellen.';

  @override
  String get habitPlannerTaskPrioritization => 'Tägliche Aufgabenpriorisierung';

  @override
  String get habitPlannerTaskPrioritizationDesc =>
      'Identifizieren Sie jeden Morgen Ihre 3 wichtigsten Prioritäten für den Tag.';

  @override
  String get habitPlannerTimeBlocking => 'Time Blocking';

  @override
  String get habitPlannerTimeBlockingDesc =>
      'Planen Sie Ihren Tag in konzentrierten Zeitblöcken für vertiefte Arbeit ein.';

  @override
  String get habitPlannerWeeklyReview => 'Wochenrückblick';

  @override
  String get habitPlannerWeeklyReviewDesc =>
      'Überprüfen Sie jeden Sonntag Ihren Fortschritt der Woche und planen Sie die nächste Woche.';

  @override
  String get habitReminderBody => 'Zeit, deine Gewohnheit abzuschließen!';

  @override
  String get habitReminders => 'Gewohnheitserinnerungen';

  @override
  String get habitRemindersSubtitle =>
      'Tägliche Erinnerungen für Ihre Gewohnheiten';

  @override
  String get habitSocialCallFriend => 'Einen Freund anrufen';

  @override
  String get habitSocialCallFriendDesc =>
      'Kontaktieren Sie einen Freund oder ein Familienmitglied für ein bedeutungsvolles Gespräch.';

  @override
  String get habitSocialCompliment => 'Ein ehrliches Kompliment machen';

  @override
  String get habitSocialComplimentDesc =>
      'Verschönern Sie jemandem den Tag mit einem aufrichtigen Kompliment.';

  @override
  String get habitSocialFamilyTime => 'Qualitätszeit mit der Familie';

  @override
  String get habitSocialFamilyTimeDesc =>
      'Verbringen Sie bewusst Zeit mit Familienmitgliedern ohne Ablenkungen.';

  @override
  String get habitSocialGroupActivity => 'An einer Gruppenaktivität teilnehmen';

  @override
  String get habitSocialGroupActivityDesc =>
      'Nehmen Sie an einer Gruppenaktivität oder einem sozialen Ereignis teil.';

  @override
  String get habitSocialVolunteer => 'Freiwilligenarbeit';

  @override
  String get habitSocialVolunteerDesc =>
      'Geben Sie Ihrer Gemeinschaft durch Freiwilligenarbeit etwas zurück.';

  @override
  String get habitTypeLabel => 'Gewohnheitstyp';

  @override
  String get habitTypePickerSubtitle =>
      'Welche Art von Gewohnheit möchten Sie erstellen?';

  @override
  String get habitTypePickerTitle => 'Gewohnheitstyp wählen';

  @override
  String get habitUpdatedMessage => 'Gewohnheit aktualisiert.';

  @override
  String get habits => 'Gewohnheit';

  @override
  String get habitsSection => 'Gewohnheiten';

  @override
  String get hard => 'Schwer';

  @override
  String get hardMode => 'Harter Modus';

  @override
  String get headerFocusLabel => 'Fokus';

  @override
  String get headerFocusReady => 'Bereit';

  @override
  String get headerHabitsLabel => 'Gewohnheit';

  @override
  String get health => 'Gesundheit';

  @override
  String get helpAndSupport => 'Hilfe & Support';

  @override
  String get history => 'Verlauf';

  @override
  String get historyTitle => 'Verlauf';

  @override
  String get historyTooltip => 'Verlauf';

  @override
  String get hourShort => 'Std.';

  @override
  String get hours => 'Stunden';

  @override
  String get hoursSuffixShort => 'Std';

  @override
  String get howAreYouFeeling => 'Wie fühlst du dich?';

  @override
  String get howDoYouFeel => 'Wie fühlen Sie sich heute?';

  @override
  String get howOftenDoHabit =>
      'Entscheide, wie oft du deine Gewohnheit ausübst';

  @override
  String get howToCancel => 'Wie kann ich kündigen?';

  @override
  String get howToEarn => 'Wie man verdient';

  @override
  String get howToTrackHabit =>
      'Wähle aus, wie deine Gewohnheit verfolgt werden soll';

  @override
  String get ifCondition => 'Wenn';

  @override
  String get ifTrialCancelled =>
      'Was passiert, wenn die Testphase gekündigt wird?';

  @override
  String get importFromLink => 'Aus Link importieren';

  @override
  String get importantNotice => 'Wichtiger Hinweis';

  @override
  String get inactive => 'Inaktiv';

  @override
  String get incomeDelta => 'Einkommens-Δ';

  @override
  String get incomeEditTitle => 'Einkommen bearbeiten';

  @override
  String get incomeLabel => 'Einkommen';

  @override
  String get incomeNewTitle => 'Neues Einkommen';

  @override
  String get incompleteSelectedDay => 'Unvollständig (ausgewählter Tag)';

  @override
  String get input => 'Eingabe';

  @override
  String get insights => 'Erkenntnisse';

  @override
  String get insufficientTokensWatchAd =>
      'Nicht genügend Tokens! Schauen Sie sich eine Anzeige an, um Tokens zu verdienen.';

  @override
  String get invalidCodeLengthError => 'Der Code muss 6 Zeichen lang sein';

  @override
  String get invalidLink => 'Ungültiger Link.';

  @override
  String get invalidValue => 'Ungültiger Wert';

  @override
  String get inviteCodeCopiedSnackbar => 'Einladungscode kopiert!';

  @override
  String get inviteCodeTooltip => 'Einladungscode';

  @override
  String get issueDescription => 'Beschreibung der Problemstellung';

  @override
  String get issueDescriptionHint => 'Beschreiben Sie das Problem im Detail...';

  @override
  String get joinButton => 'Beitreten';

  @override
  String get joinRoomCodeMessage =>
      'Geben Sie den 6-stelligen Einladungscode von Ihrem Freund ein:';

  @override
  String get joinRoomSubtitle =>
      'Treten Sie einem bestehenden Raum mit einem Einladungscode bei';

  @override
  String joinRoomSuccessSnackbar(Object roomName) {
    return 'Raum $roomName beigetreten! 🎉';
  }

  @override
  String get joinRoomTitle => 'Raum beitreten';

  @override
  String joinedAtLabel(Object date) {
    return 'Beigetreten: $date';
  }

  @override
  String get journalEntry => 'Tagebucheintrag';

  @override
  String get journalEntryDesc =>
      'Gibt es heute etwas, über das du schreiben möchtest?';

  @override
  String get journalHint => 'Etwas, über das du heute schreiben möchtest...';

  @override
  String get jsonDataExample => 'JSON-Daten (Beispiel):';

  @override
  String get justNow => 'Gerade eben';

  @override
  String get keepItUp => 'Großartig! Weiter so! 💪';

  @override
  String get language => 'Sprache';

  @override
  String get languageSelection => 'Sprachauswahl';

  @override
  String get last7DaysProgressLabel => 'Fortschritt der letzten 7 Tage';

  @override
  String lastBackup(String date) {
    return 'Letzte Sicherung: $date';
  }

  @override
  String get later => 'Später';

  @override
  String get lavenderDreams => 'Lavendel-Träume';

  @override
  String get lavenderDreamsDesc => 'Elegante Lavendel- & Lilatöne';

  @override
  String get leaderboardDetailsTitle => 'Ranking-Details';

  @override
  String get leaveButton => 'Verlassen';

  @override
  String get leaveRoomTitle => 'Raum verlassen';

  @override
  String get leaveRoomWarning =>
      'Sind Sie sicher, dass Sie diesen Raum verlassen möchten?';

  @override
  String get letsPlayGame => 'Lass uns spielen! 🎮';

  @override
  String get letsStart => 'Los geht\'s';

  @override
  String levelLabel(Object level) {
    return 'Level $level';
  }

  @override
  String levelShort(Object level) {
    return 'L$level';
  }

  @override
  String get lightTheme => 'Helles Design';

  @override
  String get likertAgree => 'Zustimmen';

  @override
  String get likertDisagree => 'Ablehnen';

  @override
  String get likertNeutral => 'Neutral';

  @override
  String get likertStronglyAgree => 'Stimme voll zu';

  @override
  String get likertStronglyDisagree => 'Stimme überhaupt nicht zu';

  @override
  String get linkHabits => 'Gewohnheiten verknüpfen';

  @override
  String listCreated(Object title) {
    return 'Liste erstellt: $title';
  }

  @override
  String listCreatedMessage(Object title) {
    return 'Liste erstellt: $title';
  }

  @override
  String get listLabel => 'Liste';

  @override
  String get listNameHint => 'Bsp.: Gesundheit';

  @override
  String get listNameLabel => 'Listenname';

  @override
  String get loadingHabits => 'Gewohnheiten werden geladen...';

  @override
  String get logout => 'Abmelden';

  @override
  String get longestStreak => 'Längste Serie';

  @override
  String get longestStreakLabel => 'Längste Serie';

  @override
  String get manageLists => 'Listen verwalten';

  @override
  String get manageListsSubtitle =>
      'Organisieren Sie Ihre Gewohnheiten und Aufgaben';

  @override
  String get manageOnGooglePlay => 'Auf Google Play verwalten';

  @override
  String get manageSubscription => 'Abonnement verwalten';

  @override
  String get manageSubscriptionDesc =>
      'Plan ändern, kündigen oder Rechnungsinfos ansehen';

  @override
  String get manageSubscriptionSubtitle =>
      'Mira Plus Abonnement über Google Play verwalten';

  @override
  String get manageVisionTasks => 'Aufgaben verwalten';

  @override
  String get manualFallback => 'Manuell erstellen';

  @override
  String get maxOptionsReached => 'Maximal 12 Optionen erlaubt';

  @override
  String get meditation => 'Meditation';

  @override
  String get medium => 'Mittel';

  @override
  String memberCountText(Object count) {
    return '$count Mitglieder';
  }

  @override
  String get memberHabitsLabel => 'Gewohnheiten des Mitglieds';

  @override
  String get memberProfileTitle => 'Mitgliederprofil';

  @override
  String get memberTableHeader => 'MITGLIED';

  @override
  String membersCompletedStatus(Object completed, Object total) {
    return '$completed/$total Mitglieder abgeschlossen';
  }

  @override
  String membersCountText(Object count) {
    return '$count Personen';
  }

  @override
  String get minLabel => 'min';

  @override
  String get mindfulness => 'Achtsamkeit';

  @override
  String get mintFresh => 'Frische Minze';

  @override
  String get mintFreshDesc => 'Frische Minze & Türkistöne';

  @override
  String get minutes => 'Minuten';

  @override
  String get minutesSuffixShort => 'min';

  @override
  String get miraPlusActive => 'Mira Plus aktiv';

  @override
  String get miraPlusInactive => 'Mira Plus inaktiv';

  @override
  String get miraPremium => 'Mira Premium';

  @override
  String get mondayShort => 'Mo';

  @override
  String get monthCount => 'Anzahl der Monate';

  @override
  String get monthCountHint => 'Bsp.: 12';

  @override
  String get monthSuffixShort => 'Mo';

  @override
  String get monthly => 'Monatlich';

  @override
  String monthlyDays(Object days) {
    return 'Tag $days des Monats';
  }

  @override
  String get monthlyDesc => 'An bestimmten Tagen des Monats';

  @override
  String get monthlyProgress => 'Monatlicher Fortschritt';

  @override
  String get monthlyTrend => 'Monatlicher Trend';

  @override
  String get monthsShort => 'Jan,Feb,Mar,Apr,May,Jun,Jul,Aug,Sep,Oct,Nov,Dec';

  @override
  String get mood => 'Stimmung';

  @override
  String get moodAnalytics => 'Stimmungsanalysen';

  @override
  String get moodBad => 'Schlecht';

  @override
  String get moodBadDesc => 'Habe eine schwere Zeit';

  @override
  String get moodDeclining => 'Deine Stimmung scheint sich zu verschlechtern';

  @override
  String get moodDistribution => 'Stimmungsverteilung';

  @override
  String get moodExcellent => 'Ausgezeichnet';

  @override
  String get moodExcellentDesc => 'Ich fühle mich ausgezeichnet';

  @override
  String get moodFlow => 'Stimmung';

  @override
  String get moodFlowSubtitle => 'Verfolgen Sie Ihr emotionales Wohlbefinden';

  @override
  String get moodFlowTitle => 'Wie fühlen Sie sich?';

  @override
  String get moodGood => 'Gut';

  @override
  String get moodGoodDesc => 'Ich fühle mich gut';

  @override
  String get moodGreat => 'Großartig';

  @override
  String get moodImproving => 'Deine Stimmung verbessert sich!';

  @override
  String get moodLevelDescription =>
      'Die Stimmung ist dein langfristiger allgemeiner Gefühlszustand.';

  @override
  String get moodNeutral => 'Neutral';

  @override
  String get moodNeutralDesc => 'Ich fühle mich neutral';

  @override
  String get moodNext => 'Weiter';

  @override
  String get moodOk => 'Okay';

  @override
  String get moodSave => 'Speichern';

  @override
  String get moodScreenTitle => 'Stimmungstagebuch';

  @override
  String get moodSelection => 'Stimmungsauswahl';

  @override
  String get moodStable => 'Deine Stimmung ist relativ stabil';

  @override
  String get moodTerrible => 'Schrecklich';

  @override
  String get moodTerribleDesc => 'Ich fühle mich schrecklich';

  @override
  String get moodTracker => 'Stimmungs-Tracker';

  @override
  String get moodTrend => 'Stimmungstrend (Letzte 30 Tage)';

  @override
  String get moreChartsButton => 'Mehr Diagramme';

  @override
  String get mostActiveMemberLabel => 'Aktivstes Mitglied';

  @override
  String get mostCommonEmotion => 'Häufigste Emotion';

  @override
  String get mostCommonMood => 'Häufigste Stimmung';

  @override
  String get mostCommonReason => 'Häufigste Ursache';

  @override
  String get motivation => 'Motivation';

  @override
  String motivationBody(Object percent, Object period) {
    return 'Gute Arbeit! $period hast du eine Erfolgsquote von $percent% erreicht.';
  }

  @override
  String motivationDayStart(Object title) {
    return 'Großartiger Tag für $title! 🌟';
  }

  @override
  String get motivationJourneyStart =>
      'Jede Reise beginnt mit dem ersten Schritt!';

  @override
  String get motivationSmallSteps =>
      'Beginne mit kleinen Schritten, um große Ziele zu erreichen 💪';

  @override
  String motivationWaiting(Object title) {
    return '$title wartet auf dich 🚀';
  }

  @override
  String get mtdAverageShort => 'MTD Durschn.';

  @override
  String get multiple => 'Mehrere';

  @override
  String get multipleSubItems => 'Mehrere Unterelemente';

  @override
  String get multipleSubItemsDesc => 'Mehrere Unterelemente';

  @override
  String get mustBePremiumToUse =>
      'Sie müssen Mira Plus Abonnent sein, um diese Funktion zu nutzen.';

  @override
  String get myBigGoal => 'Mein großes Ziel';

  @override
  String get myBoard => 'Meine Tafel';

  @override
  String get mysticTheme => 'Mystisch';

  @override
  String get mysticThemeDesc => 'Mystisches lila Design';

  @override
  String nDays(Object days) {
    return '$days Tage';
  }

  @override
  String nDaysLabel(Object count) {
    return '$count Tage';
  }

  @override
  String get nameHint => 'Bsp.: Tägliches Training';

  @override
  String get nameLabel => 'Name';

  @override
  String get nameRequired => 'Name ist erforderlich';

  @override
  String get nameYourVision => 'Benennen Sie Ihre Vision';

  @override
  String get nameYourVisionDesc =>
      'Geben Sie Ihrer Vision einen bedeutungsvollen Namen';

  @override
  String get nameYourVisionSubtitle => 'Geben Sie Ihrer Vision einen Namen';

  @override
  String get needAtLeastTwoOptions => 'Mindestens 2 Optionen erforderlich';

  @override
  String get newCategory => 'Neue Kategorie';

  @override
  String get newHabit => 'Neue Gewohnheit';

  @override
  String get newHabits => 'Neue Gewohnheiten';

  @override
  String get newList => 'Neue Liste';

  @override
  String get next => 'Weiter';

  @override
  String get nextLabel => 'Weiter';

  @override
  String get nextWeek => 'Nächste Woche';

  @override
  String get nextYear => 'Nächstes Jahr';

  @override
  String get noActiveHabitsForMember =>
      'Mitglied hat noch keine aktiven Gewohnheiten.';

  @override
  String get noBackups => 'Keine Sicherungen';

  @override
  String get noBackupsFound => 'Keine Sicherungen gefunden.';

  @override
  String get noBadgesEarned => 'Noch keine Abzeichen verdient.';

  @override
  String get noDataLast7Days => 'Keine Daten für die letzten 7 Tage';

  @override
  String get noDataThisMonth => 'Keine Daten für diesen Monat';

  @override
  String get noEndDate => 'Kein Enddatum';

  @override
  String get noEndDayDefaultsDaily =>
      'Wenn kein Endtag festgelegt ist, wird diese Gewohnheit standardmäßig jeden Tag angezeigt.';

  @override
  String get noEntriesYet => 'Noch keine Einträge';

  @override
  String get noEvents => 'Noch keine Ereignisse';

  @override
  String get noExpenseInThisCategory => 'Keine Ausgaben in dieser Kategorie';

  @override
  String get noExpenses => 'Keine Ausgaben';

  @override
  String get noExpensesThisMonth => 'Keine Ausgaben in diesem Monat';

  @override
  String get noHabitsAdded => 'Noch keine Gewohnheiten hinzugefügt';

  @override
  String get noHabitsAddedYet =>
      'Bisher wurden noch keine Gewohnheiten hinzugefügt.';

  @override
  String get noHabitsInRoom => 'Noch keine Gewohnheiten hinzugefügt';

  @override
  String get noHistory => 'Kein Verlauf';

  @override
  String get noIncomeThisMonth => 'Kein Einkommen in diesem Monat';

  @override
  String get noItemsMatchFilters =>
      'Keine Elemente entsprechen den ausgewählten Filtern';

  @override
  String get noLeaderboardData => 'Keine Ranking-Daten';

  @override
  String get noLinkedHabitsInVision =>
      'Keine Gewohnheiten mit dieser Vision verknüpft.';

  @override
  String get noMeasurableDataForMember =>
      'Für dieses Mitglied sind noch keine messbaren Daten verfügbar.';

  @override
  String get noMemberDataYet => 'Noch keine Mitgliederdaten.';

  @override
  String get noMoodData => 'Noch keine Stimmungsdaten vorhanden';

  @override
  String get noNotesYet => 'Noch keine Notizen';

  @override
  String get noPlansAvailable => 'Derzeit sind keine Pläne verfügbar.';

  @override
  String get noProgressYet => 'Noch kein Fortschritt';

  @override
  String get noReadyVisionsFound => 'Keine fertigen Visionen gefunden.';

  @override
  String get noRecordsThisMonth => 'Keine Einträge für diesen Monat';

  @override
  String get noReportsYet => 'Noch keine Berichte';

  @override
  String get noRoomsJoinedMessage =>
      'Erstellen Sie einen Raum oder treten Sie einem mit einem Einladungscode bei.\nErreichen Sie Ihre Ziele gemeinsam mit Freunden!';

  @override
  String get noRoomsJoinedTitle => 'Sie sind noch keinem Raum beigetreten';

  @override
  String get noStatsAvailable => 'Keine Statistiken verfügbar';

  @override
  String get noTasksYet => 'Noch keine Aufgaben hinzugefügt';

  @override
  String get noTrendData => 'Nicht genügend Daten für Trends';

  @override
  String get notAddedYet => 'Noch nicht hinzugefügt.';

  @override
  String get notGranted => 'Nicht gewährt';

  @override
  String get notSelected => 'Nicht ausgewählt';

  @override
  String get notUnlocked => 'Nicht freigeschaltet';

  @override
  String get noteOptional => 'Notiz (optional)';

  @override
  String get noteSharedSnackbar => 'Notiz geteilt! ✨';

  @override
  String get notesSection => '📝 Notizen';

  @override
  String get notificationBehavior => 'Benachrichtigungsverhalten';

  @override
  String get notificationPermission => 'Benachrichtigungsberechtigung';

  @override
  String get notificationSettings => 'Benachrichtigungseinstellungen';

  @override
  String get notificationSettingsSubtitle =>
      'Konfigurieren Sie Ihre Benachrichtigungseinstellungen';

  @override
  String get notificationTroubleshooting =>
      'Damit Benachrichtigungen korrekt funktionieren:\n\n• Batterieoptimierung AUSSCHALTEN (Einstellungen → Apps → Mira → Akku → Nicht eingeschränkt)\n• Hintergrundaktivität ZULASSEN\n• Sicherstellen, dass Benachrichtigungsberechtigungen EINGESCHALTET sind\n• \'Nicht stören\'-Modus überprüfen';

  @override
  String get notificationTypes => 'Benachrichtigungstypen';

  @override
  String get notifications => 'Benachrichtigungen';

  @override
  String get notificationsMasterSubtitle =>
      'Alle App-Benachrichtigungen steuern';

  @override
  String get nudgeButtonLabel => 'Anstupsen';

  @override
  String get nudgeDefaultMessage =>
      '👊 Komm schon, heute noch ein bisschen mehr! Erledige deine Gewohnheiten.';

  @override
  String nudgeNotification(Object name) {
    return '👊 $name stupst dich an!';
  }

  @override
  String nudgeSuccessSnackbar(Object displayName) {
    return '$displayName angestupst! 👊';
  }

  @override
  String nudgeTitle(Object displayName) {
    return '$displayName anstupsen 👊';
  }

  @override
  String get numberLabel => 'Nummer';

  @override
  String get numericExample => 'Trinke 8 Gläser Wasser pro Tag';

  @override
  String get numericSettings => 'Numerische Zieleinstellungen';

  @override
  String get numericTypeDesc => 'Zahlenverfolgung';

  @override
  String get numericalDescription => 'Numerische Zielverfolgung';

  @override
  String get numericalGoalShort => 'Numerisches Ziel';

  @override
  String get numericalType => 'Numerischer Wert';

  @override
  String get oceanTheme => 'Ozean';

  @override
  String get oceanThemeDesc => 'Ruhiges blaues Design';

  @override
  String get off => 'Aus';

  @override
  String get offLabel => 'Aus';

  @override
  String get ok => 'OK';

  @override
  String get onDailyLimit => 'Du hast dein Tageslimit erreicht.';

  @override
  String get onPeriodic => 'In bestimmten Intervallen';

  @override
  String get onSpecificMonthDays => 'An bestimmten Monatstagen';

  @override
  String get onSpecificWeekdays => 'An bestimmten Wochentagen';

  @override
  String get onSpecificYearDays => 'An bestimmten Jahrestagen';

  @override
  String get onboardingQ1 =>
      'Ich probiere gerne neue Erfahrungen aus und erkunde Unbekanntes.';

  @override
  String get onboardingQ10 =>
      'Ich plane wichtige Ereignisse und Aufgaben im Voraus.';

  @override
  String get onboardingQ11 =>
      'Ich probiere gerne unterschiedliche Ansätze aus, statt bei einer Methode zu bleiben.';

  @override
  String get onboardingQ12 =>
      'Ich bleibe unter Druck ruhig und erhole mich schnell von Rückschlägen.';

  @override
  String get onboardingQ2 =>
      'Ich halte meinen Bereich ordentlich und bevorzuge eine strukturierte tägliche Routine.';

  @override
  String get onboardingQ3 =>
      'Ich fühle mich voller Energie, wenn ich von anderen Menschen umgeben bin, und genieße gesellschaftliche Zusammenkünfte.';

  @override
  String get onboardingQ4 =>
      'Ich arbeite lieber mit anderen zusammen und finde Kooperation effektiver als Konkurrenz.';

  @override
  String get onboardingQ5 =>
      'Ich gehe gelassen mit stressigen Situationen um und fühle mich selten ängstlich.';

  @override
  String get onboardingQ6 =>
      'Ich mag kreative Aktivitäten wie Kunst, Musik oder Schreiben.';

  @override
  String get onboardingQ7 =>
      'Ich setze mir klare Ziele und arbeite gewissenhaft daran, sie zu erreichen.';

  @override
  String get onboardingQ8 =>
      'Ich bevorzuge Gruppenaktivitäten gegenüber dem Alleinsein.';

  @override
  String get onboardingQ9 =>
      'Ich berücksichtige oft die Gefühle anderer Menschen, bevor ich Entscheidungen treffe.';

  @override
  String get onboardingQuizIntro =>
      'Beantworten Sie ein paar Fragen, damit wir Ihre Persönlichkeit besser verstehen können. Dies basiert auf wissenschaftlich validierter psychologischer Forschung.';

  @override
  String get onboardingWelcomeDesc =>
      'Dein persönlicher Habit-Tracker, der mit dir mitwächst. Lass uns deine einzigartige Persönlichkeit entdecken und dir maßgeschneiderte Gewohnheiten vorschlagen.';

  @override
  String get onboardingWelcomeTitle => 'Willkommen bei Mira';

  @override
  String get once => 'Einmal';

  @override
  String get open => 'Öffnen';

  @override
  String get openBatteryOptimization => 'Akku-Optimierung öffnen';

  @override
  String get openNotificationSettings =>
      'Benachrichtigungseinstellungen öffnen';

  @override
  String get openSystemSettings => 'Systemeinstellungen öffnen';

  @override
  String get option1 => 'Option 1';

  @override
  String get option2 => 'Option 2';

  @override
  String get optional => 'optional';

  @override
  String get optionalLabel => 'optional';

  @override
  String get other => 'Sonstiges';

  @override
  String get outline => 'Umriss';

  @override
  String get outlineColor => 'Umrissfarbe';

  @override
  String get overall => 'Insgesamt';

  @override
  String get overallProgress => 'Gesamtfortschritt';

  @override
  String get overview => 'Übersicht';

  @override
  String get pages => 'Seiten';

  @override
  String get pastelColors => 'Pastellfarben';

  @override
  String get pause => 'Pause';

  @override
  String get perMonth => '/Monat';

  @override
  String get perYear => '/Jahr';

  @override
  String get periodic => 'Periodisch';

  @override
  String get periodicDesc => 'In bestimmten Tagesintervallen';

  @override
  String get periodicSelection => 'Periodische Auswahl';

  @override
  String get personalizedInsights => 'Personalisierte Erkenntnisse';

  @override
  String get photo => 'Foto';

  @override
  String get pickFromCalendar => 'Vom Kalender wählen';

  @override
  String get pickTime => 'Zeit wählen';

  @override
  String get pickTodaysMood => 'Wähle die heutige Stimmung';

  @override
  String get plannedMonthlySpend => 'Geplante monatliche Ausgaben';

  @override
  String plansLoadError(Object error) {
    return 'Fehler beim Laden der Pläne: $error';
  }

  @override
  String get plateColor => 'Plattenfarbe';

  @override
  String get playAgain => 'Nochmal spielen';

  @override
  String get pleaseEnterEmail => 'Bitte E-Mail eingeben';

  @override
  String get pleaseFillAllFields => 'Bitte alle Felder ausfüllen';

  @override
  String get pointsTableHeader => 'PUNKTE';

  @override
  String get pomodoroAndCustomTimers => 'Pomodoro und eigene Timer';

  @override
  String get premiumBenefits => 'Vorteile von Mira Plus:';

  @override
  String get premiumFeature => 'Mira Plus Funktion';

  @override
  String get premiumFeatureLabel => 'Premium-Funktion';

  @override
  String get premiumFeatures => 'Mira Plus Funktionen';

  @override
  String get premiumPlans => 'Mira Plus Abonnements';

  @override
  String get previous => 'Vorheriges';

  @override
  String get previousYear => 'Vorheriges Jahr';

  @override
  String get prioritizeTaskSubtitle => 'Diese Aufgabe prioritär behandeln';

  @override
  String get privacyPolicy => 'Datenschutzerklärung';

  @override
  String get privacyPolicyTitle => 'Datenschutzerklärung';

  @override
  String get privacySecurity => 'Datenschutz & Sicherheit';

  @override
  String get privacySecuritySubtitle =>
      'Einstellungen und Datenlöschungsoptionen verwalten';

  @override
  String get processingWait => 'Verarbeitung läuft, bitte warten...';

  @override
  String get productivity => 'Produktivität';

  @override
  String get profile => 'Profil';

  @override
  String get profileInfo => 'Profilinformationen';

  @override
  String get profileUpdated => 'Profil aktualisiert';

  @override
  String get progressJourneyMessage =>
      'Wenn du deine Gewohnheiten abschließt, formt sich dieses Diagramm durch deinen Erfolg ✨';

  @override
  String get progressJourneyStarts => 'Die Fortschrittsreise beginnt';

  @override
  String get promoCodeActiveMessage =>
      'Dein Premium-Zugang wurde über einen Aktionscode aktiviert ✨';

  @override
  String get promoCodeAlreadyUsed =>
      'Für dieses Konto wurde bereits ein Aktionscode verwendet.';

  @override
  String get promoCodeHint => 'Aktionscode eingeben';

  @override
  String get promoCodeInvalid =>
      'Ungültiger Aktionscode. Bitte überprüfen und erneut versuchen.';

  @override
  String get promoCodeLabel => 'Aktionscode';

  @override
  String get promoCodeSuccess =>
      '🎉 Aktionscode erfolgreich angewendet! Premium-Zugang aktiviert.';

  @override
  String get quickSuggestions => 'Schnelle Vorschläge';

  @override
  String get rankingAndHabitsSection => '🏆 Ranking & Gewohnheiten';

  @override
  String get readBook => 'Buch lesen';

  @override
  String get readyVisionsLoadFailed =>
      'Fertige Visionen konnten nicht geladen werden.';

  @override
  String get reasonAcademic => 'Akademisch';

  @override
  String get reasonFinance => 'Finanzen';

  @override
  String get reasonHealth => 'Gesundheit';

  @override
  String get reasonOther => 'Sonstiges';

  @override
  String get reasonPersonalGrowth => 'Persönliches Wachstum';

  @override
  String get reasonRelationship => 'Beziehungen';

  @override
  String get reasonSelection => 'Was ist der Grund für diesen Zustand?';

  @override
  String get reasonSocial => 'Sozial';

  @override
  String get reasonTitle => 'Grund';

  @override
  String get reasonWeather => 'Wetter';

  @override
  String get reasonWork => 'Arbeit';

  @override
  String get recommendedHabits => 'Für dich empfohlene Gewohnheiten';

  @override
  String get recurringMonthlyDesc =>
      'Jeden Monat automatisch am gewählten Datum hinzufügen';

  @override
  String get recurringMonthlyTitle => 'Wiederkehrend (monatlich)';

  @override
  String get refreshList => 'Liste aktualisieren';

  @override
  String get refundPolicy =>
      'Rückerstattungsanträge unterliegen den Richtlinien von Google Play. Sie können diese über den Play Store beantragen.';

  @override
  String get reload => 'Neu laden';

  @override
  String get remainingToday => 'Heute verbleibend';

  @override
  String get reminder => 'Erinnerung';

  @override
  String get reminderDisabled => 'Erinnerung Aus';

  @override
  String get reminderEnabled => 'Erinnerung Ein';

  @override
  String get reminderFrequency => 'Erinnerungshäufigkeit';

  @override
  String get reminderLabel => 'Erinnerung';

  @override
  String get reminderSettings => 'Erinnerungseinstellungen';

  @override
  String get reminderTime => 'Erinnerungszeit';

  @override
  String get removeFromList => 'Von Liste entfernen';

  @override
  String get repeatEveryDay => 'Wiederholt sich jeden Tag';

  @override
  String repeatEveryNDays(Object days) {
    return 'Alle N Tage wiederholen';
  }

  @override
  String get reportAlreadyExists =>
      'Für diese Woche existiert bereits ein Bericht.';

  @override
  String get reportBug => 'Fehler melden';

  @override
  String get reportBugDescription =>
      'Beschreiben Sie das aufgetretene Problem detailliert.';

  @override
  String get reportBugSubtitle => 'Melden Sie aufgetretene Probleme';

  @override
  String get reportCreatedSuccess => 'Bericht erstellt! ✨';

  @override
  String get reset => 'Zurücksetzen';

  @override
  String get resetAction => 'Zurücksetzen';

  @override
  String get resetOnboarding => 'Onboarding zurücksetzen';

  @override
  String get resetOnboardingDescription =>
      'Dies löscht Ihre aktuellen Persönlichkeitsergebnisse ve ermöglicht es Ihnen, den Test erneut zu machen.';

  @override
  String get resetOnboardingTitle => 'Onboarding zurücksetzen?';

  @override
  String get restore => 'Wiederherstellen';

  @override
  String get restoreError => 'Wiederherstellungsfehler';

  @override
  String get restoreFailed => 'Wiederherstellung fehlgeschlagen';

  @override
  String get restoreLatest => 'Neueste wiederherstellen';

  @override
  String get restorePurchases => 'Käufe wiederherstellen';

  @override
  String restoreSuccess(Object content) {
    return 'Heruntergeladen: $content';
  }

  @override
  String get restoreSuccessMessage =>
      'Ihre Daten wurden erfolgreich wiederhergestellt. Wir empfehlen, die App neu zu starten, damit die Änderungen voll wirksam werden.';

  @override
  String get retakePersonalityTest => 'Persönlichkeitstest wiederholen';

  @override
  String get retakePersonalityTestDesc => 'Entdecke deinen Charaktertyp neu';

  @override
  String get retakeRhythmTest => 'Rhythmustest wiederholen';

  @override
  String get retakeRhythmTestDesc =>
      'Konfigurieren Sie Ihre biologische Uhr neu';

  @override
  String get retry => 'Wiederholen';

  @override
  String get rhythmA1_1 => '05:00 – 06:30';

  @override
  String get rhythmA1_2 => '06:30 – 07:45';

  @override
  String get rhythmA1_3 => '07:45 – 09:45';

  @override
  String get rhythmA1_4 => '09:45 – 11:00';

  @override
  String get rhythmA1_5 => '11:00 – 12:00';

  @override
  String get rhythmA2_1 => 'Sehr müde';

  @override
  String get rhythmA2_2 => 'Ziemlich müde';

  @override
  String get rhythmA2_3 => 'Ein wenig müde';

  @override
  String get rhythmA2_4 => 'Überhaupt nicht müde';

  @override
  String get rhythmA3_1 => '20:00 – 21:00';

  @override
  String get rhythmA3_2 => '21:00 – 22:15';

  @override
  String get rhythmA3_3 => '22:15 – 00:30';

  @override
  String get rhythmA3_4 => '00:30 – 01:45';

  @override
  String get rhythmA3_5 => '01:45 – 03:00';

  @override
  String get rhythmA4_1 => '05:00 – 09:00';

  @override
  String get rhythmA4_2 => '09:00 – 14:00';

  @override
  String get rhythmA4_3 => '14:00 – 17:00';

  @override
  String get rhythmA4_4 => '17:00 – 21:00';

  @override
  String get rhythmA4_5 => '21:00 – 05:00';

  @override
  String get rhythmA5_1 => 'Eindeutig Morgentyp';

  @override
  String get rhythmA5_2 => 'Eher Morgentyp';

  @override
  String get rhythmA5_3 => 'Eher Abendtyp';

  @override
  String get rhythmA5_4 => 'Eindeutig Abendtyp';

  @override
  String get rhythmAnalyzing => 'Live Rhythm analysiert...';

  @override
  String get rhythmBenefit1 => 'Richtige Aufgabe zur richtigen Zeit';

  @override
  String get rhythmBenefit2 => 'Keine Entscheidungsmüdigkeit';

  @override
  String get rhythmBenefit3 => 'Personalisierung jede Woche';

  @override
  String get rhythmChronoEvening => 'Abendtyp (Nachteule)';

  @override
  String get rhythmChronoIntermediate => 'Intermediärer Typ (Ausgeglichen)';

  @override
  String get rhythmChronoMorning => 'Morgentyp (Frühaufsteher)';

  @override
  String get rhythmDisclaimer =>
      'Dies sind keine endgültigen Ergebnisse. Live Rhythm passt sich an, während es Sie besser kennenlernt.';

  @override
  String get rhythmEnergyHint => 'Training, körperliche Aktivität';

  @override
  String get rhythmFocusHint => 'Geistige Arbeit, Analyse, Lernen';

  @override
  String get rhythmHabitSuggestionTitle => 'Empfohlene Zeitblöcke:';

  @override
  String get rhythmLightHint => 'E-Mails, soziale Medien, kleine Aufgaben';

  @override
  String get rhythmQ1 =>
      'Wenn es ganz nach Ihnen ginge und Sie am nächsten Tag nichts vorhätten: Wann würden Sie aufstehen?';

  @override
  String get rhythmQ2 =>
      'Wie müde fühlen Sie sich normalerweise in der ersten halben Stunde nach dem Aufwachen?';

  @override
  String get rhythmQ3 =>
      'Ihr Abend ist frei und am nächsten Tag steht nichts an. Wann würden Sie schlafen gehen?';

  @override
  String get rhythmQ4 =>
      'Zu welcher Tageszeit fühlen Sie sich am besten (am energiegeladensten)?';

  @override
  String get rhythmQ5 =>
      'Betrachten Sie sich als \"Morgentyp\" oder \"Abendtyp\"?';

  @override
  String get rhythmReflectionHint => 'Tagebuch, Lesen, Entspannen';

  @override
  String get rhythmResultGotIt => 'Verstanden, fangen wir an';

  @override
  String get rhythmResultSubtitle =>
      'Wir haben Ihren Tag basierend auf Ihrem natürlichen Rhythmus geplant.';

  @override
  String get rhythmResultTitle => 'Profil Ihrer biologischen Uhr';

  @override
  String get rhythmTeaserCta => 'Pakete ansehen';

  @override
  String get rhythmTeaserSkip => 'Überspringen';

  @override
  String get rhythmTeaserSubtitle =>
      'Live Rhythm lernt Ihre produktivsten Momente kennen und platziert Gewohnheiten zur richtigen Zeit.';

  @override
  String get rhythmTeaserTitle =>
      'Maximieren Sie Ihre Gewohnheiten basierend auf Ihrer biologischen Uhr';

  @override
  String get rhythmWindowEnergy => 'Energie-Zeit';

  @override
  String get rhythmWindowEnergyDesc => 'Bewegung, Action, Sport';

  @override
  String get rhythmWindowFocus => 'Fokus-Zeit';

  @override
  String get rhythmWindowFocusDesc => 'Mentale Klarheit, Lernen, Analyse';

  @override
  String get rhythmWindowLight => 'Leichte Zeit';

  @override
  String get rhythmWindowLightDesc => 'Geringer Aufwand, kleine Aufgaben';

  @override
  String get rhythmWindowNoProfileHint =>
      'Schließen Sie den Rhythmustest ab, um personalisierte Vorschläge zu erhalten';

  @override
  String get rhythmWindowReflection => 'Reflexionszeit';

  @override
  String get rhythmWindowReflectionDesc =>
      'Tagebuchschreiben, Kontemplation, Abschluss';

  @override
  String get rhythmWindowStepSubtitle =>
      'Wann möchten Sie diese Gewohnheit ausüben?';

  @override
  String get rhythmWindowStepTitle => 'Bestes Zeitfenster';

  @override
  String get roomFabLabel => 'Raum';

  @override
  String get roomMembersLabel => 'RAUMMITGLIEDER';

  @override
  String get roomNameHint => 'z. B. Team Morgenroutine';

  @override
  String get roomNameLabel => 'Raumname';

  @override
  String get roomNotFoundError => 'Kein Raum mit diesem Code gefunden';

  @override
  String get roomSummaryHeader => 'RAUMZUSAMMENFASSUNG';

  @override
  String get roundCorners => 'Abgerundete Ecken';

  @override
  String ruleEnteredDurationAtLeast(Object target) {
    return 'Regel: Eingegebene Dauer ≥ $target';
  }

  @override
  String ruleEnteredDurationAtMost(Object target) {
    return 'Regel: Eingegebene Dauer ≤ $target';
  }

  @override
  String ruleEnteredDurationExactly(Object target) {
    return 'Regel: Eingegebene Dauer = $target';
  }

  @override
  String ruleEnteredValueAtLeast(Object target) {
    return 'Regel: Eingegebener Wert ≥ $target';
  }

  @override
  String ruleEnteredValueAtMost(Object target) {
    return 'Regel: Eingegebener Wert ≤ $target';
  }

  @override
  String ruleEnteredValueExactly(Object target) {
    return 'Regel: Eingegebener Wert = $target';
  }

  @override
  String get runningLabel => 'LÄUFT';

  @override
  String get saturdayShort => 'Sa';

  @override
  String get save => 'Speichern';

  @override
  String get saveButton => 'Speichern';

  @override
  String get saveChanges => 'Änderungen speichern';

  @override
  String get saveEntry => 'Eintrag speichern';

  @override
  String get saveError => 'Ein Fehler ist beim Speichern aufgetreten';

  @override
  String get saved => 'Gespeichert';

  @override
  String get saving => 'Wird gespeichert...';

  @override
  String get savingsBudgetPlan => 'Spar- / Budgetplan';

  @override
  String get scheduleHabit => 'Zeitplan Ihrer Gewohnheit festlegen';

  @override
  String get scheduleLabel => 'Zeitplan';

  @override
  String get schedulingOptions => 'Zeitplanoptionen';

  @override
  String get seconds => 'Sekunden';

  @override
  String get seeFullSubscriptionInfo => 'Vollständige Abonnement-Infos ansehen';

  @override
  String get select => 'Wählen';

  @override
  String get selectAll => 'Alle auswählen';

  @override
  String get selectAtLeastOneDay => 'Bitte wählen Sie mindestens einen Tag aus';

  @override
  String get selectCategory => 'Kategorie wählen';

  @override
  String get selectDate => 'Datum wählen';

  @override
  String get selectDay => 'Tag wählen';

  @override
  String get selectDuration => 'Dauer wählen';

  @override
  String get selectEmoji => 'Emoji wählen';

  @override
  String get selectEndDate => 'Enddatum wählen';

  @override
  String get selectFrequency => 'Häufigkeit wählen';

  @override
  String get selectHabitLabel => 'Gewohnheit wählen';

  @override
  String get selectHabitType => 'Gewohnheitstyp wählen';

  @override
  String get selectHabitsToAdd =>
      'Wählen Sie Gewohnheiten aus, die Sie Ihrem Alltag hinzufügen möchten:';

  @override
  String get selectMonthTooltip => 'Monat wählen';

  @override
  String get selectReason => 'Grund wählen';

  @override
  String get selectReasonDesc =>
      'Welcher Faktor hat Ihren Tag am meisten beeinflusst?';

  @override
  String get selectReportType => 'Berichtstyp wählen:';

  @override
  String get selectSubEmotion => 'Spezifisches Gefühl wählen';

  @override
  String get selectSubEmotionDesc =>
      'Welches Untergefühl beschreibt Sie am besten?';

  @override
  String get selectTime => 'Zeit wählen';

  @override
  String get selectYourCurrentMood => 'Wähle deine aktuelle Stimmung';

  @override
  String get selectYourMood => 'Wähle deine Stimmung';

  @override
  String selectedDaysOfMonth(Object sorted) {
    return 'Tag $sorted des Monats';
  }

  @override
  String get send => 'Senden';

  @override
  String get sendBackward => 'Nach hinten bringen';

  @override
  String get setAsTodayFocus => 'Als heutigen Fokus festlegen';

  @override
  String get setVisionTimeline => 'Zeitplan für Ihre Vision festlegen';

  @override
  String get settings => 'Einstellungen';

  @override
  String get shareAsLink => 'Als Link teilen';

  @override
  String get shareBoard => 'Tafel teilen';

  @override
  String get shareButton => 'Teilen';

  @override
  String get shareDashboard => 'Dashboard teilen';

  @override
  String get shareInviteCodeMessage =>
      'Teilen Sie diesen Code mit Ihren Freunden:';

  @override
  String get shareLinkCopied => 'Teilungslink in die Zwischenablage kopiert.';

  @override
  String get shareNoteHint => 'Teile deine Gedanken...';

  @override
  String get shareNoteTitle => 'Notiz teilen';

  @override
  String get shareNoteTooltip => 'Notiz teilen';

  @override
  String get shareVision => 'Vision teilen';

  @override
  String get showProgress => 'Fortschritt anzeigen';

  @override
  String get showText => 'Text anzeigen';

  @override
  String get shuffle => 'Mischen';

  @override
  String get signInFailed =>
      'Anmeldung fehlgeschlagen. Bitte versuchen Sie es erneut.';

  @override
  String get signInToSaveData => 'Anmelden zum Speichern der Daten';

  @override
  String get signInWithGoogle => 'Mit Google anmelden';

  @override
  String get signInWithGoogleButton => 'Mit Google anmelden';

  @override
  String get signInWithGoogleDesc =>
      'Verbinden Sie Ihr Google-Konto, um fortzufahren. Ihre Profil-Infos werden automatisch ausgefüllt.';

  @override
  String get signInWithGoogleTitle => 'Mit Google anmelden';

  @override
  String get signOut => 'Abmelden';

  @override
  String get signOutConfirmation => 'Möchten Sie sich wirklich abmelden?';

  @override
  String get simpleHabit => 'Einfache Gewohnheit';

  @override
  String get simpleHabitColorSubtitle =>
      'Spiegeln Sie den Charakter Ihrer Gewohnheit wider';

  @override
  String get simpleHabitColorTitle => 'Wählen Sie eine Farbe';

  @override
  String get simpleHabitEmojiSubtitle =>
      'Machen Sie Ihre Gewohnheit unterhaltsamer!';

  @override
  String get simpleHabitEmojiTitle => 'Wählen Sie ein Emoji';

  @override
  String get simpleHabitFrequencySubtitle => 'Legen Sie Ihre Ziele fest';

  @override
  String get simpleHabitFrequencyTitle => 'Wie oft möchten Sie es tun?';

  @override
  String get simpleHabitMonthDaysSubtitle => 'Wählen Sie die aktiven Tage aus';

  @override
  String get simpleHabitMonthDaysTitle => 'An welchen Monatstagen?';

  @override
  String get simpleHabitNameSubtitle =>
      'Was möchten Sie sich zur Gewohnheit machen?';

  @override
  String get simpleHabitNameTitle => 'Geben Sie Ihrer Gewohnheit einen Namen';

  @override
  String get simpleHabitPeriodicSubtitle =>
      'Legen Sie das Wiederholungsintervall fest';

  @override
  String get simpleHabitPeriodicTitle => 'Wie viele Tage Abstand?';

  @override
  String get simpleHabitPreviewSubtitle => 'Sieht alles richtig aus?';

  @override
  String get simpleHabitPreviewTitle => 'Großartig! Hier ist Ihre Gewohnheit';

  @override
  String get simpleHabitReminderSubtitle =>
      'Verpassen Sie Ihre Gewohnheit nicht mit täglichen Erinnerungen';

  @override
  String get simpleHabitReminderTitle => 'Soll ich Sie erinnern?';

  @override
  String get simpleHabitStartDateSubtitle =>
      'Wählen Sie einen Startpunkt für Ihre Reise';

  @override
  String get simpleHabitStartDateTitle => 'Wann fangen Sie an?';

  @override
  String get simpleHabitSubtitle => 'Schnell eine Gewohnheit erstellen';

  @override
  String get simpleHabitTargetOne => 'Einfache Gewohnheit (Ziel = 1)';

  @override
  String get simpleHabitTitle => 'Einfache Gewohnheit';

  @override
  String get simpleHabitTypeDescription =>
      'Für tägliche Check-ins. Abschließen oder überspringen.';

  @override
  String get simpleHabitWeekdaysSubtitle => 'Wählen Sie die aktiven Tage aus';

  @override
  String get simpleHabitWeekdaysTitle => 'An welchen Tagen?';

  @override
  String get simpleHabitWizardDesc =>
      'Ich führe Sie Schritt für Schritt. Lassen Sie uns gemeinsam eine tolle Gewohnheit erstellen!';

  @override
  String get simpleHabitWizardTitle => 'Bereit für eine neue Gewohnheit?';

  @override
  String get simpleTypeShort => 'Einfach';

  @override
  String get skip => 'Überspringen';

  @override
  String get skipOnboarding => 'Überspringen';

  @override
  String get skipTest => 'Test überspringen';

  @override
  String get social => 'Sozial';

  @override
  String get socialFeaturesGuestMessage =>
      'Sie müssen sich mit Google anmelden, um Räume zu erstellen ve den Fortschritt mit Freunden zu verfolgen.';

  @override
  String get socialFeaturesTitle => 'Soziale Funktionen';

  @override
  String get socialFeedTitle => 'Feed';

  @override
  String get socialRoomsTitle => 'Soziale Räume';

  @override
  String get softCloud => 'Sanfte Wolke';

  @override
  String get softCloudDesc => 'Wolkenähnlich, verträumt weich';

  @override
  String get softPeach => 'Sanfter Pfirsich';

  @override
  String get softPeachDesc => 'Warme Pfirsich- & Cremetöne';

  @override
  String get sound => 'Ton';

  @override
  String get soundAlerts => 'Tonbenachrichtigungen';

  @override
  String get soundSubtitle => 'Ton bei Benachrichtigungen abspielen';

  @override
  String get specificDaysOfMonth => 'Bestimmte Monatstage';

  @override
  String get specificDaysOfWeek => 'Bestimmte Wochentage';

  @override
  String get specificDaysOfYear => 'Bestimmte Jahrestage';

  @override
  String get spendingAdvisorNoBudget =>
      'Legen Sie ein Budget fest, um Ratschläge zu erhalten.';

  @override
  String get spendingAdvisorOnTrack =>
      'Großartig! Sie liegen im Rahmen Ihres Budgets.';

  @override
  String get spendingAdvisorOverBudget =>
      'Sie haben Ihr Budget überschritten. Stoppen Sie die Ausgaben.';

  @override
  String spendingAdvisorSafe(Object amount) {
    return 'Sie können $amount pro Tag ausgeben.';
  }

  @override
  String get spendingAdvisorTitle => 'Ausgabenberater';

  @override
  String spendingAdvisorWarning(Object amount) {
    return 'Reduzieren Sie Ihre täglichen Ausgaben um $amount, um im Plan zu bleiben.';
  }

  @override
  String spendingLessThanDailyAvg(Object amount) {
    return 'Großartig! Sie geben $amount weniger aus als der Tagesdurchschnitt.';
  }

  @override
  String spendingMoreThanDailyAvg(Object amount) {
    return 'Warnung! Sie geben $amount mehr aus als der Tagesdurchschnitt.';
  }

  @override
  String get spin => 'DREHEN';

  @override
  String get spinAgain => 'Nochmal drehen';

  @override
  String get start => 'Start';

  @override
  String get startDate => 'Startdatum';

  @override
  String get startDateLabel => 'Start';

  @override
  String get startDayLabel => 'Starttag (1-365)';

  @override
  String get startJourney => 'Starte deine Reise';

  @override
  String get startTest => 'Test starten';

  @override
  String get startTestDesc =>
      'Wenn Sie den Test abschließen, erhalten Sie personalisierte Vorschläge ve Empfehlungen für Gewohnheiten. Sie können diesen Schritt überspringen, wenn Sie möchten.';

  @override
  String get startTestTitle => 'Möchten Sie den Persönlichkeitstest starten?';

  @override
  String get startTime => 'Startzeit';

  @override
  String get startTrackingFinances =>
      'Fangen Sie an, Ihre Finanzen zu verfolgen ve übernehmen Sie die Kontrolle über Ihre Ausgaben.';

  @override
  String get startTrackingMood =>
      'Fangen Sie an, Ihre Stimmung zu verfolgen, um Analysen zu sehen';

  @override
  String get startsOn => 'Beginnt am';

  @override
  String get statsActiveDays => 'Aktive Tage';

  @override
  String get statusLabel => 'Status';

  @override
  String get step => 'Schritt';

  @override
  String stepOf(Object current, Object total) {
    return 'Schritt $current von $total';
  }

  @override
  String get steps => 'Schritte';

  @override
  String get stopwatchLabel => 'STOPPUHR';

  @override
  String streakDays(Object count) {
    return '$count Tage';
  }

  @override
  String get streakIndicator => 'Serienanzeige';

  @override
  String get streakIndicatorDesc => 'Flammen- ve Eiseffekte anzeigen';

  @override
  String get subEmotionAmazing => 'Fantastisch';

  @override
  String get subEmotionAngry => 'Wütend';

  @override
  String get subEmotionAnxious => 'Ängstlich';

  @override
  String get subEmotionBlessed => 'Gesegnet';

  @override
  String get subEmotionBored => 'Gelangweilt';

  @override
  String get subEmotionCalm => 'Ruhig';

  @override
  String get subEmotionCheerful => 'Heiter';

  @override
  String get subEmotionConfident => 'Zuversichtlich';

  @override
  String get subEmotionConfused => 'Verwirrt';

  @override
  String get subEmotionDemoralized => 'Demoralisiert';

  @override
  String get subEmotionDetermined => 'Entschlossen';

  @override
  String get subEmotionDistracted => 'Abgelenkt';

  @override
  String get subEmotionDrained => 'Erschöpft';

  @override
  String get subEmotionEmpty => 'Leer';

  @override
  String get subEmotionEnergetic => 'Energetisch';

  @override
  String get subEmotionEnthusiastic => 'Begeistert';

  @override
  String get subEmotionEuphoric => 'Euphorisch';

  @override
  String get subEmotionExcited => 'Aufgeregt';

  @override
  String get subEmotionExhausted => 'Erschöpft';

  @override
  String get subEmotionGrateful => 'Dankbar';

  @override
  String get subEmotionGuilty => 'Schuldig';

  @override
  String get subEmotionHappy => 'Glücklich';

  @override
  String get subEmotionHelpless => 'Hilflos';

  @override
  String get subEmotionHopeful => 'Hoffnungsvoll';

  @override
  String get subEmotionHopeless => 'Hoffnungslos';

  @override
  String get subEmotionHurt => 'Verletzt';

  @override
  String get subEmotionIndecisive => 'Unentschlossen';

  @override
  String get subEmotionInsecure => 'Unsicher';

  @override
  String get subEmotionLonely => 'Einsam';

  @override
  String get subEmotionLoving => 'Liebevoll';

  @override
  String get subEmotionMotivated => 'Motiviert';

  @override
  String get subEmotionNumb => 'Taub';

  @override
  String get subEmotionOrdinary => 'Ganz gewöhnlich';

  @override
  String get subEmotionOverwhelmed => 'Überwältigt';

  @override
  String get subEmotionPeaceful => 'Friedlich';

  @override
  String get subEmotionProud => 'Stolz';

  @override
  String get subEmotionRegretful => 'Reuevoll';

  @override
  String get subEmotionSad => 'Traurig';

  @override
  String get subEmotionSelection =>
      'Lassen Sie uns dieses Gefühl im Detail beschreiben';

  @override
  String get subEmotionStressed => 'Gestresst';

  @override
  String get subEmotionTired => 'Müde';

  @override
  String get subEmotionUnstoppable => 'Unaufhaltsam';

  @override
  String get subscribeToEnjoyPremium =>
      'Abonnieren Sie, um Premium-Funktionen zu nutzen';

  @override
  String get subscription => 'Abonnement';

  @override
  String get subscriptionDetails => 'Abonnement-Details';

  @override
  String subtaskIndex(Object index) {
    return 'Unteraufgabe $index';
  }

  @override
  String get subtasks => 'Unteraufgaben';

  @override
  String get subtasksTitle => 'Unteraufgaben';

  @override
  String get subtasksType => 'Unteraufgaben';

  @override
  String get subtasksTypeDesc => 'Mehrfachaufgabe';

  @override
  String get success => 'Erfolg';

  @override
  String get successfulDayLegend => 'Erfolgreicher Tag';

  @override
  String successfulDaysCount(Object count) {
    return '$count erfolgreiche Tage';
  }

  @override
  String get sundayShort => 'So';

  @override
  String get systemInfo => 'Systeminformationen';

  @override
  String get systemTheme => 'Systemdesign';

  @override
  String get tapFabToCreate => 'Tippen Sie auf +, um zu beginnen';

  @override
  String get tapSpinToStart => 'Tippen Sie auf Drehen, um zu beginnen';

  @override
  String get tapToPickImage => 'Tippen, um Bild zu wählen';

  @override
  String get target => 'Ziel';

  @override
  String get targetDurationMinutes => 'Zieldauer (Minuten)';

  @override
  String targetShort(Object value) {
    return 'Ziel: $value';
  }

  @override
  String get targetType => 'Zieltyp';

  @override
  String get targetValue => 'Zielwert';

  @override
  String get targetValueLabel => 'Zielwert';

  @override
  String get taskAdded => 'Aufgabe hinzugefügt';

  @override
  String taskAddedSnackbar(Object title) {
    return 'Aufgabe $title hinzugefügt! ✅';
  }

  @override
  String get taskCompleted => 'Abgeschlossen';

  @override
  String taskDeletedMessage(Object title) {
    return 'Aufgabe gelöscht';
  }

  @override
  String get taskDescription => 'Beschreibung (optional)';

  @override
  String get taskPending => 'Ausstehend';

  @override
  String get taskTitle => 'Aufgabentitel';

  @override
  String get taskTitleRequired => 'Aufgabentitel ist erforderlich';

  @override
  String get tellMeYourDream =>
      'Erzählen Sie mir von Ihrem Traum. Ich helfe Ihnen bei der Erstellung eines Vision Boards.';

  @override
  String get tellUsMore => 'Erzählen Sie uns mehr';

  @override
  String get templateDetailsNotFound => 'Vorlagendetails nicht gefunden';

  @override
  String get templatesTabManual => 'Manuell';

  @override
  String get templatesTabReady => 'Bereit';

  @override
  String get testsSection => 'Tests';

  @override
  String get textLabel => 'Text';

  @override
  String get theWinnerIs => 'Der Gewinner ist:';

  @override
  String get theme => 'Design';

  @override
  String get themeAbyss => 'Abgrund';

  @override
  String get themeAbyssDesc => 'Dunkel & Raffiniert';

  @override
  String get themeBlush => 'Rouge';

  @override
  String get themeBlushDesc => 'Süß & Feminin';

  @override
  String get themeCotton => 'Baumwolle';

  @override
  String get themeCottonDesc => 'Warm & Neutral';

  @override
  String get themeCream => 'Creme';

  @override
  String get themeCreamDesc => 'Warm & Weich';

  @override
  String get themeCrimson => 'Karmoisin';

  @override
  String get themeCrimsonDesc => 'Mutig & Leidenschaftlich';

  @override
  String get themeDetails => 'Designdetails';

  @override
  String get themeForest => 'Wald';

  @override
  String get themeForestDesc => 'Reichhaltig & Organisch';

  @override
  String get themeLavender => 'Lavendel';

  @override
  String get themeLavenderDesc => 'Ruhig & Verträumt';

  @override
  String get themeMatcha => 'Matcha';

  @override
  String get themeMatchaDesc => 'Frisch & Natürlich';

  @override
  String get themeMauve => 'Malve';

  @override
  String get themeMauveDesc => 'Elegant & Romantisch';

  @override
  String get themeMidnight => 'Mitternacht';

  @override
  String get themeMidnightDesc => 'Tief & Geheimnisvoll';

  @override
  String get themeOcean => 'Ozean';

  @override
  String get themeOceanDesc => 'Tief & Gelassen';

  @override
  String get themeRose => 'Rose';

  @override
  String get themeRoseDesc => 'Sanft & Warm';

  @override
  String get themeSelection => 'Designauswahl';

  @override
  String get themeSky => 'Himmel';

  @override
  String get themeSkyDesc => 'Luftig & Leicht';

  @override
  String get themeSlate => 'Schiefer';

  @override
  String get themeSlateDesc => 'Modern & Kühl';

  @override
  String get themeSunset => 'Sonnenuntergang';

  @override
  String get themeSunsetDesc => 'Warm & Golden';

  @override
  String get themeVintageRed => 'Vintage Rot';

  @override
  String get themeVintageRedDesc => 'Klassisches ve zeitloses Rot';

  @override
  String get thisFeatureIsPremium => 'Dies ist eine Mira Plus Funktion';

  @override
  String get thisMonth => 'Diesen Monat';

  @override
  String get thisWeek => 'Diese Woche';

  @override
  String get thisYear => 'Dieses Jahr';

  @override
  String get thursdayShort => 'Do';

  @override
  String get timer => 'Timer';

  @override
  String get timerCreateTimerHabitFirst =>
      'Erstellen Sie zuerst eine Timer-Gewohnheit';

  @override
  String get timerDescription => 'Zeitbasierte Verfolgung';

  @override
  String get timerExample => 'Machen Sie ein 30-minütiges Training';

  @override
  String get timerHabitLabel => 'Timer-Gewohnheit';

  @override
  String get timerPause => 'Pause';

  @override
  String timerPendingDurationLabel(Object duration) {
    return 'Ausstehende Dauer: $duration';
  }

  @override
  String timerPendingLabel(Object duration) {
    return 'Ausstehend: $duration';
  }

  @override
  String get timerPomodoroBreakPhase => 'Pause';

  @override
  String timerPomodoroCompletedWork(Object count) {
    return 'Abgeschlossene Arbeit: $count';
  }

  @override
  String get timerPomodoroLongBreakIntervalLabel =>
      'Zyklus für lange Pause (z. B. 4)';

  @override
  String get timerPomodoroLongBreakMinutesLabel => 'Lange Pause (min)';

  @override
  String get timerPomodoroSettings => 'Pomodoro-Einstellungen';

  @override
  String get timerPomodoroShortBreakMinutesLabel => 'Kurze Pause (min)';

  @override
  String get timerPomodoroSkipPhase => 'Phase überspringen';

  @override
  String get timerPomodoroWorkMinutesLabel => 'Arbeit (min)';

  @override
  String get timerPomodoroWorkPhase => 'Arbeit';

  @override
  String get timerQuickPresets => 'Schnell-Presets';

  @override
  String get timerResume => 'Fortsetzen';

  @override
  String get timerSaveDurationTitle => 'Dauer speichern';

  @override
  String get timerSaveSessionTitle => 'Sitzung speichern';

  @override
  String get timerSessionAlreadySaved =>
      'Diese Sitzung wurde bereits gespeichert';

  @override
  String get timerSetDurationFirst => 'Dauer zuerst festlegen';

  @override
  String get timerSettings => 'Timer-Einstellungen';

  @override
  String get timerStop => 'Stopp';

  @override
  String get timerTabCountdown => 'Countdown';

  @override
  String get timerTabPomodoro => 'Pomodoro';

  @override
  String get timerTabStopwatch => 'Stoppuhr';

  @override
  String get timerTracking => 'Timer-Verfolgung';

  @override
  String get timerType => 'Timer';

  @override
  String get times => 'Mal';

  @override
  String get timezone => 'Zeitzone';

  @override
  String get titleHint => 'z. B. Lebensmittel, Freelance etc.';

  @override
  String get titleOptional => 'Titel (optional)';

  @override
  String get today => 'Heute';

  @override
  String get todaysHabits => 'Heutige Gewohnheiten';

  @override
  String get tokenEarnedSuccess => '+1 Token verdient! 🎉';

  @override
  String get tomorrow => 'Morgen';

  @override
  String get topCategories => 'Top-Kategorien';

  @override
  String get totalDuration => 'Gesamtdauer';

  @override
  String get totalEntries => 'Einträge insgesamt';

  @override
  String get totalMembersLabel => 'Mitglieder insgesamt';

  @override
  String get totalProgress => 'Gesamtfortschritt';

  @override
  String get totalSuccessfulDays => 'Gesamtzahl erfolgreicher Tage';

  @override
  String get totalUnsuccessfulDays => 'Gesamtzahl erfolgloser Tage';

  @override
  String get trackEarnings => 'Verfolgen Sie Ihre Einnahmen';

  @override
  String get trackSpending => 'Verfolgen Sie Ihre Ausgaben';

  @override
  String get trends => 'Trends';

  @override
  String get trialCancelEffect =>
      'Wenn Sie während der kostenlosen Testphase kündigen, wird Ihnen nicht sofort etwas berechnet.';

  @override
  String get trialInfo =>
      '14-tägige kostenlose Testversion, jederzeit kündbar.';

  @override
  String get tuesdayShort => 'Di';

  @override
  String get typeEmoji => 'Emoji eingeben';

  @override
  String get typeEmojiHint => 'Geben Sie ein Emoji über die Tastatur ein';

  @override
  String get typeLabel => 'Typ';

  @override
  String get typeNotChangeable => 'Typ kann nicht geändert werden';

  @override
  String get unassignLinkedDailyTasks =>
      'Verknüpfte tägliche Aufgaben aufheben';

  @override
  String get unassignLinkedHabits => 'Verknüpfte Gewohnheiten aufheben';

  @override
  String get undo => 'Rückgängig';

  @override
  String get uninterruptedUsage => 'Unterbrechungsfreie Nutzung';

  @override
  String get unit => 'Einheit';

  @override
  String get unitAdet => 'Stk';

  @override
  String get unitAdim => 'Schritt';

  @override
  String get unitBardak => 'Glas';

  @override
  String get unitHint => 'Einheit (Glas, Schritt, Seite...)';

  @override
  String get unitKalori => 'kcal';

  @override
  String get unitKez => 'Mal';

  @override
  String get unitKm => 'km';

  @override
  String get unitLitre => 'Liter';

  @override
  String get unitSayfa => 'Seite';

  @override
  String get unknownList => 'Unbekannte Liste';

  @override
  String get unlimitedDataStorage => 'Unbegrenzter Datenspeicher';

  @override
  String get unlistedItems => 'Nicht gelistete Elemente';

  @override
  String get unlockAllFeatures =>
      'Schalten Sie alle Funktionen frei ve entfernen Sie Limits.';

  @override
  String get unnamedBackup => 'unbenannt';

  @override
  String get update => 'Aktualisieren';

  @override
  String get usePlayStoreToManage =>
      'Nutzen Sie den Google Play Store, um Ihr Abonnement zu verwalten.';

  @override
  String get validity => 'Gültigkeit';

  @override
  String get valueLabel => 'Wert';

  @override
  String get vibration => 'Vibration';

  @override
  String get vibrationSubtitle => 'Bei Benachrichtigungen vibrieren';

  @override
  String get viewInvoicesOnPlayStore =>
      'Rechnungen im Google Play Store ansehen';

  @override
  String get vision => 'Vision';

  @override
  String visionAutoDurationInfo(Object day) {
    return 'Diese Vision nutzt den letzten Tag in der Vorlage: $day.';
  }

  @override
  String get visionBoard => 'Vision Board';

  @override
  String get visionBoardDesc =>
      'Erstellen Sie eine Vision, um Ihre Ziele zu organisieren ve Ihre Reise zu verfolgen';

  @override
  String get visionBoardViewTooltip => 'Tafel-Ansicht';

  @override
  String get visionCreateTitle => 'Vision erstellen';

  @override
  String get visionDurationDaysLabel => 'Dauer (Tage)';

  @override
  String get visionDurationNote =>
      'Hinweis: Wenn die Vision beginnt, wird eine Gesamtdauer festgelegt; wenn der Endtag diese Dauer überschreitet, wird er automatisch gekürzt.';

  @override
  String get visionEditTitle => 'Vision bearbeiten';

  @override
  String get visionEmptyDescription =>
      'Visualisieren Sie Ihre Ziele ve fügen Sie Ihre erste Vision hinzu, um Ihre Träume Wirklichkeit werden zu lassen.';

  @override
  String get visionEndDayInvalid => 'Der Endtag muss zwischen 1 ve 365 liegen';

  @override
  String get visionEndDayLess =>
      'Der Endtag kann nicht vor dem Starttag liegen';

  @override
  String get visionEndDayQuestion =>
      'An welchem Tag der Vision soll sie enden?';

  @override
  String get visionEndDayRequired => 'Geben Sie den Endtag ein';

  @override
  String get visionFreeformTooltip => 'Freiform-Tafel';

  @override
  String get visionNoEndDurationInfo =>
      'Kein Endtag angegeben. Die Vision startet offen.';

  @override
  String get visionPlural => 'Visionen';

  @override
  String get visionSettingsTooltip => 'Einstellungen für Freiform-Tafel';

  @override
  String get visionStartDayInvalid =>
      'Der Starttag muss zwischen 1 ve 365 liegen';

  @override
  String get visionStartDayQuestion =>
      'An welchem Tag der Vision soll sie beginnen?';

  @override
  String get visionStartFailed => 'Vision konnte nicht gestartet werden.';

  @override
  String get visionStartLabel => 'Visionsstart:  ';

  @override
  String visionStartedMessage(Object title) {
    return 'Vision gestartet: $title';
  }

  @override
  String get visionTasks => 'Visionsaufgaben';

  @override
  String get visual => 'Visuell';

  @override
  String get warmJournal => 'Warmes Tagebuch';

  @override
  String get warmJournalDesc => 'Warmes Tagebuch & Stimmungsverfolgung';

  @override
  String get watchAdForToken => 'Anzeige ansehen (+1 Token)';

  @override
  String get wednesdayShort => 'Mi';

  @override
  String get weekDaysShort => 'Mo,Di,Mi,Do,Fr,Sa,So';

  @override
  String get weekdaysShortFri => 'Fr';

  @override
  String get weekdaysShortMon => 'Mo';

  @override
  String get weekdaysShortSat => 'Sa';

  @override
  String get weekdaysShortSun => 'So';

  @override
  String get weekdaysShortThu => 'Do';

  @override
  String get weekdaysShortTue => 'Di';

  @override
  String get weekdaysShortWed => 'Mi';

  @override
  String get weekly => 'Wöchentlich';

  @override
  String get weeklyDesc => 'An bestimmten Wochentagen';

  @override
  String get weeklyEmailSummary => 'Wöchentliche E-Mail-Zusammenfassung';

  @override
  String get weeklyProgress => 'Wöchentlicher Fortschritt';

  @override
  String get weeklyReportsTitle => 'Wochenberichte';

  @override
  String get weeklySchedule => 'Wöchentlich';

  @override
  String get weeklySummaryEmail => 'Wöchentliche Zusammenfassungs-E-Mail';

  @override
  String get whatHappensIfCancel => 'Was passiert bei einer Kündigung?';

  @override
  String get whatsTheCause => 'Was ist die Ursache für diesen Zustand?';

  @override
  String get wheelOfFortuneDescription =>
      'Optionen hinzufügen ve das Rad drehen';

  @override
  String get wheelOfFortuneTitle => 'Glücksrad';

  @override
  String get whichDays => 'An welchen Tagen';

  @override
  String get whichDaysActive => 'An welchen Tagen soll sie aktiv sein?';

  @override
  String get whichEmotionsExpress =>
      'Welche Emotionen drücken deine\nGefühle am besten aus?';

  @override
  String get whichMonthDays => 'An welchen Monatstagen?';

  @override
  String get whichWeekdays => 'An welchen Wochentagen?';

  @override
  String get whichYearDays => 'An welchen Jahrestagen';

  @override
  String get whyDoYouFeelThisWay =>
      'Was ist der Grund dafür,\ndass du dich so fühlst?';

  @override
  String get wizardFinish => 'Abschließen';

  @override
  String get wizardNext => 'Weiter';

  @override
  String get wizardOptional => 'Optional';

  @override
  String get wizardSkip => 'Überspringen';

  @override
  String get worldTheme => 'Welt';

  @override
  String get worldThemeDesc => 'Harmonie aller Farben';

  @override
  String get writeMessage => 'Nachricht schreiben...';

  @override
  String xpEarned(Object amount) {
    return '$amount XP verdient';
  }

  @override
  String xpProgressSummary(Object current, Object toNext, Object total) {
    return '$current / $total XP • $toNext XP bis zum nächsten Level';
  }

  @override
  String xpToNextLevel(Object toNext) {
    return '$toNext XP bis zum nächsten Level';
  }

  @override
  String get yearly => 'Jährlich';

  @override
  String get yearlyProgress => 'Jährlicher Fortschritt';

  @override
  String get yesNoDescription => 'Einfache Ja/Nein-Verfolgung';

  @override
  String get yesNoExample => 'Habe ich heute meditiert?';

  @override
  String get yesNoType => 'Ja/Nein';

  @override
  String get yesterday => 'Gestern';

  @override
  String get youLabel => 'Du';

  @override
  String get yourCharacterType => 'Dein Charaktertyp';

  @override
  String get yourEmail => 'Ihre E-Mail';

  @override
  String get yourEmailAddress => 'Ihre E-Mail-Adresse';

  @override
  String get yourMoodToday => 'Deine heutige Stimmung';

  @override
  String get activeGoal => 'Aktives Ziel';

  @override
  String get goals => 'Ziele';

  @override
  String todayStepsCount(Object count) {
    return 'Schritte heute: $count';
  }

  @override
  String todayTasksCount(Object count) {
    return 'Aufgaben heute: $count';
  }

  @override
  String percentCompleted(Object percent) {
    return '$percent % abgeschlossen';
  }

  @override
  String get goalSummary => 'Zielübersicht';

  @override
  String get goToGoal => 'Zum Ziel';

  @override
  String get viewAllGoals => 'Alle Ziele anzeigen';

  @override
  String get todaySteps => 'Schritte für heute';

  @override
  String get todayStepsDone => 'Du hast deine heutigen Schritte geschafft! 🌟';

  @override
  String get linkedHabits => 'Verknüpfte Gewohnheiten';

  @override
  String get oneTimeTasks => 'Einmalige Aufgaben';

  @override
  String get addSmallStep => 'Füge einen kleinen Schritt für dieses Ziel hinzu';

  @override
  String get addSmallStepSubtitle =>
      'Lege eine tägliche Handlung fest, die dich deinem Ziel näherbringt';

  @override
  String get createNewHabit => 'Neue Gewohnheit erstellen';

  @override
  String get createNewHabitSubtitle =>
      'Baue eine neue Routine auf, die dieses Ziel unterstützt';

  @override
  String get linkExistingHabit => 'Bestehende Gewohnheit verknüpfen';

  @override
  String get linkExistingHabitSubtitle =>
      'Füge diesem Ziel eine Gewohnheit hinzu, die du bereits verfolgst';

  @override
  String get skipForNow => 'Vorerst überspringen';

  @override
  String get noLinkedHabits => 'Noch keine verknüpften Gewohnheiten';

  @override
  String get addHabitStep => 'Gewohnheit hinzufügen';

  @override
  String get selectHabitsToLink => 'Gewohnheiten zum Verknüpfen auswählen';

  @override
  String get setGoal => 'Ziel festlegen';

  @override
  String get swipeGoalsHint => 'Zum Wechseln wischen';

  @override
  String get notebookTapToOpen => 'Zum Öffnen tippen';

  @override
  String get closeNotebookCover => 'Umschlag schließen';

  @override
  String get editDailyTask => 'Aufgabe bearbeiten';

  @override
  String get deleteDailyTask => 'Aufgabe löschen';
}
