// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get onboardingPlanLocal => 'Un plan de départ basé sur vos réponses';

  @override
  String get onboardingPlanAi =>
      'Un plan assisté par l\'IA, basé sur vos réponses';

  @override
  String get onboardingPlanAdvice => 'Votre guide pour la première semaine';

  @override
  String get onboardingPlanReason => 'Pourquoi cette suggestion ?';

  @override
  String get onboardingPlanChooseOne =>
      'Commencez par une seule habitude la première semaine. Ajoutez-en d\'autres à mesure que vous trouvez ce qui vous convient.';

  @override
  String get onboardingPlanSaveError =>
      'Impossible d\'enregistrer vos habitudes. Vos sélections sont toujours là ; veuillez réessayer.';

  @override
  String get onboardingStoryWelcomeTitle =>
      'Un peu plus vous.\nUn rythme bien à vous.';

  @override
  String get onboardingStoryWelcomeBody =>
      'Faisons connaissance. Avec Mira, transformez vos objectifs en petites habitudes, planifiez votre journée et prenez le temps de noter ce que vous ressentez.';

  @override
  String get onboardingStoryNote => '12 questions courtes · À votre rythme';

  @override
  String get onboardingStoryVisionTitle => 'Faites de la place à vos rêves.';

  @override
  String get onboardingStoryVisionBody =>
      'Rassemblez les objectifs qui vous inspirent sur votre tableau de vision.';

  @override
  String get onboardingStoryRoutineTitle =>
      'De petits pas, des progrès chaque jour.';

  @override
  String get onboardingStoryRoutineBody =>
      'Laissez vos habitudes et votre planning hebdomadaire faire de la place à ce qui compte pour vous.';

  @override
  String get onboardingStoryBalanceTitle => 'Écoutez-vous.';

  @override
  String get onboardingStoryBalanceBody =>
      'Suivez votre humeur et repérez les moments qui vous font du bien.';

  @override
  String get onboardingStoryConnectionTitle => 'Avancez ensemble.';

  @override
  String get onboardingStoryConnectionBody =>
      'Partagez vos objectifs dans des salles et encouragez-vous mutuellement.';

  @override
  String get onboardingStoryAnswerHint =>
      'À quel point cela vous ressemble-t-il ?';

  @override
  String get onboardingStoryResult => 'Découvrir mon profil';

  @override
  String get onboardingStoryLoading =>
      'Nous transformons vos réponses en suggestions personnalisées…';

  @override
  String get onboardingStoryError =>
      'Impossible de préparer vos suggestions pour le moment. Vos réponses sont toujours là ; veuillez réessayer.';

  @override
  String get about => 'À propos';

  @override
  String get account => 'Compte';

  @override
  String get achievements => 'Succès';

  @override
  String get active => 'Actif';

  @override
  String get activeDays => 'Jours actifs';

  @override
  String get adFreeExperience => 'Expérience sans publicité';

  @override
  String get add => 'Ajouter';

  @override
  String get addDate => 'Ajouter une date';

  @override
  String get addEvent => 'Ajouter un événement';

  @override
  String get addFabTooltip => 'Ajouter';

  @override
  String get addFirstTransaction => 'Ajouter une première transaction';

  @override
  String get addHabit => 'Ajouter une habitude';

  @override
  String get addHabitToRoomPrompt =>
      'Ajoutez une habitude à la salle avec le bouton + !';

  @override
  String get addImage => 'Ajouter une image';

  @override
  String get addMoodNoteHint =>
      'Ajoutez une note pour vous souvenir\nde ce ressenti ou de ce moment';

  @override
  String get addNew => 'Ajouter nouveau';

  @override
  String get addNewHabit => 'Ajouter une nouvelle habitude';

  @override
  String get addOptionHint => 'Ajouter une option...';

  @override
  String get addOptionsToStart => 'Ajouter des options pour commencer';

  @override
  String get addRoomButton => 'Ajouter une salle';

  @override
  String get addSpecialDays => 'Ajouter des jours spéciaux';

  @override
  String get addSubtask => 'Ajouter une sous-tâche';

  @override
  String get addTask => 'Ajouter une tâche';

  @override
  String get addText => 'Ajouter du texte';

  @override
  String get addToList => 'Ajouter à la liste';

  @override
  String addedToRoomSnackbar(Object title) {
    return '$title ajouté à la salle ! 🎯';
  }

  @override
  String get advancedAnalysis => 'Analyse avancée';

  @override
  String get advancedAnalysisAndReports => 'Analyses et rapports avancés';

  @override
  String get advancedHabit => 'Habitude avancée';

  @override
  String get advancedHabitSubtitle =>
      'Premium • Créer une habitude avec des paramètres détaillés';

  @override
  String get advancedHabitTitle => 'Habitude avancée';

  @override
  String get advancedHabitTypeDescription =>
      'Objectifs numériques, minuteurs et suivi détaillé.';

  @override
  String get advancedTimer => 'Minuteur avancé';

  @override
  String get aiAssistantOnline => 'En ligne';

  @override
  String get aiAssistantTitle => 'Assistant Mira';

  @override
  String aiContextMessage(Object tip) {
    return 'Bonjour ! J\'ai remarqué que vous êtes intéressé par cette astuce :\n\n\"$tip\"\n\nVoulez-vous que je vous montre comment l\'appliquer dans Mira ?';
  }

  @override
  String aiHabitAddedMessage(int count) {
    return '$count habitudes ajoutées via l\'IA';
  }

  @override
  String get aiInputHint => 'Décrivez l\'habitude que vous souhaitez créer...';

  @override
  String get aiPoweredRecommendations => 'Recommandations propulsées par l\'IA';

  @override
  String get aiPreviewTitle => 'Suggestions de l\'IA';

  @override
  String get aiQuickFinance => 'Conseils budgétaires';

  @override
  String get aiQuickGamification => 'Système XP expliqué';

  @override
  String get aiQuickHabit => 'Créer une nouvelle habitude';

  @override
  String get aiQuickMood => 'Analyser mon humeur';

  @override
  String get aiQuickMotivation => 'Donne-moi de la motivation';

  @override
  String get aiQuickProfile => 'Mon personnage IA';

  @override
  String get aiQuickTimer => 'Comment utiliser le minuteur ?';

  @override
  String get aiQuickVision => 'Aide au tableau de vision';

  @override
  String get aiRetry => 'Réessayer (Règles strictes)';

  @override
  String get aiShowMeHow => 'Oui, montre-moi comment';

  @override
  String get aiTip0 =>
      'Le saviez-vous ? Vous pouvez créer un tableau de vision pour vos objectifs à long terme.';

  @override
  String get aiTip1 =>
      'Astuce : Utilisez le minuteur pour des sessions de travail concentrées.';

  @override
  String get aiTip2 =>
      'Suivez votre humeur quotidiennement pour voir l\'évolution.';

  @override
  String get aiTip3 =>
      'Les habitudes s\'ancrent mieux si vous les pratiquez à la même heure chaque jour.';

  @override
  String get aiTip4 =>
      'Divisez les grandes visions en tâches plus petites et gérables.';

  @override
  String get aiTip5 =>
      'Utilisez l\'onglet Finance pour suivre vos dépenses quotidiennes.';

  @override
  String get aiTip6 =>
      'Besoin d\'aide ? Appuyez ici pour demander à l\'assistant IA !';

  @override
  String get aiTip7 => 'La constance est la clé ! Ne rompez pas la chaîne.';

  @override
  String get aiWelcomeMessage =>
      'Bonjour ! Je suis votre assistant Mira. Comment puis-je vous aider aujourd\'hui ? Vous pouvez me poser des questions sur les visions, habitudes, minuteurs ou toute autre fonctionnalité.';

  @override
  String get allDataDeleted => 'Toutes les données ont été supprimées';

  @override
  String get allHabitsLabel => 'Toutes les habitudes';

  @override
  String get allLabel => 'Tout';

  @override
  String get alsoDeleteLinkedHabits => 'Supprimer aussi les habitudes liées';

  @override
  String get amount => 'Quantité';

  @override
  String get amountLabel => 'Montant';

  @override
  String get analysis => 'Analyse';

  @override
  String get analysisTooltip => 'Analyse';

  @override
  String get analyzingHabit => '🔍 Analyse de votre habitude...';

  @override
  String get annualPlanDesc => 'Accès ininterrompu pendant 12 mois';

  @override
  String get anythingElseToAdd => 'Autre chose à ajouter ?';

  @override
  String get appTitle => 'Mira';

  @override
  String get appearance => 'Apparence';

  @override
  String get apply => 'Appliquer';

  @override
  String get applyCode => 'Appliquer le code';

  @override
  String get applying => 'Application...';

  @override
  String approxVisionDurationDays(Object days) {
    return 'Cette vision dure environ $days jours';
  }

  @override
  String get assetsReloadHint =>
      'Un redémarrage complet de l\'application peut être nécessaire pour charger certains éléments.';

  @override
  String get atLeast => 'Au moins';

  @override
  String get atMost => 'Au plus';

  @override
  String get autoBackupSubtitle =>
      'Sauvegardez vos données sur Google Drive toutes les 24 heures.';

  @override
  String get autoBackupTitle => 'Sauvegarde automatique';

  @override
  String get averageMood => 'Humeur moyenne';

  @override
  String get back => 'Retour';

  @override
  String get backgroundPlate => 'Plaque de fond';

  @override
  String get backupError => 'Erreur de sauvegarde';

  @override
  String get backupFailed => 'Échec de la sauvegarde';

  @override
  String get backupNow => 'Sauvegarder maintenant';

  @override
  String get backupRestore => 'Sauvegarde & Restauration';

  @override
  String backupSuccess(Object id) {
    return 'Sauvegardé : $id';
  }

  @override
  String get backupTitle => 'Sauvegarde';

  @override
  String get backupToDrive => 'Sauvegarder sur Drive';

  @override
  String get badgeActive100dDesc => 'Soyez actif pendant 100 jours';

  @override
  String get badgeActive100dTitle => 'Compagnon';

  @override
  String get badgeActive30dDesc => 'Soyez actif pendant 30 jours';

  @override
  String get badgeActive30dTitle => 'Engagé';

  @override
  String get badgeActive7dDesc => 'Soyez actif pendant 7 jours';

  @override
  String get badgeActive7dTitle => 'Échauffement';

  @override
  String get badgeCategoryActivity => 'Activité';

  @override
  String get badgeCategoryFinance => 'Finance';

  @override
  String get badgeCategoryHabit => 'Habitude';

  @override
  String get badgeCategoryLevel => 'Niveau';

  @override
  String get badgeCategoryVision => 'Vision';

  @override
  String get badgeCategoryXp => 'Expérience';

  @override
  String get badgeFin100Desc => 'Enregistrez 100 transactions';

  @override
  String get badgeFin100Title => 'Gourou de la finance';

  @override
  String get badgeFin10Desc => 'Enregistrez 10 transactions';

  @override
  String get badgeFin10Title => 'Économe';

  @override
  String get badgeFin250Desc => 'Enregistrez 250 transactions';

  @override
  String get badgeFin250Title => 'Banquier';

  @override
  String get badgeFin50Desc => 'Enregistrez 50 transactions';

  @override
  String get badgeFin50Title => 'Économiste';

  @override
  String get badgeHabit100Desc => 'Terminez 100 habitudes';

  @override
  String get badgeHabit100Title => 'Expert';

  @override
  String get badgeHabit10Desc => 'Terminez 10 habitudes';

  @override
  String get badgeHabit10Title => 'Débutant';

  @override
  String get badgeHabit200Desc => 'Terminez 200 habitudes';

  @override
  String get badgeHabit200Title => 'Légende';

  @override
  String get badgeHabit50Desc => 'Terminez 50 habitudes';

  @override
  String get badgeHabit50Title => 'Constant';

  @override
  String get badgeLevel10Desc => 'Atteignez le niveau 10';

  @override
  String get badgeLevel10Title => 'Ouvrier';

  @override
  String get badgeLevel20Desc => 'Atteignez le niveau 20';

  @override
  String get badgeLevel20Title => 'Maître';

  @override
  String get badgeLevel5Desc => 'Atteignez le niveau 5';

  @override
  String get badgeLevel5Title => 'Apprenti';

  @override
  String get badgeVision10Desc => 'Créez 10 visions';

  @override
  String get badgeVision10Title => 'Futuriste';

  @override
  String get badgeVision1Desc => 'Créez votre première vision';

  @override
  String get badgeVision1Title => 'Rêveur';

  @override
  String get badgeVision5Desc => 'Créez 5 visions';

  @override
  String get badgeVision5Title => 'Visionnaire';

  @override
  String get badgeVisionHabits3Desc => 'Liez 3 habitudes à une vision';

  @override
  String get badgeVisionHabits3Title => 'Axé sur les objectifs';

  @override
  String get badgeXp1000Desc => 'Cumulez 1000 XP';

  @override
  String get badgeXp1000Title => 'Sage';

  @override
  String get badgeXp500Desc => 'Cumulez 500 XP';

  @override
  String get badgeXp500Title => 'Expérimenté';

  @override
  String get badges => 'Badges';

  @override
  String balanceParenthesis(Object balance) {
    return '(Solde : $balance)';
  }

  @override
  String get becomePremium => 'Devenir Premium';

  @override
  String get becomePremiumShort => 'Passer Premium';

  @override
  String get between1And360 => 'Entre 1 et 360';

  @override
  String get billingHistory => 'Historique de facturation';

  @override
  String get bio => 'Biographie';

  @override
  String get bioHint => 'Une courte biographie sur vous-même';

  @override
  String get breakLabel => 'PAUSE';

  @override
  String get breakTime => 'Pause';

  @override
  String get breakdownByCategory => 'Répartition par catégorie';

  @override
  String get bringForward => 'Mettre en avant';

  @override
  String bugReportFailedError(Object error) {
    return 'Échec de l\'envoi du rapport de bug : $error';
  }

  @override
  String bugReportFailedStatus(Object statusCode) {
    return 'Échec de l\'envoi du rapport de bug : $statusCode';
  }

  @override
  String get bugReportSentSuccess =>
      'Votre rapport de bug a été envoyé avec succès. Merci !';

  @override
  String get buyPremium => 'Acheter Premium';

  @override
  String get calculatingLifeRhythm => '🧠 Calcul de votre rythme de vie...';

  @override
  String get canIGetRefund => 'Puis-je me faire rembourser ?';

  @override
  String get cancel => 'Annuler';

  @override
  String get cancelButton => 'Annuler';

  @override
  String get cancelEffect =>
      'Vous continuez à profiter des fonctionnalités premium jusqu\'à la fin de votre abonnement.';

  @override
  String get cancelInstructions =>
      'Google Play Store → Abonnements → Mira Plus → Annuler';

  @override
  String get cannotOpenPlayStore => 'Impossible d\'ouvrir le Play Store';

  @override
  String get category => 'Catégorie';

  @override
  String get categoryName => 'Nom de la catégorie';

  @override
  String get characterDescBalancedMindful =>
      'Vous êtes calme, stable et appréciez la paix intérieure. Vous excellez à maintenir l\'équilibre et à aborder la vie avec pleine conscience.';

  @override
  String get characterDescExplorer =>
      'Vous êtes curieux, créatif et aimez la variété. Vous vous épanouissez en apprenant de nouvelles choses et en essayant différentes approches.';

  @override
  String get characterDescPlanner =>
      'Vous êtes organisé, axé sur les objectifs et aimez la structure. Vous excellez à transformer les rêves en plans exploitables.';

  @override
  String get characterDescSocialConnector =>
      'Vous êtes chaleureux, empathique et dynamisé par les relations. Vous trouvez du sens en vous connectant aux autres.';

  @override
  String get characterTypeBalancedMindful => 'Le Sage Équilibré';

  @override
  String get characterTypeExplorer => 'L\'Explorateur';

  @override
  String get characterTypePlanner => 'Le Planificateur';

  @override
  String get characterTypeSocialConnector => 'Le Connecteur Social';

  @override
  String get checkboxType => 'Case à cocher';

  @override
  String get checkboxTypeDesc => 'Coche simple';

  @override
  String get checkingPurchases => 'Vérification des achats...';

  @override
  String get chooseBestCategory =>
      'Choisissez la meilleure catégorie pour votre habitude';

  @override
  String get chooseColor => 'Choisir la couleur :';

  @override
  String get chooseEmoji => 'Choisir l\'émoji :';

  @override
  String get choosePhoto => 'Choisir une photo';

  @override
  String get choosePhotoDesc => 'Sélectionnez une photo inspirante';

  @override
  String get choosePhotoSubtitle => 'Choisissez une photo pour vous motiver';

  @override
  String get clear => 'Effacer';

  @override
  String get clearFilters => 'Effacer les filtres';

  @override
  String get clearHistory => 'Effacer l\'historique';

  @override
  String get close => 'Fermer';

  @override
  String get closeButton => 'Fermer';

  @override
  String get cloudBackup => 'Sauvegarde Cloud';

  @override
  String get coinFlipDescription => 'Décidez entre deux options';

  @override
  String get coinFlipInstruction => 'Entrez deux options et lancez la pièce !';

  @override
  String get coinFlipTitle => 'Pile ou Face';

  @override
  String get colorLabel => 'Couleur';

  @override
  String get colorTheme => 'Thème de couleur';

  @override
  String get completeAllSubtasksToFinish =>
      'complétez tout pour terminer l\'habitude';

  @override
  String get completedSelectedDay => 'Terminé (jour sélectionné)';

  @override
  String get completedTableHeader => 'FAIT';

  @override
  String get completionPercentLabel => '% d\'achèvement';

  @override
  String completionsCount(Object count) {
    return '$count achèvements';
  }

  @override
  String get confirmDeleteAccount => 'Confirmer la suppression du compte';

  @override
  String get confirmHabits => 'Confirmer les habitudes';

  @override
  String get continueAsGuest => 'Continuer en tant qu\'invité';

  @override
  String get continueButton => 'Continuer';

  @override
  String get continueText => 'Continuer';

  @override
  String get copyButton => 'Copier';

  @override
  String get copyCodeTitle => 'Copier le code';

  @override
  String costTokens(Object cost) {
    return 'Coût : $cost jetons';
  }

  @override
  String get cottonCandy => 'Barbe à Papa';

  @override
  String get cottonCandyDesc => 'Barbe à papa - rose & bleu';

  @override
  String get countdownConfigureTitle => 'Configurer le compte à rebours';

  @override
  String get countdownLabel => 'COMPTE À REBOURS';

  @override
  String get cozyJournal => 'Journal Cosy';

  @override
  String get cozyJournalDesc => 'Tons bruns & chronologie';

  @override
  String get crashReports => 'Rapports de plantage';

  @override
  String get crashReportsSubtitle =>
      'Envoyer des rapports anonymes lors de plantages';

  @override
  String get create => 'Créer';

  @override
  String get createAdvancedHabit => 'Créer une habitude avancée';

  @override
  String get createButton => 'Créer';

  @override
  String get createDailyTask => 'Créer une tâche quotidienne';

  @override
  String get createFirstHabit => 'Créer une habitude';

  @override
  String get createFirstReportPrompt =>
      'Cliquez sur + pour créer votre premier rapport hebdomadaire';

  @override
  String get createFirstVision => 'Créez votre première vision';

  @override
  String get createHabit => 'Créer l\'habitude';

  @override
  String get createHabitAction => 'Créer une habitude';

  @override
  String get createHabitTemplateTitle => 'Créer un modèle d\'habitude';

  @override
  String get createHabitTitle => 'Créer une habitude';

  @override
  String get createList => 'Créer une liste';

  @override
  String get createNewCategory => 'Créer une nouvelle catégorie';

  @override
  String get createNewList => 'Créer une nouvelle liste';

  @override
  String get createReport => 'Créer un rapport';

  @override
  String get createRoomSubtitle =>
      'Créez une nouvelle salle et invitez vos amis';

  @override
  String get createRoomSuccessSnackbar => 'Salle créée ! 🎉';

  @override
  String get createRoomTitle => 'Créer une salle';

  @override
  String get createVision => 'Créer une vision';

  @override
  String get createVisionTemplateTitle => 'Créer un modèle de vision';

  @override
  String get createVisionWithAI => 'Créer une vision par IA';

  @override
  String get createWithAi => 'Créer avec l\'IA';

  @override
  String get creatingBackup => 'Création de la sauvegarde...';

  @override
  String get currentStreak => 'Série actuelle';

  @override
  String get custom => 'Personnalisé';

  @override
  String get customCategories => 'Catégories personnalisées';

  @override
  String get customEmoji => 'Émoji personnalisé';

  @override
  String get customEmojiHint => 'Ex : ✨';

  @override
  String get customEmojiOptional => 'Émoji personnalisé (optionnel)';

  @override
  String get customEvent => 'Événement personnalisé';

  @override
  String get customFrequency => 'Personnalisé';

  @override
  String get customUnit => 'Unité personnalisée';

  @override
  String get customUnitHint => 'Ex : portion, série, km...';

  @override
  String get daily => 'Quotidien';

  @override
  String get dailyCheck => 'Vérification quotidienne';

  @override
  String get dailyDesc => 'Tous les jours';

  @override
  String get dailyHabitInfo => 'Quotidien';

  @override
  String get dailyLimit => 'Limite quotidienne';

  @override
  String get dailyTask => 'Tâche quotidienne';

  @override
  String dailyTaskCreatedMessage(Object title) {
    return 'Tâche quotidienne créée : $title';
  }

  @override
  String get dailyTaskSubtitle => 'Ajouter une tâche spécifique à aujourd\'hui';

  @override
  String get dailyTaskTitle => 'Tâche quotidienne';

  @override
  String get dailyTasksSection => 'Tâches quotidiennes';

  @override
  String get darkTheme => 'Thème sombre';

  @override
  String get dashboard => 'Tableau de bord';

  @override
  String get date => 'Date';

  @override
  String get dateRangeLabel => 'Plage de dates';

  @override
  String get dayFriShort => 'Ven';

  @override
  String get dayMonShort => 'Lun';

  @override
  String dayRangeShort(Object end, Object start) {
    return 'Jour $start–$end';
  }

  @override
  String get daySatShort => 'Sam';

  @override
  String dayShort(Object day) {
    return 'Jour $day';
  }

  @override
  String get daySunShort => 'Dim';

  @override
  String get dayThuShort => 'Jeu';

  @override
  String get dayTueShort => 'Mar';

  @override
  String get dayWedShort => 'Mer';

  @override
  String get days => 'jours';

  @override
  String daysAgo(Object days) {
    return 'il y a $days jours';
  }

  @override
  String daysAverageShort(Object days) {
    return 'moy. ${days}j';
  }

  @override
  String daysCount(Object count) {
    return '$count jours';
  }

  @override
  String get daysInterval => 'jours';

  @override
  String get daysIntervalLabel => 'jours';

  @override
  String daysLater(Object days) {
    return 'dans $days jours';
  }

  @override
  String get daysLeft => 'jours restants';

  @override
  String get daysRemaining => 'Jours restants';

  @override
  String get daysSuffixShort => 'j';

  @override
  String get decisionEggDescription =>
      'Choisissez un œuf mystique pour des réponses';

  @override
  String get decisionEggTitle => 'Œuf de Décision';

  @override
  String get defaultUnit => 'unité';

  @override
  String get delete => 'Supprimer';

  @override
  String get deleteAccountFailed => 'Échec de la suppression du compte';

  @override
  String get deleteAccountRequestSuccess =>
      'Votre demande de suppression a été reçue avec succès';

  @override
  String get deleteAccountSubtitle =>
      'Demander la suppression de votre compte et de vos données';

  @override
  String get deleteAccountWarning =>
      'Cette action est irréversible. Veuillez confirmer l\'adresse e-mail associée à votre compte.';

  @override
  String get deleteAction => 'Supprimer';

  @override
  String get deleteAllData => 'Supprimer toutes les données';

  @override
  String get deleteAllDataConfirmContent =>
      'Êtes-vous sûr de vouloir supprimer toutes les données de votre application ? Cette action est irréversible.';

  @override
  String get deleteButton => 'Supprimer';

  @override
  String deleteCategoryConfirmNamed(Object name) {
    return 'Supprimer la catégorie \"$name\" ?';
  }

  @override
  String get deleteCategoryTitle => 'Supprimer la catégorie';

  @override
  String get deleteCustomCategoryConfirm =>
      'Supprimer cette catégorie personnalisée ?';

  @override
  String get deleteEntryConfirm =>
      'Voulez-vous vraiment supprimer cette entrée ?';

  @override
  String get deleteEvent => 'Supprimer l\'événement';

  @override
  String deleteHabitConfirm(Object title) {
    return 'Supprimer \'$title\' de la salle ?';
  }

  @override
  String get deleteHabitTitle => 'Supprimer l\'habitude';

  @override
  String get deleteListMessage =>
      'Cette liste sera supprimée. Choisissez l\'action pour les éléments liés :';

  @override
  String get deleteListTitle => 'Supprimer la liste';

  @override
  String get deleteMyAccount => 'Supprimer mon compte';

  @override
  String get deleteRoomTitle => 'Supprimer la salle';

  @override
  String get deleteRoomWarning =>
      'Cette salle et tout son contenu seront définitivement supprimés. Continuer ?';

  @override
  String get deleteTaskConfirm =>
      'Voulez-vous vraiment supprimer cette tâche ?';

  @override
  String get deleteTaskConfirmMessage =>
      'Supprimer cette tâche quotidienne ? Cette action peut être annulée.';

  @override
  String get deleteTaskConfirmTitle => 'Supprimer la tâche ?';

  @override
  String deleteTransactionConfirm(Object title) {
    return 'Supprimer l\'enregistrement \"$title\" ?';
  }

  @override
  String get deleteVisionMessage => 'Supprimer cette vision ?';

  @override
  String get deleteVisionTitle => 'Supprimer la vision';

  @override
  String get descHint => 'Détails sur votre habitude (optionnel)';

  @override
  String get descriptionHintOptional => 'Ajouter une description (optionnel)';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get detailedCharts => 'Graphiques et statistiques détaillés';

  @override
  String get determiningBestReminder =>
      '⏰ Détermination du meilleur moment pour le rappel...';

  @override
  String get determiningBestSettings =>
      'Nous déterminons les meilleurs paramètres pour vous';

  @override
  String get diagnosticsData => 'Données de diagnostic';

  @override
  String get diagnosticsDataSubtitle =>
      'Partager des statistiques d\'utilisation anonymes';

  @override
  String get difficulty => 'Niveau de difficulté';

  @override
  String get drinkWater => 'Boire de l\'eau';

  @override
  String get duration => 'Durée';

  @override
  String get durationAutoLabel => 'Durée (auto)';

  @override
  String get durationIndefinite => 'Indéfinie';

  @override
  String durationMonths(Object count) {
    return '$count mois';
  }

  @override
  String get durationSelection => 'Sélection de la durée';

  @override
  String get durationType => 'Type de durée';

  @override
  String get earthTheme => 'Terre';

  @override
  String get earthThemeDesc => 'Couleurs terreuses';

  @override
  String get easy => 'Facile';

  @override
  String get edit => 'Modifier';

  @override
  String get editButton => 'Modifier';

  @override
  String get editCategory => 'Modifier la catégorie';

  @override
  String get editDeleteTooltip => 'Modifier / Supprimer';

  @override
  String get editEvent => 'Modifier l\'événement';

  @override
  String get editHabit => 'Modifier l\'habitude';

  @override
  String get editListTitle => 'Modifier la liste';

  @override
  String get editOnlyPersonalHabits =>
      'Vous ne pouvez modifier que les habitudes ajoutées à votre liste personnelle.';

  @override
  String get education => 'Éducation';

  @override
  String get eggRevealMessage => 'L\'œuf mystique a parlé ! ✨';

  @override
  String get eggSelectMessage => 'Pensez à une question et touchez un œuf 🥚';

  @override
  String get emojiAndColor => 'Émoji & Couleur';

  @override
  String get emojiCategoryAnimals => 'Animaux';

  @override
  String get emojiCategoryCare => 'Soin';

  @override
  String get emojiCategoryFood => 'Nourriture';

  @override
  String get emojiCategoryHealth => 'Santé';

  @override
  String get emojiCategoryLife => 'Vie';

  @override
  String get emojiCategoryNature => 'Nature';

  @override
  String get emojiCategoryPopular => 'Populaire';

  @override
  String get emojiCategoryProductivity => 'Productivité';

  @override
  String get emojiCategorySport => 'Sport';

  @override
  String get emojiLabel => 'Émoji';

  @override
  String get emotionBlessed => 'Béni';

  @override
  String get emotionBored => 'Ennuyé';

  @override
  String get emotionConfident => 'Confiant';

  @override
  String get emotionConfused => 'Confus';

  @override
  String get emotionDescription =>
      'Une émotion est une réaction brève, comme la joie,\nla colère ou la tristesse, provoquée par un événement ou une expérience.';

  @override
  String get emotionDistracted => 'Distrait';

  @override
  String get emotionEuphoric => 'Euphorique';

  @override
  String get emotionGuilty => 'Coupable';

  @override
  String get emotionHopeful => 'Espoir';

  @override
  String get emotionInsecure => 'Incertain';

  @override
  String get emotionLonely => 'Seul';

  @override
  String get emotionNumb => 'Insensible';

  @override
  String get emotionOverwhelmed => 'Submergé';

  @override
  String get emotionProud => 'Fier';

  @override
  String get emotionRegretful => 'Regret';

  @override
  String get emotionUnstoppable => 'Inarrêtable';

  @override
  String get emptyHabitSubtitle =>
      'Créez votre première habitude pour suivre vos progrès.';

  @override
  String get emptyHabitTitle => 'Commencez votre voyage';

  @override
  String get enableNotifications => 'Activer les notifications';

  @override
  String get enableReminder => 'Activer le rappel';

  @override
  String get endDate => 'Date de fin';

  @override
  String get endDateLabel => 'Fin';

  @override
  String get endDayOptionalLabel => 'Jour de fin (optionnel)';

  @override
  String get endTime => 'Heure de fin';

  @override
  String get enterBothOptions => 'Veuillez entrer les deux options';

  @override
  String get enterMonthlyPlanToComputeDailyLimit =>
      'Entrez un plan mensuel pour calculer une limite quotidienne.';

  @override
  String get enterNameAndDesc =>
      'Entrez le nom et la description de l\'habitude';

  @override
  String get enterPromoCode => 'Veuillez entrer un code promo';

  @override
  String get enterValueTitle => 'Entrer une valeur';

  @override
  String get enterYourName => 'Entrez votre nom';

  @override
  String get entries => 'Entrées';

  @override
  String get entryCountLabel => 'Nombre d\'entrées';

  @override
  String get entrySaved => 'Entrée enregistrée avec succès !';

  @override
  String get errorPrefix => 'Erreur : ';

  @override
  String get eventDescription => 'Description';

  @override
  String get eventDetails => 'Détails de l\'événement';

  @override
  String get eventTitle => 'Titre de l\'événement';

  @override
  String get every => 'Chaque';

  @override
  String get everyDay => 'Chaque jour';

  @override
  String get everyLabel => 'Chaque';

  @override
  String everyNDays(Object days) {
    return 'Tous les $days jours';
  }

  @override
  String everyNDaysInfo(Object days) {
    return 'Se produit tous les $days jours';
  }

  @override
  String get everyNDaysQuestion => 'Tous les combien de jours ?';

  @override
  String everyXDays(Object periodicDays) {
    return 'Tous les $periodicDays jours';
  }

  @override
  String get everyday => 'Tous les jours';

  @override
  String get exact => 'Exact';

  @override
  String get exactAlarmPermission =>
      'Autorisation d\'alarme précise (Android 12+)';

  @override
  String examplePrefix(Object example) {
    return 'Exemple : $example';
  }

  @override
  String get expenseDelta => 'Deltas dépenses';

  @override
  String get expenseDistributionPie => 'Répartition des dépenses (camembert)';

  @override
  String get expenseEditTitle => 'Modifier la dépense';

  @override
  String get expenseLabel => 'Dépense';

  @override
  String get expenseNewTitle => 'Nouvelle dépense';

  @override
  String failedToLoad(Object error) {
    return 'Échec du chargement : $error';
  }

  @override
  String get featureAdvancedFinance => 'Fonctions financières avancées';

  @override
  String get featureAdvancedFinanceDesc =>
      'Définir un budget mensuel de dépenses';

  @override
  String get featureAdvancedHabits => 'Création d\'habitudes avancées';

  @override
  String get featureAdvancedHabitsDesc =>
      'Habitudes avec objectifs de nombre, de durée et de sous-tâches';

  @override
  String get featureAiBioClock => 'Horloge biologique';

  @override
  String get featureAiBioClockDesc =>
      'Timing optimal selon votre rythme biologique';

  @override
  String get featureAiWeeklyReport => 'Rapport hebdomadaire IA';

  @override
  String get featureAiWeeklyReportDesc => 'Analyse IA détaillée de vos progrès';

  @override
  String get featureBackup => 'Fonction de sauvegarde';

  @override
  String get featureBackupDesc =>
      'Sauvegarde manuelle ou automatique sur Google Drive';

  @override
  String get featurePremiumThemes => 'Thèmes Premium';

  @override
  String get featurePremiumThemesDesc => '4 thèmes de couleur supplémentaires';

  @override
  String get featureVisionCreation => 'Création de vision';

  @override
  String get featureVisionCreationDesc =>
      'Rassemblez vos objectifs sur un tableau visuel';

  @override
  String get feelingMoreSpecific => 'Décrivons ce sentiment plus précisément';

  @override
  String get filterTitle => 'Filtrer';

  @override
  String get filterTooltip => 'Filtrer';

  @override
  String get finalizingSettingsProgress => '✨ Finalisation des paramètres...';

  @override
  String get finance => 'Finance';

  @override
  String get financeAddAiStatementOption => 'Charger relevé/ticket par IA';

  @override
  String get financeAddAiStatementSubtitle => 'Ajoute via image ou PDF';

  @override
  String get financeAddManualOption => 'Ajouter manuellement';

  @override
  String financeAnalysisTitle(Object month) {
    return 'Analyse financière · $month';
  }

  @override
  String get financeLast7Days => 'Finance · 7 derniers jours';

  @override
  String get financeNet => 'Net';

  @override
  String get finish => 'Terminer';

  @override
  String get fitness => 'Fitness';

  @override
  String get fixedDuration => 'Fixe';

  @override
  String get flexiblePlan => 'Plan flexible, annulation possible';

  @override
  String get flipCoin => 'Lancer la pièce';

  @override
  String get focusLabel => 'FOCUS';

  @override
  String get focusedZen => 'Zen Concentré';

  @override
  String get focusedZenDesc => 'Minimaliste, un seul point focal';

  @override
  String get font => 'Police';

  @override
  String get forestTheme => 'Forêt';

  @override
  String get forestThemeDesc => 'Thème vert naturel';

  @override
  String get forever => 'Pour toujours';

  @override
  String get fortuneDisclaimer => 'Pour le divertissement uniquement.';

  @override
  String fortuneEggSemantic(int index) {
    return 'Œuf $index';
  }

  @override
  String get fortuneEggsSubtitle => 'Choisissez un œuf ci-dessous';

  @override
  String get fortuneNoQuestion => 'Vous n\'avez pas écrit de question';

  @override
  String get fortunePlay => 'Œufs de chance';

  @override
  String get fortuneProceedToEggs => 'Passer aux œufs';

  @override
  String get fortuneQuestionHint =>
      'Ex : Devrais-je essayer quelque chose de nouveau ?';

  @override
  String get fortuneQuestionPrompt => 'Tapez votre question';

  @override
  String get fortuneResultTitle => 'Votre réponse';

  @override
  String get fortuneSwipeInstruction =>
      'Glissez pour changer l\'œuf, touchez pour révéler';

  @override
  String get fortuneTitle => 'Œufs de chance';

  @override
  String get freeTrial14Days => 'Essai gratuit de 14 jours';

  @override
  String get frequency => 'Fréquence';

  @override
  String get frequencyLabel => 'Fréquence';

  @override
  String get fridayShort => 'Ven';

  @override
  String get fullName => 'Nom complet';

  @override
  String get fullScreen => 'Plein écran';

  @override
  String get gallery => 'Galerie';

  @override
  String get gamesDescription =>
      'Du mal à décider ? Laissez les jeux vous aider !';

  @override
  String get gamesTitle => 'Jeux';

  @override
  String get general => 'Général';

  @override
  String get generalNotifications => 'Notifications générales';

  @override
  String get generalRoomStatsHeader => 'STATISTIQUES GÉNÉRALES DE SALLE';

  @override
  String get generate => 'Générer';

  @override
  String generatedAtDate(Object date) {
    return 'Généré le : $date';
  }

  @override
  String get generating => 'Génération...';

  @override
  String get glasses => 'Verres';

  @override
  String get goToPlayStore => 'Aller sur le Play Store';

  @override
  String get goldenTheme => 'Or';

  @override
  String get goldenThemeDesc => 'Thème doré chaleureux';

  @override
  String get goodMorning => 'Bonjour ! ☀️';

  @override
  String get googleDrive => 'Google Drive';

  @override
  String get granted => 'Accordé';

  @override
  String get greatDayAhead =>
      'C\'est une belle journée, vous allez y arriver !';

  @override
  String get greetingAfternoon => 'Bon après-midi';

  @override
  String get greetingEvening => 'Bonsoir';

  @override
  String get greetingMorning => 'Bonjour';

  @override
  String get guestAccount => 'Compte Invité';

  @override
  String get guidedJourney => 'Voyage Guidé';

  @override
  String get guidedJourneyDesc => 'Flux guidé étape par étape';

  @override
  String get habit => 'Habitude';

  @override
  String habitAddError(Object error) {
    return 'Erreur lors de l\'ajout : $error';
  }

  @override
  String habitAddSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count habitudes ajoutées',
      one: '1 habitude ajoutée',
      zero: 'Aucune habitude ajoutée',
    );
    return '$_temp0';
  }

  @override
  String get habitBlock => 'Habitude';

  @override
  String habitCreatedMessage(Object title) {
    return 'Habitude créée : $title';
  }

  @override
  String habitDeletedMessage(Object title) {
    return 'Habitude supprimée : $title';
  }

  @override
  String get habitDescription => 'Description';

  @override
  String get habitDescriptionHint => 'Ajouter une description...';

  @override
  String get habitDetails => 'Détails de l\'habitude';

  @override
  String get habitExplorerCreativeProject => 'Temps de projet créatif';

  @override
  String get habitExplorerCreativeProjectDesc =>
      'Travaillez sur un projet qui stimule votre imagination.';

  @override
  String get habitExplorerExplorePlace => 'Explorer un nouveau lieu';

  @override
  String get habitExplorerExplorePlaceDesc =>
      'Visitez un nouveau quartier, parc ou lieu proche.';

  @override
  String get habitExplorerLearnNewSkill => 'Apprendre quelque chose';

  @override
  String get habitExplorerLearnNewSkillDesc =>
      'Apprenez une nouvelle compétence chaque semaine.';

  @override
  String get habitExplorerReadDiverse => 'Lire des contenus variés';

  @override
  String get habitExplorerReadDiverseDesc =>
      'Lisez des livres ou articles de genres différents.';

  @override
  String get habitExplorerTryNewActivity => 'Essayer une nouvelle activité';

  @override
  String get habitExplorerTryNewActivityDesc =>
      'Sortez de votre zone de confort.';

  @override
  String get habitMindfulBreathing => 'Respiration profonde';

  @override
  String get habitMindfulBreathingDesc =>
      'Pratiquez la respiration pour vous recentrer.';

  @override
  String get habitMindfulGratitude => 'Pratique de gratitude';

  @override
  String get habitMindfulGratitudeDesc =>
      'Écrivez trois choses pour lesquelles vous êtes reconnaissant.';

  @override
  String get habitMindfulJournaling => 'Journal de réflexion';

  @override
  String get habitMindfulJournalingDesc =>
      'Notez vos pensées pour mieux vous connaître.';

  @override
  String get habitMindfulMeditation => 'Méditation';

  @override
  String get habitMindfulMeditationDesc =>
      'Méditez en pleine conscience pendant 10-15 minutes.';

  @override
  String get habitMindfulNatureWalk => 'Marche en nature';

  @override
  String get habitMindfulNatureWalkDesc =>
      'Promenez-vous en observant votre environnement.';

  @override
  String get habitName => 'Nom de l\'habitude';

  @override
  String get habitNameHint => 'Ex : Boire de l\'eau, Lire un livre...';

  @override
  String get habitNameHintNumerical =>
      'Ex : Boire de l\'eau, Lire des pages...';

  @override
  String get habitNameHintTimer => 'Ex : Méditation, Sport...';

  @override
  String get habitNamePlaceholder => 'Nom de l\'habitude';

  @override
  String get habitNotFound => 'Habitude introuvable.';

  @override
  String get habitOfThisVision => 'Habitude de cette vision';

  @override
  String get habitPlannerGoalSetting => 'Objectifs mensuels';

  @override
  String get habitPlannerGoalSettingDesc =>
      'Fixez des objectifs mesurables pour le mois.';

  @override
  String get habitPlannerMorningRoutine => 'Routine matinale';

  @override
  String get habitPlannerMorningRoutineDesc =>
      'Commencez la journée avec une routine structurée.';

  @override
  String get habitPlannerTaskPrioritization => 'Priorités quotidiennes';

  @override
  String get habitPlannerTaskPrioritizationDesc =>
      'Identifiez vos 3 priorités chaque matin.';

  @override
  String get habitPlannerTimeBlocking => 'Blocs de temps';

  @override
  String get habitPlannerTimeBlockingDesc =>
      'Planifiez des blocs de temps pour le travail profond.';

  @override
  String get habitPlannerWeeklyReview => 'Bilan hebdomadaire';

  @override
  String get habitPlannerWeeklyReviewDesc =>
      'Analysez vos progrès chaque dimanche.';

  @override
  String get habitReminderBody => 'Il est temps de compléter votre habitude !';

  @override
  String get habitReminders => 'Rappels d\'habitudes';

  @override
  String get habitRemindersSubtitle => 'Rappels quotidiens pour vos habitudes';

  @override
  String get habitSocialCallFriend => 'Appeler un ami';

  @override
  String get habitSocialCallFriendDesc =>
      'Contactez un proche pour une discussion.';

  @override
  String get habitSocialCompliment => 'Faire un compliment';

  @override
  String get habitSocialComplimentDesc =>
      'Embellissez la journée de quelqu\'un.';

  @override
  String get habitSocialFamilyTime => 'Temps en famille';

  @override
  String get habitSocialFamilyTimeDesc =>
      'Passez du temps de qualité sans distractions.';

  @override
  String get habitSocialGroupActivity => 'Activité de groupe';

  @override
  String get habitSocialGroupActivityDesc =>
      'Participez à un événement social.';

  @override
  String get habitSocialVolunteer => 'Bénévolat';

  @override
  String get habitSocialVolunteerDesc => 'Aidez votre communauté.';

  @override
  String get habitTypeLabel => 'Type d\'habitude';

  @override
  String get habitTypePickerSubtitle =>
      'Quel type d\'habitude voulez-vous créer ?';

  @override
  String get habitTypePickerTitle => 'Choisir le type d\'habitude';

  @override
  String get habitUpdatedMessage => 'Habitude mise à jour.';

  @override
  String get habits => 'Habitudes';

  @override
  String get habitsSection => 'Habitudes';

  @override
  String get hard => 'Difficile';

  @override
  String get hardMode => 'Mode difficile';

  @override
  String get headerFocusLabel => 'Focus';

  @override
  String get headerFocusReady => 'Prêt';

  @override
  String get headerHabitsLabel => 'Habitude';

  @override
  String get health => 'Santé';

  @override
  String get helpAndSupport => 'Aide et Support';

  @override
  String get history => 'Historique';

  @override
  String get historyTitle => 'Historique';

  @override
  String get historyTooltip => 'Historique';

  @override
  String get hourShort => 'h';

  @override
  String get hours => 'Heures';

  @override
  String get hoursSuffixShort => 'h';

  @override
  String get howAreYouFeeling => 'Comment vous sentez-vous ?';

  @override
  String get howDoYouFeel => 'Comment allez-vous aujourd\'hui ?';

  @override
  String get howOftenDoHabit => 'Décidez de la fréquence de l\'habitude';

  @override
  String get howToCancel => 'Comment annuler ?';

  @override
  String get howToEarn => 'Comment gagner';

  @override
  String get howToTrackHabit => 'Choisissez comment suivre l\'habitude';

  @override
  String get ifCondition => 'Si';

  @override
  String get ifTrialCancelled => 'Et si l\'essai est annulé ?';

  @override
  String get importFromLink => 'Importer depuis un lien';

  @override
  String get importantNotice => 'Avis important';

  @override
  String get inactive => 'Inactif';

  @override
  String get incomeDelta => 'Δ Revenus';

  @override
  String get incomeEditTitle => 'Modifier le revenu';

  @override
  String get incomeLabel => 'Revenu';

  @override
  String get incomeNewTitle => 'Nouveau revenu';

  @override
  String get incompleteSelectedDay => 'Incomplet (jour sélectionné)';

  @override
  String get input => 'Entrée';

  @override
  String get insights => 'Analyses';

  @override
  String get insufficientTokensWatchAd =>
      'Jetons insuffisants ! Regardez une pub.';

  @override
  String get invalidCodeLengthError => 'Le code doit faire 6 caractères';

  @override
  String get invalidLink => 'Lien invalide.';

  @override
  String get invalidValue => 'Valeur invalide';

  @override
  String get inviteCodeCopiedSnackbar => 'Code d\'invitation copié !';

  @override
  String get inviteCodeTooltip => 'Code d\'invitation';

  @override
  String get issueDescription => 'Description du problème';

  @override
  String get issueDescriptionHint => 'Décrivez le problème en détail...';

  @override
  String get joinButton => 'Rejoindre';

  @override
  String get joinRoomCodeMessage =>
      'Entrez le code à 6 chiffres de votre ami :';

  @override
  String get joinRoomSubtitle => 'Rejoignez une salle avec un code';

  @override
  String joinRoomSuccessSnackbar(Object roomName) {
    return 'Salle $roomName rejointe ! 🎉';
  }

  @override
  String get joinRoomTitle => 'Rejoindre une salle';

  @override
  String joinedAtLabel(Object date) {
    return 'Rejoint le : $date';
  }

  @override
  String get journalEntry => 'Entrée de journal';

  @override
  String get journalEntryDesc => 'Un mot sur votre journée ?';

  @override
  String get journalHint => 'Quelque chose sur votre journée...';

  @override
  String get jsonDataExample => 'Données JSON (exemple) :';

  @override
  String get justNow => 'À l\'instant';

  @override
  String get keepItUp => 'Génial ! Continuez ! 💪';

  @override
  String get language => 'Langue';

  @override
  String get languageSelection => 'Sélection de la langue';

  @override
  String get last7DaysProgressLabel => 'Progrès des 7 derniers jours';

  @override
  String lastBackup(String date) {
    return 'Dernière sauvegarde : $date';
  }

  @override
  String get later => 'Plus tard';

  @override
  String get lavenderDreams => 'Rêves de Lavande';

  @override
  String get lavenderDreamsDesc => 'Tons élégants lavande & violet';

  @override
  String get leaderboardDetailsTitle => 'Détails du classement';

  @override
  String get leaveButton => 'Quitter';

  @override
  String get leaveRoomTitle => 'Quitter la salle';

  @override
  String get leaveRoomWarning => 'Voulez-vous vraiment quitter cette salle ?';

  @override
  String get letsPlayGame => 'Jouons ! 🎮';

  @override
  String get letsStart => 'C\'est parti';

  @override
  String levelLabel(Object level) {
    return 'Niveau $level';
  }

  @override
  String levelShort(Object level) {
    return 'N$level';
  }

  @override
  String get lightTheme => 'Thème clair';

  @override
  String get likertAgree => 'D\'accord';

  @override
  String get likertDisagree => 'Pas d\'accord';

  @override
  String get likertNeutral => 'Neutre';

  @override
  String get likertStronglyAgree => 'Tout à fait d\'accord';

  @override
  String get likertStronglyDisagree => 'Pas du tout d\'accord';

  @override
  String get linkHabits => 'Lier des habitudes';

  @override
  String listCreated(Object title) {
    return 'Liste créée : $title';
  }

  @override
  String listCreatedMessage(Object title) {
    return 'Liste créée : $title';
  }

  @override
  String get listLabel => 'Liste';

  @override
  String get listNameHint => 'Ex : Santé';

  @override
  String get listNameLabel => 'Nom de la liste';

  @override
  String get loadingHabits => 'Chargement...';

  @override
  String get logout => 'Déconnexion';

  @override
  String get longestStreak => 'Plus longue série';

  @override
  String get longestStreakLabel => 'Plus longue série';

  @override
  String get manageLists => 'Gérer les listes';

  @override
  String get manageListsSubtitle =>
      'Ajouter, renommer ou supprimer des listes.';

  @override
  String get manageOnGooglePlay => 'Gérer sur Google Play';

  @override
  String get manageSubscription => 'Gérer l\'abonnement';

  @override
  String get manageSubscriptionDesc => 'Changer d\'offre ou annuler';

  @override
  String get manageSubscriptionSubtitle => 'Gérez Mira Plus via le Play Store';

  @override
  String get manageVisionTasks => 'Gérer les tâches';

  @override
  String get manualFallback => 'Créer manuellement';

  @override
  String get maxOptionsReached => 'Maximum 12 options';

  @override
  String get meditation => 'Méditation';

  @override
  String get medium => 'Moyen';

  @override
  String memberCountText(Object count) {
    return '$count membres';
  }

  @override
  String get memberHabitsLabel => 'Habitudes du membre';

  @override
  String get memberProfileTitle => 'Profil du membre';

  @override
  String get memberTableHeader => 'MEMBRE';

  @override
  String membersCompletedStatus(Object completed, Object total) {
    return '$completed/$total membres ont terminé';
  }

  @override
  String membersCountText(Object count) {
    return '$count personnes';
  }

  @override
  String get minLabel => 'min';

  @override
  String get mindfulness => 'Pleine conscience';

  @override
  String get mintFresh => 'Menthe Fraîche';

  @override
  String get mintFreshDesc => 'Tons menthe & turquoise';

  @override
  String get minutes => 'Minutes';

  @override
  String get minutesSuffixShort => 'min';

  @override
  String get miraPlusActive => 'Mira Plus Actif';

  @override
  String get miraPlusInactive => 'Mira Plus Inactif';

  @override
  String get miraPremium => 'Mira Premium';

  @override
  String get mondayShort => 'Lun';

  @override
  String get monthCount => 'Nombre de mois';

  @override
  String get monthCountHint => 'Ex : 12';

  @override
  String get monthSuffixShort => 'mois';

  @override
  String get monthly => 'Mensuel';

  @override
  String monthlyDays(Object days) {
    return 'Jours $days du mois';
  }

  @override
  String get monthlyDesc => 'Certains jours du mois';

  @override
  String get monthlyProgress => 'Progrès mensuel';

  @override
  String get monthlyTrend => 'Tendance mensuelle';

  @override
  String get monthsShort =>
      'Jan,Fév,Mar,Avr,Mai,Juin,Juil,Août,Sep,Oct,Nov,Déc';

  @override
  String get mood => 'Humeur';

  @override
  String get moodAnalytics => 'Analyse de l\'humeur';

  @override
  String get moodBad => 'Mauvais';

  @override
  String get moodBadDesc => 'Je passe un mauvais moment';

  @override
  String get moodDeclining => 'Votre humeur semble baisser';

  @override
  String get moodDistribution => 'Répartition';

  @override
  String get moodExcellent => 'Excellent';

  @override
  String get moodExcellentDesc => 'Je me sens super bien';

  @override
  String get moodFlow => 'Humeur';

  @override
  String get moodFlowSubtitle => 'Suivez votre bien-être';

  @override
  String get moodFlowTitle => 'Comment ça va ?';

  @override
  String get moodGood => 'Bien';

  @override
  String get moodGoodDesc => 'Je me sens bien';

  @override
  String get moodGreat => 'Génial';

  @override
  String get moodImproving => 'Votre humeur s\'améliore !';

  @override
  String get moodLevelDescription =>
      'L\'humeur est votre état émotionnel général sur le long terme.';

  @override
  String get moodNeutral => 'Neutre';

  @override
  String get moodNeutralDesc => 'Normal';

  @override
  String get moodNext => 'Suivant';

  @override
  String get moodOk => 'Ok';

  @override
  String get moodSave => 'Enregistrer';

  @override
  String get moodScreenTitle => 'Journal d\'humeur';

  @override
  String get moodSelection => 'Sélection de l\'humeur';

  @override
  String get moodStable => 'Humeur stable';

  @override
  String get moodTerrible => 'Terrible';

  @override
  String get moodTerribleDesc => 'Très mal';

  @override
  String get moodTracker => 'Suivi de l\'humeur';

  @override
  String get moodTrend => 'Tendance (30 jours)';

  @override
  String get moreChartsButton => 'Plus de graphiques';

  @override
  String get mostActiveMemberLabel => 'Membre le plus actif';

  @override
  String get mostCommonEmotion => 'Émotion fréquente';

  @override
  String get mostCommonMood => 'Humeur fréquente';

  @override
  String get mostCommonReason => 'Raison fréquente';

  @override
  String get motivation => 'Motivation';

  @override
  String motivationBody(Object percent, Object period) {
    return 'Bravo ! En $period, votre taux de succès est de $percent%.';
  }

  @override
  String motivationDayStart(Object title) {
    return 'Belle journée pour $title ! 🌟';
  }

  @override
  String get motivationJourneyStart => 'Chaque voyage commence par un pas !';

  @override
  String get motivationSmallSteps => 'Commencez petit pour voir grand 💪';

  @override
  String motivationWaiting(Object title) {
    return '$title vous attend 🚀';
  }

  @override
  String get mtdAverageShort => 'Moy. mensuelle';

  @override
  String get multiple => 'Plusieurs';

  @override
  String get multipleSubItems => 'Plusieurs sous-éléments';

  @override
  String get multipleSubItemsDesc => 'Plusieurs sous-éléments';

  @override
  String get mustBePremiumToUse => 'Abonnez-vous à Premium pour utiliser ceci.';

  @override
  String get myBigGoal => 'Mon grand objectif';

  @override
  String get myBoard => 'Mon tableau';

  @override
  String get mysticTheme => 'Mystique';

  @override
  String get mysticThemeDesc => 'Thème violet mystique';

  @override
  String nDays(Object days) {
    return '$days jours';
  }

  @override
  String nDaysLabel(Object count) {
    return '$count jours';
  }

  @override
  String get nameHint => 'Ex : Sport quotidien';

  @override
  String get nameLabel => 'Nom';

  @override
  String get nameRequired => 'Nom obligatoire';

  @override
  String get nameYourVision => 'Nommez votre vision';

  @override
  String get nameYourVisionDesc => 'Donnez un nom à votre vision';

  @override
  String get nameYourVisionSubtitle => 'Donnez un nom à votre vision';

  @override
  String get needAtLeastTwoOptions => 'Au moins 2 options requises';

  @override
  String get newCategory => 'Nouvelle catégorie';

  @override
  String get newHabit => 'Nouvelle habitude';

  @override
  String get newHabits => 'Nouvelles habitudes';

  @override
  String get newList => 'Nouvelle liste';

  @override
  String get next => 'Suivant';

  @override
  String get nextLabel => 'Suivant';

  @override
  String get nextWeek => 'Semaine prochaine';

  @override
  String get nextYear => 'Année prochaine';

  @override
  String get noActiveHabitsForMember =>
      'Aucune habitude active pour ce membre.';

  @override
  String get noBackups => 'Aucune sauvegarde';

  @override
  String get noBackupsFound => 'Aucune sauvegarde trouvée.';

  @override
  String get noBadgesEarned => 'Aucun badge pour le moment.';

  @override
  String get noDataLast7Days => 'Pas de données sur 7 jours';

  @override
  String get noDataThisMonth => 'Pas de données ce mois-ci';

  @override
  String get noEndDate => 'Pas de date de fin';

  @override
  String get noEndDayDefaultsDaily =>
      'Sans jour de fin, l\'habitude sera quotidienne par défaut.';

  @override
  String get noEntriesYet => 'Aucune entrée';

  @override
  String get noEvents => 'Aucun événement';

  @override
  String get noExpenseInThisCategory => 'Aucune dépense ici';

  @override
  String get noExpenses => 'Aucune dépense';

  @override
  String get noExpensesThisMonth => 'Aucune dépense ce mois-ci';

  @override
  String get noHabitsAdded => 'Aucune habitude';

  @override
  String get noHabitsAddedYet => 'Aucune habitude ajoutée.';

  @override
  String get noHabitsInRoom => 'Aucune habitude ajoutée';

  @override
  String get noHistory => 'Aucun historique';

  @override
  String get noIncomeThisMonth => 'Aucun revenu ce mois-ci';

  @override
  String get noItemsMatchFilters => 'Aucun élément ne correspond';

  @override
  String get noLeaderboardData => 'Aucun classement';

  @override
  String get noLinkedHabitsInVision => 'Pas d\'habitudes liées à cette vision.';

  @override
  String get noMeasurableDataForMember => 'Pas encore de données mesurables.';

  @override
  String get noMemberDataYet => 'Pas encore de données membre.';

  @override
  String get noMoodData => 'Pas de données d\'humeur';

  @override
  String get noNotesYet => 'Aucune note';

  @override
  String get noPlansAvailable => 'Aucune offre disponible.';

  @override
  String get noProgressYet => 'Pas encore de progrès';

  @override
  String get noReadyVisionsFound => 'Pas de visions prêtes.';

  @override
  String get noRecordsThisMonth => 'Aucun enregistrement ce mois-ci';

  @override
  String get noReportsYet => 'Aucun rapport';

  @override
  String get noRoomsJoinedMessage =>
      'Rejoignez une salle pour progresser avec des amis !';

  @override
  String get noRoomsJoinedTitle => 'Aucune salle rejointe';

  @override
  String get noStatsAvailable => 'Aucune statistique';

  @override
  String get noTasksYet => 'Aucune tâche';

  @override
  String get noTrendData => 'Pas assez de données';

  @override
  String get notAddedYet => 'Pas encore ajouté.';

  @override
  String get notGranted => 'Non accordé';

  @override
  String get notSelected => 'Non sélectionné';

  @override
  String get notUnlocked => 'Verrouillé';

  @override
  String get noteOptional => 'Note (optionnel)';

  @override
  String get noteSharedSnackbar => 'Note partagée ! ✨';

  @override
  String get notesSection => '📝 Notes';

  @override
  String get notificationBehavior => 'Comportement des notifications';

  @override
  String get notificationPermission => 'Permission de notification';

  @override
  String get notificationSettings => 'Paramètres de notification';

  @override
  String get notificationSettingsSubtitle => 'Configurez vos préférences';

  @override
  String get notificationTroubleshooting =>
      'Pour recevoir les notifications :\n\n• DÉSACTIVEZ l\'optimisation batterie\n• AUTORISEZ l\'activité en arrière-plan\n• Vérifiez que les permissions sont ACTIVÉES\n• Vérifiez le mode \'Ne pas déranger\'';

  @override
  String get notificationTypes => 'Types de notifications';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsMasterSubtitle =>
      'Contrôler toutes les notifications';

  @override
  String get nudgeButtonLabel => 'Encourager';

  @override
  String get nudgeDefaultMessage =>
      '👊 Allez ! Encore un effort pour tes habitudes.';

  @override
  String nudgeNotification(Object name) {
    return '👊 $name t\'encourage !';
  }

  @override
  String nudgeSuccessSnackbar(Object displayName) {
    return '$displayName a été encouragé ! 👊';
  }

  @override
  String nudgeTitle(Object displayName) {
    return 'Encourager $displayName 👊';
  }

  @override
  String get numberLabel => 'Nombre';

  @override
  String get numericExample => 'Boire 8 verres d\'eau par jour';

  @override
  String get numericSettings => 'Paramètres de l\'objectif';

  @override
  String get numericTypeDesc => 'Suivi par nombre';

  @override
  String get numericalDescription => 'Suivi d\'objectif numérique';

  @override
  String get numericalGoalShort => 'Objectif numérique';

  @override
  String get numericalType => 'Valeur numérique';

  @override
  String get oceanTheme => 'Océan';

  @override
  String get oceanThemeDesc => 'Thème bleu calme';

  @override
  String get off => 'Désactivé';

  @override
  String get offLabel => 'Désactivé';

  @override
  String get ok => 'OK';

  @override
  String get onDailyLimit => 'Limite quotidienne atteinte.';

  @override
  String get onPeriodic => 'À intervalles réguliers';

  @override
  String get onSpecificMonthDays => 'Certains jours du mois';

  @override
  String get onSpecificWeekdays => 'Certains jours de la semaine';

  @override
  String get onSpecificYearDays => 'Certains jours de l\'année';

  @override
  String get onboardingQ1 => 'J\'aime les nouvelles expériences et l\'inconnu.';

  @override
  String get onboardingQ10 =>
      'Je planifie les événements importants à l\'avance.';

  @override
  String get onboardingQ11 =>
      'J\'aime essayer différentes approches plutôt qu\'une seule méthode.';

  @override
  String get onboardingQ12 =>
      'Je reste calme sous la pression et rebondis vite.';

  @override
  String get onboardingQ2 =>
      'Je garde mon espace organisé et préfère la routine.';

  @override
  String get onboardingQ3 => 'Être avec les autres me donne de l\'énergie.';

  @override
  String get onboardingQ4 => 'Je préfère coopérer que d\'être en compétition.';

  @override
  String get onboardingQ5 => 'Je gère le stress sereinement.';

  @override
  String get onboardingQ6 => 'J\'aime les activités créatives (art, musique).';

  @override
  String get onboardingQ7 => 'Je me fixe des objectifs clairs et m\'y tiens.';

  @override
  String get onboardingQ8 =>
      'Je préfère les activités de groupe à la solitude.';

  @override
  String get onboardingQ9 => 'Je prends en compte les sentiments des autres.';

  @override
  String get onboardingQuizIntro =>
      'Répondez à quelques questions basées sur la recherche en psychologie.';

  @override
  String get onboardingWelcomeDesc =>
      'Le tracker d\'habitudes qui grandit avec vous. Découvrez vos habitudes sur mesure.';

  @override
  String get onboardingWelcomeTitle => 'Bienvenue sur Mira';

  @override
  String get once => 'Une fois';

  @override
  String get open => 'Ouvrir';

  @override
  String get openBatteryOptimization => 'Ouvrir l\'optimisation batterie';

  @override
  String get openNotificationSettings => 'Ouvrir les paramètres notifications';

  @override
  String get openSystemSettings => 'Ouvrir les paramètres système';

  @override
  String get option1 => 'Option 1';

  @override
  String get option2 => 'Option 2';

  @override
  String get optional => 'optionnel';

  @override
  String get optionalLabel => 'optionnel';

  @override
  String get other => 'Autre';

  @override
  String get outline => 'Contour';

  @override
  String get outlineColor => 'Couleur du contour';

  @override
  String get overall => 'Global';

  @override
  String get overallProgress => 'Progrès global';

  @override
  String get overview => 'Aperçu';

  @override
  String get pages => 'Pages';

  @override
  String get pastelColors => 'Couleurs Pastel';

  @override
  String get pause => 'Pause';

  @override
  String get perMonth => '/mois';

  @override
  String get perYear => '/an';

  @override
  String get periodic => 'Périodique';

  @override
  String get periodicDesc => 'Tous les X jours';

  @override
  String get periodicSelection => 'Sélection périodique';

  @override
  String get personalizedInsights => 'Analyses personnalisées';

  @override
  String get photo => 'Photo';

  @override
  String get pickFromCalendar => 'Choisir sur le calendrier';

  @override
  String get pickTime => 'Choisir l\'heure';

  @override
  String get pickTodaysMood => 'Quelle est l\'humeur du jour ?';

  @override
  String get plannedMonthlySpend => 'Dépense mensuelle prévue';

  @override
  String plansLoadError(Object error) {
    return 'Erreur offres : $error';
  }

  @override
  String get plateColor => 'Couleur plaque';

  @override
  String get playAgain => 'Rejouer';

  @override
  String get pleaseEnterEmail => 'Entrez un e-mail';

  @override
  String get pleaseFillAllFields => 'Remplissez tous les champs';

  @override
  String get pointsTableHeader => 'POINTS';

  @override
  String get pomodoroAndCustomTimers => 'Pomodoro & minuteurs';

  @override
  String get premiumBenefits => 'Avantages Premium :';

  @override
  String get premiumFeature => 'Fonction Premium';

  @override
  String get premiumFeatureLabel => 'Fonction Premium';

  @override
  String get premiumFeatures => 'Fonctions Premium';

  @override
  String get premiumPlans => 'Offres Premium';

  @override
  String get previous => 'Précédent';

  @override
  String get previousYear => 'Année dernière';

  @override
  String get prioritizeTaskSubtitle => 'Prioriser cette tâche';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get privacyPolicyTitle => 'Politique de confidentialité';

  @override
  String get privacySecurity => 'Confidentialité & Sécurité';

  @override
  String get privacySecuritySubtitle => 'Gérer les paramètres et données';

  @override
  String get processingWait => 'Traitement en cours...';

  @override
  String get productivity => 'Productivité';

  @override
  String get profile => 'Profil';

  @override
  String get profileInfo => 'Infos profil';

  @override
  String get profileUpdated => 'Profil mis à jour';

  @override
  String get progressJourneyMessage =>
      'Complétez vos habitudes pour dessiner ce graphique ✨';

  @override
  String get progressJourneyStarts => 'Début de l\'aventure';

  @override
  String get promoCodeActiveMessage => 'Accès Premium activé par code promo ✨';

  @override
  String get promoCodeAlreadyUsed => 'Code déjà utilisé sur ce compte.';

  @override
  String get promoCodeHint => 'Entrez votre code promo';

  @override
  String get promoCodeInvalid => 'Code invalide. Réessayez.';

  @override
  String get promoCodeLabel => 'Code Promo';

  @override
  String get promoCodeSuccess => '🎉 Code appliqué ! Accès Premium activé.';

  @override
  String get quickSuggestions => 'Suggestions rapides';

  @override
  String get rankingAndHabitsSection => '🏆 Classement & Habitudes';

  @override
  String get readBook => 'Lire un livre';

  @override
  String get readyVisionsLoadFailed => 'Échec chargement visions.';

  @override
  String get reasonAcademic => 'Académique';

  @override
  String get reasonFinance => 'Finance';

  @override
  String get reasonHealth => 'Santé';

  @override
  String get reasonOther => 'Autre';

  @override
  String get reasonPersonalGrowth => 'Développement personnel';

  @override
  String get reasonRelationship => 'Relation';

  @override
  String get reasonSelection => 'Quelle en est la cause ?';

  @override
  String get reasonSocial => 'Social';

  @override
  String get reasonTitle => 'Raison';

  @override
  String get reasonWeather => 'Météo';

  @override
  String get reasonWork => 'Travail';

  @override
  String get recommendedHabits => 'Habitudes recommandées';

  @override
  String get recurringMonthlyDesc =>
      'Ajout automatique chaque mois à cette date';

  @override
  String get recurringMonthlyTitle => 'Récurrent (mensuel)';

  @override
  String get refreshList => 'Rafraîchir la liste';

  @override
  String get refundPolicy => 'Remboursements selon les règles du Play Store.';

  @override
  String get reload => 'Recharger';

  @override
  String get remainingToday => 'Reste aujourd\'hui';

  @override
  String get reminder => 'Rappel';

  @override
  String get reminderDisabled => 'Rappel désactivé';

  @override
  String get reminderEnabled => 'Rappel activé';

  @override
  String get reminderFrequency => 'Fréquence du rappel';

  @override
  String get reminderLabel => 'Rappel';

  @override
  String get reminderSettings => 'Paramètres de rappel';

  @override
  String get reminderTime => 'Heure du rappel';

  @override
  String get removeFromList => 'Retirer de la liste';

  @override
  String get repeatEveryDay => 'Répéter chaque jour';

  @override
  String repeatEveryNDays(Object days) {
    return 'Répéter tous les N jours';
  }

  @override
  String get reportAlreadyExists =>
      'Un rapport existe déjà pour cette semaine.';

  @override
  String get reportBug => 'Signaler un bug';

  @override
  String get reportBugDescription => 'Décrivez le problème rencontré.';

  @override
  String get reportBugSubtitle => 'Signaler un problème';

  @override
  String get reportCreatedSuccess => 'Rapport créé ! ✨';

  @override
  String get reset => 'Réinitialiser';

  @override
  String get resetAction => 'Réinitialiser';

  @override
  String get resetOnboarding => 'Réinitialiser l\'intro';

  @override
  String get resetOnboardingDescription =>
      'Efface vos résultats de personnalité pour refaire le test.';

  @override
  String get resetOnboardingTitle => 'Réinitialiser l\'intro ?';

  @override
  String get restore => 'Restaurer';

  @override
  String get restoreError => 'Erreur restauration';

  @override
  String get restoreFailed => 'Échec restauration';

  @override
  String get restoreLatest => 'Restaurer la dernière sauvegarde';

  @override
  String get restorePurchases => 'Restaurer les achats';

  @override
  String restoreSuccess(Object content) {
    return 'Téléchargé : $content';
  }

  @override
  String get restoreSuccessMessage =>
      'Données restaurées. Redémarrez l\'appli.';

  @override
  String get retakePersonalityTest => 'Refaire le test personnalité';

  @override
  String get retakePersonalityTestDesc => 'Redécouvrez votre profil';

  @override
  String get retakeRhythmTest => 'Refaire le test de rythme';

  @override
  String get retakeRhythmTestDesc => 'Reconfigurez votre horloge';

  @override
  String get retry => 'Réessayer';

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
  String get rhythmA2_1 => 'Beaucoup de fatigue';

  @override
  String get rhythmA2_2 => 'Pas mal de fatigue';

  @override
  String get rhythmA2_3 => 'Un peu de fatigue';

  @override
  String get rhythmA2_4 => 'Aucune fatigue';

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
  String get rhythmA5_1 => 'Clairement du matin';

  @override
  String get rhythmA5_2 => 'Plutôt du matin';

  @override
  String get rhythmA5_3 => 'Plutôt du soir';

  @override
  String get rhythmA5_4 => 'Clairement du soir';

  @override
  String get rhythmAnalyzing => 'Analyse du rythme...';

  @override
  String get rhythmBenefit1 => 'Tâche adaptée au moment';

  @override
  String get rhythmBenefit2 => 'Moins de fatigue décisionnelle';

  @override
  String get rhythmBenefit3 => 'Personnalisation hebdomadaire';

  @override
  String get rhythmChronoEvening => 'Profil du soir (Hibou)';

  @override
  String get rhythmChronoIntermediate => 'Profil intermédiaire (Équilibré)';

  @override
  String get rhythmChronoMorning => 'Profil du matin (Alouette)';

  @override
  String get rhythmDisclaimer =>
      'Résultats non définitifs, s\'adaptent avec le temps.';

  @override
  String get rhythmEnergyHint => 'Sport, activité physique';

  @override
  String get rhythmFocusHint => 'Travail mental, analyse, étude';

  @override
  String get rhythmHabitSuggestionTitle => 'Créneaux recommandés :';

  @override
  String get rhythmLightHint => 'Emails, réseaux, petites tâches';

  @override
  String get rhythmQ1 =>
      'Si cela ne dépendait que de vous et que rien n\'était prévu le lendemain, à quelle heure vous lèveriez-vous ?';

  @override
  String get rhythmQ2 =>
      'Quel niveau de fatigue ressentez-vous d\'habitude pendant la première demi-heure après le réveil ?';

  @override
  String get rhythmQ3 =>
      'Votre soirée est libre et rien n\'est prévu le lendemain. À quelle heure iriez-vous vous coucher ?';

  @override
  String get rhythmQ4 => 'Moment de pic d\'énergie ?';

  @override
  String get rhythmQ5 => 'Êtes-vous plutôt matin ou soir ?';

  @override
  String get rhythmReflectionHint => 'Journal, lecture, détente';

  @override
  String get rhythmResultGotIt => 'Compris, c\'est parti';

  @override
  String get rhythmResultSubtitle => 'Planning basé sur votre rythme naturel.';

  @override
  String get rhythmResultTitle => 'Votre horloge biologique';

  @override
  String get rhythmTeaserCta => 'Voir les offres';

  @override
  String get rhythmTeaserSkip => 'Passer';

  @override
  String get rhythmTeaserSubtitle => 'Placez vos habitudes au bon moment.';

  @override
  String get rhythmTeaserTitle =>
      'Optimisez vos habitudes via votre horloge bio';

  @override
  String get rhythmWindowEnergy => 'Temps d\'Énergie';

  @override
  String get rhythmWindowEnergyDesc => 'Mouvement, action, sport';

  @override
  String get rhythmWindowFocus => 'Temps de Focus';

  @override
  String get rhythmWindowFocusDesc => 'Clarté, étude, analyse';

  @override
  String get rhythmWindowLight => 'Temps Léger';

  @override
  String get rhythmWindowLightDesc => 'Faible effort, petites tâches';

  @override
  String get rhythmWindowNoProfileHint =>
      'Faites le test pour des suggestions personnalisées';

  @override
  String get rhythmWindowReflection => 'Temps de Réflexion';

  @override
  String get rhythmWindowReflectionDesc => 'Journal, méditation, bilan';

  @override
  String get rhythmWindowStepSubtitle => 'Quand pratiquer cette habitude ?';

  @override
  String get rhythmWindowStepTitle => 'Meilleur créneau';

  @override
  String get roomFabLabel => 'Salle';

  @override
  String get roomMembersLabel => 'MEMBRES DE LA SALLE';

  @override
  String get roomNameHint => 'Ex : Équipe Routine Matinale';

  @override
  String get roomNameLabel => 'Nom de la salle';

  @override
  String get roomNotFoundError => 'Aucune salle avec ce code';

  @override
  String get roomSummaryHeader => 'RÉSUMÉ DE LA SALLE';

  @override
  String get roundCorners => 'Coins arrondis';

  @override
  String ruleEnteredDurationAtLeast(Object target) {
    return 'Règle : Durée ≥ $target';
  }

  @override
  String ruleEnteredDurationAtMost(Object target) {
    return 'Règle : Durée ≤ $target';
  }

  @override
  String ruleEnteredDurationExactly(Object target) {
    return 'Règle : Durée = $target';
  }

  @override
  String ruleEnteredValueAtLeast(Object target) {
    return 'Règle : Valeur ≥ $target';
  }

  @override
  String ruleEnteredValueAtMost(Object target) {
    return 'Règle : Valeur ≤ $target';
  }

  @override
  String ruleEnteredValueExactly(Object target) {
    return 'Règle : Valeur = $target';
  }

  @override
  String get runningLabel => 'EN COURS';

  @override
  String get saturdayShort => 'Sam';

  @override
  String get save => 'Enregistrer';

  @override
  String get saveButton => 'Enregistrer';

  @override
  String get saveChanges => 'Enregistrer les modifications';

  @override
  String get saveEntry => 'Enregistrer l\'entrée';

  @override
  String get saveError => 'Erreur lors de l\'enregistrement';

  @override
  String get saved => 'Enregistré';

  @override
  String get saving => 'Enregistrement...';

  @override
  String get savingsBudgetPlan => 'Épargne / Budget';

  @override
  String get scheduleHabit => 'Réglez le planning';

  @override
  String get scheduleLabel => 'Planning';

  @override
  String get schedulingOptions => 'Options de planning';

  @override
  String get seconds => 'Secondes';

  @override
  String get seeFullSubscriptionInfo => 'Voir infos d\'abonnement';

  @override
  String get select => 'Sélectionner';

  @override
  String get selectAll => 'Tout sélectionner';

  @override
  String get selectAtLeastOneDay => 'Sélectionnez au moins un jour';

  @override
  String get selectCategory => 'Choisir catégorie';

  @override
  String get selectDate => 'Choisir date';

  @override
  String get selectDay => 'Choisir jour';

  @override
  String get selectDuration => 'Choisir durée';

  @override
  String get selectEmoji => 'Choisir émoji';

  @override
  String get selectEndDate => 'Choisir date de fin';

  @override
  String get selectFrequency => 'Choisir fréquence';

  @override
  String get selectHabitLabel => 'Choisir habitude';

  @override
  String get selectHabitType => 'Choisir type';

  @override
  String get selectHabitsToAdd => 'Habitudes à ajouter :';

  @override
  String get selectMonthTooltip => 'Choisir mois';

  @override
  String get selectReason => 'Choisir raison';

  @override
  String get selectReasonDesc => 'Qu\'est-ce qui a influé sur votre humeur ?';

  @override
  String get selectReportType => 'Type de rapport :';

  @override
  String get selectSubEmotion => 'Sous-émotion';

  @override
  String get selectSubEmotionDesc => 'Précisez votre émotion';

  @override
  String get selectTime => 'Choisir l\'heure';

  @override
  String get selectYourCurrentMood => 'Humeur actuelle';

  @override
  String get selectYourMood => 'Votre humeur';

  @override
  String selectedDaysOfMonth(Object sorted) {
    return 'Jours $sorted du mois';
  }

  @override
  String get send => 'Envoyer';

  @override
  String get sendBackward => 'Envoyer en arrière';

  @override
  String get setAsTodayFocus => 'Objectif du jour';

  @override
  String get setVisionTimeline => 'Chronologie de la vision';

  @override
  String get settings => 'Paramètres';

  @override
  String get shareAsLink => 'Partager lien';

  @override
  String get shareBoard => 'Partager tableau';

  @override
  String get shareButton => 'Partager';

  @override
  String get shareDashboard => 'Partager tableau';

  @override
  String get shareInviteCodeMessage => 'Code à partager :';

  @override
  String get shareLinkCopied => 'Lien copié !';

  @override
  String get shareNoteHint => 'Partagez vos pensées...';

  @override
  String get shareNoteTitle => 'Partager Note';

  @override
  String get shareNoteTooltip => 'Partager Note';

  @override
  String get shareVision => 'Partager vision';

  @override
  String get showProgress => 'Voir progrès';

  @override
  String get showText => 'Voir textes';

  @override
  String get shuffle => 'Mélanger';

  @override
  String get signInFailed => 'Échec connexion.';

  @override
  String get signInToSaveData => 'Se connecter pour sauvegarder';

  @override
  String get signInWithGoogle => 'Google Connect';

  @override
  String get signInWithGoogleButton => 'Se connecter avec Google';

  @override
  String get signInWithGoogleDesc => 'Liez Google pour remplir le profil.';

  @override
  String get signInWithGoogleTitle => 'Connexion Google';

  @override
  String get signOut => 'Déconnexion';

  @override
  String get signOutConfirmation => 'Voulez-vous vous déconnecter ?';

  @override
  String get simpleHabit => 'Habitude simple';

  @override
  String get simpleHabitColorSubtitle => 'Couleur de l\'habitude';

  @override
  String get simpleHabitColorTitle => 'Choisir couleur';

  @override
  String get simpleHabitEmojiSubtitle => 'Rendez l\'habitude fun !';

  @override
  String get simpleHabitEmojiTitle => 'Choisir émoji';

  @override
  String get simpleHabitFrequencySubtitle => 'Fixez vos buts';

  @override
  String get simpleHabitFrequencyTitle => 'Fréquence ?';

  @override
  String get simpleHabitMonthDaysSubtitle => 'Jours actifs';

  @override
  String get simpleHabitMonthDaysTitle => 'Quels jours du mois ?';

  @override
  String get simpleHabitNameSubtitle => 'Quelle habitude ?';

  @override
  String get simpleHabitNameTitle => 'Nommez-la';

  @override
  String get simpleHabitPeriodicSubtitle => 'Intervalle';

  @override
  String get simpleHabitPeriodicTitle => 'Combien de jours ?';

  @override
  String get simpleHabitPreviewSubtitle => 'Tout est bon ?';

  @override
  String get simpleHabitPreviewTitle => 'Voici votre habitude';

  @override
  String get simpleHabitReminderSubtitle => 'Ne l\'oubliez pas';

  @override
  String get simpleHabitReminderTitle => 'Rappel ?';

  @override
  String get simpleHabitStartDateSubtitle => 'Départ';

  @override
  String get simpleHabitStartDateTitle => 'Quand commencer ?';

  @override
  String get simpleHabitSubtitle => 'Créer vite';

  @override
  String get simpleHabitTargetOne => 'Habitude simple (but = 1)';

  @override
  String get simpleHabitTitle => 'Habitude simple';

  @override
  String get simpleHabitTypeDescription => 'Pour le quotidien. Fait ou non.';

  @override
  String get simpleHabitWeekdaysSubtitle => 'Jours actifs';

  @override
  String get simpleHabitWeekdaysTitle => 'Quels jours ?';

  @override
  String get simpleHabitWizardDesc => 'Je vous guide pas à pas.';

  @override
  String get simpleHabitWizardTitle => 'Prêt pour une habitude ?';

  @override
  String get simpleTypeShort => 'Simple';

  @override
  String get skip => 'Passer';

  @override
  String get skipOnboarding => 'Passer';

  @override
  String get skipTest => 'Passer test';

  @override
  String get social => 'Social';

  @override
  String get socialFeaturesGuestMessage =>
      'Connectez-vous pour créer des salles.';

  @override
  String get socialFeaturesTitle => 'Fonctions Sociales';

  @override
  String get socialFeedTitle => 'Flux';

  @override
  String get socialRoomsTitle => 'Salons Sociaux';

  @override
  String get softCloud => 'Nuage Doux';

  @override
  String get softCloudDesc => 'Doux comme un nuage';

  @override
  String get softPeach => 'Pêche Douce';

  @override
  String get softPeachDesc => 'Tons pêche & crème';

  @override
  String get sound => 'Son';

  @override
  String get soundAlerts => 'Alertes sonores';

  @override
  String get soundSubtitle => 'Son avec notifications';

  @override
  String get specificDaysOfMonth => 'Jours du mois';

  @override
  String get specificDaysOfWeek => 'Jours de la semaine';

  @override
  String get specificDaysOfYear => 'Jours de l\'année';

  @override
  String get spendingAdvisorNoBudget => 'Fixez un budget.';

  @override
  String get spendingAdvisorOnTrack => 'Parfait !';

  @override
  String get spendingAdvisorOverBudget => 'Budget dépassé.';

  @override
  String spendingAdvisorSafe(Object amount) {
    return '$amount par jour possible.';
  }

  @override
  String get spendingAdvisorTitle => 'Conseiller dépenses';

  @override
  String spendingAdvisorWarning(Object amount) {
    return 'Réduire de $amount par jour.';
  }

  @override
  String spendingLessThanDailyAvg(Object amount) {
    return 'Bravo ! -$amount / moyenne.';
  }

  @override
  String spendingMoreThanDailyAvg(Object amount) {
    return 'Attention ! +$amount / moyenne.';
  }

  @override
  String get spin => 'TOURNER';

  @override
  String get spinAgain => 'Rejouer';

  @override
  String get start => 'Démarrer';

  @override
  String get startDate => 'Date de début';

  @override
  String get startDateLabel => 'Début';

  @override
  String get startDayLabel => 'Jour de début (1-365)';

  @override
  String get startJourney => 'C\'est parti';

  @override
  String get startTest => 'Démarrer test';

  @override
  String get startTestDesc => 'Test pour suggestions personnalisées.';

  @override
  String get startTestTitle => 'Faire le test ?';

  @override
  String get startTime => 'Heure début';

  @override
  String get startTrackingFinances => 'Suivez vos finances.';

  @override
  String get startTrackingMood => 'Suivez votre humeur.';

  @override
  String get startsOn => 'Commence le';

  @override
  String get statsActiveDays => 'Jours actifs';

  @override
  String get statusLabel => 'Statut';

  @override
  String get step => 'Étape';

  @override
  String stepOf(Object current, Object total) {
    return 'Étape $current / $total';
  }

  @override
  String get steps => 'Étapes';

  @override
  String get stopwatchLabel => 'CHRONO';

  @override
  String streakDays(Object count) {
    return '$count jours';
  }

  @override
  String get streakIndicator => 'Série';

  @override
  String get streakIndicatorDesc => 'Effets visuels';

  @override
  String get subEmotionAmazing => 'Incroyable';

  @override
  String get subEmotionAngry => 'Colère';

  @override
  String get subEmotionAnxious => 'Anxieux';

  @override
  String get subEmotionBlessed => 'Béni';

  @override
  String get subEmotionBored => 'Ennui';

  @override
  String get subEmotionCalm => 'Calme';

  @override
  String get subEmotionCheerful => 'Joyeux';

  @override
  String get subEmotionConfident => 'Confiant';

  @override
  String get subEmotionConfused => 'Confus';

  @override
  String get subEmotionDemoralized => 'Démoralisé';

  @override
  String get subEmotionDetermined => 'Déterminé';

  @override
  String get subEmotionDistracted => 'Distrait';

  @override
  String get subEmotionDrained => 'Épuisé';

  @override
  String get subEmotionEmpty => 'Vide';

  @override
  String get subEmotionEnergetic => 'Énergique';

  @override
  String get subEmotionEnthusiastic => 'Enthousiaste';

  @override
  String get subEmotionEuphoric => 'Euphorique';

  @override
  String get subEmotionExcited => 'Excité';

  @override
  String get subEmotionExhausted => 'Éreinté';

  @override
  String get subEmotionGrateful => 'Reconnaissant';

  @override
  String get subEmotionGuilty => 'Coupable';

  @override
  String get subEmotionHappy => 'Heureux';

  @override
  String get subEmotionHelpless => 'Impuissant';

  @override
  String get subEmotionHopeful => 'Espoir';

  @override
  String get subEmotionHopeless => 'Désespéré';

  @override
  String get subEmotionHurt => 'Blessé';

  @override
  String get subEmotionIndecisive => 'Indécis';

  @override
  String get subEmotionInsecure => 'Incertain';

  @override
  String get subEmotionLonely => 'Seul';

  @override
  String get subEmotionLoving => 'Aimant';

  @override
  String get subEmotionMotivated => 'Motivé';

  @override
  String get subEmotionNumb => 'Insensible';

  @override
  String get subEmotionOrdinary => 'Ordinaire';

  @override
  String get subEmotionOverwhelmed => 'Submergé';

  @override
  String get subEmotionPeaceful => 'Paisible';

  @override
  String get subEmotionProud => 'Fier';

  @override
  String get subEmotionRegretful => 'Regret';

  @override
  String get subEmotionSad => 'Triste';

  @override
  String get subEmotionSelection => 'Précisez le sentiment';

  @override
  String get subEmotionStressed => 'Stressé';

  @override
  String get subEmotionTired => 'Fatigué';

  @override
  String get subEmotionUnstoppable => 'Inarrêtable';

  @override
  String get subscribeToEnjoyPremium => 'Abonnez-vous à Mira Plus';

  @override
  String get subscription => 'Abonnement';

  @override
  String get subscriptionDetails => 'Détails abonnement';

  @override
  String subtaskIndex(Object index) {
    return 'Sous-tâche $index';
  }

  @override
  String get subtasks => 'Sous-tâches';

  @override
  String get subtasksTitle => 'Sous-tâches';

  @override
  String get subtasksType => 'Sous-tâches';

  @override
  String get subtasksTypeDesc => 'Multi-tâches';

  @override
  String get success => 'Succès';

  @override
  String get successfulDayLegend => 'Jour réussi';

  @override
  String successfulDaysCount(Object count) {
    return '$count jours réussis';
  }

  @override
  String get sundayShort => 'Dim';

  @override
  String get systemInfo => 'Infos système';

  @override
  String get systemTheme => 'Thème système';

  @override
  String get tapFabToCreate => 'Appuyez sur +';

  @override
  String get tapSpinToStart => 'Appuyez pour tourner';

  @override
  String get tapToPickImage => 'Choisir image';

  @override
  String get target => 'Objectif';

  @override
  String get targetDurationMinutes => 'But (min)';

  @override
  String targetShort(Object value) {
    return 'But : $value';
  }

  @override
  String get targetType => 'Type d\'objectif';

  @override
  String get targetValue => 'Valeur cible';

  @override
  String get targetValueLabel => 'Valeur cible';

  @override
  String get taskAdded => 'Tâche ajoutée';

  @override
  String taskAddedSnackbar(Object title) {
    return '$title ajoutée ! ✅';
  }

  @override
  String get taskCompleted => 'Terminé';

  @override
  String taskDeletedMessage(Object title) {
    return 'Tâche supprimée : $title';
  }

  @override
  String get taskDescription => 'Description (optionnel)';

  @override
  String get taskPending => 'En attente';

  @override
  String get taskTitle => 'Titre tâche';

  @override
  String get taskTitleRequired => 'Titre obligatoire';

  @override
  String get tellMeYourDream => 'Racontez votre rêve.';

  @override
  String get tellUsMore => 'Dites-en plus';

  @override
  String get templateDetailsNotFound => 'Modèle introuvable';

  @override
  String get templatesTabManual => 'Manuel';

  @override
  String get templatesTabReady => 'Prêt';

  @override
  String get testsSection => 'Tests';

  @override
  String get textLabel => 'Texte';

  @override
  String get theWinnerIs => 'Gagnant :';

  @override
  String get theme => 'Thème';

  @override
  String get themeAbyss => 'Abysse';

  @override
  String get themeAbyssDesc => 'Sombre & sophistiqué';

  @override
  String get themeBlush => 'Blush';

  @override
  String get themeBlushDesc => 'Doux & féminin';

  @override
  String get themeCotton => 'Cotton';

  @override
  String get themeCottonDesc => 'Neutre & chaud';

  @override
  String get themeCream => 'Crème';

  @override
  String get themeCreamDesc => 'Chaud & doux';

  @override
  String get themeCrimson => 'Crimson';

  @override
  String get themeCrimsonDesc => 'Audacieux & passionné';

  @override
  String get themeDetails => 'Détails thème';

  @override
  String get themeForest => 'Forêt';

  @override
  String get themeForestDesc => 'Riche & organique';

  @override
  String get themeLavender => 'Lavender';

  @override
  String get themeLavenderDesc => 'Calme & onirique';

  @override
  String get themeMatcha => 'Matcha';

  @override
  String get themeMatchaDesc => 'Vert frais';

  @override
  String get themeMauve => 'Mauve';

  @override
  String get themeMauveDesc => 'Élégant & romantique';

  @override
  String get themeMidnight => 'Midnight';

  @override
  String get themeMidnightDesc => 'Profond & mystérieux';

  @override
  String get themeOcean => 'Ocean';

  @override
  String get themeOceanDesc => 'Profond & serein';

  @override
  String get themeRose => 'Rose';

  @override
  String get themeRoseDesc => 'Doux & chaud';

  @override
  String get themeSelection => 'Choisir thème';

  @override
  String get themeSky => 'Sky';

  @override
  String get themeSkyDesc => 'Léger & frais';

  @override
  String get themeSlate => 'Slate';

  @override
  String get themeSlateDesc => 'Moderne & frais';

  @override
  String get themeSunset => 'Sunset';

  @override
  String get themeSunsetDesc => 'Chaud & doré';

  @override
  String get themeVintageRed => 'Rouge Vintage';

  @override
  String get themeVintageRedDesc => 'Rouge classique';

  @override
  String get thisFeatureIsPremium => 'Premium uniquement';

  @override
  String get thisMonth => 'Ce mois';

  @override
  String get thisWeek => 'Cette semaine';

  @override
  String get thisYear => 'Cette année';

  @override
  String get thursdayShort => 'Jeu';

  @override
  String get timer => 'Minuteur';

  @override
  String get timerCreateTimerHabitFirst => 'Créez une habitude minuteur.';

  @override
  String get timerDescription => 'Suivi temporel';

  @override
  String get timerExample => 'Faire 30 min de sport';

  @override
  String get timerHabitLabel => 'Habitude minuteur';

  @override
  String get timerPause => 'Pause';

  @override
  String timerPendingDurationLabel(Object duration) {
    return 'Reste : $duration';
  }

  @override
  String timerPendingLabel(Object duration) {
    return 'Attente : $duration';
  }

  @override
  String get timerPomodoroBreakPhase => 'Pause';

  @override
  String timerPomodoroCompletedWork(Object count) {
    return 'Cycles : $count';
  }

  @override
  String get timerPomodoroLongBreakIntervalLabel => 'Cycle pause longue';

  @override
  String get timerPomodoroLongBreakMinutesLabel => 'Pause longue (min)';

  @override
  String get timerPomodoroSettings => 'Réglages Pomodoro';

  @override
  String get timerPomodoroShortBreakMinutesLabel => 'Pause courte (min)';

  @override
  String get timerPomodoroSkipPhase => 'Passer phase';

  @override
  String get timerPomodoroWorkMinutesLabel => 'Travail (min)';

  @override
  String get timerPomodoroWorkPhase => 'Travail';

  @override
  String get timerQuickPresets => 'Préréglages';

  @override
  String get timerResume => 'Reprendre';

  @override
  String get timerSaveDurationTitle => 'Sauver durée';

  @override
  String get timerSaveSessionTitle => 'Sauver session';

  @override
  String get timerSessionAlreadySaved => 'Session déjà sauvée';

  @override
  String get timerSetDurationFirst => 'Réglez la durée';

  @override
  String get timerSettings => 'Réglages minuteur';

  @override
  String get timerStop => 'Stop';

  @override
  String get timerTabCountdown => 'Rebours';

  @override
  String get timerTabPomodoro => 'Pomodoro';

  @override
  String get timerTabStopwatch => 'Chrono';

  @override
  String get timerTracking => 'Suivi minuteur';

  @override
  String get timerType => 'Minuteur';

  @override
  String get times => 'fois';

  @override
  String get timezone => 'Fuseau horaire';

  @override
  String get titleHint => 'Ex : Courses, Freelance...';

  @override
  String get titleOptional => 'Titre (optionnel)';

  @override
  String get today => 'Aujourd\'hui';

  @override
  String get todaysHabits => 'Habitudes du jour';

  @override
  String get tokenEarnedSuccess => '+1 jeton ! 🎉';

  @override
  String get tomorrow => 'Demain';

  @override
  String get topCategories => 'Top catégories';

  @override
  String get totalDuration => 'Durée totale';

  @override
  String get totalEntries => 'Total entrées';

  @override
  String get totalMembersLabel => 'Total membres';

  @override
  String get totalProgress => 'Progrès total';

  @override
  String get totalSuccessfulDays => 'Jours réussis';

  @override
  String get totalUnsuccessfulDays => 'Jours échoués';

  @override
  String get trackEarnings => 'Suivez vos gains';

  @override
  String get trackSpending => 'Suivez vos dépenses';

  @override
  String get trends => 'Tendances';

  @override
  String get trialCancelEffect => 'Pas de débit immédiat si annulation.';

  @override
  String get trialInfo => '14 jours d\'essai gratuit.';

  @override
  String get tuesdayShort => 'Mar';

  @override
  String get typeEmoji => 'Tapez un émoji';

  @override
  String get typeEmojiHint => 'Émoji du clavier';

  @override
  String get typeLabel => 'Type';

  @override
  String get typeNotChangeable => 'Type non modifiable';

  @override
  String get unassignLinkedDailyTasks => 'Délier tâches quotidiennes';

  @override
  String get unassignLinkedHabits => 'Délier habitudes';

  @override
  String get undo => 'Annuler';

  @override
  String get uninterruptedUsage => 'Usage sans coupure';

  @override
  String get unit => 'Unité';

  @override
  String get unitAdet => 'pièce';

  @override
  String get unitAdim => 'pas';

  @override
  String get unitBardak => 'verre';

  @override
  String get unitHint => 'Unité (verre, pas...)';

  @override
  String get unitKalori => 'cal';

  @override
  String get unitKez => 'fois';

  @override
  String get unitKm => 'km';

  @override
  String get unitLitre => 'litre';

  @override
  String get unitSayfa => 'page';

  @override
  String get unknownList => 'Liste inconnue';

  @override
  String get unlimitedDataStorage => 'Stockage illimité';

  @override
  String get unlistedItems => 'Non listés';

  @override
  String get unlockAllFeatures => 'Débloquez tout.';

  @override
  String get unnamedBackup => 'Sans nom';

  @override
  String get update => 'Mise à jour';

  @override
  String get usePlayStoreToManage => 'Gérez via le Play Store.';

  @override
  String get validity => 'Validité';

  @override
  String get valueLabel => 'Valeur';

  @override
  String get vibration => 'Vibration';

  @override
  String get vibrationSubtitle => 'Vibreur avec notifications';

  @override
  String get viewInvoicesOnPlayStore => 'Voir factures sur Play Store';

  @override
  String get vision => 'Vision';

  @override
  String visionAutoDurationInfo(Object day) {
    return 'Utilisera le dernier jour : $day.';
  }

  @override
  String get visionBoard => 'Tableau de Vision';

  @override
  String get visionBoardDesc => 'Organisez vos buts et suivez votre voyage';

  @override
  String get visionBoardViewTooltip => 'Vue tableau';

  @override
  String get visionCreateTitle => 'Créer Vision';

  @override
  String get visionDurationDaysLabel => 'Durée (jours)';

  @override
  String get visionDurationNote =>
      'Note : La durée sera ajustée si le jour de fin dépasse.';

  @override
  String get visionEditTitle => 'Modifier Vision';

  @override
  String get visionEmptyDescription => 'Visualisez vos buts pour les réaliser.';

  @override
  String get visionEndDayInvalid => 'Jour entre 1 et 365';

  @override
  String get visionEndDayLess => 'Fin après début';

  @override
  String get visionEndDayQuestion => 'Jour de fin ?';

  @override
  String get visionEndDayRequired => 'Entrez le jour de fin';

  @override
  String get visionFreeformTooltip => 'Tableau libre';

  @override
  String get visionNoEndDurationInfo =>
      'Sans fin définie, la vision sera ouverte.';

  @override
  String get visionPlural => 'Visions';

  @override
  String get visionSettingsTooltip => 'Réglages tableau';

  @override
  String get visionStartDayInvalid => 'Début entre 1 et 365';

  @override
  String get visionStartDayQuestion => 'Jour de début ?';

  @override
  String get visionStartFailed => 'Échec démarrage.';

  @override
  String get visionStartLabel => 'Début vision : ';

  @override
  String visionStartedMessage(Object title) {
    return 'Vision lancée : $title';
  }

  @override
  String get visionTasks => 'Tâches vision';

  @override
  String get visual => 'Visuel';

  @override
  String get warmJournal => 'Journal Chaleureux';

  @override
  String get warmJournalDesc => 'Journal & humeur';

  @override
  String get watchAdForToken => 'Pub (+1 Jeton)';

  @override
  String get wednesdayShort => 'Mer';

  @override
  String get weekDaysShort => 'Lun,Mar,Mer,Jeu,Ven,Sam,Dim';

  @override
  String get weekdaysShortFri => 'Ven';

  @override
  String get weekdaysShortMon => 'Lun';

  @override
  String get weekdaysShortSat => 'Sam';

  @override
  String get weekdaysShortSun => 'Dim';

  @override
  String get weekdaysShortThu => 'Jeu';

  @override
  String get weekdaysShortTue => 'Mar';

  @override
  String get weekdaysShortWed => 'Mer';

  @override
  String get weekly => 'Hebdomadaire';

  @override
  String get weeklyDesc => 'Certains jours de la semaine';

  @override
  String get weeklyEmailSummary => 'Résumé e-mail hebdo';

  @override
  String get weeklyProgress => 'Progrès hebdo';

  @override
  String get weeklyReportsTitle => 'Rapports Hebdo';

  @override
  String get weeklySchedule => 'Hebdomadaire';

  @override
  String get weeklySummaryEmail => 'E-mail de résumé hebdo';

  @override
  String get whatHappensIfCancel => 'Quid si j\'annule ?';

  @override
  String get whatsTheCause => 'Quelle en est la cause ?';

  @override
  String get wheelOfFortuneDescription => 'Écrivez et tournez';

  @override
  String get wheelOfFortuneTitle => 'Roue de la fortune';

  @override
  String get whichDays => 'Quels jours';

  @override
  String get whichDaysActive => 'Jours actifs ?';

  @override
  String get whichEmotionsExpress =>
      'Quelles émotions expriment le mieux\nce que vous ressentez ?';

  @override
  String get whichMonthDays => 'Jours du mois ?';

  @override
  String get whichWeekdays => 'Jours semaine ?';

  @override
  String get whichYearDays => 'Jours année ?';

  @override
  String get whyDoYouFeelThisWay =>
      'Pour quelle raison vous\nsentez-vous ainsi ?';

  @override
  String get wizardFinish => 'Terminer';

  @override
  String get wizardNext => 'Suivant';

  @override
  String get wizardOptional => 'Facultatif';

  @override
  String get wizardSkip => 'Passer';

  @override
  String get worldTheme => 'Monde';

  @override
  String get worldThemeDesc => 'Harmonie des couleurs';

  @override
  String get writeMessage => 'Écrire un message...';

  @override
  String xpEarned(Object amount) {
    return '$amount XP gagnés';
  }

  @override
  String xpProgressSummary(Object current, Object toNext, Object total) {
    return '$current / $total XP • $toNext XP restants';
  }

  @override
  String xpToNextLevel(Object toNext) {
    return 'jusqu\'au niveau suivant';
  }

  @override
  String get yearly => 'Annuel';

  @override
  String get yearlyProgress => 'Progrès annuel';

  @override
  String get yesNoDescription => 'Suivi simple oui/non';

  @override
  String get yesNoExample => 'Ai-je médité ?';

  @override
  String get yesNoType => 'Oui/Non';

  @override
  String get yesterday => 'Hier';

  @override
  String get youLabel => 'Vous';

  @override
  String get yourCharacterType => 'Votre profil';

  @override
  String get yourEmail => 'Votre e-mail';

  @override
  String get yourEmailAddress => 'Votre adresse e-mail';

  @override
  String get yourMoodToday => 'Votre humeur du jour';

  @override
  String get activeGoal => 'Objectif actif';

  @override
  String get goals => 'Objectifs';

  @override
  String todayStepsCount(Object count) {
    return 'Étapes du jour : $count';
  }

  @override
  String todayTasksCount(Object count) {
    return 'Tâches du jour : $count';
  }

  @override
  String percentCompleted(Object percent) {
    return '$percent % accompli';
  }

  @override
  String get goalSummary => 'Résumé de l\'objectif';

  @override
  String get goToGoal => 'Aller à l\'objectif';

  @override
  String get viewAllGoals => 'Voir tous les objectifs';

  @override
  String get todaySteps => 'Étapes du jour';

  @override
  String get todayStepsDone => 'Vous avez terminé vos étapes du jour ! 🌟';

  @override
  String get linkedHabits => 'Habitudes associées';

  @override
  String get oneTimeTasks => 'Tâches ponctuelles';

  @override
  String get addSmallStep => 'Ajoutez une petite étape pour cet objectif';

  @override
  String get addSmallStepSubtitle =>
      'Définissez une action quotidienne qui vous rapproche de votre objectif';

  @override
  String get createNewHabit => 'Créer une nouvelle habitude';

  @override
  String get createNewHabitSubtitle =>
      'Mettez en place une nouvelle routine au service de cet objectif';

  @override
  String get linkExistingHabit => 'Associer une habitude existante';

  @override
  String get linkExistingHabitSubtitle =>
      'Ajoutez à cet objectif une habitude que vous suivez déjà';

  @override
  String get skipForNow => 'Passer pour l\'instant';

  @override
  String get noLinkedHabits => 'Aucune habitude associée pour l\'instant';

  @override
  String get addHabitStep => 'Ajouter une habitude';

  @override
  String get selectHabitsToLink => 'Sélectionner les habitudes à associer';

  @override
  String get setGoal => 'Définir un objectif';

  @override
  String get swipeGoalsHint => 'Balayez pour changer';

  @override
  String get notebookTapToOpen => 'Appuyer pour ouvrir';

  @override
  String get closeNotebookCover => 'Fermer la couverture';

  @override
  String get editDailyTask => 'Modifier la tâche';

  @override
  String get deleteDailyTask => 'Supprimer la tâche';
}
