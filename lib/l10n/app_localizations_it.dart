// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get onboardingPlanLocal =>
      'Un piano iniziale basato sulle tue risposte';

  @override
  String get onboardingPlanAi =>
      'Un piano assistito dall\'IA basato sulle tue risposte';

  @override
  String get onboardingPlanAdvice => 'La tua guida per la prima settimana';

  @override
  String get onboardingPlanReason => 'Perché te lo suggeriamo?';

  @override
  String get onboardingPlanChooseOne =>
      'Inizia con una sola per la prima settimana. Aggiungine altre man mano che scopri cosa fa per te.';

  @override
  String get onboardingPlanSaveError =>
      'Non siamo riusciti a salvare le tue abitudini. Le tue selezioni sono ancora qui; riprova.';

  @override
  String get onboardingStoryWelcomeTitle =>
      'Un po\' più te.\nUn ritmo tutto tuo.';

  @override
  String get onboardingStoryWelcomeBody =>
      'Conosciamoci meglio. Con Mira trasforma i tuoi obiettivi in piccole abitudini, pianifica la giornata e presta attenzione a come ti senti.';

  @override
  String get onboardingStoryNote => '12 domande brevi · Al tuo ritmo';

  @override
  String get onboardingStoryVisionTitle => 'Fai spazio ai tuoi sogni.';

  @override
  String get onboardingStoryVisionBody =>
      'Riunisci gli obiettivi che ti ispirano nella tua Vision Board.';

  @override
  String get onboardingStoryRoutineTitle =>
      'Piccoli passi, progressi ogni giorno.';

  @override
  String get onboardingStoryRoutineBody =>
      'Lascia che le tue abitudini e il tuo piano settimanale facciano spazio a ciò che conta per te.';

  @override
  String get onboardingStoryBalanceTitle => 'Ascoltati.';

  @override
  String get onboardingStoryBalanceBody =>
      'Monitora il tuo umore e nota i momenti che ti fanno stare bene.';

  @override
  String get onboardingStoryConnectionTitle => 'Crescere insieme.';

  @override
  String get onboardingStoryConnectionBody =>
      'Condividi i tuoi obiettivi nelle stanze e incoraggiatevi a vicenda lungo il percorso.';

  @override
  String get onboardingStoryAnswerHint => 'Quanto ti rispecchia?';

  @override
  String get onboardingStoryResult => 'Scopri il mio profilo';

  @override
  String get onboardingStoryLoading =>
      'Stiamo trasformando le tue risposte in suggerimenti personali…';

  @override
  String get onboardingStoryError =>
      'Al momento non siamo riusciti a preparare i tuoi suggerimenti. Le tue risposte sono ancora qui; riprova.';

  @override
  String get about => 'Informazioni';

  @override
  String get account => 'Account';

  @override
  String get achievements => 'Obiettivi';

  @override
  String get active => 'Attivo';

  @override
  String get activeDays => 'Giorni attivi';

  @override
  String get adFreeExperience => 'Esperienza senza pubblicità';

  @override
  String get add => 'Aggiungi';

  @override
  String get addDate => 'Aggiungi data';

  @override
  String get addEvent => 'Aggiungi evento';

  @override
  String get addFabTooltip => 'Aggiungi';

  @override
  String get addFirstTransaction => 'Aggiungi prima transazione';

  @override
  String get addHabit => 'Aggiungi abitudine';

  @override
  String get addHabitToRoomPrompt =>
      'Aggiungi un\'abitudine alla stanza con il pulsante +!';

  @override
  String get addImage => 'Aggiungi immagine';

  @override
  String get addMoodNoteHint =>
      'Aggiungi una nota per ricordare\nquesta sensazione o questo momento';

  @override
  String get addNew => 'Aggiungi nuovo';

  @override
  String get addNewHabit => 'Aggiungi nuova abitudine';

  @override
  String get addOptionHint => 'Aggiungi opzione...';

  @override
  String get addOptionsToStart => 'Aggiungi opzioni per iniziare';

  @override
  String get addRoomButton => 'Aggiungi stanza';

  @override
  String get addSpecialDays => 'Aggiungi giorni speciali';

  @override
  String get addSubtask => 'Aggiungi sotto-attività';

  @override
  String get addTask => 'Aggiungi compito';

  @override
  String get addText => 'Aggiungi testo';

  @override
  String get addToList => 'Aggiungi alla lista';

  @override
  String addedToRoomSnackbar(Object title) {
    return '$title aggiunto alla stanza! 🎯';
  }

  @override
  String get advancedAnalysis => 'Analisi avanzata';

  @override
  String get advancedAnalysisAndReports => 'Analisi e report avanzati';

  @override
  String get advancedHabit => 'Hábito avanzado';

  @override
  String get advancedHabitSubtitle =>
      'Premium • Crea abitudine con impostazioni dettagliate';

  @override
  String get advancedHabitTitle => 'Abitudine avanzata';

  @override
  String get advancedHabitTypeDescription =>
      'Obiettivi numerici, timer e monitoraggio dettagliato.';

  @override
  String get advancedTimer => 'Timer avanzato';

  @override
  String get aiAssistantOnline => 'Online';

  @override
  String get aiAssistantTitle => 'Assistente Mira';

  @override
  String aiContextMessage(Object tip) {
    return 'Ciao! Ho notato che ti interessa questo suggerimento:\n\n\"$tip\"\n\nVuoi che ti mostri come applicarlo in Mira?';
  }

  @override
  String aiHabitAddedMessage(int count) {
    return '$count abitudini aggiunte tramite IA';
  }

  @override
  String get aiInputHint => 'Descrivi l\'abitudine che vuoi creare...';

  @override
  String get aiPoweredRecommendations => 'Suggerimenti basati su IA';

  @override
  String get aiPreviewTitle => 'Suggerimenti IA';

  @override
  String get aiQuickFinance => 'Consigli per il budget';

  @override
  String get aiQuickGamification => 'Cos\'è il sistema XP?';

  @override
  String get aiQuickHabit => 'Crea nuova abitudine';

  @override
  String get aiQuickMood => 'Analizza il mio umore';

  @override
  String get aiQuickMotivation => 'Dammi motivazione';

  @override
  String get aiQuickProfile => 'Mio personaggio IA';

  @override
  String get aiQuickTimer => 'Come usare il Timer?';

  @override
  String get aiQuickVision => 'Aiuto per la Vision Board';

  @override
  String get aiRetry => 'Riprova (Regole rigide)';

  @override
  String get aiShowMeHow => 'Sì, mostrami come';

  @override
  String get aiTip0 =>
      'Lo sapevi? Puoi creare una Vision Board per i tuoi obiettivi a lungo termine.';

  @override
  String get aiTip1 =>
      'Suggerimento: Usa il Timer per sessioni di lavoro focalizzate.';

  @override
  String get aiTip2 =>
      'Monitora il tuo umore ogni giorno per vedere le variazioni nel tempo.';

  @override
  String get aiTip3 =>
      'Le abitudini si consolidano meglio se fatte alla stessa ora ogni giorno.';

  @override
  String get aiTip4 =>
      'Dividi le grandi Visioni in compiti più piccoli e gestibili.';

  @override
  String get aiTip5 =>
      'Usa la scheda Finanze per tenere traccia delle tue spese quotidiane.';

  @override
  String get aiTip6 =>
      'Serve aiuto? Tocca qui per chiedere all\'assistente IA!';

  @override
  String get aiTip7 => 'La costanza è la chiave! Non interrompere la catena.';

  @override
  String get aiWelcomeMessage =>
      'Ciao! Sono il tuo assistente Mira. Come posso aiutarti oggi? Puoi chiedermi informazioni su visioni, abitudini, timer o qualsiasi altra funzione.';

  @override
  String get allDataDeleted => 'Tutti i dati eliminati';

  @override
  String get allHabitsLabel => 'Tutte le abitudini';

  @override
  String get allLabel => 'Tutto';

  @override
  String get alsoDeleteLinkedHabits => 'Elimina anche le abitudini collegate';

  @override
  String get amount => 'Quantità';

  @override
  String get amountLabel => 'Importo';

  @override
  String get analysis => 'Analisi';

  @override
  String get analysisTooltip => 'Analisi';

  @override
  String get analyzingHabit => '🔍 Analisi della tua abitudine...';

  @override
  String get annualPlanDesc => 'Accesso ininterrotto per 12 mesi';

  @override
  String get anythingElseToAdd => 'Vuoi aggiungere altro?';

  @override
  String get appTitle => 'Mira';

  @override
  String get appearance => 'Aspetto';

  @override
  String get apply => 'Applica';

  @override
  String get applyCode => 'Applica codice';

  @override
  String get applying => 'Applicazione in corso...';

  @override
  String approxVisionDurationDays(Object days) {
    return 'Questa visione dura circa $days giorni';
  }

  @override
  String get assetsReloadHint =>
      'Potrebbe essere necessario un riavvio completo dell\'app per caricare alcuni elementi.';

  @override
  String get atLeast => 'Almeno';

  @override
  String get atMost => 'Al massimo';

  @override
  String get autoBackupSubtitle =>
      'Esegui il backup automatico dei dati su Google Drive ogni 24 ore.';

  @override
  String get autoBackupTitle => 'Backup automatico';

  @override
  String get averageMood => 'Umore medio';

  @override
  String get back => 'Indietro';

  @override
  String get backgroundPlate => 'Piastra di sfondo';

  @override
  String get backupError => 'Errore di backup';

  @override
  String get backupFailed => 'Backup fallito';

  @override
  String get backupNow => 'Esegui backup ora';

  @override
  String get backupRestore => 'Backup e Ripristino';

  @override
  String backupSuccess(Object id) {
    return 'Backup eseguito: $id';
  }

  @override
  String get backupTitle => 'Backup';

  @override
  String get backupToDrive => 'Backup su Drive';

  @override
  String get badgeActive100dDesc => 'Sii attivo per 100 giorni diversi';

  @override
  String get badgeActive100dTitle => '100 Giorni Attivo';

  @override
  String get badgeActive30dDesc => 'Sii attivo per 30 giorni diversi';

  @override
  String get badgeActive30dTitle => '30 Giorni Attivo';

  @override
  String get badgeActive7dDesc => 'Sii attivo per 7 giorni diversi';

  @override
  String get badgeActive7dTitle => '7 Giorni Attivo';

  @override
  String get badgeCategoryActivity => 'Attività';

  @override
  String get badgeCategoryFinance => 'Finanza';

  @override
  String get badgeCategoryHabit => 'Abitudine';

  @override
  String get badgeCategoryLevel => 'Livello';

  @override
  String get badgeCategoryVision => 'Visione';

  @override
  String get badgeCategoryXp => 'XP';

  @override
  String get badgeFin100Desc => 'Registra 100 transazioni';

  @override
  String get badgeFin100Title => 'Finanziere 100';

  @override
  String get badgeFin10Desc => 'Registra 10 transazioni';

  @override
  String get badgeFin10Title => 'Finanziere 10';

  @override
  String get badgeFin250Desc => 'Registra 250 transazioni';

  @override
  String get badgeFin250Title => 'Finanziere 250';

  @override
  String get badgeFin50Desc => 'Registra 50 transazioni';

  @override
  String get badgeFin50Title => 'Finanziere 50';

  @override
  String get badgeHabit100Desc => 'Completa 100 abitudini in totale';

  @override
  String get badgeHabit100Title => 'Abitudine 100';

  @override
  String get badgeHabit10Desc => 'Completa 10 abitudini in totale';

  @override
  String get badgeHabit10Title => 'Abitudine 10';

  @override
  String get badgeHabit200Desc => 'Completa 200 abitudini in totale';

  @override
  String get badgeHabit200Title => 'Abitudine 200';

  @override
  String get badgeHabit50Desc => 'Completa 50 abitudini in totale';

  @override
  String get badgeHabit50Title => 'Abitudine 50';

  @override
  String get badgeLevel10Desc => 'Raggiungi il livello 10';

  @override
  String get badgeLevel10Title => 'Livello 10';

  @override
  String get badgeLevel20Desc => 'Raggiungi il livello 20';

  @override
  String get badgeLevel20Title => 'Livello 20';

  @override
  String get badgeLevel5Desc => 'Raggiungi il livello 5';

  @override
  String get badgeLevel5Title => 'Livello 5';

  @override
  String get badgeVision10Desc => 'Crea 10 visioni';

  @override
  String get badgeVision10Title => 'Gran Maestro della Visione';

  @override
  String get badgeVision1Desc => 'Crea la tua prima visione';

  @override
  String get badgeVision1Title => 'Visionario';

  @override
  String get badgeVision5Desc => 'Crea 5 visioni';

  @override
  String get badgeVision5Title => 'Maestro della Visione';

  @override
  String get badgeVisionHabits3Desc =>
      'Collega oltre 3 abitudini a una visione';

  @override
  String get badgeVisionHabits3Title => 'Connettore';

  @override
  String get badgeXp1000Desc => 'Guadagna un totale di 1000 XP';

  @override
  String get badgeXp1000Title => '1000 XP';

  @override
  String get badgeXp500Desc => 'Guadagna un totale di 500 XP';

  @override
  String get badgeXp500Title => '500 XP';

  @override
  String get badges => 'Distintivi';

  @override
  String balanceParenthesis(Object balance) {
    return '(Saldo: $balance)';
  }

  @override
  String get becomePremium => 'Diventa Premium';

  @override
  String get becomePremiumShort => 'Passa a Premium';

  @override
  String get between1And360 => 'Tra 1 e 360';

  @override
  String get billingHistory => 'Storico fatturazione';

  @override
  String get bio => 'Biografia';

  @override
  String get bioHint => 'Una breve biografia su di te';

  @override
  String get breakLabel => 'PAUSA';

  @override
  String get breakTime => 'Pausa';

  @override
  String get breakdownByCategory => 'Ripartizione per categoria';

  @override
  String get bringForward => 'Porta avanti';

  @override
  String bugReportFailedError(Object error) {
    return 'Impossibile inviare la segnalazione bug: $error';
  }

  @override
  String bugReportFailedStatus(Object statusCode) {
    return 'Impossibile inviare la segnalazione bug: $statusCode';
  }

  @override
  String get bugReportSentSuccess =>
      'La tua segnalazione bug è stata inviata con successo. Grazie!';

  @override
  String get buyPremium => 'Acquista Premium';

  @override
  String get calculatingLifeRhythm => '🧠 Calcolo del tuo ritmo di vita...';

  @override
  String get canIGetRefund => 'Posso ottenere un rimborso?';

  @override
  String get cancel => 'Annulla';

  @override
  String get cancelButton => 'Annulla';

  @override
  String get cancelEffect =>
      'Continuerai a usufruire delle funzioni premium fino alla fine dell\'abbonamento.';

  @override
  String get cancelInstructions =>
      'Google Play Store → Abbonamenti → Mira Plus → Annulla';

  @override
  String get cannotOpenPlayStore => 'Impossibile aprire il Play Store';

  @override
  String get category => 'Categoria';

  @override
  String get categoryName => 'Nome categoria';

  @override
  String get characterDescBalancedMindful =>
      'Sei calmo, stabile e dai valore alla pace interiore. Eccelli nel mantenere l\'equilibrio e nell\'approcciarti alla vita con consapevolezza e compostezza.';

  @override
  String get characterDescExplorer =>
      'Sei curioso, creativo e ami la varietà. Prosperi imparando cose nuove e provando diversi approcci alle sfide della vita.';

  @override
  String get characterDescPlanner =>
      'Sei organizzato, orientato agli obiettivi e ami la struttura. Sei eccellente nel trasformare i sogni in piani d\'azione e nel seguirli con disciplina.';

  @override
  String get characterDescSocialConnector =>
      'Sei caloroso, empatico e ricevi energia dalle relazioni. Trovi significato nel connetterti con gli altri e nel costruire comunità forti.';

  @override
  String get characterTypeBalancedMindful => 'Equilibrato Consapevole';

  @override
  String get characterTypeExplorer => 'Esploratore';

  @override
  String get characterTypePlanner => 'Pianificatore';

  @override
  String get characterTypeSocialConnector => 'Connettore Sociale';

  @override
  String get checkboxType => 'Casella di controllo';

  @override
  String get checkboxTypeDesc => 'Spunta semplice';

  @override
  String get checkingPurchases => 'Verifica acquisti in corso...';

  @override
  String get chooseBestCategory =>
      'Scegli la categoria migliore per la tua abitudine';

  @override
  String get chooseColor => 'Scegli colore:';

  @override
  String get chooseEmoji => 'Scegli Emoji:';

  @override
  String get choosePhoto => 'Scegli Foto';

  @override
  String get choosePhotoDesc => 'Seleziona una foto che ti ispiri';

  @override
  String get choosePhotoSubtitle => 'Scegli una foto che ti motivi';

  @override
  String get clear => 'Cancella';

  @override
  String get clearFilters => 'Rimuovi filtri';

  @override
  String get clearHistory => 'Cancella cronologia';

  @override
  String get close => 'Chiudi';

  @override
  String get closeButton => 'Chiudi';

  @override
  String get cloudBackup => 'Backup su Cloud';

  @override
  String get coinFlipDescription => 'Decidi tra due opzioni';

  @override
  String get coinFlipInstruction => 'Scrivi due opzioni e lancia la moneta!';

  @override
  String get coinFlipTitle => 'Testa o Croce';

  @override
  String get colorLabel => 'Colore';

  @override
  String get colorTheme => 'Tema colore';

  @override
  String get completeAllSubtasksToFinish =>
      'completa tutto per finire l\'abitudine';

  @override
  String get completedSelectedDay => 'Completato (giorno selezionato)';

  @override
  String get completedTableHeader => 'FATTO';

  @override
  String get completionPercentLabel => 'Completamento %';

  @override
  String completionsCount(Object count) {
    return '$count completamenti';
  }

  @override
  String get confirmDeleteAccount => 'Conferma eliminazione account';

  @override
  String get confirmHabits => 'Conferma abitudini';

  @override
  String get continueAsGuest => 'Continua come ospite';

  @override
  String get continueButton => 'Continua';

  @override
  String get continueText => 'Continua';

  @override
  String get copyButton => 'Copia';

  @override
  String get copyCodeTitle => 'Copia codice';

  @override
  String costTokens(Object cost) {
    return 'Costo: $cost token';
  }

  @override
  String get cottonCandy => 'Zucchero Filato';

  @override
  String get cottonCandyDesc => 'Zucchero filato - rosa e blu';

  @override
  String get countdownConfigureTitle => 'Configura Conto alla Rovescia';

  @override
  String get countdownLabel => 'CONTO ALLA ROVESCIA';

  @override
  String get cozyJournal => 'Diario Accogliente';

  @override
  String get cozyJournalDesc => 'Toni marroni e timeline';

  @override
  String get crashReports => 'Segnalazioni di crash';

  @override
  String get crashReportsSubtitle =>
      'Invia segnalazioni anonime in caso di crash dell\'app';

  @override
  String get create => 'Crea';

  @override
  String get createAdvancedHabit => 'Crea abitudine avanzata';

  @override
  String get createButton => 'Crea';

  @override
  String get createDailyTask => 'Crea compito giornaliero';

  @override
  String get createFirstHabit => 'Crea abitudine';

  @override
  String get createFirstReportPrompt =>
      'Clicca sul pulsante + per creare il tuo primo report settimanale';

  @override
  String get createFirstVision => 'Crea la tua prima Visione';

  @override
  String get createHabit => 'Crea abitudine';

  @override
  String get createHabitAction => 'Crea abitudine';

  @override
  String get createHabitTemplateTitle => 'Crea modello abitudine';

  @override
  String get createHabitTitle => 'Crea abitudine';

  @override
  String get createList => 'Crea lista';

  @override
  String get createNewCategory => 'Crea nuova categoria';

  @override
  String get createNewList => 'Crea nuova lista';

  @override
  String get createReport => 'Crea Report';

  @override
  String get createRoomSubtitle =>
      'Crea una nuova stanza e invita i tuoi amici';

  @override
  String get createRoomSuccessSnackbar => 'Stanza creata! 🎉';

  @override
  String get createRoomTitle => 'Crea Stanza';

  @override
  String get createVision => 'Crea Visione';

  @override
  String get createVisionTemplateTitle => 'Crea modello visione';

  @override
  String get createVisionWithAI => 'Crea Visione con IA';

  @override
  String get createWithAi => 'Crea con IA';

  @override
  String get creatingBackup => 'Creazione backup...';

  @override
  String get currentStreak => 'Serie attuale';

  @override
  String get custom => 'Personalizzato';

  @override
  String get customCategories => 'Categorie personalizzate';

  @override
  String get customEmoji => 'Emoji personalizzata';

  @override
  String get customEmojiHint => 'Es: ✨';

  @override
  String get customEmojiOptional => 'Emoji personalizzata (opzionale)';

  @override
  String get customEvent => 'Evento personalizzato';

  @override
  String get customFrequency => 'Personalizzato';

  @override
  String get customUnit => 'Unità personalizzata';

  @override
  String get customUnitHint => 'Es: porzione, set, km...';

  @override
  String get daily => 'Giornaliero';

  @override
  String get dailyCheck => 'Controllo giornaliero';

  @override
  String get dailyDesc => 'Ogni giorno';

  @override
  String get dailyHabitInfo => 'Giornaliero';

  @override
  String get dailyLimit => 'Limite giornaliero';

  @override
  String get dailyTask => 'Compito giornaliero';

  @override
  String dailyTaskCreatedMessage(Object title) {
    return 'Compito giornaliero creato: $title';
  }

  @override
  String get dailyTaskSubtitle => 'Aggiungi un compito specifico per oggi';

  @override
  String get dailyTaskTitle => 'Compito giornaliero';

  @override
  String get dailyTasksSection => 'Compiti giornalieri';

  @override
  String get darkTheme => 'Tema scuro';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get date => 'Data';

  @override
  String get dateRangeLabel => 'Intervallo di date';

  @override
  String get dayFriShort => 'Ven';

  @override
  String get dayMonShort => 'Lun';

  @override
  String dayRangeShort(Object end, Object start) {
    return 'Giorno $start–$end';
  }

  @override
  String get daySatShort => 'Sab';

  @override
  String dayShort(Object day) {
    return 'Giorno $day';
  }

  @override
  String get daySunShort => 'Dom';

  @override
  String get dayThuShort => 'Gio';

  @override
  String get dayTueShort => 'Mar';

  @override
  String get dayWedShort => 'Mer';

  @override
  String get days => 'giorni';

  @override
  String daysAgo(Object days) {
    return '$days giorni fa';
  }

  @override
  String daysAverageShort(Object days) {
    return 'media ${days}g';
  }

  @override
  String daysCount(Object count) {
    return '$count giorni';
  }

  @override
  String get daysInterval => 'giorni';

  @override
  String get daysIntervalLabel => 'giorni';

  @override
  String daysLater(Object days) {
    return 'tra $days giorni';
  }

  @override
  String get daysLeft => 'giorni rimasti';

  @override
  String get daysRemaining => 'Giorni rimasti';

  @override
  String get daysSuffixShort => 'g';

  @override
  String get decisionEggDescription => 'Scegli un uovo mistico per le risposte';

  @override
  String get decisionEggTitle => 'Uovo della Decisione';

  @override
  String get defaultUnit => 'unità';

  @override
  String get delete => 'Elimina';

  @override
  String get deleteAccountFailed => 'Eliminazione account fallita';

  @override
  String get deleteAccountRequestSuccess =>
      'La tua richiesta di eliminazione account è stata ricevuta con successo';

  @override
  String get deleteAccountSubtitle =>
      'Richiedi l\'eliminazione del tuo account e dei tuoi dati';

  @override
  String get deleteAccountWarning =>
      'Questa operazione non può essere annullata. Conferma l\'indirizzo email associato al tuo account.';

  @override
  String get deleteAction => 'Elimina';

  @override
  String get deleteAllData => 'Elimina tutti i dati';

  @override
  String get deleteAllDataConfirmContent =>
      'Sei sicuro di voler eliminare tutti i dati dell\'app? Questa operazione non può essere annullata.';

  @override
  String get deleteButton => 'Elimina';

  @override
  String deleteCategoryConfirmNamed(Object name) {
    return 'Eliminare la categoria \"$name\"?';
  }

  @override
  String get deleteCategoryTitle => 'Elimina categoria';

  @override
  String get deleteCustomCategoryConfirm =>
      'Eliminare questa categoria personalizzata?';

  @override
  String get deleteEntryConfirm => 'Sei sicuro di voler eliminare questa voce?';

  @override
  String get deleteEvent => 'Elimina evento';

  @override
  String deleteHabitConfirm(Object title) {
    return 'Eliminare \'$title\' dalla stanza?';
  }

  @override
  String get deleteHabitTitle => 'Elimina abitudine';

  @override
  String get deleteListMessage =>
      'Questa lista verrà eliminata. Scegli cosa fare con gli elementi collegati:';

  @override
  String get deleteListTitle => 'Elimina lista';

  @override
  String get deleteMyAccount => 'Elimina il mio account';

  @override
  String get deleteRoomTitle => 'Elimina Stanza';

  @override
  String get deleteRoomWarning =>
      'Questa stanza e tutti i suoi contenuti verranno eliminati definitivamente. Vuoi continuare?';

  @override
  String get deleteTaskConfirm =>
      'Sei sicuro di voler eliminare questo compito?';

  @override
  String get deleteTaskConfirmMessage =>
      'Eliminare questo compito giornaliero? Questa operazione può essere annullata.';

  @override
  String get deleteTaskConfirmTitle => 'Eliminare compito?';

  @override
  String deleteTransactionConfirm(Object title) {
    return 'Eliminare la registrazione \"$title\"?';
  }

  @override
  String get deleteVisionMessage => 'Eliminare questa visione?';

  @override
  String get deleteVisionTitle => 'Elimina visione';

  @override
  String get descHint => 'Dettagli sull\'abitudine (opzionale)';

  @override
  String get descriptionHintOptional => 'Aggiungi descrizione (opzionale)';

  @override
  String get descriptionLabel => 'Descrizione';

  @override
  String get detailedCharts => 'Grafici e statistiche dettagliate';

  @override
  String get determiningBestReminder =>
      '⏰ Determinazione del miglior orario per il promemoria...';

  @override
  String get determiningBestSettings =>
      'Stiamo determinando le migliori impostazioni per te';

  @override
  String get diagnosticsData => 'Dati diagnostici';

  @override
  String get diagnosticsDataSubtitle => 'Condividi statistiche d\'uso anonime';

  @override
  String get difficulty => 'Livello di difficoltà';

  @override
  String get drinkWater => 'Bevi acqua';

  @override
  String get duration => 'Durata';

  @override
  String get durationAutoLabel => 'Durata (auto)';

  @override
  String get durationIndefinite => 'Indefinita';

  @override
  String durationMonths(Object count) {
    return '$count mesi';
  }

  @override
  String get durationSelection => 'Selezione durata';

  @override
  String get durationType => 'Tipo durata';

  @override
  String get earthTheme => 'Terra';

  @override
  String get earthThemeDesc => 'Colori della terra';

  @override
  String get easy => 'Facile';

  @override
  String get edit => 'Modifica';

  @override
  String get editButton => 'Modifica';

  @override
  String get editCategory => 'Modifica categoria';

  @override
  String get editDeleteTooltip => 'Modifica / Elimina';

  @override
  String get editEvent => 'Modifica evento';

  @override
  String get editHabit => 'Modifica abitudine';

  @override
  String get editListTitle => 'Modifica lista';

  @override
  String get editOnlyPersonalHabits =>
      'Puoi modificare solo le abitudini aggiunte alla tua lista personale.';

  @override
  String get education => 'Istruzione';

  @override
  String get eggRevealMessage => 'L\'uovo mistico ha dato la sua risposta! ✨';

  @override
  String get eggSelectMessage => 'Pensa a una domanda e tocca un uovo 🥚';

  @override
  String get emojiAndColor => 'Emoji e Colore';

  @override
  String get emojiCategoryAnimals => 'Animali';

  @override
  String get emojiCategoryCare => 'Cura';

  @override
  String get emojiCategoryFood => 'Cibo';

  @override
  String get emojiCategoryHealth => 'Salute';

  @override
  String get emojiCategoryLife => 'Vita';

  @override
  String get emojiCategoryNature => 'Natura';

  @override
  String get emojiCategoryPopular => 'Popolari';

  @override
  String get emojiCategoryProductivity => 'Produttività';

  @override
  String get emojiCategorySport => 'Sport';

  @override
  String get emojiLabel => 'Emoji';

  @override
  String get emotionBlessed => 'Benedetto/Fortunato';

  @override
  String get emotionBored => 'Annoiato';

  @override
  String get emotionConfident => 'Sicuro di sé';

  @override
  String get emotionConfused => 'Confuso';

  @override
  String get emotionDescription =>
      'Un\'emozione è una reazione di breve durata, come felicità,\nrabbia o tristezza, causata da un evento o un\'esperienza.';

  @override
  String get emotionDistracted => 'Distratto';

  @override
  String get emotionEuphoric => 'Euforico';

  @override
  String get emotionGuilty => 'In colpa';

  @override
  String get emotionHopeful => 'Speranzoso';

  @override
  String get emotionInsecure => 'Insicuro';

  @override
  String get emotionLonely => 'Solo';

  @override
  String get emotionNumb => 'Apatico';

  @override
  String get emotionOverwhelmed => 'Sopraffatto';

  @override
  String get emotionProud => 'Orgoglioso';

  @override
  String get emotionRegretful => 'Pentito';

  @override
  String get emotionUnstoppable => 'Inarrestabile';

  @override
  String get emptyHabitSubtitle =>
      'Crea la tua prima abitudine per monitorare i tuoi progressi.';

  @override
  String get emptyHabitTitle => 'Inizia il tuo viaggio';

  @override
  String get enableNotifications => 'Attiva notifiche';

  @override
  String get enableReminder => 'Attiva Promemoria';

  @override
  String get endDate => 'Data di fine';

  @override
  String get endDateLabel => 'Fine';

  @override
  String get endDayOptionalLabel => 'Giorno di fine (opzionale)';

  @override
  String get endTime => 'Ora di fine';

  @override
  String get enterBothOptions => 'Inserisci entrambe le opzioni';

  @override
  String get enterMonthlyPlanToComputeDailyLimit =>
      'Inserisci un piano mensile per calcolare un limite giornaliero.';

  @override
  String get enterNameAndDesc =>
      'Inserisci il nome e la descrizione dell\'abitudine';

  @override
  String get enterPromoCode => 'Inserisci un codice promozionale';

  @override
  String get enterValueTitle => 'Inserisci valore';

  @override
  String get enterYourName => 'Inserisci il tuo nome';

  @override
  String get entries => 'Voci';

  @override
  String get entryCountLabel => 'Numero di voci';

  @override
  String get entrySaved => 'Voce salvata con successo!';

  @override
  String get errorPrefix => 'Errore: ';

  @override
  String get eventDescription => 'Descrizione';

  @override
  String get eventDetails => 'Dettagli evento';

  @override
  String get eventTitle => 'Titolo evento';

  @override
  String get every => 'Ogni';

  @override
  String get everyDay => 'Ogni giorno';

  @override
  String get everyLabel => 'Ogni';

  @override
  String everyNDays(Object days) {
    return 'Ogni $days giorni';
  }

  @override
  String everyNDaysInfo(Object days) {
    return 'Si verifica ogni $days giorni';
  }

  @override
  String get everyNDaysQuestion => 'Ogni quanti giorni?';

  @override
  String everyXDays(Object periodicDays) {
    return 'Ogni $periodicDays giorni';
  }

  @override
  String get everyday => 'Tutti i giorni';

  @override
  String get exact => 'Esatto';

  @override
  String get exactAlarmPermission => 'Permesso Sveglia Esatta (Android 12+)';

  @override
  String examplePrefix(Object example) {
    return 'Esempio: $example';
  }

  @override
  String get expenseDelta => 'Delta spese';

  @override
  String get expenseDistributionPie => 'Distribuzione spese (torta)';

  @override
  String get expenseEditTitle => 'Modifica spesa';

  @override
  String get expenseLabel => 'Spesa';

  @override
  String get expenseNewTitle => 'Nuova spesa';

  @override
  String failedToLoad(Object error) {
    return 'Caricamento fallito: $error';
  }

  @override
  String get featureAdvancedFinance => 'Funzioni finanziarie avanzate';

  @override
  String get featureAdvancedFinanceDesc => 'Imposta un budget mensile di spesa';

  @override
  String get featureAdvancedHabits => 'Creazione abitudini avanzate';

  @override
  String get featureAdvancedHabitsDesc =>
      'Abitudini con obiettivi di numero, durata e sottoattività';

  @override
  String get featureAiBioClock => 'Orologio biologico';

  @override
  String get featureAiBioClockDesc =>
      'Tempismo ottimale in base al ritmo biologico';

  @override
  String get featureAiWeeklyReport => 'Report settimanale basato su IA';

  @override
  String get featureAiWeeklyReportDesc =>
      'Analisi IA dettagliata dei progressi';

  @override
  String get featureBackup => 'Funzione di backup';

  @override
  String get featureBackupDesc => 'Backup manuale o automatico su Google Drive';

  @override
  String get featurePremiumThemes => 'Temi Premium';

  @override
  String get featurePremiumThemesDesc => '4 temi colore aggiuntivi';

  @override
  String get featureVisionCreation => 'Creazione Visioni';

  @override
  String get featureVisionCreationDesc =>
      'Raccogli i tuoi obiettivi in una bacheca visiva';

  @override
  String get feelingMoreSpecific =>
      'Descriviamo questo sentimento più in dettaglio';

  @override
  String get filterTitle => 'Filtra';

  @override
  String get filterTooltip => 'Filtra';

  @override
  String get finalizingSettingsProgress =>
      '✨ Finalizzazione delle impostazioni...';

  @override
  String get finance => 'Finanza';

  @override
  String get financeAddAiStatementOption =>
      'Carica estratto conto/ricevuta con IA';

  @override
  String get financeAddAiStatementSubtitle =>
      'Aggiunge automaticamente da immagine o PDF';

  @override
  String get financeAddManualOption => 'Aggiungi manualmente';

  @override
  String financeAnalysisTitle(Object month) {
    return 'Analisi Finanziaria · $month';
  }

  @override
  String get financeLast7Days => 'Finanza · Ultimi 7 giorni';

  @override
  String get financeNet => 'Netto';

  @override
  String get finish => 'Finisci';

  @override
  String get fitness => 'Fitness';

  @override
  String get fixedDuration => 'Fisso';

  @override
  String get flexiblePlan => 'Piano flessibile, annulla quando vuoi';

  @override
  String get flipCoin => 'Lancia moneta';

  @override
  String get focusLabel => 'FOCUS';

  @override
  String get focusedZen => 'Zen Focalizzato';

  @override
  String get focusedZenDesc => 'Minimalista, singolo punto focale';

  @override
  String get font => 'Carattere';

  @override
  String get forestTheme => 'Foresta';

  @override
  String get forestThemeDesc => 'Tema verde naturale';

  @override
  String get forever => 'Sempre';

  @override
  String get fortuneDisclaimer => 'Solo per scopi di intrattenimento.';

  @override
  String fortuneEggSemantic(int index) {
    return 'Uovo $index';
  }

  @override
  String get fortuneEggsSubtitle => 'Scegli un uovo qui sotto';

  @override
  String get fortuneNoQuestion => 'Non hai scritto una domanda';

  @override
  String get fortunePlay => 'Uova della Fortuna';

  @override
  String get fortuneProceedToEggs => 'Vai alle Uova';

  @override
  String get fortuneQuestionHint =>
      'Es: Dovrei provare qualcosa di nuovo questa settimana?';

  @override
  String get fortuneQuestionPrompt => 'Scrivi la domanda che hai in mente';

  @override
  String get fortuneResultTitle => 'La tua risposta';

  @override
  String get fortuneSwipeInstruction =>
      'Scorri a sinistra/destra per cambiare uovo, tocca per rivelare la risposta';

  @override
  String get fortuneTitle => 'Uova della Fortuna';

  @override
  String get freeTrial14Days => 'Prova gratuita di 14 giorni';

  @override
  String get frequency => 'Frequenza';

  @override
  String get frequencyLabel => 'Frequenza';

  @override
  String get fridayShort => 'Ven';

  @override
  String get fullName => 'Nome completo';

  @override
  String get fullScreen => 'Schermo intero';

  @override
  String get gallery => 'Galleria';

  @override
  String get gamesDescription =>
      'Difficoltà a decidere? Lascia che i giochi divertenti ti aiutino!';

  @override
  String get gamesTitle => 'Giochi';

  @override
  String get general => 'Generale';

  @override
  String get generalNotifications => 'Notifiche generali';

  @override
  String get generalRoomStatsHeader => 'STATISTICHE GENERALI STANZA';

  @override
  String get generate => 'Genera';

  @override
  String generatedAtDate(Object date) {
    return 'Creato: $date';
  }

  @override
  String get generating => 'Creazione in corso...';

  @override
  String get glasses => 'Bicchieri';

  @override
  String get goToPlayStore => 'Vai al Play Store';

  @override
  String get goldenTheme => 'Oro';

  @override
  String get goldenThemeDesc => 'Tema oro caldo';

  @override
  String get goodMorning => 'Buongiorno! ☀️';

  @override
  String get googleDrive => 'Google Drive';

  @override
  String get granted => 'Concesso';

  @override
  String get greatDayAhead => 'Oggi è un grande giorno, ce la puoi fare!';

  @override
  String get greetingAfternoon => 'Buon pomeriggio';

  @override
  String get greetingEvening => 'Buonasera';

  @override
  String get greetingMorning => 'Buongiorno';

  @override
  String get guestAccount => 'Account ospite';

  @override
  String get guidedJourney => 'Viaggio Guidato';

  @override
  String get guidedJourneyDesc => 'Flusso guidato passo dopo passo';

  @override
  String get habit => 'Abitudine';

  @override
  String habitAddError(Object error) {
    return 'Errore durante l\'aggiunta delle abitudini: $error';
  }

  @override
  String habitAddSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count abitudini aggiunte',
      one: '1 abitudine aggiunta',
      zero: 'Nessuna abitudine aggiunta',
    );
    return '$_temp0';
  }

  @override
  String get habitBlock => 'Abitudine';

  @override
  String habitCreatedMessage(Object title) {
    return 'Abitudine creata: $title';
  }

  @override
  String habitDeletedMessage(Object title) {
    return 'Abitudine eliminata: $title';
  }

  @override
  String get habitDescription => 'Descrizione';

  @override
  String get habitDescriptionHint => 'Aggiungi una breve descrizione...';

  @override
  String get habitDetails => 'Dettagli abitudine';

  @override
  String get habitExplorerCreativeProject => 'Tempo di progetto creativo';

  @override
  String get habitExplorerCreativeProjectDesc =>
      'Lavora a un progetto creativo che stimoli la tua immaginazione.';

  @override
  String get habitExplorerExplorePlace => 'Esplora un posto nuovo';

  @override
  String get habitExplorerExplorePlaceDesc =>
      'Visita un nuovo quartiere, parco o luogo nella tua zona.';

  @override
  String get habitExplorerLearnNewSkill => 'Impara qualcosa di nuovo';

  @override
  String get habitExplorerLearnNewSkillDesc =>
      'Dedica del tempo ogni settimana a imparare una nuova abilità o un nuovo argomento.';

  @override
  String get habitExplorerReadDiverse => 'Leggi contenuti diversi';

  @override
  String get habitExplorerReadDiverseDesc =>
      'Leggi libri, articoli o contenuti di generi e prospettive diverse.';

  @override
  String get habitExplorerTryNewActivity => 'Prova una nuova attività';

  @override
  String get habitExplorerTryNewActivityDesc =>
      'Esci dalla tua zona di comfort e prova qualcosa di diverso.';

  @override
  String get habitMindfulBreathing => 'Esercizio di respirazione profonda';

  @override
  String get habitMindfulBreathingDesc =>
      'Pratica tecniche di respirazione profonda per centrarti.';

  @override
  String get habitMindfulGratitude => 'Pratica della gratitudine';

  @override
  String get habitMindfulGratitudeDesc =>
      'Scrivi tre cose per cui sei grato oggi.';

  @override
  String get habitMindfulJournaling => 'Journaling riflessivo';

  @override
  String get habitMindfulJournalingDesc =>
      'Annota i tuoi pensieri e riflessioni per l\'autoconsapevolezza.';

  @override
  String get habitMindfulMeditation => 'Meditazione';

  @override
  String get habitMindfulMeditationDesc =>
      'Pratica la meditazione consapevole per 10-15 minuti.';

  @override
  String get habitMindfulNatureWalk => 'Passeggiata nella natura';

  @override
  String get habitMindfulNatureWalkDesc =>
      'Fai una passeggiata consapevole nella natura, prestando attenzione a ciò che ti circonda.';

  @override
  String get habitName => 'Nome abitudine';

  @override
  String get habitNameHint => 'Es: Leggi libro, Bevi acqua...';

  @override
  String get habitNameHintNumerical => 'Es: Bere acqua, Leggere pagine...';

  @override
  String get habitNameHintTimer => 'Es: Meditazione, Esercizio...';

  @override
  String get habitNamePlaceholder => 'Nome abitudine';

  @override
  String get habitNotFound => 'Abitudine non trovata.';

  @override
  String get habitOfThisVision => 'Abitudine di questa visione';

  @override
  String get habitPlannerGoalSetting => 'Definizione obiettivi mensili';

  @override
  String get habitPlannerGoalSettingDesc =>
      'Imposta obiettivi specifici e misurabili per il prossimo mese.';

  @override
  String get habitPlannerMorningRoutine => 'Routine mattutina';

  @override
  String get habitPlannerMorningRoutineDesc =>
      'Inizia ogni giornata con una routine mattutina strutturata per dare il tono alla produttività.';

  @override
  String get habitPlannerTaskPrioritization =>
      'Priorità dei compiti giornalieri';

  @override
  String get habitPlannerTaskPrioritizationDesc =>
      'Identifica ogni mattina le tue prime 3 priorità per la giornata.';

  @override
  String get habitPlannerTimeBlocking => 'Blocchi di tempo';

  @override
  String get habitPlannerTimeBlockingDesc =>
      'Pianifica la tua giornata in blocchi di tempo focalizzati per il lavoro profondo.';

  @override
  String get habitPlannerWeeklyReview => 'Revisione settimanale';

  @override
  String get habitPlannerWeeklyReviewDesc =>
      'Ogni domenica rivedi i progressi della settimana e pianifica la prossima.';

  @override
  String get habitReminderBody => 'È ora di completare la tua abitudine!';

  @override
  String get habitReminders => 'Promemoria abitudini';

  @override
  String get habitRemindersSubtitle =>
      'Promemoria giornalieri per le tue abitudini';

  @override
  String get habitSocialCallFriend => 'Chiama un amico';

  @override
  String get habitSocialCallFriendDesc =>
      'Contatta un amico o un familiare per una conversazione significativa.';

  @override
  String get habitSocialCompliment => 'Fai un complimento sincero';

  @override
  String get habitSocialComplimentDesc =>
      'Illumina la giornata di qualcuno con un complimento sincero.';

  @override
  String get habitSocialFamilyTime => 'Tempo di qualità in famiglia';

  @override
  String get habitSocialFamilyTimeDesc =>
      'Trascorri del tempo dedicato con i membri della famiglia senza distrazioni.';

  @override
  String get habitSocialGroupActivity => 'Unisciti a un\'attività di gruppo';

  @override
  String get habitSocialGroupActivityDesc =>
      'Partecipa a un\'attività di gruppo o a un evento sociale.';

  @override
  String get habitSocialVolunteer => 'Volontariato';

  @override
  String get habitSocialVolunteerDesc =>
      'Ricambia alla tua comunità attraverso il lavoro volontario.';

  @override
  String get habitTypeLabel => 'Tipo di abitudine';

  @override
  String get habitTypePickerSubtitle => 'Che tipo di abitudine vuoi creare?';

  @override
  String get habitTypePickerTitle => 'Scegli tipo di abitudine';

  @override
  String get habitUpdatedMessage => 'Abitudine aggiornata.';

  @override
  String get habits => 'Abitudini';

  @override
  String get habitsSection => 'Abitudini';

  @override
  String get hard => 'Difficile';

  @override
  String get hardMode => 'Modalità Difficile';

  @override
  String get headerFocusLabel => 'Focus';

  @override
  String get headerFocusReady => 'Pronto';

  @override
  String get headerHabitsLabel => 'Abitudine';

  @override
  String get health => 'Salute';

  @override
  String get helpAndSupport => 'Aiuto e Supporto';

  @override
  String get history => 'Cronologia';

  @override
  String get historyTitle => 'Cronologia';

  @override
  String get historyTooltip => 'Cronologia';

  @override
  String get hourShort => 'h';

  @override
  String get hours => 'Ore';

  @override
  String get hoursSuffixShort => 'h';

  @override
  String get howAreYouFeeling => 'Come ti senti?';

  @override
  String get howDoYouFeel => 'Come ti senti oggi?';

  @override
  String get howOftenDoHabit => 'Decidi quanto spesso farai la tua abitudine';

  @override
  String get howToCancel => 'Come posso annullare?';

  @override
  String get howToEarn => 'Come guadagnare';

  @override
  String get howToTrackHabit => 'Scegli come monitorare la tua abitudine';

  @override
  String get ifCondition => 'Se';

  @override
  String get ifTrialCancelled => 'E se la prova gratuita viene annullata?';

  @override
  String get importFromLink => 'Importa da link';

  @override
  String get importantNotice => 'Avviso Importante';

  @override
  String get inactive => 'Inattivo';

  @override
  String get incomeDelta => 'Delta entrate';

  @override
  String get incomeEditTitle => 'Modifica entrata';

  @override
  String get incomeLabel => 'Entrata';

  @override
  String get incomeNewTitle => 'Nuova entrata';

  @override
  String get incompleteSelectedDay => 'Incompleto (giorno selezionato)';

  @override
  String get input => 'Input';

  @override
  String get insights => 'Approfondimenti';

  @override
  String get insufficientTokensWatchAd =>
      'Token insufficienti! Guarda un annuncio per guadagnare token.';

  @override
  String get invalidCodeLengthError => 'Il codice deve essere di 6 caratteri';

  @override
  String get invalidLink => 'Link non valido.';

  @override
  String get invalidValue => 'Valore non valido';

  @override
  String get inviteCodeCopiedSnackbar => 'Codice invito copiato!';

  @override
  String get inviteCodeTooltip => 'Codice Invito';

  @override
  String get issueDescription => 'Descrizione del problema';

  @override
  String get issueDescriptionHint => 'Descrivi il problema in dettaglio...';

  @override
  String get joinButton => 'Partecipa';

  @override
  String get joinRoomCodeMessage =>
      'Inserisci il codice invito di 6 cifre ricevuto dal tuo amico:';

  @override
  String get joinRoomSubtitle =>
      'Partecipa a una stanza esistente con un codice invito';

  @override
  String joinRoomSuccessSnackbar(Object roomName) {
    return 'Ti sei unito alla stanza $roomName! 🎉';
  }

  @override
  String get joinRoomTitle => 'Partecipa alla Stanza';

  @override
  String joinedAtLabel(Object date) {
    return 'Partecipazione: $date';
  }

  @override
  String get journalEntry => 'Voce di diario';

  @override
  String get journalEntryDesc => 'C\'è qualcosa di cui vorresti scrivere oggi?';

  @override
  String get journalHint => 'Qualcosa di cui vorresti scrivere oggi...';

  @override
  String get jsonDataExample => 'Dati JSON (esempio):';

  @override
  String get justNow => 'Proprio ora';

  @override
  String get keepItUp => 'Ottimo! Continua così! 💪';

  @override
  String get language => 'Lingua';

  @override
  String get languageSelection => 'Selezione lingua';

  @override
  String get last7DaysProgressLabel => 'Progressi ultimi 7 giorni';

  @override
  String lastBackup(String date) {
    return 'Ultimo backup: $date';
  }

  @override
  String get later => 'Più tardi';

  @override
  String get lavenderDreams => 'Sogni di Lavanda';

  @override
  String get lavenderDreamsDesc => 'Eleganti toni lavanda e viola';

  @override
  String get leaderboardDetailsTitle => 'Dettagli classifica';

  @override
  String get leaveButton => 'Esci';

  @override
  String get leaveRoomTitle => 'Esci dalla Stanza';

  @override
  String get leaveRoomWarning => 'Sei sicuro di voler uscire da questa stanza?';

  @override
  String get letsPlayGame => 'Giochiamo! 🎮';

  @override
  String get letsStart => 'Iniziamo';

  @override
  String levelLabel(Object level) {
    return 'Livello $level';
  }

  @override
  String levelShort(Object level) {
    return 'L$level';
  }

  @override
  String get lightTheme => 'Tema chiaro';

  @override
  String get likertAgree => 'D\'accordo';

  @override
  String get likertDisagree => 'In disaccordo';

  @override
  String get likertNeutral => 'Neutrale';

  @override
  String get likertStronglyAgree => 'Fortemente d\'accordo';

  @override
  String get likertStronglyDisagree => 'Fortemente in disaccordo';

  @override
  String get linkHabits => 'Collega abitudini';

  @override
  String listCreated(Object title) {
    return 'Lista creata: $title';
  }

  @override
  String listCreatedMessage(Object title) {
    return 'Lista creata: $title';
  }

  @override
  String get listLabel => 'Lista';

  @override
  String get listNameHint => 'Es: Salute';

  @override
  String get listNameLabel => 'Nome lista';

  @override
  String get loadingHabits => 'Caricamento abitudini...';

  @override
  String get logout => 'Disconnetti';

  @override
  String get longestStreak => 'Serie più lunga';

  @override
  String get longestStreakLabel => 'Serie più lunga';

  @override
  String get manageLists => 'Gestisci liste';

  @override
  String get manageListsSubtitle =>
      'Aggiungi nuove liste, rinominale o eliminale.';

  @override
  String get manageOnGooglePlay => 'Gestisci su Google Play';

  @override
  String get manageSubscription => 'Gestisci Abbonamento';

  @override
  String get manageSubscriptionDesc =>
      'Cambia piano, annulla o vedi fatturazione';

  @override
  String get manageSubscriptionSubtitle =>
      'Gestisci l\'abbonamento Mira Plus tramite Google Play';

  @override
  String get manageVisionTasks => 'Gestisci compiti';

  @override
  String get manualFallback => 'Crea manualmente';

  @override
  String get maxOptionsReached => 'Puoi aggiungere al massimo 12 opzioni';

  @override
  String get meditation => 'Meditazione';

  @override
  String get medium => 'Medio';

  @override
  String memberCountText(Object count) {
    return '$count membri';
  }

  @override
  String get memberHabitsLabel => 'Abitudini del membro';

  @override
  String get memberProfileTitle => 'Profilo membro';

  @override
  String get memberTableHeader => 'MEMBRO';

  @override
  String membersCompletedStatus(Object completed, Object total) {
    return '$completed/$total membri hanno completato';
  }

  @override
  String membersCountText(Object count) {
    return '$count persone';
  }

  @override
  String get minLabel => 'min';

  @override
  String get mindfulness => 'Consapevolezza';

  @override
  String get mintFresh => 'Menta Fresca';

  @override
  String get mintFreshDesc => 'Toni menta fresca e turchese';

  @override
  String get minutes => 'Minuti';

  @override
  String get minutesSuffixShort => 'min';

  @override
  String get miraPlusActive => 'Mira Plus Attivo';

  @override
  String get miraPlusInactive => 'Mira Plus Non Attivo';

  @override
  String get miraPremium => 'Mira Premium';

  @override
  String get mondayShort => 'Lun';

  @override
  String get monthCount => 'Numero di mesi';

  @override
  String get monthCountHint => 'Es: 12';

  @override
  String get monthSuffixShort => 'mesi';

  @override
  String get monthly => 'Mensile';

  @override
  String monthlyDays(Object days) {
    return 'Giorni $days del mese';
  }

  @override
  String get monthlyDesc => 'In giorni specifici del mese';

  @override
  String get monthlyProgress => 'Progresso mensile';

  @override
  String get monthlyTrend => 'Trend mensile';

  @override
  String get monthsShort => 'Gen,Feb,Mar,Apr,Mag,Giu,Lug,Ago,Set,Ott,Nov,Dic';

  @override
  String get mood => 'Umore';

  @override
  String get moodAnalytics => 'Analisi dell\'umore';

  @override
  String get moodBad => 'Cattivo';

  @override
  String get moodBadDesc => 'Sto passando un brutto momento';

  @override
  String get moodDeclining => 'Il tuo umore sembra in calo';

  @override
  String get moodDistribution => 'Distribuzione umore';

  @override
  String get moodExcellent => 'Eccellente';

  @override
  String get moodExcellentDesc => 'Mi sento benissimo';

  @override
  String get moodFlow => 'Umore';

  @override
  String get moodFlowSubtitle => 'Monitora il tuo benessere emotivo';

  @override
  String get moodFlowTitle => 'Come ti senti?';

  @override
  String get moodGood => 'Buono';

  @override
  String get moodGoodDesc => 'Mi sento positivo';

  @override
  String get moodGreat => 'Ottimo';

  @override
  String get moodImproving => 'Il tuo umore sta migliorando!';

  @override
  String get moodLevelDescription =>
      'L\'umore è il tuo stato emotivo generale a lungo termine.';

  @override
  String get moodNeutral => 'Neutrale';

  @override
  String get moodNeutralDesc => 'Mi sento normale';

  @override
  String get moodNext => 'Avanti';

  @override
  String get moodOk => 'Normale';

  @override
  String get moodSave => 'Salva';

  @override
  String get moodScreenTitle => 'Diario dell\'umore';

  @override
  String get moodSelection => 'Selezione umore';

  @override
  String get moodStable => 'Il tuo umore è relativamente stabile';

  @override
  String get moodTerrible => 'Terribile';

  @override
  String get moodTerribleDesc => 'Mi sento molto male';

  @override
  String get moodTracker => 'Monitoraggio umore';

  @override
  String get moodTrend => 'Trend dell\'umore (ultimi 30 giorni)';

  @override
  String get moreChartsButton => 'Altri grafici';

  @override
  String get mostActiveMemberLabel => 'Membro più attivo';

  @override
  String get mostCommonEmotion => 'Emozione più comune';

  @override
  String get mostCommonMood => 'Umore più comune';

  @override
  String get mostCommonReason => 'Motivo più comune';

  @override
  String get motivation => 'Motivazione';

  @override
  String motivationBody(Object percent, Object period) {
    return 'Ottimo lavoro! In $period hai raggiunto un tasso di successo del $percent%.';
  }

  @override
  String motivationDayStart(Object title) {
    return 'Grande giornata per $title! 🌟';
  }

  @override
  String get motivationJourneyStart =>
      'Ogni viaggio inizia con un singolo passo!';

  @override
  String get motivationSmallSteps =>
      'Inizia con piccoli passi per raggiungere grandi obiettivi 💪';

  @override
  String motivationWaiting(Object title) {
    return '$title ti sta aspettando 🚀';
  }

  @override
  String get mtdAverageShort => 'media MTD';

  @override
  String get multiple => 'Multiplo';

  @override
  String get multipleSubItems => 'Più sotto-elementi';

  @override
  String get multipleSubItemsDesc => 'Più sotto-elementi';

  @override
  String get mustBePremiumToUse =>
      'Devi essere un abbonato Premium per usare questa funzione.';

  @override
  String get myBigGoal => 'Mio grande obiettivo';

  @override
  String get myBoard => 'Mia bacheca';

  @override
  String get mysticTheme => 'Mistico';

  @override
  String get mysticThemeDesc => 'Tema viola mistico';

  @override
  String nDays(Object days) {
    return '$days giorni';
  }

  @override
  String nDaysLabel(Object count) {
    return '$count giorni';
  }

  @override
  String get nameHint => 'Es: Allenamento quotidiano';

  @override
  String get nameLabel => 'Nome';

  @override
  String get nameRequired => 'Nome richiesto';

  @override
  String get nameYourVision => 'Dai un nome alla tua Visione';

  @override
  String get nameYourVisionDesc => 'Dai alla tua visione un nome significativo';

  @override
  String get nameYourVisionSubtitle =>
      'Dai alla tua visione un nome significativo';

  @override
  String get needAtLeastTwoOptions => 'Servono almeno 2 opzioni';

  @override
  String get newCategory => 'Nuova categoria';

  @override
  String get newHabit => 'Nuova abitudine';

  @override
  String get newHabits => 'Nuove abitudini';

  @override
  String get newList => 'Nuova lista';

  @override
  String get next => 'Avanti';

  @override
  String get nextLabel => 'Successivo';

  @override
  String get nextWeek => 'Prossima settimana';

  @override
  String get nextYear => 'Prossimo anno';

  @override
  String get noActiveHabitsForMember =>
      'Il membro non ha ancora abitudini attive.';

  @override
  String get noBackups => 'Nessun backup trovato';

  @override
  String get noBackupsFound => 'Nessun backup trovato.';

  @override
  String get noBadgesEarned => 'Nessun distintivo ancora ottenuto.';

  @override
  String get noDataLast7Days => 'Nessun dato per gli ultimi 7 giorni';

  @override
  String get noDataThisMonth => 'Nessun dato per questo mese';

  @override
  String get noEndDate => 'Nessuna data di fine';

  @override
  String get noEndDayDefaultsDaily =>
      'Quando non è impostato un giorno di fine, questa abitudine apparirà ogni giorno per impostazione predefinita.';

  @override
  String get noEntriesYet => 'Ancora nessuna voce';

  @override
  String get noEvents => 'Ancora nessun evento';

  @override
  String get noExpenseInThisCategory => 'Nessuna spesa in questa categoria';

  @override
  String get noExpenses => 'Nessuna spesa';

  @override
  String get noExpensesThisMonth => 'Nessuna spesa per questo mese';

  @override
  String get noHabitsAdded => 'Ancora nessuna abitudine aggiunta';

  @override
  String get noHabitsAddedYet => 'Ancora nessuna abitudine aggiunta.';

  @override
  String get noHabitsInRoom => 'Ancora nessuna abitudine aggiunta';

  @override
  String get noHistory => 'Nessuna registrazione cronologica';

  @override
  String get noIncomeThisMonth => 'Nessun\'entrata per questo mese';

  @override
  String get noItemsMatchFilters =>
      'Nessun elemento corrisponde ai filtri selezionati';

  @override
  String get noLeaderboardData => 'Nessun dato classifica';

  @override
  String get noLinkedHabitsInVision =>
      'Nessuna abitudine collegata a questa visione.';

  @override
  String get noMeasurableDataForMember =>
      'Dati misurabili non ancora disponibili per questo membro.';

  @override
  String get noMemberDataYet => 'Ancora nessun dato membro.';

  @override
  String get noMoodData => 'Ancora nessun dato sull\'umore';

  @override
  String get noNotesYet => 'Ancora nessuna nota';

  @override
  String get noPlansAvailable => 'Nessun piano da visualizzare al momento.';

  @override
  String get noProgressYet => 'Ancora nessun progresso';

  @override
  String get noReadyVisionsFound => 'Nessuna visione pronta trovata.';

  @override
  String get noRecordsThisMonth => 'Nessun record per questo mese';

  @override
  String get noReportsYet => 'Ancora nessun report';

  @override
  String get noRoomsJoinedMessage =>
      'Crea una stanza o partecipa a una con un codice invito.\nRaggiungi i tuoi obiettivi insieme ai tuoi amici!';

  @override
  String get noRoomsJoinedTitle => 'Non ti sei ancora unito a nessuna stanza';

  @override
  String get noStatsAvailable => 'Statistiche non disponibili';

  @override
  String get noTasksYet => 'Ancora nessun compito';

  @override
  String get noTrendData => 'Dati insufficienti per il trend';

  @override
  String get notAddedYet => 'Non ancora aggiunto.';

  @override
  String get notGranted => 'Non concesso';

  @override
  String get notSelected => 'Non selezionato';

  @override
  String get notUnlocked => 'Non sbloccato';

  @override
  String get noteOptional => 'Nota (opzionale)';

  @override
  String get noteSharedSnackbar => 'Nota condivisa! ✨';

  @override
  String get notesSection => '📝 Note';

  @override
  String get notificationBehavior => 'Comportamento notifiche';

  @override
  String get notificationPermission => 'Permesso notifica';

  @override
  String get notificationSettings => 'Impostazioni notifiche';

  @override
  String get notificationSettingsSubtitle =>
      'Configura le tue preferenze di notifica';

  @override
  String get notificationTroubleshooting =>
      'Per far funzionare correttamente le notifiche:\n\n• DISATTIVA l\'ottimizzazione batteria (Impostazioni → App → Mira → Batteria → Senza restrizioni)\n• CONSENTI l\'attività in background\n• Assicurati che i permessi notifica siano ATTIVI\n• Controlla la modalità \'Non disturbare\'';

  @override
  String get notificationTypes => 'Tipi di notifica';

  @override
  String get notifications => 'Notifiche';

  @override
  String get notificationsMasterSubtitle =>
      'Controlla tutte le notifiche dell\'app';

  @override
  String get nudgeButtonLabel => 'Incoraggia';

  @override
  String get nudgeDefaultMessage =>
      '👊 Dai amico, ancora un po\' di impegno oggi! Completa le tue abitudini.';

  @override
  String nudgeNotification(Object name) {
    return '👊 $name ti sta incoraggiando!';
  }

  @override
  String nudgeSuccessSnackbar(Object displayName) {
    return '$displayName incoraggiato! 👊';
  }

  @override
  String nudgeTitle(Object displayName) {
    return 'Incoraggia $displayName 👊';
  }

  @override
  String get numberLabel => 'Numero';

  @override
  String get numericExample => 'Bevi 8 bicchieri d\'acqua al giorno';

  @override
  String get numericSettings => 'Impostazioni obiettivo numerico';

  @override
  String get numericTypeDesc => 'Monitoraggio numeri';

  @override
  String get numericalDescription => 'Monitoraggio obiettivo numerico';

  @override
  String get numericalGoalShort => 'Obiettivo numerico';

  @override
  String get numericalType => 'Valore Numerico';

  @override
  String get oceanTheme => 'Oceano';

  @override
  String get oceanThemeDesc => 'Tema blu calmo';

  @override
  String get off => 'Disattivo';

  @override
  String get offLabel => 'Spento';

  @override
  String get ok => 'OK';

  @override
  String get onDailyLimit => 'Sei al tuo limite giornaliero.';

  @override
  String get onPeriodic => 'A intervalli specifici';

  @override
  String get onSpecificMonthDays => 'In giorni specifici del mese';

  @override
  String get onSpecificWeekdays => 'In giorni specifici della settimana';

  @override
  String get onSpecificYearDays => 'In giorni specifici dell\'anno';

  @override
  String get onboardingQ1 =>
      'Mi piace provare nuove esperienze ed esplorare cose sconosciute.';

  @override
  String get onboardingQ10 =>
      'Pianifico in anticipo eventi e compiti importanti.';

  @override
  String get onboardingQ11 =>
      'Mi piace provare approcci diversi invece di attenermi a un solo metodo.';

  @override
  String get onboardingQ12 =>
      'Rimango calmo sotto pressione e mi riprendo velocemente dagli intoppi.';

  @override
  String get onboardingQ2 =>
      'Mantengo il mio spazio organizzato e preferisco avere una routine quotidiana strutturata.';

  @override
  String get onboardingQ3 =>
      'Mi sento pieno di energia quando sono vicino ad altre persone e mi piacciono gli incontri sociali.';

  @override
  String get onboardingQ4 =>
      'Preferisco lavorare con gli altri e trovo la cooperazione più efficace della competizione.';

  @override
  String get onboardingQ5 =>
      'Gestisco le situazioni stressanti con calma e raramente mi sento ansioso.';

  @override
  String get onboardingQ6 =>
      'Mi piacciono le attività creative come l\'arte, la musica o la scrittura.';

  @override
  String get onboardingQ7 =>
      'Mi pongo obiettivi chiari e lavoro diligentemente per raggiungerli.';

  @override
  String get onboardingQ8 =>
      'Preferisco le attività di gruppo rispetto al passare del tempo da solo.';

  @override
  String get onboardingQ9 =>
      'Spesso considero i sentimenti degli altri prima di prendere decisioni.';

  @override
  String get onboardingQuizIntro =>
      'Rispondi a qualche domanda per aiutarci a capire meglio la tua personalità. Si basa su ricerche psicologiche scientificamente validate.';

  @override
  String get onboardingWelcomeDesc =>
      'Il tuo tracker di abitudini personale che cresce con te. Scopriamo la tua personalità unica e suggeriamo abitudini su misura per te.';

  @override
  String get onboardingWelcomeTitle => 'Benvenuto in Mira';

  @override
  String get once => 'Una volta';

  @override
  String get open => 'Apri';

  @override
  String get openBatteryOptimization => 'Apri ottimizzazione batteria';

  @override
  String get openNotificationSettings => 'Apri impostazioni notifiche';

  @override
  String get openSystemSettings => 'Apri impostazioni di sistema';

  @override
  String get option1 => 'Opzione 1';

  @override
  String get option2 => 'Opzione 2';

  @override
  String get optional => 'opzionale';

  @override
  String get optionalLabel => 'opzionale';

  @override
  String get other => 'Altro';

  @override
  String get outline => 'Contorno';

  @override
  String get outlineColor => 'Colore contorno';

  @override
  String get overall => 'Generale';

  @override
  String get overallProgress => 'Progresso generale';

  @override
  String get overview => 'Panoramica';

  @override
  String get pages => 'Pagine';

  @override
  String get pastelColors => 'Colori Pastello';

  @override
  String get pause => 'Pausa';

  @override
  String get perMonth => '/mese';

  @override
  String get perYear => '/anno';

  @override
  String get periodic => 'Periodico';

  @override
  String get periodicDesc => 'A intervalli di giorni specifici';

  @override
  String get periodicSelection => 'Selezione periodica';

  @override
  String get personalizedInsights => 'Approfondimenti personalizzati';

  @override
  String get photo => 'Foto';

  @override
  String get pickFromCalendar => 'Scegli dal calendario';

  @override
  String get pickTime => 'Scegli ora';

  @override
  String get pickTodaysMood => 'Scegli l\'umore di oggi';

  @override
  String get plannedMonthlySpend => 'Spesa mensile pianificata';

  @override
  String plansLoadError(Object error) {
    return 'Errore durante il caricamento dei piani: $error';
  }

  @override
  String get plateColor => 'Colore piastra';

  @override
  String get playAgain => 'Gioca ancora';

  @override
  String get pleaseEnterEmail => 'Inserisci l\'email';

  @override
  String get pleaseFillAllFields => 'Compila tutti i campi';

  @override
  String get pointsTableHeader => 'PUNTI';

  @override
  String get pomodoroAndCustomTimers => 'Pomodoro e timer personalizzati';

  @override
  String get premiumBenefits => 'Vantaggi Mira Plus:';

  @override
  String get premiumFeature => 'Funzione Premium';

  @override
  String get premiumFeatureLabel => 'Funzione Premium';

  @override
  String get premiumFeatures => 'Funzioni Premium';

  @override
  String get premiumPlans => 'Piani Premium';

  @override
  String get previous => 'Precedente';

  @override
  String get previousYear => 'Anno precedente';

  @override
  String get prioritizeTaskSubtitle => 'Dai priorità a questo compito';

  @override
  String get privacyPolicy => 'Informativa sulla Privacy';

  @override
  String get privacyPolicyTitle => 'Informativa sulla Privacy';

  @override
  String get privacySecurity => 'Privacy e sicurezza';

  @override
  String get privacySecuritySubtitle =>
      'Gestisci impostazioni e opzioni di eliminazione dati';

  @override
  String get processingWait => 'Elaborazione in corso, attendere...';

  @override
  String get productivity => 'Produttività';

  @override
  String get profile => 'Profilo';

  @override
  String get profileInfo => 'Informazioni profilo';

  @override
  String get profileUpdated => 'Profilo aggiornato';

  @override
  String get progressJourneyMessage =>
      'Man mano che completi le tue abitudini, questo grafico prenderà forma con il tuo successo ✨';

  @override
  String get progressJourneyStarts => 'Il viaggio del progresso inizia';

  @override
  String get promoCodeActiveMessage =>
      'Il tuo accesso Premium è stato attivato tramite codice promozionale ✨';

  @override
  String get promoCodeAlreadyUsed =>
      'Un codice promozionale è già stato usato su questo account.';

  @override
  String get promoCodeHint => 'Inserisci il tuo codice promozionale';

  @override
  String get promoCodeInvalid =>
      'Codice promozionale non valido. Controlla e riprova.';

  @override
  String get promoCodeLabel => 'Codice Promo';

  @override
  String get promoCodeSuccess =>
      '🎉 Codice promozionale applicato con successo! Accesso Premium attivato.';

  @override
  String get quickSuggestions => 'Suggerimenti rapidi';

  @override
  String get rankingAndHabitsSection => '🏆 Classifica e Abitudini';

  @override
  String get readBook => 'Leggi libro';

  @override
  String get readyVisionsLoadFailed =>
      'Impossibile caricare le visioni pronte.';

  @override
  String get reasonAcademic => 'Accademico';

  @override
  String get reasonFinance => 'Finanza';

  @override
  String get reasonHealth => 'Salute';

  @override
  String get reasonOther => 'Altro';

  @override
  String get reasonPersonalGrowth => 'Crescita personale';

  @override
  String get reasonRelationship => 'Relazione';

  @override
  String get reasonSelection => 'Qual è il motivo di questo stato?';

  @override
  String get reasonSocial => 'Sociale';

  @override
  String get reasonTitle => 'Motivo';

  @override
  String get reasonWeather => 'Meteo';

  @override
  String get reasonWork => 'Lavoro';

  @override
  String get recommendedHabits => 'Abitudini consigliate per te';

  @override
  String get recurringMonthlyDesc =>
      'Aggiungi automaticamente ogni mese alla data selezionata';

  @override
  String get recurringMonthlyTitle => 'Ricorrente (mensile)';

  @override
  String get refreshList => 'Aggiorna lista';

  @override
  String get refundPolicy =>
      'Le richieste di rimborso sono soggette alle politiche di Google Play. Puoi fare richiesta tramite Play Store.';

  @override
  String get reload => 'Ricarica';

  @override
  String get remainingToday => 'Rimasti oggi';

  @override
  String get reminder => 'Promemoria';

  @override
  String get reminderDisabled => 'Promemoria Disattivo';

  @override
  String get reminderEnabled => 'Promemoria Attivo';

  @override
  String get reminderFrequency => 'Frequenza promemoria';

  @override
  String get reminderLabel => 'Promemoria';

  @override
  String get reminderSettings => 'Impostazioni promemoria';

  @override
  String get reminderTime => 'Ora del promemoria';

  @override
  String get removeFromList => 'Rimuovi dalla lista';

  @override
  String get repeatEveryDay => 'Si ripete ogni giorno';

  @override
  String repeatEveryNDays(Object days) {
    return 'Ripeti ogni N giorni';
  }

  @override
  String get reportAlreadyExists =>
      'Esiste già un report per questa settimana.';

  @override
  String get reportBug => 'Segnala un bug';

  @override
  String get reportBugDescription =>
      'Descrivi in dettaglio il problema riscontrato qui sotto.';

  @override
  String get reportBugSubtitle => 'Segnala i problemi che riscontri';

  @override
  String get reportCreatedSuccess => 'Report creato! ✨';

  @override
  String get reset => 'Ripristina';

  @override
  String get resetAction => 'Ripristina';

  @override
  String get resetOnboarding => 'Ripristina introduzione';

  @override
  String get resetOnboardingDescription =>
      'Questa operazione cancellerà i risultati attuali della personalità e ti permetterà di rifare il test.';

  @override
  String get resetOnboardingTitle => 'Ripristinare introduzione?';

  @override
  String get restore => 'Ripristina';

  @override
  String get restoreError => 'Errore di ripristino';

  @override
  String get restoreFailed => 'Ripristino fallito';

  @override
  String get restoreLatest => 'Ripristina l\'ultimo backup';

  @override
  String get restorePurchases => 'Ripristina acquisti';

  @override
  String restoreSuccess(Object content) {
    return 'Scaricato: $content';
  }

  @override
  String get restoreSuccessMessage =>
      'I tuoi dati sono stati ripristinati con successo. Ti consigliamo di riavviare l\'app perché le modifiche abbiano pieno effetto.';

  @override
  String get retakePersonalityTest => 'Rifai Test Personalità';

  @override
  String get retakePersonalityTestDesc => 'Riscopri il tuo tipo di personaggio';

  @override
  String get retakeRhythmTest => 'Rifai Test Ritmo';

  @override
  String get retakeRhythmTestDesc => 'Riconfigura il tuo orologio biologico';

  @override
  String get retry => 'Riprova';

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
  String get rhythmA2_1 => 'Molta stanchezza';

  @override
  String get rhythmA2_2 => 'Parecchia stanchezza';

  @override
  String get rhythmA2_3 => 'Un po\' di stanchezza';

  @override
  String get rhythmA2_4 => 'Nessuna stanchezza';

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
  String get rhythmA5_1 => 'Decisamente mattiniero';

  @override
  String get rhythmA5_2 => 'Piuttosto mattiniero';

  @override
  String get rhythmA5_3 => 'Piuttosto serale';

  @override
  String get rhythmA5_4 => 'Decisamente serale';

  @override
  String get rhythmAnalyzing => 'Il Ritmo Vivo sta analizzando...';

  @override
  String get rhythmBenefit1 => 'Compito giusto al momento giusto';

  @override
  String get rhythmBenefit2 => 'Nessuna fatica decisionale';

  @override
  String get rhythmBenefit3 => 'Personalizzazione ogni settimana';

  @override
  String get rhythmChronoEvening => 'Tipo Serale (Gufo)';

  @override
  String get rhythmChronoIntermediate => 'Tipo Intermedio (Equilibrato)';

  @override
  String get rhythmChronoMorning => 'Tipo Mattutino (Allodola)';

  @override
  String get rhythmDisclaimer =>
      'Questi non sono risultati definitivi. Il Ritmo Vivo si adatterà man mano che ti conoscerà.';

  @override
  String get rhythmEnergyHint => 'Allenamento, attività fisica';

  @override
  String get rhythmFocusHint => 'Lavoro mentale, analisi, apprendimento';

  @override
  String get rhythmHabitSuggestionTitle => 'Fasce orarie consigliate per te:';

  @override
  String get rhythmLightHint => 'Email, social media, piccoli compiti';

  @override
  String get rhythmQ1 =>
      'Se dipendesse solo da te e il giorno dopo non avessi impegni, a che ora ti alzeresti?';

  @override
  String get rhythmQ2 =>
      'Quanta stanchezza senti di solito nella prima mezz\'ora dopo il risveglio?';

  @override
  String get rhythmQ3 =>
      'La tua serata è libera e il giorno dopo non hai impegni. A che ora andresti a dormire?';

  @override
  String get rhythmQ4 =>
      'In quale momento della giornata ti senti al meglio (più energico)?';

  @override
  String get rhythmQ5 => 'Ti consideri una persona \'mattutina\' o \'serale\'?';

  @override
  String get rhythmReflectionHint => 'Diario, lettura, relax';

  @override
  String get rhythmResultGotIt => 'Ottimo, Iniziamo';

  @override
  String get rhythmResultSubtitle =>
      'Abbiamo suddiviso la tua giornata in base al tuo ritmo naturale.';

  @override
  String get rhythmResultTitle => 'Il tuo profilo Orologio Biologico';

  @override
  String get rhythmTeaserCta => 'Vedi Pacchetti';

  @override
  String get rhythmTeaserSkip => 'Salta';

  @override
  String get rhythmTeaserSubtitle =>
      'Il Ritmo Vivo impara i tuoi momenti più produttivi e colloca le abitudini al momento giusto.';

  @override
  String get rhythmTeaserTitle =>
      'Massimizza le tue abitudini in base al tuo orologio biologico';

  @override
  String get rhythmWindowEnergy => 'Tempo di Energia';

  @override
  String get rhythmWindowEnergyDesc => 'Movimento, azione, sport';

  @override
  String get rhythmWindowFocus => 'Tempo di Focus';

  @override
  String get rhythmWindowFocusDesc =>
      'Chiarezza mentale, apprendimento, analisi';

  @override
  String get rhythmWindowLight => 'Tempo Leggero';

  @override
  String get rhythmWindowLightDesc => 'Basso sforzo, piccoli compiti';

  @override
  String get rhythmWindowNoProfileHint =>
      'Completa il test del ritmo per ricevere suggerimenti personalizzati';

  @override
  String get rhythmWindowReflection => 'Tempo di Riflessione';

  @override
  String get rhythmWindowReflectionDesc => 'Diario, meditazione, chiusura';

  @override
  String get rhythmWindowStepSubtitle =>
      'In quale fascia oraria vorresti fare questa abitudine?';

  @override
  String get rhythmWindowStepTitle => 'Fascia oraria più adatta';

  @override
  String get roomFabLabel => 'Stanza';

  @override
  String get roomMembersLabel => 'MEMBRI DELLA STANZA';

  @override
  String get roomNameHint => 'Es: Team Routine Mattutina';

  @override
  String get roomNameLabel => 'Nome stanza';

  @override
  String get roomNotFoundError => 'Nessuna stanza trovata con questo codice';

  @override
  String get roomSummaryHeader => 'RIEPILOGO STANZA';

  @override
  String get roundCorners => 'Arrotonda angoli';

  @override
  String ruleEnteredDurationAtLeast(Object target) {
    return 'Regola: Durata inserita ≥ $target';
  }

  @override
  String ruleEnteredDurationAtMost(Object target) {
    return 'Regola: Durata inserita ≤ $target';
  }

  @override
  String ruleEnteredDurationExactly(Object target) {
    return 'Regola: Durata inserita = $target';
  }

  @override
  String ruleEnteredValueAtLeast(Object target) {
    return 'Regola: Valore inserito ≥ $target';
  }

  @override
  String ruleEnteredValueAtMost(Object target) {
    return 'Regola: Valore inserito ≤ $target';
  }

  @override
  String ruleEnteredValueExactly(Object target) {
    return 'Regola: Valore inserito = $target';
  }

  @override
  String get runningLabel => 'IN ESECUZIONE';

  @override
  String get saturdayShort => 'Sab';

  @override
  String get save => 'Salva';

  @override
  String get saveButton => 'Salva';

  @override
  String get saveChanges => 'Salva modifiche';

  @override
  String get saveEntry => 'Salva voce';

  @override
  String get saveError => 'Si è verificato un errore durante il salvataggio';

  @override
  String get saved => 'Salvato';

  @override
  String get saving => 'Salvataggio in corso...';

  @override
  String get savingsBudgetPlan => 'Risparmio / Piano Budget';

  @override
  String get scheduleHabit => 'Imposta il programma della tua abitudine';

  @override
  String get scheduleLabel => 'Programma';

  @override
  String get schedulingOptions => 'Opzioni di programmazione';

  @override
  String get seconds => 'Secondi';

  @override
  String get seeFullSubscriptionInfo => 'Vedi info abbonamento completo';

  @override
  String get select => 'Seleziona';

  @override
  String get selectAll => 'Seleziona tutto';

  @override
  String get selectAtLeastOneDay => 'Seleziona almeno un giorno';

  @override
  String get selectCategory => 'Seleziona categoria';

  @override
  String get selectDate => 'Seleziona data';

  @override
  String get selectDay => 'Seleziona giorno';

  @override
  String get selectDuration => 'Seleziona durata';

  @override
  String get selectEmoji => 'Seleziona emoji';

  @override
  String get selectEndDate => 'Seleziona data di fine';

  @override
  String get selectFrequency => 'Seleziona frequenza';

  @override
  String get selectHabitLabel => 'Seleziona abitudine';

  @override
  String get selectHabitType => 'Seleziona tipo abitudine';

  @override
  String get selectHabitsToAdd =>
      'Seleziona le abitudini da aggiungere alla tua routine:';

  @override
  String get selectMonthTooltip => 'Seleziona mese';

  @override
  String get selectReason => 'Seleziona motivo';

  @override
  String get selectReasonDesc =>
      'Quale fattore ha influenzato di più la giornata?';

  @override
  String get selectReportType => 'Seleziona tipo di report:';

  @override
  String get selectSubEmotion => 'Seleziona sotto-emozione';

  @override
  String get selectSubEmotionDesc => 'Quale sotto-emozione ti descrive meglio?';

  @override
  String get selectTime => 'Seleziona ora';

  @override
  String get selectYourCurrentMood => 'Seleziona il tuo umore attuale';

  @override
  String get selectYourMood => 'Seleziona il tuo umore';

  @override
  String selectedDaysOfMonth(Object sorted) {
    return 'Giorni $sorted del mese';
  }

  @override
  String get send => 'Invia';

  @override
  String get sendBackward => 'Invia indietro';

  @override
  String get setAsTodayFocus => 'Imposta come focus di oggi';

  @override
  String get setVisionTimeline => 'Imposta la cronologia della tua visione';

  @override
  String get settings => 'Impostazioni';

  @override
  String get shareAsLink => 'Condividi come link';

  @override
  String get shareBoard => 'Condividi bacheca';

  @override
  String get shareButton => 'Condividi';

  @override
  String get shareDashboard => 'Condividi bacheca';

  @override
  String get shareInviteCodeMessage =>
      'Condividi questo codice con i tuoi amici:';

  @override
  String get shareLinkCopied => 'Link di condivisione copiato negli appunti.';

  @override
  String get shareNoteHint => 'Condividi i tuoi pensieri...';

  @override
  String get shareNoteTitle => 'Condividi Nota';

  @override
  String get shareNoteTooltip => 'Condividi Nota';

  @override
  String get shareVision => 'Condividi visione';

  @override
  String get showProgress => 'Mostra progresso';

  @override
  String get showText => 'Mostra scritte';

  @override
  String get shuffle => 'Mescola';

  @override
  String get signInFailed => 'Accesso fallito. Riprova.';

  @override
  String get signInToSaveData => 'Accedi per salvare i dati';

  @override
  String get signInWithGoogle => 'Accedi con Google';

  @override
  String get signInWithGoogleButton => 'Accedi con Google';

  @override
  String get signInWithGoogleDesc =>
      'Collega il tuo account Google per continuare. Le info del profilo saranno compilate automaticamente.';

  @override
  String get signInWithGoogleTitle => 'Accedi con il tuo account Google';

  @override
  String get signOut => 'Esci';

  @override
  String get signOutConfirmation => 'Sei sicuro di voler uscire?';

  @override
  String get simpleHabit => 'Hábito simples';

  @override
  String get simpleHabitColorSubtitle =>
      'Rifletti la personalità della tua abitudine';

  @override
  String get simpleHabitColorTitle => 'Scegli un colore';

  @override
  String get simpleHabitEmojiSubtitle =>
      'Rendi la tua abitudine più divertente!';

  @override
  String get simpleHabitEmojiTitle => 'Scegli un emoji che la rappresenti';

  @override
  String get simpleHabitFrequencySubtitle => 'Imposta i tuoi obiettivi';

  @override
  String get simpleHabitFrequencyTitle => 'Quanto spesso vuoi farlo?';

  @override
  String get simpleHabitMonthDaysSubtitle => 'Scegli i giorni attivi';

  @override
  String get simpleHabitMonthDaysTitle => 'Quali giorni del mese?';

  @override
  String get simpleHabitNameSubtitle => 'Cosa vuoi rendere un\'abitudine?';

  @override
  String get simpleHabitNameTitle => 'Dai un nome alla tua abitudine';

  @override
  String get simpleHabitPeriodicSubtitle =>
      'Imposta l\'intervallo di ripetizione';

  @override
  String get simpleHabitPeriodicTitle => 'Ogni quanti giorni?';

  @override
  String get simpleHabitPreviewSubtitle => 'Sembra tutto corretto?';

  @override
  String get simpleHabitPreviewTitle => 'Ottimo! Ecco la tua abitudine';

  @override
  String get simpleHabitReminderSubtitle =>
      'Non dimenticare l\'abitudine con il promemoria giornaliero';

  @override
  String get simpleHabitReminderTitle => 'Vuoi che te lo ricordi?';

  @override
  String get simpleHabitStartDateSubtitle =>
      'Scegli un punto di partenza per il tuo viaggio';

  @override
  String get simpleHabitStartDateTitle => 'Quando inizierai?';

  @override
  String get simpleHabitSubtitle => 'Crea un\'abitudine velocemente';

  @override
  String get simpleHabitTargetOne => 'Abitudine semplice (obiettivo = 1)';

  @override
  String get simpleHabitTitle => 'Abitudine Semplice';

  @override
  String get simpleHabitTypeDescription =>
      'Per i check-in giornalieri. Completato o meno.';

  @override
  String get simpleHabitWeekdaysSubtitle => 'Scegli i giorni attivi';

  @override
  String get simpleHabitWeekdaysTitle => 'In quali giorni?';

  @override
  String get simpleHabitWizardDesc =>
      'Ti guiderò passo dopo passo. Creiamo insieme un\'abitudine fantastica!';

  @override
  String get simpleHabitWizardTitle =>
      'Pronto per acquisire una nuova abitudine?';

  @override
  String get simpleTypeShort => 'Semplice';

  @override
  String get skip => 'Salta';

  @override
  String get skipOnboarding => 'Salta';

  @override
  String get skipTest => 'Salta test';

  @override
  String get social => 'Social';

  @override
  String get socialFeaturesGuestMessage =>
      'Devi accedere con Google per creare stanze e monitorare i progressi con gli amici.';

  @override
  String get socialFeaturesTitle => 'Funzioni Sociali';

  @override
  String get socialFeedTitle => 'Feed';

  @override
  String get socialRoomsTitle => 'Salas Sociales';

  @override
  String get softCloud => 'Nuvola Soffice';

  @override
  String get softCloudDesc => 'Come una nuvola, soffice e sognante';

  @override
  String get softPeach => 'Pesca Morbida';

  @override
  String get softPeachDesc => 'Toni pesca caldo e crema';

  @override
  String get sound => 'Suono';

  @override
  String get soundAlerts => 'Avvisi sonori';

  @override
  String get soundSubtitle => 'Riproduci suono con le notifiche';

  @override
  String get specificDaysOfMonth => 'Giorni specifici del mese';

  @override
  String get specificDaysOfWeek => 'Giorni specifici della settimana';

  @override
  String get specificDaysOfYear => 'Giorni specifici dell\'anno';

  @override
  String get spendingAdvisorNoBudget =>
      'Imposta un budget per ricevere consigli.';

  @override
  String get spendingAdvisorOnTrack =>
      'Ottimo! Sei perfettamente in linea con il tuo budget.';

  @override
  String get spendingAdvisorOverBudget =>
      'Hai superato il budget. Interrompi le spese.';

  @override
  String spendingAdvisorSafe(Object amount) {
    return 'Puoi spendere $amount al giorno.';
  }

  @override
  String get spendingAdvisorTitle => 'Consulente Spese';

  @override
  String spendingAdvisorWarning(Object amount) {
    return 'Riduci la spesa giornaliera di $amount per rimanere nel limite.';
  }

  @override
  String spendingLessThanDailyAvg(Object amount) {
    return 'Ottimo! Stai spendendo $amount meno della media giornaliera.';
  }

  @override
  String spendingMoreThanDailyAvg(Object amount) {
    return 'Attenzione! Stai spendendo $amount più della media giornaliera.';
  }

  @override
  String get spin => 'GIRA';

  @override
  String get spinAgain => 'Gira ancora';

  @override
  String get start => 'Inizia';

  @override
  String get startDate => 'Data di inizio';

  @override
  String get startDateLabel => 'Inizio';

  @override
  String get startDayLabel => 'Giorno di inizio (1-365)';

  @override
  String get startJourney => 'Inizia il tuo viaggio';

  @override
  String get startTest => 'Inizia test';

  @override
  String get startTestDesc =>
      'Completando il test riceverai suggerimenti adatti alla tua personalità e abitudini consigliate. Puoi saltare questo passaggio ora se desideri.';

  @override
  String get startTestTitle => 'Vuoi iniziare il test della personalità?';

  @override
  String get startTime => 'Ora di inizio';

  @override
  String get startTrackingFinances =>
      'Inizia a monitorare le tue finanze e prendi il controllo delle tue spese.';

  @override
  String get startTrackingMood =>
      'Inizia a registrare l\'umore per vedere le analisi';

  @override
  String get startsOn => 'Inizia il';

  @override
  String get statsActiveDays => 'Giorni Attivi';

  @override
  String get statusLabel => 'Stato';

  @override
  String get step => 'Passaggio';

  @override
  String stepOf(Object current, Object total) {
    return 'Passaggio $current / $total';
  }

  @override
  String get steps => 'Passaggi';

  @override
  String get stopwatchLabel => 'CRONOMETRO';

  @override
  String streakDays(Object count) {
    return '$count giorni';
  }

  @override
  String get streakIndicator => 'Indicatore serie';

  @override
  String get streakIndicatorDesc => 'Mostra effetti fuoco e ghiaccio';

  @override
  String get subEmotionAmazing => 'Incredibile';

  @override
  String get subEmotionAngry => 'Arrabbiato';

  @override
  String get subEmotionAnxious => 'Ansioso';

  @override
  String get subEmotionBlessed => 'Fortunato';

  @override
  String get subEmotionBored => 'Annoiato';

  @override
  String get subEmotionCalm => 'Calmo';

  @override
  String get subEmotionCheerful => 'Allegro';

  @override
  String get subEmotionConfident => 'Sicuro';

  @override
  String get subEmotionConfused => 'Confuso';

  @override
  String get subEmotionDemoralized => 'Demoralizzato';

  @override
  String get subEmotionDetermined => 'Determinato';

  @override
  String get subEmotionDistracted => 'Distratto';

  @override
  String get subEmotionDrained => 'Svuotato';

  @override
  String get subEmotionEmpty => 'Vuoto';

  @override
  String get subEmotionEnergetic => 'Energico';

  @override
  String get subEmotionEnthusiastic => 'Entusiasta';

  @override
  String get subEmotionEuphoric => 'Euforico';

  @override
  String get subEmotionExcited => 'Emozionato';

  @override
  String get subEmotionExhausted => 'Esausto';

  @override
  String get subEmotionGrateful => 'Grato';

  @override
  String get subEmotionGuilty => 'In colpa';

  @override
  String get subEmotionHappy => 'Felice';

  @override
  String get subEmotionHelpless => 'Impotente';

  @override
  String get subEmotionHopeful => 'Speranzoso';

  @override
  String get subEmotionHopeless => 'Senza speranza';

  @override
  String get subEmotionHurt => 'Ferito';

  @override
  String get subEmotionIndecisive => 'Indeciso';

  @override
  String get subEmotionInsecure => 'Insicuro';

  @override
  String get subEmotionLonely => 'Solo';

  @override
  String get subEmotionLoving => 'Amorevole';

  @override
  String get subEmotionMotivated => 'Motivato';

  @override
  String get subEmotionNumb => 'Apatico';

  @override
  String get subEmotionOrdinary => 'Ordinario';

  @override
  String get subEmotionOverwhelmed => 'Sopraffatto';

  @override
  String get subEmotionPeaceful => 'Pacifico';

  @override
  String get subEmotionProud => 'Orgoglioso';

  @override
  String get subEmotionRegretful => 'Pentito';

  @override
  String get subEmotionSad => 'Triste';

  @override
  String get subEmotionSelection =>
      'Descriviamo questo sentimento più in dettaglio';

  @override
  String get subEmotionStressed => 'Stressato';

  @override
  String get subEmotionTired => 'Stanco';

  @override
  String get subEmotionUnstoppable => 'Inarrestabile';

  @override
  String get subscribeToEnjoyPremium =>
      'Abbonati per godere delle funzioni premium';

  @override
  String get subscription => 'Abbonamento';

  @override
  String get subscriptionDetails => 'Dettagli abbonamento';

  @override
  String subtaskIndex(Object index) {
    return 'Sotto-attività $index';
  }

  @override
  String get subtasks => 'Sotto-attività';

  @override
  String get subtasksTitle => 'Sotto-attività';

  @override
  String get subtasksType => 'Sotto-attività';

  @override
  String get subtasksTypeDesc => 'Multi-compito';

  @override
  String get success => 'Successo';

  @override
  String get successfulDayLegend => 'Giorno riuscito';

  @override
  String successfulDaysCount(Object count) {
    return '$count giorni riusciti';
  }

  @override
  String get sundayShort => 'Dom';

  @override
  String get systemInfo => 'Informazioni sistema';

  @override
  String get systemTheme => 'Tema di sistema';

  @override
  String get tapFabToCreate => 'Premi il pulsante + per iniziare';

  @override
  String get tapSpinToStart => 'Tocca il pulsante centrale per girare la ruota';

  @override
  String get tapToPickImage => 'Tocca per scegliere un\'immagine';

  @override
  String get target => 'Obiettivo';

  @override
  String get targetDurationMinutes => 'Durata obiettivo (minuti)';

  @override
  String targetShort(Object value) {
    return 'Obiettivo: $value';
  }

  @override
  String get targetType => 'Tipo obiettivo';

  @override
  String get targetValue => 'Valore obiettivo';

  @override
  String get targetValueLabel => 'Valore obiettivo';

  @override
  String get taskAdded => 'Compito aggiunto';

  @override
  String taskAddedSnackbar(Object title) {
    return 'Compito $title aggiunto! ✅';
  }

  @override
  String get taskCompleted => 'Completato';

  @override
  String taskDeletedMessage(Object title) {
    return 'Compito eliminato: $title';
  }

  @override
  String get taskDescription => 'Descrizione (opzionale)';

  @override
  String get taskPending => 'In attesa';

  @override
  String get taskTitle => 'Titolo compito';

  @override
  String get taskTitleRequired => 'Titolo compito richiesto';

  @override
  String get tellMeYourDream =>
      'Raccontami il tuo sogno. Ti aiuterò a costruire una Vision Board.';

  @override
  String get tellUsMore => 'Raccontaci di più';

  @override
  String get templateDetailsNotFound => 'Dettagli modello non trovati';

  @override
  String get templatesTabManual => 'Manuale';

  @override
  String get templatesTabReady => 'Pronto';

  @override
  String get testsSection => 'Test';

  @override
  String get textLabel => 'Testo';

  @override
  String get theWinnerIs => 'Il vincitore è:';

  @override
  String get theme => 'Tema';

  @override
  String get themeAbyss => 'Abisso';

  @override
  String get themeAbyssDesc => 'Scuro e sofisticato';

  @override
  String get themeBlush => 'Blush';

  @override
  String get themeBlushDesc => 'Dolce e femminile';

  @override
  String get themeCotton => 'Cotton';

  @override
  String get themeCottonDesc => 'Neutro e caldo';

  @override
  String get themeCream => 'Cream';

  @override
  String get themeCreamDesc => 'Caldo e morbido';

  @override
  String get themeCrimson => 'Cremisi';

  @override
  String get themeCrimsonDesc => 'Audace e appassionato';

  @override
  String get themeDetails => 'Dettagli tema';

  @override
  String get themeForest => 'Foresta';

  @override
  String get themeForestDesc => 'Ricco e organico';

  @override
  String get themeLavender => 'Lavender';

  @override
  String get themeLavenderDesc => 'Viola calmo';

  @override
  String get themeMatcha => 'Matcha';

  @override
  String get themeMatchaDesc => 'Verde fresco';

  @override
  String get themeMauve => 'Malva';

  @override
  String get themeMauveDesc => 'Elegante e romantico';

  @override
  String get themeMidnight => 'Mezzanotte';

  @override
  String get themeMidnightDesc => 'Profondo e misterioso';

  @override
  String get themeOcean => 'Oceano';

  @override
  String get themeOceanDesc => 'Profondo e sereno';

  @override
  String get themeRose => 'Rose';

  @override
  String get themeRoseDesc => 'Rosa caldo';

  @override
  String get themeSelection => 'Selezione tema';

  @override
  String get themeSky => 'Sky';

  @override
  String get themeSkyDesc => 'Azzurro fresco';

  @override
  String get themeSlate => 'Slate';

  @override
  String get themeSlateDesc => 'Grigio moderno';

  @override
  String get themeSunset => 'Tramonto';

  @override
  String get themeSunsetDesc => 'Caldo e dorato';

  @override
  String get themeVintageRed => 'Rosso Vintage';

  @override
  String get themeVintageRedDesc => 'Rosso classico e intramontabile';

  @override
  String get thisFeatureIsPremium => 'Questa funzione è in Premium';

  @override
  String get thisMonth => 'Questo mese';

  @override
  String get thisWeek => 'Questa settimana';

  @override
  String get thisYear => 'Quest\'anno';

  @override
  String get thursdayShort => 'Gio';

  @override
  String get timer => 'Timer';

  @override
  String get timerCreateTimerHabitFirst => 'Crea prima un\'abitudine con timer';

  @override
  String get timerDescription => 'Monitoraggio temporale';

  @override
  String get timerExample => 'Fai un allenamento di 30 minuti';

  @override
  String get timerHabitLabel => 'Abitudine con Timer';

  @override
  String get timerPause => 'Pausa';

  @override
  String timerPendingDurationLabel(Object duration) {
    return 'Tempo rimanente: $duration';
  }

  @override
  String timerPendingLabel(Object duration) {
    return 'In attesa: $duration';
  }

  @override
  String get timerPomodoroBreakPhase => 'Pausa';

  @override
  String timerPomodoroCompletedWork(Object count) {
    return 'Lavoro completato: $count';
  }

  @override
  String get timerPomodoroLongBreakIntervalLabel => 'Ciclo pausa lunga (es. 4)';

  @override
  String get timerPomodoroLongBreakMinutesLabel => 'Pausa lunga (min)';

  @override
  String get timerPomodoroSettings => 'Impostazioni Pomodoro';

  @override
  String get timerPomodoroShortBreakMinutesLabel => 'Pausa breve (min)';

  @override
  String get timerPomodoroSkipPhase => 'Salta fase';

  @override
  String get timerPomodoroWorkMinutesLabel => 'Lavoro (min)';

  @override
  String get timerPomodoroWorkPhase => 'Lavoro';

  @override
  String get timerQuickPresets => 'Impostazioni rapide';

  @override
  String get timerResume => 'Riprendi';

  @override
  String get timerSaveDurationTitle => 'Salva durata';

  @override
  String get timerSaveSessionTitle => 'Salva sessione';

  @override
  String get timerSessionAlreadySaved => 'Questa sessione è già stata salvata';

  @override
  String get timerSetDurationFirst => 'Imposta prima la durata';

  @override
  String get timerSettings => 'Impostazioni timer';

  @override
  String get timerStop => 'Finisci';

  @override
  String get timerTabCountdown => 'Conto alla Rovescia';

  @override
  String get timerTabPomodoro => 'Pomodoro';

  @override
  String get timerTabStopwatch => 'Cronometro';

  @override
  String get timerTracking => 'Monitoraggio timer';

  @override
  String get timerType => 'Timer';

  @override
  String get times => 'volte';

  @override
  String get timezone => 'Fuso orario';

  @override
  String get titleHint => 'Es: Spesa, Lavoro freelance, ecc.';

  @override
  String get titleOptional => 'Titolo (opzionale)';

  @override
  String get today => 'Oggi';

  @override
  String get todaysHabits => 'Abitudini di Oggi';

  @override
  String get tokenEarnedSuccess => '+1 token guadagnato! 🎉';

  @override
  String get tomorrow => 'Domani';

  @override
  String get topCategories => 'Migliori categorie';

  @override
  String get totalDuration => 'Durata totale';

  @override
  String get totalEntries => 'Voci totali';

  @override
  String get totalMembersLabel => 'Totale membri';

  @override
  String get totalProgress => 'Progresso totale';

  @override
  String get totalSuccessfulDays => 'Giorni riusciti totali';

  @override
  String get totalUnsuccessfulDays => 'Giorni falliti totali';

  @override
  String get trackEarnings => 'Monitora i tuoi guadagni';

  @override
  String get trackSpending => 'Monitora le tue spese';

  @override
  String get trends => 'Trend';

  @override
  String get trialCancelEffect =>
      'Se annulli durante la prova gratuita, non ti verrà addebitato nulla immediatamente.';

  @override
  String get trialInfo => '14 giorni di prova gratuita, annulla quando vuoi.';

  @override
  String get tuesdayShort => 'Mar';

  @override
  String get typeEmoji => 'Inserisci un emoji';

  @override
  String get typeEmojiHint => 'Scrivi un emoji dalla tastiera';

  @override
  String get typeLabel => 'Tipo';

  @override
  String get typeNotChangeable => 'Il tipo non può essere cambiato';

  @override
  String get unassignLinkedDailyTasks =>
      'Scollega i compiti giornalieri collegati';

  @override
  String get unassignLinkedHabits => 'Scollega le abitudini collegate';

  @override
  String get undo => 'Annulla';

  @override
  String get uninterruptedUsage => 'Utilizzo senza interruzioni';

  @override
  String get unit => 'Unità';

  @override
  String get unitAdet => 'pezzo';

  @override
  String get unitAdim => 'passo';

  @override
  String get unitBardak => 'bicchiere';

  @override
  String get unitHint => 'Unità (bicchiere, passo, pagina...)';

  @override
  String get unitKalori => 'caloria';

  @override
  String get unitKez => 'volta';

  @override
  String get unitKm => 'km';

  @override
  String get unitLitre => 'litro';

  @override
  String get unitSayfa => 'pagina';

  @override
  String get unknownList => 'Lista sconosciuta';

  @override
  String get unlimitedDataStorage => 'Archiviazione dati illimitata';

  @override
  String get unlistedItems => 'Non in elenco';

  @override
  String get unlockAllFeatures =>
      'Sblocca tutte le funzioni e rimuovi i limiti.';

  @override
  String get unnamedBackup => 'senza nome';

  @override
  String get update => 'Aggiorna';

  @override
  String get usePlayStoreToManage =>
      'Usa Google Play Store per gestire l\'abbonamento.';

  @override
  String get validity => 'Validità';

  @override
  String get valueLabel => 'Valore';

  @override
  String get vibration => 'Vibrazione';

  @override
  String get vibrationSubtitle => 'Vibrazione con le notifiche';

  @override
  String get viewInvoicesOnPlayStore =>
      'Vedi le tue fatture su Google Play Store';

  @override
  String get vision => 'Visione';

  @override
  String visionAutoDurationInfo(Object day) {
    return 'Questa visione userà l\'ultimo giorno nel modello: $day.';
  }

  @override
  String get visionBoard => 'Vision Board';

  @override
  String get visionBoardDesc =>
      'Crea una visione per organizzare i tuoi obiettivi e monitorare il tuo viaggio';

  @override
  String get visionBoardViewTooltip => 'Vista bacheca';

  @override
  String get visionCreateTitle => 'Crea Visione';

  @override
  String get visionDurationDaysLabel => 'Durata (giorni)';

  @override
  String get visionDurationNote =>
      'Nota: All\'inizio della visione viene impostata una durata totale; se il giorno di fine supera questa durata, verrà accorciata automaticamente.';

  @override
  String get visionEditTitle => 'Modifica Visione';

  @override
  String get visionEmptyDescription =>
      'Visualizza i tuoi obiettivi e aggiungi la tua prima visione per trasformare i tuoi sogni in realtà.';

  @override
  String get visionEndDayInvalid => 'Il giorno di fine deve essere tra 1 e 365';

  @override
  String get visionEndDayLess =>
      'Il giorno di fine non può essere inferiore al giorno di inizio';

  @override
  String get visionEndDayQuestion =>
      'In quale giorno della visione dovrebbe finire?';

  @override
  String get visionEndDayRequired => 'Inserisci il giorno di fine';

  @override
  String get visionFreeformTooltip => 'Bacheca libera';

  @override
  String get visionNoEndDurationInfo =>
      'Giorno di fine non specificato. La visione inizierà senza una fine definita.';

  @override
  String get visionPlural => 'Visioni';

  @override
  String get visionSettingsTooltip => 'Impostazioni bacheca libera';

  @override
  String get visionStartDayInvalid =>
      'Il giorno di inizio deve essere tra 1 e 365';

  @override
  String get visionStartDayQuestion =>
      'In quale giorno della visione dovrebbe iniziare?';

  @override
  String get visionStartFailed => 'Impossibile avviare la visione.';

  @override
  String get visionStartLabel => 'Inizio visione: ';

  @override
  String visionStartedMessage(Object title) {
    return 'Visione avviata: $title';
  }

  @override
  String get visionTasks => 'Compiti della Visione';

  @override
  String get visual => 'Visuale';

  @override
  String get warmJournal => 'Diario Caldo';

  @override
  String get warmJournalDesc => 'Diario caldo e monitoraggio dell\'umore';

  @override
  String get watchAdForToken => 'Guarda Annuncio (+1 Token)';

  @override
  String get wednesdayShort => 'Mer';

  @override
  String get weekDaysShort => 'Lun,Mar,Mer,Gio,Ven,Sab,Dom';

  @override
  String get weekdaysShortFri => 'Ven';

  @override
  String get weekdaysShortMon => 'Lun';

  @override
  String get weekdaysShortSat => 'Sab';

  @override
  String get weekdaysShortSun => 'Dom';

  @override
  String get weekdaysShortThu => 'Gio';

  @override
  String get weekdaysShortTue => 'Mar';

  @override
  String get weekdaysShortWed => 'Mer';

  @override
  String get weekly => 'Settimanale';

  @override
  String get weeklyDesc => 'In giorni specifici della settimana';

  @override
  String get weeklyEmailSummary => 'Riepilogo settimanale via email';

  @override
  String get weeklyProgress => 'Progresso settimanale';

  @override
  String get weeklyReportsTitle => 'Report Settimanali';

  @override
  String get weeklySchedule => 'Settimanale';

  @override
  String get weeklySummaryEmail => 'Email di riepilogo settimanale';

  @override
  String get whatHappensIfCancel => 'Cosa succede se annullo?';

  @override
  String get whatsTheCause => 'Qual è la causa di questo stato?';

  @override
  String get wheelOfFortuneDescription =>
      'Scrivi le tue opzioni e gira la ruota';

  @override
  String get wheelOfFortuneTitle => 'Gira la Ruota';

  @override
  String get whichDays => 'Quali giorni';

  @override
  String get whichDaysActive => 'Quali giorni dovrebbero essere attivi?';

  @override
  String get whichEmotionsExpress =>
      'Quali emozioni esprimono meglio\nciò che provi?';

  @override
  String get whichMonthDays => 'Quali giorni del mese';

  @override
  String get whichWeekdays => 'Quali giorni della settimana?';

  @override
  String get whichYearDays => 'Quali giorni dell\'anno';

  @override
  String get whyDoYouFeelThisWay => 'Qual è il motivo per cui\nti senti così?';

  @override
  String get wizardFinish => 'Fine';

  @override
  String get wizardNext => 'Avanti';

  @override
  String get wizardOptional => 'Facoltativo';

  @override
  String get wizardSkip => 'Salta';

  @override
  String get worldTheme => 'Mondo';

  @override
  String get worldThemeDesc => 'Armonia di tutti i colori';

  @override
  String get writeMessage => 'Scrivi un messaggio...';

  @override
  String xpEarned(Object amount) {
    return '$amount XP guadagnati';
  }

  @override
  String xpProgressSummary(Object current, Object toNext, Object total) {
    return '$current / $total XP • $toNext XP per il livello successivo';
  }

  @override
  String xpToNextLevel(Object toNext) {
    return 'al prossimo livello';
  }

  @override
  String get yearly => 'Annuale';

  @override
  String get yearlyProgress => 'Progresso annuale';

  @override
  String get yesNoDescription => 'Semplice monitoraggio sì/no';

  @override
  String get yesNoExample => 'Ho meditato oggi?';

  @override
  String get yesNoType => 'Sì/No';

  @override
  String get yesterday => 'Ieri';

  @override
  String get youLabel => 'Tu';

  @override
  String get yourCharacterType => 'Tuo tipo di personaggio';

  @override
  String get yourEmail => 'Tua email';

  @override
  String get yourEmailAddress => 'Tuo indirizzo email';

  @override
  String get yourMoodToday => 'Tuo umore di oggi';

  @override
  String get activeGoal => 'Obiettivo attivo';

  @override
  String get goals => 'Obiettivi';

  @override
  String todayStepsCount(Object count) {
    return 'Passi per oggi: $count';
  }

  @override
  String todayTasksCount(Object count) {
    return 'Attività per oggi: $count';
  }

  @override
  String percentCompleted(Object percent) {
    return '$percent% completato';
  }

  @override
  String get goalSummary => 'Riepilogo obiettivo';

  @override
  String get goToGoal => 'Vai all\'obiettivo';

  @override
  String get viewAllGoals => 'Vedi tutti gli obiettivi';

  @override
  String get todaySteps => 'Passi per oggi';

  @override
  String get todayStepsDone => 'Hai completato i passi di oggi! 🌟';

  @override
  String get linkedHabits => 'Abitudini collegate';

  @override
  String get oneTimeTasks => 'Attività una tantum';

  @override
  String get addSmallStep => 'Aggiungi un piccolo passo per questo obiettivo';

  @override
  String get addSmallStepSubtitle =>
      'Stabilisci un\'azione quotidiana che ti avvicini al tuo obiettivo';

  @override
  String get createNewHabit => 'Crea nuova abitudine';

  @override
  String get createNewHabitSubtitle =>
      'Crea una nuova routine che sostenga questo obiettivo';

  @override
  String get linkExistingHabit => 'Collega abitudine esistente';

  @override
  String get linkExistingHabitSubtitle =>
      'Aggiungi a questo obiettivo un\'abitudine che segui già';

  @override
  String get skipForNow => 'Salta per ora';

  @override
  String get noLinkedHabits => 'Ancora nessuna abitudine collegata';

  @override
  String get addHabitStep => 'Aggiungi abitudine';

  @override
  String get selectHabitsToLink => 'Seleziona le abitudini da collegare';

  @override
  String get setGoal => 'Imposta obiettivo';

  @override
  String get swipeGoalsHint => 'Scorri per cambiare';

  @override
  String get notebookTapToOpen => 'Tocca per aprire';

  @override
  String get closeNotebookCover => 'Chiudi copertina';

  @override
  String get editDailyTask => 'Modifica compito';

  @override
  String get deleteDailyTask => 'Elimina compito';
}
