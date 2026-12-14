// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get onboardingPlanLocal => 'Un plan inicial basado en tus respuestas';

  @override
  String get onboardingPlanAi =>
      'Un plan con ayuda de la IA basado en tus respuestas';

  @override
  String get onboardingPlanAdvice => 'Tu guía para la primera semana';

  @override
  String get onboardingPlanReason => '¿Por qué te lo sugerimos?';

  @override
  String get onboardingPlanChooseOne =>
      'Empieza con uno durante la primera semana. Añade más a medida que descubras lo que te va bien.';

  @override
  String get onboardingPlanSaveError =>
      'No pudimos guardar tus hábitos. Tus selecciones siguen aquí; inténtalo de nuevo.';

  @override
  String get onboardingStoryWelcomeTitle => 'Un poco más tú.\nUn ritmo propio.';

  @override
  String get onboardingStoryWelcomeBody =>
      'Queremos conocerte. Con Mira, convierte tus objetivos en pequeños hábitos, planifica tu día y presta atención a cómo te sientes.';

  @override
  String get onboardingStoryNote => '12 preguntas cortas · A tu ritmo';

  @override
  String get onboardingStoryVisionTitle => 'Haz sitio a tus sueños.';

  @override
  String get onboardingStoryVisionBody =>
      'Reúne los objetivos que te inspiran en tu tablero de visión.';

  @override
  String get onboardingStoryRoutineTitle => 'Pequeños pasos, progreso diario.';

  @override
  String get onboardingStoryRoutineBody =>
      'Deja que tus hábitos y tu plan semanal hagan sitio a lo que te importa.';

  @override
  String get onboardingStoryBalanceTitle => 'Escúchate.';

  @override
  String get onboardingStoryBalanceBody =>
      'Registra tu estado de ánimo y descubre los momentos que te hacen sentir bien.';

  @override
  String get onboardingStoryConnectionTitle => 'Crecer en compañía.';

  @override
  String get onboardingStoryConnectionBody =>
      'Comparte tus objetivos en salas y avanza con el apoyo de los demás.';

  @override
  String get onboardingStoryAnswerHint => '¿Cuánto se parece esto a ti?';

  @override
  String get onboardingStoryResult => 'Descubrir mi perfil';

  @override
  String get onboardingStoryLoading =>
      'Convirtiendo tus respuestas en sugerencias personales…';

  @override
  String get onboardingStoryError =>
      'No pudimos preparar tus sugerencias en este momento. Tus respuestas siguen aquí; inténtalo de nuevo.';

  @override
  String get about => 'Acerca de';

  @override
  String get account => 'Cuenta';

  @override
  String get achievements => 'Logros';

  @override
  String get active => 'Activo';

  @override
  String get activeDays => 'Días activos';

  @override
  String get adFreeExperience => 'Experiencia sin anuncios';

  @override
  String get add => 'Añadir';

  @override
  String get addDate => 'Añadir fecha';

  @override
  String get addEvent => 'Añadir evento';

  @override
  String get addFabTooltip => 'Añadir';

  @override
  String get addFirstTransaction => 'Añadir primera transacción';

  @override
  String get addHabit => 'Añadir Hábito';

  @override
  String get addHabitToRoomPrompt =>
      '¡Añade un hábito a la sala con el botón +!';

  @override
  String get addImage => 'Añadir imagen';

  @override
  String get addMoodNoteHint =>
      'Añade una nota que te ayude a recordar\neste sentimiento o momento';

  @override
  String get addNew => 'Agregar nuevo';

  @override
  String get addNewHabit => 'Añadir Nuevo Hábito';

  @override
  String get addOptionHint => 'Añadir opción...';

  @override
  String get addOptionsToStart => 'Añadir opciones para empezar';

  @override
  String get addRoomButton => 'Añadir sala';

  @override
  String get addSpecialDays => 'Añadir días especiales';

  @override
  String get addSubtask => 'Añadir subtarea';

  @override
  String get addTask => 'Añadir tarea';

  @override
  String get addText => 'Añadir texto';

  @override
  String get addToList => 'Añadir a la lista';

  @override
  String addedToRoomSnackbar(Object title) {
    return '¡$title añadido a la sala! 🎯';
  }

  @override
  String get advancedAnalysis => 'Análisis avanzado';

  @override
  String get advancedAnalysisAndReports => 'Análisis e informes avanzados';

  @override
  String get advancedHabit => 'Hábito avanzado';

  @override
  String get advancedHabitSubtitle =>
      'Premium • Crea un hábito con ajustes detallados';

  @override
  String get advancedHabitTitle => 'Hábito Avanzado';

  @override
  String get advancedHabitTypeDescription =>
      'Objetivos numéricos, temporizadores y seguimiento detallado.';

  @override
  String get advancedTimer => 'Temporizador avanzado';

  @override
  String get aiAssistantOnline => 'En línea';

  @override
  String get aiAssistantTitle => 'Asistente Mira';

  @override
  String aiContextMessage(Object tip) {
    return '¡Hola! He notado que te interesa este consejo:\n\n\"$tip\"\n\n¿Quieres que te enseñe a aplicarlo en Mira?';
  }

  @override
  String aiHabitAddedMessage(int count) {
    return '$count hábitos añadidos con IA';
  }

  @override
  String get aiInputHint => 'Describe el hábito que quieres crear...';

  @override
  String get aiPoweredRecommendations => 'Recomendaciones impulsadas por IA';

  @override
  String get aiPreviewTitle => 'Sugerencias de IA';

  @override
  String get aiQuickFinance => 'Consejos de presupuesto';

  @override
  String get aiQuickGamification => '¿Qué es el sistema XP?';

  @override
  String get aiQuickHabit => 'Crear nuevo hábito';

  @override
  String get aiQuickMood => 'Analizar mi estado de ánimo';

  @override
  String get aiQuickMotivation => 'Dame motivación';

  @override
  String get aiQuickProfile => 'Mi personaje IA';

  @override
  String get aiQuickTimer => '¿Cómo usar el temporizador?';

  @override
  String get aiQuickVision => 'Ayuda con el Tablero de Visión';

  @override
  String get aiRetry => 'Reintentar (Reglas más estrictas)';

  @override
  String get aiShowMeHow => 'Sí, enséñame cómo';

  @override
  String get aiTip0 =>
      '¿Sabías que? Puedes crear un Tablero de Visión para tus objetivos a largo plazo.';

  @override
  String get aiTip1 =>
      'Consejo: Usa el temporizador para sesiones de trabajo enfocadas.';

  @override
  String get aiTip2 =>
      'Registra tu estado de ánimo diariamente para ver cambios a lo largo del tiempo.';

  @override
  String get aiTip3 =>
      'Los hábitos se mantienen mejor si los haces a la misma hora todos los días.';

  @override
  String get aiTip4 =>
      'Divide las grandes visiones en tareas más pequeñas y manejables.';

  @override
  String get aiTip5 =>
      'Usa la pestaña de Finanzas para rastrear tus gastos diarios.';

  @override
  String get aiTip6 =>
      '¿Necesitas ayuda? ¡Toca aquí para preguntar al asistente de IA!';

  @override
  String get aiTip7 => '¡La consistencia es clave! No rompas la racha.';

  @override
  String get aiWelcomeMessage =>
      '¡Hola! Soy tu asistente Mira. ¿En qué puedo ayudarte hoy? Puedes preguntarme sobre visiones, hábitos, temporizadores u otras funciones.';

  @override
  String get allDataDeleted => 'Todos los datos eliminados';

  @override
  String get allHabitsLabel => 'Todos los hábitos';

  @override
  String get allLabel => 'Todos';

  @override
  String get alsoDeleteLinkedHabits =>
      'Eliminar también los hábitos vinculados';

  @override
  String get amount => 'Cantidad';

  @override
  String get amountLabel => 'Cantidad';

  @override
  String get analysis => 'Análisis';

  @override
  String get analysisTooltip => 'Análisis';

  @override
  String get analyzingHabit => '🔍 Analizando tu hábito...';

  @override
  String get annualPlanDesc => 'Acceso ininterrumpido durante 12 meses';

  @override
  String get anythingElseToAdd => '¿Algo más que añadir?';

  @override
  String get appTitle => 'Mira';

  @override
  String get appearance => 'Apariencia';

  @override
  String get apply => 'Aplicar';

  @override
  String get applyCode => 'Aplicar código';

  @override
  String get applying => 'Aplicando...';

  @override
  String approxVisionDurationDays(Object days) {
    return 'Esta visión dura unos $days días';
  }

  @override
  String get assetsReloadHint =>
      'Puede ser necesario reiniciar la aplicación por completo para cargar algunos activos.';

  @override
  String get atLeast => 'Al menos';

  @override
  String get atMost => 'Como máximo';

  @override
  String get autoBackupSubtitle =>
      'Copia de seguridad automática en Google Drive cada 24 horas.';

  @override
  String get autoBackupTitle => 'Copia de seguridad automática';

  @override
  String get averageMood => 'Estado de ánimo promedio';

  @override
  String get back => 'Atrás';

  @override
  String get backgroundPlate => 'Placa de fondo';

  @override
  String get backupError => 'Error de copia de seguridad';

  @override
  String get backupFailed => 'Error en la copia de seguridad';

  @override
  String get backupNow => 'Hacer copia ahora';

  @override
  String get backupRestore => 'Copia de seguridad y Restauración';

  @override
  String backupSuccess(Object id) {
    return 'Respaldado: $id';
  }

  @override
  String get backupTitle => 'Copia de seguridad';

  @override
  String get backupToDrive => 'Copia en Drive';

  @override
  String get badgeActive100dDesc => 'Estar activo en 100 días diferentes';

  @override
  String get badgeActive100dTitle => '100 Días Activo';

  @override
  String get badgeActive30dDesc => 'Estar activo en 30 días diferentes';

  @override
  String get badgeActive30dTitle => '30 Días Activo';

  @override
  String get badgeActive7dDesc => 'Estar activo en 7 días diferentes';

  @override
  String get badgeActive7dTitle => '7 Días Activo';

  @override
  String get badgeCategoryActivity => 'Actividad';

  @override
  String get badgeCategoryFinance => 'Finanzas';

  @override
  String get badgeCategoryHabit => 'Hábito';

  @override
  String get badgeCategoryLevel => 'Nivel';

  @override
  String get badgeCategoryVision => 'Visión';

  @override
  String get badgeCategoryXp => 'XP';

  @override
  String get badgeFin100Desc => 'Registrar 100 transacciones';

  @override
  String get badgeFin100Title => 'Financiero 100';

  @override
  String get badgeFin10Desc => 'Registrar 10 transacciones';

  @override
  String get badgeFin10Title => 'Financiero 10';

  @override
  String get badgeFin250Desc => 'Registrar 250 transacciones';

  @override
  String get badgeFin250Title => 'Financiero 250';

  @override
  String get badgeFin50Desc => 'Registrar 50 transacciones';

  @override
  String get badgeFin50Title => 'Financiero 50';

  @override
  String get badgeHabit100Desc => 'Completar 100 hábitos en total';

  @override
  String get badgeHabit100Title => 'Hábito 100';

  @override
  String get badgeHabit10Desc => 'Completar 10 hábitos en total';

  @override
  String get badgeHabit10Title => 'Hábito 10';

  @override
  String get badgeHabit200Desc => 'Completar 200 hábitos en total';

  @override
  String get badgeHabit200Title => 'Hábito 200';

  @override
  String get badgeHabit50Desc => 'Completar 50 hábitos en total';

  @override
  String get badgeHabit50Title => 'Hábito 50';

  @override
  String get badgeLevel10Desc => 'Alcanzar el nivel 10';

  @override
  String get badgeLevel10Title => 'Nivel 10';

  @override
  String get badgeLevel20Desc => 'Alcanzar el nivel 20';

  @override
  String get badgeLevel20Title => 'Nivel 20';

  @override
  String get badgeLevel5Desc => 'Alcanzar el nivel 5';

  @override
  String get badgeLevel5Title => 'Nivel 5';

  @override
  String get badgeVision10Desc => 'Crear 10 visiones';

  @override
  String get badgeVision10Title => 'Gran Maestro de la Visión';

  @override
  String get badgeVision1Desc => 'Crea tu primera visión';

  @override
  String get badgeVision1Title => 'Visionario';

  @override
  String get badgeVision5Desc => 'Crear 5 visiones';

  @override
  String get badgeVision5Title => 'Maestro de la Visión';

  @override
  String get badgeVisionHabits3Desc => 'Vincular 3+ hábitos a una visión';

  @override
  String get badgeVisionHabits3Title => 'Conector';

  @override
  String get badgeXp1000Desc => 'Ganar un total de 1000 XP';

  @override
  String get badgeXp1000Title => '1000 XP';

  @override
  String get badgeXp500Desc => 'Ganar un total de 500 XP';

  @override
  String get badgeXp500Title => '500 XP';

  @override
  String get badges => 'Insignias';

  @override
  String balanceParenthesis(Object balance) {
    return '(Saldo: $balance)';
  }

  @override
  String get becomePremium => 'Hazte Premium';

  @override
  String get becomePremiumShort => 'Obtener Premium';

  @override
  String get between1And360 => 'Entre 1 y 360';

  @override
  String get billingHistory => 'Historial de facturación';

  @override
  String get bio => 'Biografía';

  @override
  String get bioHint => 'Una breve biografía sobre ti';

  @override
  String get breakLabel => 'DESCANSO';

  @override
  String get breakTime => 'Descanso';

  @override
  String get breakdownByCategory => 'Desglose por categoría';

  @override
  String get bringForward => 'Traer adelante';

  @override
  String bugReportFailedError(Object error) {
    return 'Error al enviar informe de errores: $error';
  }

  @override
  String bugReportFailedStatus(Object statusCode) {
    return 'Error al enviar informe de errores: $statusCode';
  }

  @override
  String get bugReportSentSuccess =>
      'Tu informe de error ha sido enviado con éxito. ¡Gracias!';

  @override
  String get buyPremium => 'Comprar Premium';

  @override
  String get calculatingLifeRhythm => '🧠 Calculando tu ritmo de vida...';

  @override
  String get canIGetRefund => '¿Puedo obtener un reembolso?';

  @override
  String get cancel => 'Cancelar';

  @override
  String get cancelButton => 'Cancelar';

  @override
  String get cancelEffect =>
      'Seguirás disfrutando de las funciones premium hasta que finalice tu suscripción.';

  @override
  String get cancelInstructions =>
      'Google Play Store → Suscripciones → Mira Plus → Cancelar';

  @override
  String get cannotOpenPlayStore => 'No se puede abrir Play Store';

  @override
  String get category => 'Categoría';

  @override
  String get categoryName => 'Nombre de la categoría';

  @override
  String get characterDescBalancedMindful =>
      'Eres una persona tranquila, estable y valoras la paz interior. Te destacas por mantener el equilibrio y abordar la vida con conciencia y serenidad.';

  @override
  String get characterDescExplorer =>
      'Eres una persona curiosa, creativa y te encanta la variedad. Prosperas aprendiendo cosas nuevas y probando diferentes enfoques ante los desafíos de la vida.';

  @override
  String get characterDescPlanner =>
      'Eres una persona organizada, orientada a objetivos y te gusta la estructura. Eres excelente convirtiendo sueños en planes realizables y siguiéndolos con disciplina.';

  @override
  String get characterDescSocialConnector =>
      'Eres una persona cálida, empática y te cargan de energía las relaciones. Encuentras sentido al conectar con los demás y construir comunidades sólidas.';

  @override
  String get characterTypeBalancedMindful => 'Consciente Equilibrado';

  @override
  String get characterTypeExplorer => 'Explorador';

  @override
  String get characterTypePlanner => 'Planificador';

  @override
  String get characterTypeSocialConnector => 'Conector Social';

  @override
  String get checkboxType => 'Casilla de verificación';

  @override
  String get checkboxTypeDesc => 'Marca simple';

  @override
  String get checkingPurchases => 'Comprobando compras...';

  @override
  String get chooseBestCategory => 'Elige la mejor categoría para tu hábito';

  @override
  String get chooseColor => 'Elegir color:';

  @override
  String get chooseEmoji => 'Elegir Emoji:';

  @override
  String get choosePhoto => 'Elegir foto';

  @override
  String get choosePhotoDesc => 'Elige una foto que te inspire';

  @override
  String get choosePhotoSubtitle => 'Elige una foto que te motive';

  @override
  String get clear => 'Limpiar';

  @override
  String get clearFilters => 'Limpiar filtros';

  @override
  String get clearHistory => 'Limpiar historial';

  @override
  String get close => 'Cerrar';

  @override
  String get closeButton => 'Cerrar';

  @override
  String get cloudBackup => 'Copia de seguridad en la nube';

  @override
  String get coinFlipDescription => 'Decide entre dos opciones';

  @override
  String get coinFlipInstruction => '¡Escribe dos opciones y lanza la moneda!';

  @override
  String get coinFlipTitle => 'Lanzar moneda';

  @override
  String get colorLabel => 'Color';

  @override
  String get colorTheme => 'Tema de color';

  @override
  String get completeAllSubtasksToFinish =>
      'completar todo para terminar el hábito';

  @override
  String get completedSelectedDay => 'Completado (día seleccionado)';

  @override
  String get completedTableHeader => 'HECHO';

  @override
  String get completionPercentLabel => '% completado';

  @override
  String completionsCount(Object count) {
    return '$count completados';
  }

  @override
  String get confirmDeleteAccount => 'Confirmar eliminación de cuenta';

  @override
  String get confirmHabits => 'Confirmar hábitos';

  @override
  String get continueAsGuest => 'Continuar como invitado';

  @override
  String get continueButton => 'Continuar';

  @override
  String get continueText => 'Continuar';

  @override
  String get copyButton => 'Copiar';

  @override
  String get copyCodeTitle => 'Copiar código';

  @override
  String costTokens(Object cost) {
    return 'Costo: $cost fichas';
  }

  @override
  String get cottonCandy => 'Algodón de azúcar';

  @override
  String get cottonCandyDesc => 'Algodón de azúcar - Rosa y Azul';

  @override
  String get countdownConfigureTitle => 'Configurar cuenta atrás';

  @override
  String get countdownLabel => 'CUENTA ATRÁS';

  @override
  String get cozyJournal => 'Diario acogedor';

  @override
  String get cozyJournalDesc => 'Tonos marrones y línea de tiempo';

  @override
  String get crashReports => 'Informes de fallos';

  @override
  String get crashReportsSubtitle =>
      'Enviar informes anónimos sobre fallos de la aplicación';

  @override
  String get create => 'Crear';

  @override
  String get createAdvancedHabit => 'Crear Hábito Avanzado';

  @override
  String get createButton => 'Crear';

  @override
  String get createDailyTask => 'Crear tarea diaria';

  @override
  String get createFirstHabit => 'Crear primer hábito';

  @override
  String get createFirstReportPrompt =>
      'Haga clic en + para crear su primer informe semanal';

  @override
  String get createFirstVision => 'Crear tu primera visión';

  @override
  String get createHabit => 'Crear hábito';

  @override
  String get createHabitAction => 'Crear Hábito';

  @override
  String get createHabitTemplateTitle => 'Crear plantilla de hábito';

  @override
  String get createHabitTitle => 'Crear Hábito';

  @override
  String get createList => 'Crear lista';

  @override
  String get createNewCategory => 'Crear Nueva Categoría';

  @override
  String get createNewList => 'Crear nueva lista';

  @override
  String get createReport => 'Crear Informe';

  @override
  String get createRoomSubtitle => 'Crea una nueva sala e invita a tus amigos';

  @override
  String get createRoomSuccessSnackbar => '¡Sala creada! 🎉';

  @override
  String get createRoomTitle => 'Crear Sala';

  @override
  String get createVision => 'Crear Visión';

  @override
  String get createVisionTemplateTitle => 'Crear plantilla de visión';

  @override
  String get createVisionWithAI => 'Crear visión con IA';

  @override
  String get createWithAi => 'Crear con IA';

  @override
  String get creatingBackup => 'Creando copia de seguridad...';

  @override
  String get currentStreak => 'Racha actual';

  @override
  String get custom => 'Personalizado';

  @override
  String get customCategories => 'Categorías personalizadas';

  @override
  String get customEmoji => 'Emoji personalizado';

  @override
  String get customEmojiHint => 'Ej: ✨';

  @override
  String get customEmojiOptional => 'Emoji personalizado (opcional)';

  @override
  String get customEvent => 'Evento personalizado';

  @override
  String get customFrequency => 'Personalizado';

  @override
  String get customUnit => 'Unidad personalizada';

  @override
  String get customUnitHint => 'Ej: porción, serie, km...';

  @override
  String get daily => 'Diario';

  @override
  String get dailyCheck => 'Comprobación diaria';

  @override
  String get dailyDesc => 'Todos los días';

  @override
  String get dailyHabitInfo => 'Diario';

  @override
  String get dailyLimit => 'Límite diario';

  @override
  String get dailyTask => 'Tarea diaria';

  @override
  String dailyTaskCreatedMessage(Object title) {
    return 'Tarea diaria creada: $title';
  }

  @override
  String get dailyTaskSubtitle => 'Añade una tarea específica para hoy';

  @override
  String get dailyTaskTitle => 'Tarea diaria';

  @override
  String get dailyTasksSection => 'Tareas diarias';

  @override
  String get darkTheme => 'Tema oscuro';

  @override
  String get dashboard => 'Panel';

  @override
  String get date => 'Fecha';

  @override
  String get dateRangeLabel => 'Rango de fechas';

  @override
  String get dayFriShort => 'Vie';

  @override
  String get dayMonShort => 'Lun';

  @override
  String dayRangeShort(Object end, Object start) {
    return 'Día $start–$end';
  }

  @override
  String get daySatShort => 'Sáb';

  @override
  String dayShort(Object day) {
    return 'Día $day';
  }

  @override
  String get daySunShort => 'Dom';

  @override
  String get dayThuShort => 'Jue';

  @override
  String get dayTueShort => 'Mar';

  @override
  String get dayWedShort => 'Mié';

  @override
  String get days => 'días';

  @override
  String daysAgo(Object days) {
    return 'hace $days días';
  }

  @override
  String daysAverageShort(Object days) {
    return '${days}d prom.';
  }

  @override
  String daysCount(Object count) {
    return '$count días';
  }

  @override
  String get daysInterval => 'días';

  @override
  String get daysIntervalLabel => 'días';

  @override
  String daysLater(Object days) {
    return 'dentro de $days días';
  }

  @override
  String get daysLeft => 'días restantes';

  @override
  String get daysRemaining => 'Días restantes';

  @override
  String get daysSuffixShort => 'd';

  @override
  String get decisionEggDescription =>
      'Elige un huevo místico para obtener respuestas';

  @override
  String get decisionEggTitle => 'Huevo de la Decisión';

  @override
  String get defaultUnit => 'unidad';

  @override
  String get delete => 'Eliminar';

  @override
  String get deleteAccountFailed => 'Error al eliminar la cuenta';

  @override
  String get deleteAccountRequestSuccess =>
      'Su solicitud de eliminación de cuenta se ha recibido con éxito';

  @override
  String get deleteAccountSubtitle =>
      'Solicitar la eliminación de su cuenta y datos';

  @override
  String get deleteAccountWarning =>
      'Esta acción no se puede deshacer. Por favor, confirme el correo electrónico asociado a su cuenta.';

  @override
  String get deleteAction => 'Eliminar';

  @override
  String get deleteAllData => 'Eliminar todos los datos';

  @override
  String get deleteAllDataConfirmContent =>
      '¿Estás seguro de que quieres eliminar todos los datos de tu aplicación? Esta acción no se puede deshacer.';

  @override
  String get deleteButton => 'Eliminar';

  @override
  String deleteCategoryConfirmNamed(Object name) {
    return '¿Eliminar la categoría \"$name\"?';
  }

  @override
  String get deleteCategoryTitle => 'Eliminar categoría';

  @override
  String get deleteCustomCategoryConfirm =>
      '¿Eliminar esta categoría personalizada?';

  @override
  String get deleteEntryConfirm =>
      '¿Estás seguro de que quieres eliminar esta entrada?';

  @override
  String get deleteEvent => 'Eliminar evento';

  @override
  String deleteHabitConfirm(Object title) {
    return '¿Eliminar \'$title\' de la sala?';
  }

  @override
  String get deleteHabitTitle => 'Eliminar hábito';

  @override
  String get deleteListMessage =>
      'Esta lista se eliminará. Elige qué hacer con los elementos vinculados:';

  @override
  String get deleteListTitle => 'Eliminar lista';

  @override
  String get deleteMyAccount => 'Eliminar mi cuenta';

  @override
  String get deleteRoomTitle => 'Eliminar Sala';

  @override
  String get deleteRoomWarning =>
      'Esta sala y todo su contenido se eliminarán permanentemente. ¿Quieres continuar?';

  @override
  String get deleteTaskConfirm =>
      '¿Estás seguro de que quieres eliminar esta tarea?';

  @override
  String get deleteTaskConfirmMessage =>
      '¿Quieres eliminar esta tarea diaria? Esta acción se puede deshacer.';

  @override
  String get deleteTaskConfirmTitle => '¿Eliminar tarea?';

  @override
  String deleteTransactionConfirm(Object title) {
    return '¿Eliminar el registro \"$title\"?';
  }

  @override
  String get deleteVisionMessage => '¿Eliminar esta visión?';

  @override
  String get deleteVisionTitle => 'Eliminar visión';

  @override
  String get descHint => 'Detalles sobre tu hábito (opcional)';

  @override
  String get descriptionHintOptional => 'Añadir descripción (opcional)';

  @override
  String get descriptionLabel => 'Descripción';

  @override
  String get detailedCharts => 'Gráficos y estadísticas detallados';

  @override
  String get determiningBestReminder =>
      '⏰ Determinando el mejor momento para el recordatorio...';

  @override
  String get determiningBestSettings =>
      'Estamos determinando los mejores ajustes para ti';

  @override
  String get diagnosticsData => 'Datos de diagnóstico';

  @override
  String get diagnosticsDataSubtitle =>
      'Compartir estadísticas de uso anónimas';

  @override
  String get difficulty => 'Nivel de Dificultad';

  @override
  String get drinkWater => 'Beber agua';

  @override
  String get duration => 'Duración';

  @override
  String get durationAutoLabel => 'Duración (auto)';

  @override
  String get durationIndefinite => 'Indefinida';

  @override
  String durationMonths(Object count) {
    return '$count meses';
  }

  @override
  String get durationSelection => 'Selección de duración';

  @override
  String get durationType => 'Tipo de duración';

  @override
  String get earthTheme => 'Tierra';

  @override
  String get earthThemeDesc => 'Colores de la tierra';

  @override
  String get easy => 'Fácil';

  @override
  String get edit => 'Editar';

  @override
  String get editButton => 'Editar';

  @override
  String get editCategory => 'Editar Categoría';

  @override
  String get editDeleteTooltip => 'Editar / Eliminar';

  @override
  String get editEvent => 'Editar evento';

  @override
  String get editHabit => 'Editar Hábito';

  @override
  String get editListTitle => 'Editar lista';

  @override
  String get editOnlyPersonalHabits =>
      'Solo puedes editar hábitos añadidos a tu lista personal.';

  @override
  String get education => 'Educación';

  @override
  String get eggRevealMessage => '¡El huevo místico ha hablado! ✨';

  @override
  String get eggSelectMessage => 'Piensa en una pregunta y toca un huevo 🥚';

  @override
  String get emojiAndColor => 'Emoji y Color';

  @override
  String get emojiCategoryAnimals => 'Animales';

  @override
  String get emojiCategoryCare => 'Cuidado';

  @override
  String get emojiCategoryFood => 'Comida';

  @override
  String get emojiCategoryHealth => 'Salud';

  @override
  String get emojiCategoryLife => 'Vida';

  @override
  String get emojiCategoryNature => 'Naturaleza';

  @override
  String get emojiCategoryPopular => 'Popular';

  @override
  String get emojiCategoryProductivity => 'Productividad';

  @override
  String get emojiCategorySport => 'Deporte';

  @override
  String get emojiLabel => 'Emoji';

  @override
  String get emotionBlessed => 'Bendecido';

  @override
  String get emotionBored => 'Aburrido';

  @override
  String get emotionConfident => 'Confiado';

  @override
  String get emotionConfused => 'Confundido';

  @override
  String get emotionDescription =>
      'Una emoción es una reacción breve, como la felicidad,\nla ira o la tristeza, causada por un hecho o una experiencia.';

  @override
  String get emotionDistracted => 'Distraído';

  @override
  String get emotionEuphoric => 'Eufórico';

  @override
  String get emotionGuilty => 'Culpable';

  @override
  String get emotionHopeful => 'Esperanzado';

  @override
  String get emotionInsecure => 'Inseguro';

  @override
  String get emotionLonely => 'Solitario';

  @override
  String get emotionNumb => 'Insensible';

  @override
  String get emotionOverwhelmed => 'Abrumado';

  @override
  String get emotionProud => 'Orgulloso';

  @override
  String get emotionRegretful => 'Arrepentido';

  @override
  String get emotionUnstoppable => 'Imparable';

  @override
  String get emptyHabitSubtitle =>
      'Crea tu primer hábito para rastrear tu progreso.';

  @override
  String get emptyHabitTitle => 'Comienza tu viaje';

  @override
  String get enableNotifications => 'Activar notificaciones';

  @override
  String get enableReminder => 'Activar Recordatorio';

  @override
  String get endDate => 'Fecha de finalización';

  @override
  String get endDateLabel => 'Fin';

  @override
  String get endDayOptionalLabel => 'Día de finalización (opcional)';

  @override
  String get endTime => 'Hora de fin';

  @override
  String get enterBothOptions => 'Por favor, introduce ambas opciones';

  @override
  String get enterMonthlyPlanToComputeDailyLimit =>
      'Introduce un plan mensual para calcular un límite diario.';

  @override
  String get enterNameAndDesc =>
      'Introduce el nombre y la descripción de tu hábito';

  @override
  String get enterPromoCode => 'Por favor, introduce un código promocional';

  @override
  String get enterValueTitle => 'Introducir valor';

  @override
  String get enterYourName => 'Introduce tu nombre';

  @override
  String get entries => 'Entradas';

  @override
  String get entryCountLabel => 'Recuento de entradas';

  @override
  String get entrySaved => '¡Entrada guardada con éxito!';

  @override
  String get errorPrefix => 'Error: ';

  @override
  String get eventDescription => 'Descripción';

  @override
  String get eventDetails => 'Detalles del evento';

  @override
  String get eventTitle => 'Título del evento';

  @override
  String get every => 'Cada';

  @override
  String get everyDay => 'Cada día';

  @override
  String get everyLabel => 'Cada';

  @override
  String everyNDays(Object days) {
    return 'Cada $days días';
  }

  @override
  String everyNDaysInfo(Object days) {
    return 'Ocurre cada $days días';
  }

  @override
  String get everyNDaysQuestion => '¿Cada cuántos días?';

  @override
  String everyXDays(Object periodicDays) {
    return 'Cada $periodicDays días';
  }

  @override
  String get everyday => 'Todos los días';

  @override
  String get exact => 'Exacto';

  @override
  String get exactAlarmPermission => 'Permiso de alarma exacta (Android 12+)';

  @override
  String examplePrefix(Object example) {
    return 'Ejemplo: $example';
  }

  @override
  String get expenseDelta => 'Gasto Δ';

  @override
  String get expenseDistributionPie => 'Distribución de gastos (tarta)';

  @override
  String get expenseEditTitle => 'Editar Gasto';

  @override
  String get expenseLabel => 'Gasto';

  @override
  String get expenseNewTitle => 'Nuevo Gasto';

  @override
  String failedToLoad(Object error) {
    return 'Error al cargar: $error';
  }

  @override
  String get featureAdvancedFinance => 'Funciones de finanzas avanzadas';

  @override
  String get featureAdvancedFinanceDesc =>
      'Define un presupuesto mensual de gastos';

  @override
  String get featureAdvancedHabits => 'Creación de hábitos avanzada';

  @override
  String get featureAdvancedHabitsDesc =>
      'Hábitos con metas de cantidad, duración y subtareas';

  @override
  String get featureAiBioClock => 'Reloj biológico';

  @override
  String get featureAiBioClockDesc =>
      'Sincronización óptima según tu ritmo biológico';

  @override
  String get featureAiWeeklyReport => 'Informe semanal con IA';

  @override
  String get featureAiWeeklyReportDesc =>
      'Análisis detallado de tu progreso con IA';

  @override
  String get featureBackup => 'Función de copia de seguridad';

  @override
  String get featureBackupDesc => 'Copia manual o automática en Google Drive';

  @override
  String get featurePremiumThemes => 'Temas Premium';

  @override
  String get featurePremiumThemesDesc => '4 temas de color adicionales';

  @override
  String get featureVisionCreation => 'Creación de Visión';

  @override
  String get featureVisionCreationDesc =>
      'Reúne tus metas en un tablero visual';

  @override
  String get feelingMoreSpecific =>
      'Describamos este sentimiento más específicamente';

  @override
  String get filterTitle => 'Filtro';

  @override
  String get filterTooltip => 'Filtro';

  @override
  String get finalizingSettingsProgress =>
      '✨ Realizando los últimos ajustes...';

  @override
  String get finance => 'Finanzas';

  @override
  String get financeAddAiStatementOption => 'Subir extracto/recibo con IA';

  @override
  String get financeAddAiStatementSubtitle =>
      'Agrega automáticamente desde imagen o PDF';

  @override
  String get financeAddManualOption => 'Agregar manualmente';

  @override
  String financeAnalysisTitle(Object month) {
    return 'Análisis Financiero · $month';
  }

  @override
  String get financeLast7Days => 'Finanzas · Últimos 7 días';

  @override
  String get financeNet => 'Neto';

  @override
  String get finish => 'Finalizar';

  @override
  String get fitness => 'Fitness';

  @override
  String get fixedDuration => 'Fijo';

  @override
  String get flexiblePlan => 'Plan flexible, cancela en cualquier momento';

  @override
  String get flipCoin => 'Lanzar moneda';

  @override
  String get focusLabel => 'FOCO';

  @override
  String get focusedZen => 'Zen enfocado';

  @override
  String get focusedZenDesc => 'Minimalista, punto de enfoque único';

  @override
  String get font => 'Fuente';

  @override
  String get forestTheme => 'Bosque';

  @override
  String get forestThemeDesc => 'Tema verde natural';

  @override
  String get forever => 'Para siempre';

  @override
  String get fortuneDisclaimer => 'Solo para entretenimiento.';

  @override
  String fortuneEggSemantic(int index) {
    return 'Huevo $index';
  }

  @override
  String get fortuneEggsSubtitle => 'Elige un huevo a continuación';

  @override
  String get fortuneNoQuestion => 'No escribiste una pregunta';

  @override
  String get fortunePlay => 'Huevos de la fortuna';

  @override
  String get fortuneProceedToEggs => 'Proceder a los huevos';

  @override
  String get fortuneQuestionHint =>
      'Ej: ¿Debería probar algo nuevo esta semana?';

  @override
  String get fortuneQuestionPrompt => 'Escribe la pregunta que tienes en mente';

  @override
  String get fortuneResultTitle => 'Tu respuesta';

  @override
  String get fortuneSwipeInstruction =>
      'Desliza a la izquierda/derecha para cambiar el huevo, toca para revelar la respuesta';

  @override
  String get fortuneTitle => 'Huevos de la fortuna';

  @override
  String get freeTrial14Days => 'Prueba gratuita de 14 días';

  @override
  String get frequency => 'Frecuencia';

  @override
  String get frequencyLabel => 'Frecuencia';

  @override
  String get fridayShort => 'Vie';

  @override
  String get fullName => 'Nombre completo';

  @override
  String get fullScreen => 'Pantalla completa';

  @override
  String get gallery => 'Galería';

  @override
  String get gamesDescription =>
      '¿Te cuesta decidir? ¡Toma tu decisión con juegos divertidos!';

  @override
  String get gamesTitle => 'Juegos';

  @override
  String get general => 'General';

  @override
  String get generalNotifications => 'Notificaciones generales';

  @override
  String get generalRoomStatsHeader => 'ESTADÍSTICAS GENERALES DE LA SALA';

  @override
  String get generate => 'Generar';

  @override
  String generatedAtDate(Object date) {
    return 'Generado: $date';
  }

  @override
  String get generating => 'Generando...';

  @override
  String get glasses => 'Vasos';

  @override
  String get goToPlayStore => 'Ir a Play Store';

  @override
  String get goldenTheme => 'Dorado';

  @override
  String get goldenThemeDesc => 'Tema dorado cálido';

  @override
  String get goodMorning => '¡Buenos días! ☀️';

  @override
  String get googleDrive => 'Google Drive';

  @override
  String get granted => 'Concedido';

  @override
  String get greatDayAhead => '¡Hoy es un gran día, puedes hacerlo!';

  @override
  String get greetingAfternoon => 'Buenas tardes';

  @override
  String get greetingEvening => 'Buenas noches';

  @override
  String get greetingMorning => 'Buenos días';

  @override
  String get guestAccount => 'Cuenta de invitado';

  @override
  String get guidedJourney => 'Viaje Guiado';

  @override
  String get guidedJourneyDesc => 'Flujo guiado paso a paso';

  @override
  String get habit => 'Hábito';

  @override
  String habitAddError(Object error) {
    return 'Error al añadir hábitos: $error';
  }

  @override
  String habitAddSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se añadieron $count hábitos',
      one: 'Se añadió 1 hábito',
      zero: 'No se añadieron hábitos',
    );
    return '$_temp0';
  }

  @override
  String get habitBlock => 'Hábito';

  @override
  String habitCreatedMessage(Object title) {
    return 'Hábito creado: $title';
  }

  @override
  String habitDeletedMessage(Object title) {
    return 'Hábito eliminado: $title';
  }

  @override
  String get habitDescription => 'Descripción';

  @override
  String get habitDescriptionHint => 'Añadir una breve descripción...';

  @override
  String get habitDetails => 'Detalles del Hábito';

  @override
  String get habitExplorerCreativeProject => 'Tiempo de Proyecto Creativo';

  @override
  String get habitExplorerCreativeProjectDesc =>
      'Trabaja en un proyecto creativo que despierte tu imaginación.';

  @override
  String get habitExplorerExplorePlace => 'Explora un Lugar Nuevo';

  @override
  String get habitExplorerExplorePlaceDesc =>
      'Visita un barrio, parque o ubicación nueva en tu zona.';

  @override
  String get habitExplorerLearnNewSkill => 'Aprende Algo Nuevo';

  @override
  String get habitExplorerLearnNewSkillDesc =>
      'Dedica tiempo cada semana a aprender una nueva habilidad o tema.';

  @override
  String get habitExplorerReadDiverse => 'Lee Contenido Diverso';

  @override
  String get habitExplorerReadDiverseDesc =>
      'Lee libros, artículos o contenido de diferentes géneros y perspectivas.';

  @override
  String get habitExplorerTryNewActivity => 'Prueba una Actividad Nueva';

  @override
  String get habitExplorerTryNewActivityDesc =>
      'Sal de tu zona de confort y experimenta algo diferente.';

  @override
  String get habitMindfulBreathing => 'Ejercicio de Respiración Profunda';

  @override
  String get habitMindfulBreathingDesc =>
      'Practica técnicas de respiración profunda para centrarte.';

  @override
  String get habitMindfulGratitude => 'Práctica de Gratitud';

  @override
  String get habitMindfulGratitudeDesc =>
      'Escribe tres cosas por las que estés agradecido hoy.';

  @override
  String get habitMindfulJournaling => 'Diario Reflexivo';

  @override
  String get habitMindfulJournalingDesc =>
      'Escribe en tu diario tus pensamientos y reflexiones para el autoconocimiento.';

  @override
  String get habitMindfulMeditation => 'Meditación';

  @override
  String get habitMindfulMeditationDesc =>
      'Practica la meditación de atención plena durante 10-15 minutos.';

  @override
  String get habitMindfulNatureWalk => 'Caminata por la Naturaleza';

  @override
  String get habitMindfulNatureWalkDesc =>
      'Da un paseo consciente por la naturaleza, prestando atención a tu entorno.';

  @override
  String get habitName => 'Nombre del Hábito';

  @override
  String get habitNameHint => 'Ej: Leer libro, Beber agua...';

  @override
  String get habitNameHintNumerical => 'Ej: Beber agua, Leer páginas...';

  @override
  String get habitNameHintTimer => 'Ej: Meditación, Ejercicio...';

  @override
  String get habitNamePlaceholder => 'Nombre del Hábito';

  @override
  String get habitNotFound => 'Hábito no encontrado.';

  @override
  String get habitOfThisVision => 'Hábito de esta visión';

  @override
  String get habitPlannerGoalSetting =>
      'Establecimiento de Objetivos Mensuales';

  @override
  String get habitPlannerGoalSettingDesc =>
      'Establece objetivos específicos y medibles para el próximo mes.';

  @override
  String get habitPlannerMorningRoutine => 'Rutina Mañanera';

  @override
  String get habitPlannerMorningRoutineDesc =>
      'Comienza cada día con una rutina matutina estructurada para marcar el tono de la productividad.';

  @override
  String get habitPlannerTaskPrioritization => 'Priorización de Tareas Diarias';

  @override
  String get habitPlannerTaskPrioritizationDesc =>
      'Identifica tus 3 prioridades principales del día cada mañana.';

  @override
  String get habitPlannerTimeBlocking => 'Bloques de Tiempo';

  @override
  String get habitPlannerTimeBlockingDesc =>
      'Programa tu día en bloques de tiempo enfocados para el trabajo profundo.';

  @override
  String get habitPlannerWeeklyReview => 'Revisión Semanal';

  @override
  String get habitPlannerWeeklyReviewDesc =>
      'Revisa tu progreso de la semana y planifica la próxima semana cada domingo.';

  @override
  String get habitReminderBody => '¡Hora de completar tu hábito!';

  @override
  String get habitReminders => 'Recordatorios de hábitos';

  @override
  String get habitRemindersSubtitle => 'Recordatorios diarios para tus hábitos';

  @override
  String get habitSocialCallFriend => 'Llamar a un Amigo';

  @override
  String get habitSocialCallFriendDesc =>
      'Contacta con un amigo o familiar para tener una conversación significativa.';

  @override
  String get habitSocialCompliment => 'Haz un Cumplido Sincero';

  @override
  String get habitSocialComplimentDesc =>
      'Alégrale el día a alguien con un cumplido genuino.';

  @override
  String get habitSocialFamilyTime => 'Tiempo de Calidad en Familia';

  @override
  String get habitSocialFamilyTimeDesc =>
      'Pasa tiempo dedicado con miembros de la familia sin distracciones.';

  @override
  String get habitSocialGroupActivity => 'Unirse a Actividad Grupal';

  @override
  String get habitSocialGroupActivityDesc =>
      'Participa en una actividad grupal o evento social.';

  @override
  String get habitSocialVolunteer => 'Voluntariado';

  @override
  String get habitSocialVolunteerDesc =>
      'Retribuye a tu comunidad a través del trabajo voluntario.';

  @override
  String get habitTypeLabel => 'Tipo de Hábito';

  @override
  String get habitTypePickerSubtitle => '¿Qué tipo de hábito quieres crear?';

  @override
  String get habitTypePickerTitle => 'Elegir Tipo de Hábito';

  @override
  String get habitUpdatedMessage => 'Hábito actualizado.';

  @override
  String get habits => 'Hábitos';

  @override
  String get habitsSection => 'Hábitos';

  @override
  String get hard => 'Difícil';

  @override
  String get hardMode => 'Modo Difícil';

  @override
  String get headerFocusLabel => 'Foco';

  @override
  String get headerFocusReady => 'Listo';

  @override
  String get headerHabitsLabel => 'Hábito';

  @override
  String get health => 'Salud';

  @override
  String get helpAndSupport => 'Ayuda y Soporte';

  @override
  String get history => 'Historial';

  @override
  String get historyTitle => 'Historial';

  @override
  String get historyTooltip => 'Historial';

  @override
  String get hourShort => 'h';

  @override
  String get hours => 'Horas';

  @override
  String get hoursSuffixShort => 'h';

  @override
  String get howAreYouFeeling => '¿Cómo te sientes?';

  @override
  String get howDoYouFeel => '¿Cómo te sientes hoy?';

  @override
  String get howOftenDoHabit =>
      'Decide con qué frecuencia realizarás tu hábito';

  @override
  String get howToCancel => '¿Cómo cancelar?';

  @override
  String get howToEarn => 'Cómo ganar';

  @override
  String get howToTrackHabit => 'Elige cómo se seguirá tu hábito';

  @override
  String get ifCondition => 'Si';

  @override
  String get ifTrialCancelled => '¿Y si se cancela la prueba gratuita?';

  @override
  String get importFromLink => 'Importar desde enlace';

  @override
  String get importantNotice => 'Aviso importante';

  @override
  String get inactive => 'Inactivo';

  @override
  String get incomeDelta => 'Δ de ingresos';

  @override
  String get incomeEditTitle => 'Editar Ingreso';

  @override
  String get incomeLabel => 'Ingreso';

  @override
  String get incomeNewTitle => 'Nuevo Ingreso';

  @override
  String get incompleteSelectedDay => 'Incompleto (día seleccionado)';

  @override
  String get input => 'Entrada';

  @override
  String get insights => 'Perspectivas';

  @override
  String get insufficientTokensWatchAd =>
      '¡Fichas insuficientes! Vea un anuncio para ganar fichas.';

  @override
  String get invalidCodeLengthError => 'El código debe tener 6 caracteres';

  @override
  String get invalidLink => 'Enlace no válido.';

  @override
  String get invalidValue => 'Valor no válido';

  @override
  String get inviteCodeCopiedSnackbar => '¡Código de invitación copiado!';

  @override
  String get inviteCodeTooltip => 'Código de invitación';

  @override
  String get issueDescription => 'Descripción del Problema';

  @override
  String get issueDescriptionHint => 'Describe el problema en detalle...';

  @override
  String get joinButton => 'Unirse';

  @override
  String get joinRoomCodeMessage =>
      'Introduce el código de invitación de 6 dígitos de tu amigo:';

  @override
  String get joinRoomSubtitle =>
      'Únete a una sala existente con un código de invitación';

  @override
  String joinRoomSuccessSnackbar(Object roomName) {
    return '¡Te has unido a la sala $roomName! 🎉';
  }

  @override
  String get joinRoomTitle => 'Unirse a Sala';

  @override
  String joinedAtLabel(Object date) {
    return 'Se unió: $date';
  }

  @override
  String get journalEntry => 'Entrada de Diario';

  @override
  String get journalEntryDesc =>
      '¿Hay algo sobre lo que te gustaría escribir hoy?';

  @override
  String get journalHint => 'Algo sobre lo que te gustaría escribir hoy...';

  @override
  String get jsonDataExample => 'Datos JSON (ejemplo):';

  @override
  String get justNow => 'Ahora mismo';

  @override
  String get keepItUp => '¡Genial! ¡Sigue así! 💪';

  @override
  String get language => 'Idioma';

  @override
  String get languageSelection => 'Selección de Idioma';

  @override
  String get last7DaysProgressLabel => 'Progreso de los últimos 7 días';

  @override
  String lastBackup(String date) {
    return 'Última copia: $date';
  }

  @override
  String get later => 'Más tarde';

  @override
  String get lavenderDreams => 'Sueños de lavanda';

  @override
  String get lavenderDreamsDesc => 'Tonos elegantes de lavanda y lila';

  @override
  String get leaderboardDetailsTitle => 'Detalles del ranking';

  @override
  String get leaveButton => 'Salir';

  @override
  String get leaveRoomTitle => 'Abandonar Sala';

  @override
  String get leaveRoomWarning =>
      '¿Estás seguro de que quieres abandonar esta sala?';

  @override
  String get letsPlayGame => '¡Vamos a jugar! 🎮';

  @override
  String get letsStart => '¡Empecemos!';

  @override
  String levelLabel(Object level) {
    return 'Nivel $level';
  }

  @override
  String levelShort(Object level) {
    return 'N$level';
  }

  @override
  String get lightTheme => 'Tema claro';

  @override
  String get likertAgree => 'De acuerdo';

  @override
  String get likertDisagree => 'En desacuerdo';

  @override
  String get likertNeutral => 'Neutral';

  @override
  String get likertStronglyAgree => 'Totalmente de acuerdo';

  @override
  String get likertStronglyDisagree => 'Totalmente en desacuerdo';

  @override
  String get linkHabits => 'Vincular hábitos';

  @override
  String listCreated(Object title) {
    return 'Lista creada: $title';
  }

  @override
  String listCreatedMessage(Object title) {
    return 'Lista creada: $title';
  }

  @override
  String get listLabel => 'Lista';

  @override
  String get listNameHint => 'Ej: Salud';

  @override
  String get listNameLabel => 'Nombre de la lista';

  @override
  String get loadingHabits => 'Cargando hábitos...';

  @override
  String get logout => 'Cerrar sesión';

  @override
  String get longestStreak => 'Racha más larga';

  @override
  String get longestStreakLabel => 'Racha más larga';

  @override
  String get manageLists => 'Gestionar listas';

  @override
  String get manageListsSubtitle =>
      'Añadir una nueva lista, renombrar o eliminar.';

  @override
  String get manageOnGooglePlay => 'Gestionar en Google Play';

  @override
  String get manageSubscription => 'Gestionar Suscripción';

  @override
  String get manageSubscriptionDesc =>
      'Cambiar plan, cancelar o ver facturación';

  @override
  String get manageSubscriptionSubtitle =>
      'Administra tu suscripción a Mira Plus a través de Google Play';

  @override
  String get manageVisionTasks => 'Gestionar Tareas';

  @override
  String get manualFallback => 'Crear manualmente';

  @override
  String get maxOptionsReached => 'Puedes añadir un máximo de 12 opciones';

  @override
  String get meditation => 'Meditación';

  @override
  String get medium => 'Medio';

  @override
  String memberCountText(Object count) {
    return '$count miembros';
  }

  @override
  String get memberHabitsLabel => 'Hábitos del miembro';

  @override
  String get memberProfileTitle => 'Perfil del miembro';

  @override
  String get memberTableHeader => 'MIEMBRO';

  @override
  String membersCompletedStatus(Object completed, Object total) {
    return '$completed/$total miembros completados';
  }

  @override
  String membersCountText(Object count) {
    return '$count personas';
  }

  @override
  String get minLabel => 'min';

  @override
  String get mindfulness => 'Atención Plena';

  @override
  String get mintFresh => 'Menta Fresca';

  @override
  String get mintFreshDesc => 'Tonos frescos de menta y turquesa';

  @override
  String get minutes => 'Minutos';

  @override
  String get minutesSuffixShort => 'min';

  @override
  String get miraPlusActive => 'Mira Plus Activo';

  @override
  String get miraPlusInactive => 'Mira Plus Inactivo';

  @override
  String get miraPremium => 'Mira Premium';

  @override
  String get mondayShort => 'Lun';

  @override
  String get monthCount => 'Número de meses';

  @override
  String get monthCountHint => 'Ej: 12';

  @override
  String get monthSuffixShort => 'mes';

  @override
  String get monthly => 'Mensual';

  @override
  String monthlyDays(Object days) {
    return 'Días $days del mes';
  }

  @override
  String get monthlyDesc => 'En días específicos del mes';

  @override
  String get monthlyProgress => 'Progreso mensual';

  @override
  String get monthlyTrend => 'Tendencia mensual';

  @override
  String get monthsShort => 'Ene,Feb,Mar,Abr,May,Jun,Jul,Ago,Sep,Oct,Nov,Dic';

  @override
  String get mood => 'Estado de ánimo';

  @override
  String get moodAnalytics => 'Análisis del humor';

  @override
  String get moodBad => 'Malo';

  @override
  String get moodBadDesc => 'Pasando un mal momento';

  @override
  String get moodDeclining => 'Tu estado de ánimo parece estar decayendo';

  @override
  String get moodDistribution => 'Distribución del humor';

  @override
  String get moodExcellent => 'Excelente';

  @override
  String get moodExcellentDesc => 'Me siento increíble';

  @override
  String get moodFlow => 'Estado de ánimo';

  @override
  String get moodFlowSubtitle => 'Rastrea tu bienestar emocional';

  @override
  String get moodFlowTitle => '¿Cómo te sientes?';

  @override
  String get moodGood => 'Bueno';

  @override
  String get moodGoodDesc => 'Me siento positivo';

  @override
  String get moodGreat => 'Genial';

  @override
  String get moodImproving => '¡Tu estado de ánimo está mejorando!';

  @override
  String get moodLevelDescription =>
      'El estado de ánimo es tu estado emocional general a largo plazo.';

  @override
  String get moodNeutral => 'Neutral';

  @override
  String get moodNeutralDesc => 'Me siento bien';

  @override
  String get moodNext => 'Siguiente';

  @override
  String get moodOk => 'Bien';

  @override
  String get moodSave => 'Guardar';

  @override
  String get moodScreenTitle => 'Diario de ánimo';

  @override
  String get moodSelection => 'Selección de humor';

  @override
  String get moodStable => 'Tu estado de ánimo es relativamente estable';

  @override
  String get moodTerrible => 'Terrible';

  @override
  String get moodTerribleDesc => 'Me siento muy mal';

  @override
  String get moodTracker => 'Seguimiento del humor';

  @override
  String get moodTrend => 'Tendencia del humor (Últimos 30 días)';

  @override
  String get moreChartsButton => 'Más gráficos';

  @override
  String get mostActiveMemberLabel => 'Miembro más activo';

  @override
  String get mostCommonEmotion => 'Emoción más común';

  @override
  String get mostCommonMood => 'Humor más común';

  @override
  String get mostCommonReason => 'Razón más común';

  @override
  String get motivation => 'Motivación';

  @override
  String motivationBody(Object percent, Object period) {
    return '¡Buen trabajo! En $period has alcanzado una tasa de éxito del $percent%. Has hecho un gran progreso.';
  }

  @override
  String motivationDayStart(Object title) {
    return '¡Gran día para $title! 🌟';
  }

  @override
  String get motivationJourneyStart => '¡Cada viaje comienza con un solo paso!';

  @override
  String get motivationSmallSteps =>
      'Comienza con pequeños pasos para alcanzar grandes metas 💪';

  @override
  String motivationWaiting(Object title) {
    return '$title te espera 🚀';
  }

  @override
  String get mtdAverageShort => 'Prom. MTD';

  @override
  String get multiple => 'Múltiple';

  @override
  String get multipleSubItems => 'Múltiples sub-elementos';

  @override
  String get multipleSubItemsDesc => 'Múltiples sub-elementos';

  @override
  String get mustBePremiumToUse =>
      'Debes ser suscriptor Premium para usar esta función.';

  @override
  String get myBigGoal => 'Mi gran objetivo';

  @override
  String get myBoard => 'Mi tablero';

  @override
  String get mysticTheme => 'Místico';

  @override
  String get mysticThemeDesc => 'Tema púrpura místico';

  @override
  String nDays(Object days) {
    return '$days días';
  }

  @override
  String nDaysLabel(Object count) {
    return '$count días';
  }

  @override
  String get nameHint => 'Ej: Entrenamiento diario';

  @override
  String get nameLabel => 'Nombre';

  @override
  String get nameRequired => 'El nombre es obligatorio';

  @override
  String get nameYourVision => 'Nombra tu Visión';

  @override
  String get nameYourVisionDesc => 'Dale a tu visión un nombre significativo';

  @override
  String get nameYourVisionSubtitle =>
      'Dale a tu visión un nombre significativo';

  @override
  String get needAtLeastTwoOptions => 'Se necesitan al menos 2 opciones';

  @override
  String get newCategory => 'Nueva categoría';

  @override
  String get newHabit => 'Nuevo Hábito';

  @override
  String get newHabits => 'Nuevos hábitos';

  @override
  String get newList => 'Nueva lista';

  @override
  String get next => 'Siguiente';

  @override
  String get nextLabel => 'Siguiente';

  @override
  String get nextWeek => 'Semana que viene';

  @override
  String get nextYear => 'Próximo año';

  @override
  String get noActiveHabitsForMember =>
      'El miembro aún no tiene hábitos activos.';

  @override
  String get noBackups => 'No se encontraron copias';

  @override
  String get noBackupsFound => 'No se encontraron copias de seguridad.';

  @override
  String get noBadgesEarned => 'Aún no se han ganado insignias.';

  @override
  String get noDataLast7Days => 'No hay datos de los últimos 7 días';

  @override
  String get noDataThisMonth => 'No hay datos para este mes';

  @override
  String get noEndDate => 'Sin fecha de finalización';

  @override
  String get noEndDayDefaultsDaily =>
      'Cuando no se establece un día de finalización, este hábito aparecerá todos los días por defecto.';

  @override
  String get noEntriesYet => 'Aún no hay entradas';

  @override
  String get noEvents => 'Aún no hay eventos';

  @override
  String get noExpenseInThisCategory => 'No hay gastos en esta categoría';

  @override
  String get noExpenses => 'No hay gastos';

  @override
  String get noExpensesThisMonth => 'No hay gastos para este mes';

  @override
  String get noHabitsAdded => 'Aún no se han añadido hábitos';

  @override
  String get noHabitsAddedYet => 'Aún no se han añadido hábitos.';

  @override
  String get noHabitsInRoom => 'Aún no se han añadido hábitos';

  @override
  String get noHistory => 'Sin historial';

  @override
  String get noIncomeThisMonth => 'No hay ingresos para este mes';

  @override
  String get noItemsMatchFilters =>
      'Ningún elemento coincide con los filtros seleccionados';

  @override
  String get noLeaderboardData => 'Sin datos de ranking';

  @override
  String get noLinkedHabitsInVision =>
      'No hay hábitos vinculados a esta visión.';

  @override
  String get noMeasurableDataForMember =>
      'Aún no hay datos medibles disponibles para este miembro.';

  @override
  String get noMemberDataYet => 'Aún no hay datos de miembros.';

  @override
  String get noMoodData => 'Aún no hay datos de humor';

  @override
  String get noNotesYet => 'Aún no hay notas';

  @override
  String get noPlansAvailable => 'No hay planes disponibles por el momento.';

  @override
  String get noProgressYet => 'Aún no hay progreso';

  @override
  String get noReadyVisionsFound => 'No se encontraron visiones listas.';

  @override
  String get noRecordsThisMonth => 'No hay registros para este mes';

  @override
  String get noReportsYet => 'Aún no hay informes';

  @override
  String get noRoomsJoinedMessage =>
      'Crea una sala o únete a una con un código de invitación.\n¡Alcanza tus metas junto con tus amigos!';

  @override
  String get noRoomsJoinedTitle => 'Aún no te has unido a ninguna sala';

  @override
  String get noStatsAvailable => 'Sin estadísticas disponibles';

  @override
  String get noTasksYet => 'Aún no hay tareas';

  @override
  String get noTrendData => 'No hay datos suficientes para la tendencia';

  @override
  String get notAddedYet => 'Aún no añadido.';

  @override
  String get notGranted => 'No concedido';

  @override
  String get notSelected => 'No seleccionado';

  @override
  String get notUnlocked => 'No desbloqueado';

  @override
  String get noteOptional => 'Nota (opcional)';

  @override
  String get noteSharedSnackbar => '¡Nota compartida! ✨';

  @override
  String get notesSection => '📝 Notas';

  @override
  String get notificationBehavior => 'Comportamiento de notificaciones';

  @override
  String get notificationPermission => 'Permiso de notificación';

  @override
  String get notificationSettings => 'Configuración de notificaciones';

  @override
  String get notificationSettingsSubtitle =>
      'Configure sus preferencias de notificación';

  @override
  String get notificationTroubleshooting =>
      'Para que las notificaciones funcionen correctamente:\n\n• DESACTIVE la optimización de batería (Ajustes → Aplicaciones → Mira → Batería → Sin restricciones)\n• PERMITA la actividad en segundo plano\n• Asegúrese de que los permisos de notificación estén ACTIVADOS\n• Verifique el modo \'No molestar\'';

  @override
  String get notificationTypes => 'Tipos de notificaciones';

  @override
  String get notifications => 'Notificaciones';

  @override
  String get notificationsMasterSubtitle =>
      'Controlar todas las notificaciones de la aplicación';

  @override
  String get nudgeButtonLabel => 'Empujar';

  @override
  String get nudgeDefaultMessage =>
      '👊 Vamos, amigo, un poco más de esfuerzo hoy. Completa tus hábitos.';

  @override
  String nudgeNotification(Object name) {
    return '👊 ¡$name te está animando!';
  }

  @override
  String nudgeSuccessSnackbar(Object displayName) {
    return '¡$displayName fue animado! 👊';
  }

  @override
  String nudgeTitle(Object displayName) {
    return 'Animar a $displayName 👊';
  }

  @override
  String get numberLabel => 'Número';

  @override
  String get numericExample => 'Beber 8 vasos de agua al día';

  @override
  String get numericSettings => 'Configuración de objetivo numérico';

  @override
  String get numericTypeDesc => 'Seguimiento de números';

  @override
  String get numericalDescription => 'Seguimiento de objetivo numérico';

  @override
  String get numericalGoalShort => 'Objetivo numérico';

  @override
  String get numericalType => 'Valor Numérico';

  @override
  String get oceanTheme => 'Océano';

  @override
  String get oceanThemeDesc => 'Tema azul tranquilo';

  @override
  String get off => 'Desactivado';

  @override
  String get offLabel => 'Desactivado';

  @override
  String get ok => 'OK';

  @override
  String get onDailyLimit => 'Estás en tu límite diario.';

  @override
  String get onPeriodic => 'En intervalos específicos';

  @override
  String get onSpecificMonthDays => 'En días específicos del mes';

  @override
  String get onSpecificWeekdays => 'En días específicos de la semana';

  @override
  String get onSpecificYearDays => 'En días específicos del año';

  @override
  String get onboardingQ1 =>
      'Disfruto probar nuevas experiencias y explorar cosas desconocidas.';

  @override
  String get onboardingQ10 =>
      'Planifico con anticipación eventos y tareas importantes.';

  @override
  String get onboardingQ11 =>
      'Me gusta probar enfoques diferentes en lugar de ceñirme a un solo método.';

  @override
  String get onboardingQ12 =>
      'Me mantengo tranquilo bajo presión y me recupero rápidamente de los contratiempos.';

  @override
  String get onboardingQ2 =>
      'Mantengo mi espacio organizado y prefiero tener una rutina diaria estructurada.';

  @override
  String get onboardingQ3 =>
      'Me siento con energía cuando estoy con otras personas y disfruto de las reuniones sociales.';

  @override
  String get onboardingQ4 =>
      'Prefiero trabajar con otros y considero que la cooperación es más efectiva que la competencia.';

  @override
  String get onboardingQ5 =>
      'Manejo las situaciones estresantes con calma y rara vez me siento ansioso.';

  @override
  String get onboardingQ6 =>
      'Disfruto de actividades creativas como el arte, la música o la escritura.';

  @override
  String get onboardingQ7 =>
      'Me fijo metas claras y trabajo con constancia para lograrlas.';

  @override
  String get onboardingQ8 =>
      'Prefiero las actividades en grupo a pasar tiempo a solas.';

  @override
  String get onboardingQ9 =>
      'A menudo considero los sentimientos de los demás antes de tomar decisiones.';

  @override
  String get onboardingQuizIntro =>
      'Responde algunas preguntas para ayudarnos a entender mejor tu personalidad. Se basa en investigaciones psicológicas científicamente validadas.';

  @override
  String get onboardingWelcomeDesc =>
      'Tu rastreador de hábitos personal que crece contigo. Descubramos tu personalidad única y sugiramos hábitos hechos a tu medida.';

  @override
  String get onboardingWelcomeTitle => 'Bienvenido a Mira';

  @override
  String get once => 'Una vez';

  @override
  String get open => 'Abrir';

  @override
  String get openBatteryOptimization => 'Abrir optimización de batería';

  @override
  String get openNotificationSettings =>
      'Abrir configuración de notificaciones';

  @override
  String get openSystemSettings => 'Abrir configuración del sistema';

  @override
  String get option1 => 'Opción 1';

  @override
  String get option2 => 'Opción 2';

  @override
  String get optional => 'opcional';

  @override
  String get optionalLabel => 'opcional';

  @override
  String get other => 'Otro';

  @override
  String get outline => 'Contorno';

  @override
  String get outlineColor => 'Color del contorno';

  @override
  String get overall => 'General';

  @override
  String get overallProgress => 'Progreso general';

  @override
  String get overview => 'Resumen';

  @override
  String get pages => 'Páginas';

  @override
  String get pastelColors => 'Colores pastel';

  @override
  String get pause => 'Pausa';

  @override
  String get perMonth => '/mes';

  @override
  String get perYear => '/año';

  @override
  String get periodic => 'Periódico';

  @override
  String get periodicDesc => 'En intervalos de días específicos';

  @override
  String get periodicSelection => 'Selección periódica';

  @override
  String get personalizedInsights => 'Perspectivas personalizadas';

  @override
  String get photo => 'Foto';

  @override
  String get pickFromCalendar => 'Elegir del calendario';

  @override
  String get pickTime => 'Elegir hora';

  @override
  String get pickTodaysMood => 'Elige el estado de ánimo de hoy';

  @override
  String get plannedMonthlySpend => 'Gasto mensual planificado';

  @override
  String plansLoadError(Object error) {
    return 'Error al cargar los planes: $error';
  }

  @override
  String get plateColor => 'Color de la placa';

  @override
  String get playAgain => 'Jugar de nuevo';

  @override
  String get pleaseEnterEmail => 'Por favor, introduce tu correo';

  @override
  String get pleaseFillAllFields => 'Por favor, rellena todos los campos';

  @override
  String get pointsTableHeader => 'PUNTOS';

  @override
  String get pomodoroAndCustomTimers =>
      'Pomodoro y temporizadores personalizados';

  @override
  String get premiumBenefits => 'Beneficios Premium:';

  @override
  String get premiumFeature => 'Función Premium';

  @override
  String get premiumFeatureLabel => 'Función Premium';

  @override
  String get premiumFeatures => 'Funciones Premium';

  @override
  String get premiumPlans => 'Planes Premium';

  @override
  String get previous => 'Anterior';

  @override
  String get previousYear => 'Año anterior';

  @override
  String get prioritizeTaskSubtitle => 'Priorizar esta tarea';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get privacyPolicyTitle => 'Política de privacidad';

  @override
  String get privacySecurity => 'Privacidad y seguridad';

  @override
  String get privacySecuritySubtitle =>
      'Gestionar ajustes y opciones de eliminación de datos';

  @override
  String get processingWait => 'Procesando, por favor espera...';

  @override
  String get productivity => 'Productividad';

  @override
  String get profile => 'Perfil';

  @override
  String get profileInfo => 'Información del perfil';

  @override
  String get profileUpdated => 'Perfil actualizado';

  @override
  String get progressJourneyMessage =>
      'A medida que completes tus hábitos, este gráfico tomará forma con tu éxito ✨';

  @override
  String get progressJourneyStarts => 'Comienza el viaje del progreso';

  @override
  String get promoCodeActiveMessage =>
      'Tu acceso Premium se ha activado mediante un código promocional ✨';

  @override
  String get promoCodeAlreadyUsed =>
      'Ya se ha utilizado un código promocional en esta cuenta.';

  @override
  String get promoCodeHint => 'Introduce tu código promocional';

  @override
  String get promoCodeInvalid =>
      'Código promocional no válido. Por favor, compruébalo e inténtalo de nuevo.';

  @override
  String get promoCodeLabel => 'Código promocional';

  @override
  String get promoCodeSuccess =>
      '🎉 ¡Código promocional aplicado con éxito! Acceso Premium activado.';

  @override
  String get quickSuggestions => 'Sugerencias rápidas';

  @override
  String get rankingAndHabitsSection => '🏆 Ranking y Hábitos';

  @override
  String get readBook => 'Leer un libro';

  @override
  String get readyVisionsLoadFailed =>
      'No se pudieron cargar las visiones listas.';

  @override
  String get reasonAcademic => 'Académico';

  @override
  String get reasonFinance => 'Finanzas';

  @override
  String get reasonHealth => 'Salud';

  @override
  String get reasonOther => 'Otro';

  @override
  String get reasonPersonalGrowth => 'Desarrollo Personal';

  @override
  String get reasonRelationship => 'Relación';

  @override
  String get reasonSelection => '¿Cuál es la razón de este estado?';

  @override
  String get reasonSocial => 'Social';

  @override
  String get reasonTitle => 'Razón';

  @override
  String get reasonWeather => 'Clima';

  @override
  String get reasonWork => 'Trabajo';

  @override
  String get recommendedHabits => 'Hábitos recomendados para ti';

  @override
  String get recurringMonthlyDesc =>
      'Añadir automáticamente cada mes en la fecha seleccionada';

  @override
  String get recurringMonthlyTitle => 'Recurrente (mensual)';

  @override
  String get refreshList => 'Refrescar lista';

  @override
  String get refundPolicy =>
      'Las solicitudes de reembolso están sujetas a las políticas de Google Play. Puedes solicitarlas desde la Play Store.';

  @override
  String get reload => 'Recargar';

  @override
  String get remainingToday => 'Restante hoy';

  @override
  String get reminder => 'Recordatorio';

  @override
  String get reminderDisabled => 'Recordatorio desactivado';

  @override
  String get reminderEnabled => 'Recordatorio activado';

  @override
  String get reminderFrequency => 'Frecuencia del recordatorio';

  @override
  String get reminderLabel => 'Recordatorio';

  @override
  String get reminderSettings => 'Ajustes de recordatorios';

  @override
  String get reminderTime => 'Hora del recordatorio';

  @override
  String get removeFromList => 'Eliminar de la lista';

  @override
  String get repeatEveryDay => 'Se repite todos los días';

  @override
  String repeatEveryNDays(Object days) {
    return 'Repetir cada N días';
  }

  @override
  String get reportAlreadyExists => 'Ya existe un informe para esta semana.';

  @override
  String get reportBug => 'Informar de un error';

  @override
  String get reportBugDescription =>
      'Describe el problema que encontraste en detalle a continuación.';

  @override
  String get reportBugSubtitle => 'Informa sobre los problemas que encuentres';

  @override
  String get reportCreatedSuccess => '¡Informe creado! ✨';

  @override
  String get reset => 'Reiniciar';

  @override
  String get resetAction => 'Reiniciar';

  @override
  String get resetOnboarding => 'Reiniciar introducción';

  @override
  String get resetOnboardingDescription =>
      'Esto borrará los resultados actuales de tu test de personalidad y te permitirá volver a hacerlo.';

  @override
  String get resetOnboardingTitle => '¿Reiniciar introducción?';

  @override
  String get restore => 'Restaurar';

  @override
  String get restoreError => 'Error de restauración';

  @override
  String get restoreFailed => 'Error en la restauración';

  @override
  String get restoreLatest => 'Restaurar última copia';

  @override
  String get restorePurchases => 'Restaurar compras';

  @override
  String restoreSuccess(Object content) {
    return 'Descargado: $content';
  }

  @override
  String get restoreSuccessMessage =>
      'Tus datos se han restaurado con éxito. Recomendamos reiniciar la aplicación para que los cambios surtan efecto por completo.';

  @override
  String get retakePersonalityTest => 'Volver a hacer test de personalidad';

  @override
  String get retakePersonalityTestDesc => 'Redescubre tu tipo de personaje';

  @override
  String get retakeRhythmTest => 'Volver a hacer test de ritmo';

  @override
  String get retakeRhythmTestDesc => 'Reconfigura tu reloj biológico';

  @override
  String get retry => 'Reintentar';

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
  String get rhythmA2_1 => 'Mucho cansancio';

  @override
  String get rhythmA2_2 => 'Bastante cansancio';

  @override
  String get rhythmA2_3 => 'Un poco de cansancio';

  @override
  String get rhythmA2_4 => 'Ningún cansancio';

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
  String get rhythmA5_1 => 'Claramente de mañana';

  @override
  String get rhythmA5_2 => 'Más bien de mañana';

  @override
  String get rhythmA5_3 => 'Más bien de noche';

  @override
  String get rhythmA5_4 => 'Claramente de noche';

  @override
  String get rhythmAnalyzing => 'Ritmo Vivo está analizando...';

  @override
  String get rhythmBenefit1 => 'Tarea correcta en el momento correcto';

  @override
  String get rhythmBenefit2 => 'Sin fatiga de decisión';

  @override
  String get rhythmBenefit3 => 'Personalización cada semana';

  @override
  String get rhythmChronoEvening => 'Tipo vespertino (Búho nocturno)';

  @override
  String get rhythmChronoIntermediate => 'Tipo intermedio (Equilibrado)';

  @override
  String get rhythmChronoMorning => 'Tipo matutino (Madrugador)';

  @override
  String get rhythmDisclaimer =>
      'Estos no son resultados definitivos. Ritmo Vivo se ajustará a medida que te conozca.';

  @override
  String get rhythmEnergyHint => 'Entrenamiento, actividad física';

  @override
  String get rhythmFocusHint => 'Trabajo mental, análisis, aprendizaje';

  @override
  String get rhythmHabitSuggestionTitle => 'Horarios recomendados para ti:';

  @override
  String get rhythmLightHint => 'Correos, redes sociales, tareas pequeñas';

  @override
  String get rhythmQ1 =>
      'Si dependiera solo de ti y no tuvieras nada previsto al día siguiente, ¿a qué hora te levantarías?';

  @override
  String get rhythmQ2 =>
      '¿Qué cansancio sueles sentir durante la primera media hora después de despertarte?';

  @override
  String get rhythmQ3 =>
      'Tienes la noche libre y nada previsto al día siguiente. ¿A qué hora te acostarías?';

  @override
  String get rhythmQ4 => '¿A qué hora del día te sientes mejor (más enérgico)?';

  @override
  String get rhythmQ5 =>
      '¿Te consideras una persona \'mañanera\' o \'nocturna\'?';

  @override
  String get rhythmReflectionHint => 'Diario, lectura, preparación para dormir';

  @override
  String get rhythmResultGotIt => 'Genial, empecemos';

  @override
  String get rhythmResultSubtitle =>
      'Basándonos en tus datos, hemos dividido tu día en secciones para ti.';

  @override
  String get rhythmResultTitle => 'Tu perfil de reloj biológico';

  @override
  String get rhythmTeaserCta => 'Ver paquetes';

  @override
  String get rhythmTeaserSkip => 'Saltar';

  @override
  String get rhythmTeaserSubtitle =>
      'Ritmo Vivo aprende tus momentos más productivos y ubica los hábitos en el momento adecuado.';

  @override
  String get rhythmTeaserTitle =>
      'Gana hábitos con máxima eficiencia según tu reloj biológico';

  @override
  String get rhythmWindowEnergy => 'Tiempo de Energía';

  @override
  String get rhythmWindowEnergyDesc => 'Movimiento, acción, deporte';

  @override
  String get rhythmWindowFocus => 'Tiempo de Foco';

  @override
  String get rhythmWindowFocusDesc => 'Claridad mental, aprendizaje, análisis';

  @override
  String get rhythmWindowLight => 'Tiempo Ligero';

  @override
  String get rhythmWindowLightDesc => 'Bajo esfuerzo, tareas pequeñas';

  @override
  String get rhythmWindowNoProfileHint =>
      'Completa el test de ritmo para recibir sugerencias personalizadas';

  @override
  String get rhythmWindowReflection => 'Tiempo de Reflexión';

  @override
  String get rhythmWindowReflectionDesc => 'Diario, meditación, cierre';

  @override
  String get rhythmWindowStepSubtitle =>
      '¿En qué franja horaria te gustaría realizar este hábito?';

  @override
  String get rhythmWindowStepTitle => 'Franja horaria más adecuada';

  @override
  String get roomFabLabel => 'Sala';

  @override
  String get roomMembersLabel => 'MIEMBROS DE LA SALA';

  @override
  String get roomNameHint => 'Ej: Equipo de Rutina Mañanera';

  @override
  String get roomNameLabel => 'Nombre de la sala';

  @override
  String get roomNotFoundError => 'No se encontró ninguna sala con este código';

  @override
  String get roomSummaryHeader => 'RESUMEN DE LA SALA';

  @override
  String get roundCorners => 'Redondear esquinas';

  @override
  String ruleEnteredDurationAtLeast(Object target) {
    return 'Regla: Duración introducida ≥ $target';
  }

  @override
  String ruleEnteredDurationAtMost(Object target) {
    return 'Regla: Duración introducida ≤ $target';
  }

  @override
  String ruleEnteredDurationExactly(Object target) {
    return 'Regla: Duración introducida = $target';
  }

  @override
  String ruleEnteredValueAtLeast(Object target) {
    return 'Regla: Valor introducido ≥ $target';
  }

  @override
  String ruleEnteredValueAtMost(Object target) {
    return 'Regla: Valor introducido ≤ $target';
  }

  @override
  String ruleEnteredValueExactly(Object target) {
    return 'Regla: Valor introducido = $target';
  }

  @override
  String get runningLabel => 'EN EJECUCIÓN';

  @override
  String get saturdayShort => 'Sáb';

  @override
  String get save => 'Guardar';

  @override
  String get saveButton => 'Guardar';

  @override
  String get saveChanges => 'Guardar cambios';

  @override
  String get saveEntry => 'Guardar entrada';

  @override
  String get saveError => 'Ocurrió un error al guardar';

  @override
  String get saved => 'Guardado';

  @override
  String get saving => 'Guardando...';

  @override
  String get savingsBudgetPlan => 'Plan de Ahorro / Presupuesto';

  @override
  String get scheduleHabit => 'Establece el horario de tu hábito';

  @override
  String get scheduleLabel => 'Horario';

  @override
  String get schedulingOptions => 'Opciones de programación';

  @override
  String get seconds => 'Segundos';

  @override
  String get seeFullSubscriptionInfo =>
      'Ver información completa de la suscripción';

  @override
  String get select => 'Seleccionar';

  @override
  String get selectAll => 'Seleccionar todo';

  @override
  String get selectAtLeastOneDay => 'Por favor, selecciona al menos un día';

  @override
  String get selectCategory => 'Seleccionar Categoría';

  @override
  String get selectDate => 'Seleccionar fecha';

  @override
  String get selectDay => 'Seleccionar día';

  @override
  String get selectDuration => 'Seleccionar duración';

  @override
  String get selectEmoji => 'Seleccionar emoji';

  @override
  String get selectEndDate => 'Seleccionar fecha de fin';

  @override
  String get selectFrequency => 'Seleccionar frecuencia';

  @override
  String get selectHabitLabel => 'Seleccionar Hábito';

  @override
  String get selectHabitType => 'Seleccionar Tipo de Hábito';

  @override
  String get selectHabitsToAdd =>
      'Selecciona los hábitos que quieres añadir a tu rutina diaria:';

  @override
  String get selectMonthTooltip => 'Seleccionar mes';

  @override
  String get selectReason => 'Seleccionar razón';

  @override
  String get selectReasonDesc => '¿Qué factor afectó más a tu día?';

  @override
  String get selectReportType => 'Seleccionar tipo de informe:';

  @override
  String get selectSubEmotion => 'Seleccionar sub-emoción';

  @override
  String get selectSubEmotionDesc => '¿Qué sub-emoción te describe mejor?';

  @override
  String get selectTime => 'Seleccionar hora';

  @override
  String get selectYourCurrentMood => 'Selecciona tu estado de ánimo actual';

  @override
  String get selectYourMood => 'Selecciona tu humor';

  @override
  String selectedDaysOfMonth(Object sorted) {
    return 'Días $sorted del mes';
  }

  @override
  String get send => 'Enviar';

  @override
  String get sendBackward => 'Enviar atrás';

  @override
  String get setAsTodayFocus => 'Establecer como foco de hoy';

  @override
  String get setVisionTimeline => 'Establece la línea de tiempo para tu visión';

  @override
  String get settings => 'Ajustes';

  @override
  String get shareAsLink => 'Compartir como enlace';

  @override
  String get shareBoard => 'Compartir tablero';

  @override
  String get shareButton => 'Compartir';

  @override
  String get shareDashboard => 'Compartir Panel';

  @override
  String get shareInviteCodeMessage => 'Comparte este código con tus amigos:';

  @override
  String get shareLinkCopied =>
      'Enlace para compartir copiado al portapapeles.';

  @override
  String get shareNoteHint => 'Comparte tus pensamientos...';

  @override
  String get shareNoteTitle => 'Compartir Nota';

  @override
  String get shareNoteTooltip => 'Compartir Nota';

  @override
  String get shareVision => 'Compartir visión';

  @override
  String get showProgress => 'Mostrar progreso';

  @override
  String get showText => 'Mostrar textos';

  @override
  String get shuffle => 'Mezclar';

  @override
  String get signInFailed =>
      'El inicio de sesión falló. Por favor, inténtalo de nuevo.';

  @override
  String get signInToSaveData => 'Inicia sesión para guardar datos';

  @override
  String get signInWithGoogle => 'Iniciar sesión con Google';

  @override
  String get signInWithGoogleButton => 'Iniciar sesión con Google';

  @override
  String get signInWithGoogleDesc =>
      'Conecta tu cuenta de Google para continuar. Tu información de perfil se rellenará automáticamente.';

  @override
  String get signInWithGoogleTitle => 'Inicia sesión con tu cuenta de Google';

  @override
  String get signOut => 'Cerrar Sesión';

  @override
  String get signOutConfirmation =>
      '¿Estás seguro de que quieres cerrar sesión?';

  @override
  String get simpleHabit => 'Hábito simple';

  @override
  String get simpleHabitColorSubtitle => 'Refleja la personalidad de tu hábito';

  @override
  String get simpleHabitColorTitle => 'Elige un color';

  @override
  String get simpleHabitEmojiSubtitle =>
      '¡Haz que tu hábito sea más divertido!';

  @override
  String get simpleHabitEmojiTitle => 'Elige un emoji que lo represente';

  @override
  String get simpleHabitFrequencySubtitle => 'Establece tus objetivos';

  @override
  String get simpleHabitFrequencyTitle =>
      '¿Con qué frecuencia quieres hacerlo?';

  @override
  String get simpleHabitMonthDaysSubtitle =>
      'Elige los días en que estará activo';

  @override
  String get simpleHabitMonthDaysTitle => '¿Qué días del mes?';

  @override
  String get simpleHabitNameSubtitle => '¿Qué quieres convertir en un hábito?';

  @override
  String get simpleHabitNameTitle => 'Dale un nombre a tu hábito';

  @override
  String get simpleHabitPeriodicSubtitle =>
      'Establece el intervalo de repetición';

  @override
  String get simpleHabitPeriodicTitle => '¿Cada cuántos días?';

  @override
  String get simpleHabitPreviewSubtitle => '¿Todo parece estar correcto?';

  @override
  String get simpleHabitPreviewTitle => '¡Genial! Aquí tienes tu hábito';

  @override
  String get simpleHabitReminderSubtitle =>
      'No pierdas tu hábito con el recordatorio diario';

  @override
  String get simpleHabitReminderTitle => '¿Quieres que te lo recuerde?';

  @override
  String get simpleHabitStartDateSubtitle =>
      'Elige un punto de partida para tu viaje';

  @override
  String get simpleHabitStartDateTitle => '¿Cuándo empezarás?';

  @override
  String get simpleHabitSubtitle => 'Crea un hábito rápidamente';

  @override
  String get simpleHabitTargetOne => 'Hábito simple (objetivo = 1)';

  @override
  String get simpleHabitTitle => 'Hábito Simple';

  @override
  String get simpleHabitTypeDescription =>
      'Para tareas diarias. Completar o no completar.';

  @override
  String get simpleHabitWeekdaysSubtitle =>
      'Elige los días en que estará activo';

  @override
  String get simpleHabitWeekdaysTitle => '¿Qué días?';

  @override
  String get simpleHabitWizardDesc =>
      'Te guiaré paso a paso. ¡Creemos un hábito genial juntos!';

  @override
  String get simpleHabitWizardTitle =>
      '¿Estás listo para ganar un nuevo hábito?';

  @override
  String get simpleTypeShort => 'Simple';

  @override
  String get skip => 'Saltar';

  @override
  String get skipOnboarding => 'Saltar';

  @override
  String get skipTest => 'Saltar test';

  @override
  String get social => 'Social';

  @override
  String get socialFeaturesGuestMessage =>
      'Debes iniciar sesión con Google para crear salas con amigos y seguir el progreso mutuo.';

  @override
  String get socialFeaturesTitle => 'Funciones Sociales';

  @override
  String get socialFeedTitle => 'Flujo';

  @override
  String get socialRoomsTitle => 'Salas Sociales';

  @override
  String get softCloud => 'Nube suave';

  @override
  String get softCloudDesc => 'Como una nube, suave como un sueño';

  @override
  String get softPeach => 'Melocotón Suave';

  @override
  String get softPeachDesc => 'Tonos cálidos de melocotón y crema';

  @override
  String get sound => 'Sonido';

  @override
  String get soundAlerts => 'Alertas sonoras';

  @override
  String get soundSubtitle => 'Reproducir sonido con las notificaciones';

  @override
  String get specificDaysOfMonth => 'Días específicos del mes';

  @override
  String get specificDaysOfWeek => 'Días específicos de la semana';

  @override
  String get specificDaysOfYear => 'Días específicos del año';

  @override
  String get spendingAdvisorNoBudget =>
      'Establece un presupuesto para recibir consejos.';

  @override
  String get spendingAdvisorOnTrack =>
      '¡Genial! Estás cumpliendo totalmente con tu presupuesto.';

  @override
  String get spendingAdvisorOverBudget =>
      'Has excedido el presupuesto. Detén tus gastos.';

  @override
  String spendingAdvisorSafe(Object amount) {
    return 'Puedes gastar $amount al día.';
  }

  @override
  String get spendingAdvisorTitle => 'Asesor de Gastos';

  @override
  String spendingAdvisorWarning(Object amount) {
    return 'Reduce el gasto diario en $amount para mantenerte en tu límite.';
  }

  @override
  String spendingLessThanDailyAvg(Object amount) {
    return '¡Genial! Estás gastando $amount menos que el promedio diario.';
  }

  @override
  String spendingMoreThanDailyAvg(Object amount) {
    return '¡Aviso! Estás gastando $amount más que el promedio diario.';
  }

  @override
  String get spin => 'GIRAR';

  @override
  String get spinAgain => 'Girar de nuevo';

  @override
  String get start => 'Iniciar';

  @override
  String get startDate => 'Fecha de inicio';

  @override
  String get startDateLabel => 'Inicio';

  @override
  String get startDayLabel => 'Día de inicio (1-365)';

  @override
  String get startJourney => 'Comienza tu viaje';

  @override
  String get startTest => 'Iniciar test';

  @override
  String get startTestDesc =>
      'Si completas el test, recibirás sugerencias adecuadas a tu personalidad y hábitos recomendados. Puedes saltar este paso ahora si lo deseas.';

  @override
  String get startTestTitle => '¿Quieres comenzar el test de personalidad?';

  @override
  String get startTime => 'Hora de inicio';

  @override
  String get startTrackingFinances =>
      'Comienza a rastrear tus finanzas y toma el control de tus gastos.';

  @override
  String get startTrackingMood =>
      'Comienza a registrar tu humor para ver los análisis';

  @override
  String get startsOn => 'Comienza el';

  @override
  String get statsActiveDays => 'Días activos';

  @override
  String get statusLabel => 'Estado';

  @override
  String get step => 'Paso';

  @override
  String stepOf(Object current, Object total) {
    return 'Paso $current / $total';
  }

  @override
  String get steps => 'Pasos';

  @override
  String get stopwatchLabel => 'CRONÓMETRO';

  @override
  String streakDays(Object count) {
    return '$count días';
  }

  @override
  String get streakIndicator => 'Indicador de racha';

  @override
  String get streakIndicatorDesc => 'Mostrar efectos de fuego y hielo';

  @override
  String get subEmotionAmazing => 'Increíble';

  @override
  String get subEmotionAngry => 'Enojado';

  @override
  String get subEmotionAnxious => 'Ansioso';

  @override
  String get subEmotionBlessed => 'Afortunado';

  @override
  String get subEmotionBored => 'Aburrido';

  @override
  String get subEmotionCalm => 'Calmado';

  @override
  String get subEmotionCheerful => 'Alegre';

  @override
  String get subEmotionConfident => 'Confiado';

  @override
  String get subEmotionConfused => 'Confundido';

  @override
  String get subEmotionDemoralized => 'Desmoralizado';

  @override
  String get subEmotionDetermined => 'Decidido';

  @override
  String get subEmotionDistracted => 'Distraído';

  @override
  String get subEmotionDrained => 'Agotado';

  @override
  String get subEmotionEmpty => 'Vacío';

  @override
  String get subEmotionEnergetic => 'Enérgico';

  @override
  String get subEmotionEnthusiastic => 'Entusiasta';

  @override
  String get subEmotionEuphoric => 'Eufórico';

  @override
  String get subEmotionExcited => 'Emocionado';

  @override
  String get subEmotionExhausted => 'Extenuado';

  @override
  String get subEmotionGrateful => 'Agradecido';

  @override
  String get subEmotionGuilty => 'Culpable';

  @override
  String get subEmotionHappy => 'Feliz';

  @override
  String get subEmotionHelpless => 'Indefenso';

  @override
  String get subEmotionHopeful => 'Esperanzado';

  @override
  String get subEmotionHopeless => 'Desesperanzado';

  @override
  String get subEmotionHurt => 'Dolido';

  @override
  String get subEmotionIndecisive => 'Indeciso';

  @override
  String get subEmotionInsecure => 'Inseguro';

  @override
  String get subEmotionLonely => 'Solitario';

  @override
  String get subEmotionLoving => 'Cariñoso';

  @override
  String get subEmotionMotivated => 'Motivado';

  @override
  String get subEmotionNumb => 'Insensible';

  @override
  String get subEmotionOrdinary => 'Ordinario';

  @override
  String get subEmotionOverwhelmed => 'Abrumado';

  @override
  String get subEmotionPeaceful => 'Pacífico';

  @override
  String get subEmotionProud => 'Orgulloso';

  @override
  String get subEmotionRegretful => 'Arrepentido';

  @override
  String get subEmotionSad => 'Triste';

  @override
  String get subEmotionSelection =>
      'Describamos este sentimiento más detalladamente';

  @override
  String get subEmotionStressed => 'Estresado';

  @override
  String get subEmotionTired => 'Cansado';

  @override
  String get subEmotionUnstoppable => 'Imparable';

  @override
  String get subscribeToEnjoyPremium =>
      'Suscríbete para disfrutar de las funciones premium';

  @override
  String get subscription => 'Suscripción';

  @override
  String get subscriptionDetails => 'Detalles de la suscripción';

  @override
  String subtaskIndex(Object index) {
    return 'Subtarea $index';
  }

  @override
  String get subtasks => 'Subtareas';

  @override
  String get subtasksTitle => 'Subtareas';

  @override
  String get subtasksType => 'Subtareas';

  @override
  String get subtasksTypeDesc => 'Múltiples tareas';

  @override
  String get success => 'Éxito';

  @override
  String get successfulDayLegend => 'Día exitoso';

  @override
  String successfulDaysCount(Object count) {
    return '$count Días Exitosos';
  }

  @override
  String get sundayShort => 'Dom';

  @override
  String get systemInfo => 'Información del sistema';

  @override
  String get systemTheme => 'Tema del sistema';

  @override
  String get tapFabToCreate => 'Presiona el botón + para comenzar';

  @override
  String get tapSpinToStart => 'Toca el botón central para girar la ruleta';

  @override
  String get tapToPickImage => 'Toca para elegir una imagen';

  @override
  String get target => 'Objetivo';

  @override
  String get targetDurationMinutes => 'Duración objetivo (minutos)';

  @override
  String targetShort(Object value) {
    return 'Objetivo: $value';
  }

  @override
  String get targetType => 'Tipo de objetivo';

  @override
  String get targetValue => 'Valor objetivo';

  @override
  String get targetValueLabel => 'Valor objetivo';

  @override
  String get taskAdded => 'Tarea añadida';

  @override
  String taskAddedSnackbar(Object title) {
    return '¡Tarea $title añadida! ✅';
  }

  @override
  String get taskCompleted => 'Completada';

  @override
  String taskDeletedMessage(Object title) {
    return 'Tarea eliminada: $title';
  }

  @override
  String get taskDescription => 'Descripción (Opcional)';

  @override
  String get taskPending => 'Pendiente';

  @override
  String get taskTitle => 'Título de la tarea';

  @override
  String get taskTitleRequired => 'El título de la tarea es obligatorio';

  @override
  String get tellMeYourDream =>
      'Cuéntame tu sueño. Te ayudaré a construir un Tablero de Visión.';

  @override
  String get tellUsMore => 'Cuéntanos más';

  @override
  String get templateDetailsNotFound =>
      'No se encontraron detalles de la plantilla';

  @override
  String get templatesTabManual => 'Manual';

  @override
  String get templatesTabReady => 'Listo';

  @override
  String get testsSection => 'Tests';

  @override
  String get textLabel => 'Texto';

  @override
  String get theWinnerIs => 'Ganador:';

  @override
  String get theme => 'Tema';

  @override
  String get themeAbyss => 'Abismo';

  @override
  String get themeAbyssDesc => 'Oscuro y sofisticado';

  @override
  String get themeBlush => 'Rubor';

  @override
  String get themeBlushDesc => 'Dulce y femenino';

  @override
  String get themeCotton => 'Algodón';

  @override
  String get themeCottonDesc => 'Neutro y cálido';

  @override
  String get themeCream => 'Crema';

  @override
  String get themeCreamDesc => 'Cálido y suave';

  @override
  String get themeCrimson => 'Carmesí';

  @override
  String get themeCrimsonDesc => 'Audaz y apasionado';

  @override
  String get themeDetails => 'Detalles del tema';

  @override
  String get themeForest => 'Bosque';

  @override
  String get themeForestDesc => 'Rico y orgánico';

  @override
  String get themeLavender => 'Lavanda';

  @override
  String get themeLavenderDesc => 'Púrpura tranquilo';

  @override
  String get themeMatcha => 'Matcha';

  @override
  String get themeMatchaDesc => 'Verde fresco';

  @override
  String get themeMauve => 'Malva';

  @override
  String get themeMauveDesc => 'Elegante y romántico';

  @override
  String get themeMidnight => 'Medianoche';

  @override
  String get themeMidnightDesc => 'Profundo y misterioso';

  @override
  String get themeOcean => 'Océano';

  @override
  String get themeOceanDesc => 'Profundo y sereno';

  @override
  String get themeRose => 'Rosa';

  @override
  String get themeRoseDesc => 'Rosa cálido';

  @override
  String get themeSelection => 'Selección de tema';

  @override
  String get themeSky => 'Cielo';

  @override
  String get themeSkyDesc => 'Azul fresco';

  @override
  String get themeSlate => 'Pizarra';

  @override
  String get themeSlateDesc => 'Gris moderno';

  @override
  String get themeSunset => 'Atardecer';

  @override
  String get themeSunsetDesc => 'Cálido y dorado';

  @override
  String get themeVintageRed => 'Rojo Vintage';

  @override
  String get themeVintageRedDesc => 'Rojo clásico y atemporal';

  @override
  String get thisFeatureIsPremium => 'Esta función es Premium';

  @override
  String get thisMonth => 'Este mes';

  @override
  String get thisWeek => 'Esta semana';

  @override
  String get thisYear => 'Este año';

  @override
  String get thursdayShort => 'Jue';

  @override
  String get timer => 'Temporizador';

  @override
  String get timerCreateTimerHabitFirst =>
      'Crea primero un hábito de temporizador';

  @override
  String get timerDescription => 'Seguimiento basado en tiempo';

  @override
  String get timerExample => 'Haz un entrenamiento de 30 minutos';

  @override
  String get timerHabitLabel => 'Hábito con Temporizador';

  @override
  String get timerPause => 'Pausa';

  @override
  String timerPendingDurationLabel(Object duration) {
    return 'Tiempo pendiente: $duration';
  }

  @override
  String timerPendingLabel(Object duration) {
    return 'En espera: $duration';
  }

  @override
  String get timerPomodoroBreakPhase => 'Descanso';

  @override
  String timerPomodoroCompletedWork(Object count) {
    return 'Trabajo completado: $count';
  }

  @override
  String get timerPomodoroLongBreakIntervalLabel =>
      'Ciclo de descanso largo (ej: 4)';

  @override
  String get timerPomodoroLongBreakMinutesLabel => 'Descanso largo (min)';

  @override
  String get timerPomodoroSettings => 'Ajustes de Pomodoro';

  @override
  String get timerPomodoroShortBreakMinutesLabel => 'Descanso corto (min)';

  @override
  String get timerPomodoroSkipPhase => 'Saltar fase';

  @override
  String get timerPomodoroWorkMinutesLabel => 'Trabajo (min)';

  @override
  String get timerPomodoroWorkPhase => 'Trabajo';

  @override
  String get timerQuickPresets => 'Ajustes rápidos';

  @override
  String get timerResume => 'Continuar';

  @override
  String get timerSaveDurationTitle => 'Guardar duración';

  @override
  String get timerSaveSessionTitle => 'Guardar sesión';

  @override
  String get timerSessionAlreadySaved => 'Esta sesión ya ha sido guardada';

  @override
  String get timerSetDurationFirst => 'Establece la duración primero';

  @override
  String get timerSettings => 'Ajustes del temporizador';

  @override
  String get timerStop => 'Finalizar';

  @override
  String get timerTabCountdown => 'Cuenta atrás';

  @override
  String get timerTabPomodoro => 'Pomodoro';

  @override
  String get timerTabStopwatch => 'Cronómetro';

  @override
  String get timerTracking => 'Seguimiento de tiempo';

  @override
  String get timerType => 'Temporizador';

  @override
  String get times => 'veces';

  @override
  String get timezone => 'Zona horaria';

  @override
  String get titleHint => 'Ej: Mercado, Trabajo freelance, etc.';

  @override
  String get titleOptional => 'Título (opcional)';

  @override
  String get today => 'Hoy';

  @override
  String get todaysHabits => 'Hábitos de Hoy';

  @override
  String get tokenEarnedSuccess => '¡Has ganado +1 ficha! 🎉';

  @override
  String get tomorrow => 'Mañana';

  @override
  String get topCategories => 'Mejores categorías';

  @override
  String get totalDuration => 'Duración total';

  @override
  String get totalEntries => 'Total de entradas';

  @override
  String get totalMembersLabel => 'Total de miembros';

  @override
  String get totalProgress => 'Progreso total';

  @override
  String get totalSuccessfulDays => 'Total de días exitosos';

  @override
  String get totalUnsuccessfulDays => 'Total de días fallidos';

  @override
  String get trackEarnings => 'Rastrea tus ingresos';

  @override
  String get trackSpending => 'Rastrea tus gastos';

  @override
  String get trends => 'Tendencias';

  @override
  String get trialCancelEffect =>
      'Si cancelas durante la prueba gratuita, no se te cobrará de inmediato.';

  @override
  String get trialInfo =>
      '14 días de prueba gratuita, cancela en cualquier momento.';

  @override
  String get tuesdayShort => 'Mar';

  @override
  String get typeEmoji => 'Introduce un emoji';

  @override
  String get typeEmojiHint => 'Escribe un emoji desde el teclado';

  @override
  String get typeLabel => 'Tipo';

  @override
  String get typeNotChangeable => 'El tipo no se puede cambiar';

  @override
  String get unassignLinkedDailyTasks => 'Desasignar tareas diarias vinculadas';

  @override
  String get unassignLinkedHabits => 'Desasignar hábitos vinculados';

  @override
  String get undo => 'Deshacer';

  @override
  String get uninterruptedUsage => 'Uso ininterrumpido';

  @override
  String get unit => 'Unidad';

  @override
  String get unitAdet => 'unidad';

  @override
  String get unitAdim => 'paso';

  @override
  String get unitBardak => 'vaso';

  @override
  String get unitHint => 'Unidad (vaso, paso, página...)';

  @override
  String get unitKalori => 'caloría';

  @override
  String get unitKez => 'vez';

  @override
  String get unitKm => 'km';

  @override
  String get unitLitre => 'litro';

  @override
  String get unitSayfa => 'página';

  @override
  String get unknownList => 'Lista desconocida';

  @override
  String get unlimitedDataStorage => 'Almacenamiento de datos ilimitado';

  @override
  String get unlistedItems => 'No listados';

  @override
  String get unlockAllFeatures =>
      'Desbloquea todas las funciones y elimina los límites.';

  @override
  String get unnamedBackup => 'sin nombre';

  @override
  String get update => 'Actualizar';

  @override
  String get usePlayStoreToManage =>
      'Usa Google Play Store para gestionar tu suscripción.';

  @override
  String get validity => 'Validez';

  @override
  String get valueLabel => 'Valor';

  @override
  String get vibration => 'Vibración';

  @override
  String get vibrationSubtitle => 'Vibración con las notificaciones';

  @override
  String get viewInvoicesOnPlayStore => 'Ver tus facturas en Google Play Store';

  @override
  String get vision => 'Visión';

  @override
  String visionAutoDurationInfo(Object day) {
    return 'Esta visión usará el último día en la plantilla: $day.';
  }

  @override
  String get visionBoard => 'Tablero de Visión';

  @override
  String get visionBoardDesc =>
      'Crea una visión para organizar tus metas y rastrear tu viaje';

  @override
  String get visionBoardViewTooltip => 'Vista de tablero';

  @override
  String get visionCreateTitle => 'Crear Visión';

  @override
  String get visionDurationDaysLabel => 'Duración (días)';

  @override
  String get visionDurationNote =>
      'Nota: Al comenzar la visión se establece una duración total; si el día de fin supera esta duración, se acortará automáticamente.';

  @override
  String get visionEditTitle => 'Editar Visión';

  @override
  String get visionEmptyDescription =>
      'Visualiza tus metas y añade tu primera visión para convertir tus sueños en realidad.';

  @override
  String get visionEndDayInvalid => 'El día de fin debe estar entre 1 y 365';

  @override
  String get visionEndDayLess =>
      'El día de fin no puede ser menor que el día de inicio';

  @override
  String get visionEndDayQuestion => '¿En qué día de la visión debe terminar?';

  @override
  String get visionEndDayRequired => 'Introduce el día de fin';

  @override
  String get visionFreeformTooltip => 'Tablero libre';

  @override
  String get visionNoEndDurationInfo =>
      'No se especificó un día de fin. La visión comenzará abierta.';

  @override
  String get visionPlural => 'Visiones';

  @override
  String get visionSettingsTooltip => 'Ajustes del tablero libre';

  @override
  String get visionStartDayInvalid =>
      'El día de inicio debe estar entre 1 y 365';

  @override
  String get visionStartDayQuestion =>
      '¿En qué día de la visión debe comenzar?';

  @override
  String get visionStartFailed => 'No se pudo iniciar la visión.';

  @override
  String get visionStartLabel => 'Inicio de la visión: ';

  @override
  String visionStartedMessage(Object title) {
    return 'Visión iniciada: $title';
  }

  @override
  String get visionTasks => 'Tareas de la Visión';

  @override
  String get visual => 'Visual';

  @override
  String get warmJournal => 'Diario cálido';

  @override
  String get warmJournalDesc => 'Diario cálido y seguimiento de humor';

  @override
  String get watchAdForToken => 'Ver anuncio (+1 ficha)';

  @override
  String get wednesdayShort => 'Mié';

  @override
  String get weekDaysShort => 'Lun,Mar,Mié,Jue,Vie,Sáb,Dom';

  @override
  String get weekdaysShortFri => 'Vie';

  @override
  String get weekdaysShortMon => 'Lun';

  @override
  String get weekdaysShortSat => 'Sáb';

  @override
  String get weekdaysShortSun => 'Dom';

  @override
  String get weekdaysShortThu => 'Jue';

  @override
  String get weekdaysShortTue => 'Mar';

  @override
  String get weekdaysShortWed => 'Mié';

  @override
  String get weekly => 'Semanal';

  @override
  String get weeklyDesc => 'En días específicos de la semana';

  @override
  String get weeklyEmailSummary => 'Resumen semanal por correo';

  @override
  String get weeklyProgress => 'Progreso semanal';

  @override
  String get weeklyReportsTitle => 'Informes Semanales';

  @override
  String get weeklySchedule => 'Semanal';

  @override
  String get weeklySummaryEmail => 'Correo electrónico de resumen semanal';

  @override
  String get whatHappensIfCancel => '¿Qué pasa si cancelo?';

  @override
  String get whatsTheCause => '¿Cuál es la causa de este estado?';

  @override
  String get wheelOfFortuneDescription =>
      'Escribe tus opciones y gira la ruleta';

  @override
  String get wheelOfFortuneTitle => 'Girar Ruleta';

  @override
  String get whichDays => 'Qué días';

  @override
  String get whichDaysActive => '¿Qué días deben estar activos?';

  @override
  String get whichEmotionsExpress =>
      '¿Qué emociones expresan mejor\nlo que sientes?';

  @override
  String get whichMonthDays => 'Qué días del mes';

  @override
  String get whichWeekdays => '¿Qué días de la semana?';

  @override
  String get whichYearDays => 'Qué días del año';

  @override
  String get whyDoYouFeelThisWay =>
      '¿Cuál es la razón por la que\nte sientes así?';

  @override
  String get wizardFinish => 'Finalizar';

  @override
  String get wizardNext => 'Siguiente';

  @override
  String get wizardOptional => 'Opcional';

  @override
  String get wizardSkip => 'Omitir';

  @override
  String get worldTheme => 'Mundo';

  @override
  String get worldThemeDesc => 'Armonía de todos los colores';

  @override
  String get writeMessage => 'Escribir un mensaje...';

  @override
  String xpEarned(Object amount) {
    return '¡$amount XP ganados!';
  }

  @override
  String xpProgressSummary(Object current, Object toNext, Object total) {
    return '$current / $total XP • $toNext XP para el siguiente nivel';
  }

  @override
  String xpToNextLevel(Object toNext) {
    return 'para el siguiente nivel';
  }

  @override
  String get yearly => 'Anual';

  @override
  String get yearlyProgress => 'Progreso anual';

  @override
  String get yesNoDescription => 'Seguimiento simple de sí/no';

  @override
  String get yesNoExample => '¿He meditado hoy?';

  @override
  String get yesNoType => 'Sí/No';

  @override
  String get yesterday => 'Ayer';

  @override
  String get youLabel => 'Tú';

  @override
  String get yourCharacterType => 'Tu tipo de personaje';

  @override
  String get yourEmail => 'Tu dirección de correo';

  @override
  String get yourEmailAddress => 'Tu dirección de correo electrónico';

  @override
  String get yourMoodToday => 'Tu estado de ánimo de hoy';

  @override
  String get activeGoal => 'Objetivo activo';

  @override
  String get goals => 'Objetivos';

  @override
  String todayStepsCount(Object count) {
    return 'Pasos para hoy: $count';
  }

  @override
  String todayTasksCount(Object count) {
    return 'Tareas para hoy: $count';
  }

  @override
  String percentCompleted(Object percent) {
    return '$percent% completado';
  }

  @override
  String get goalSummary => 'Resumen del objetivo';

  @override
  String get goToGoal => 'Ir al objetivo';

  @override
  String get viewAllGoals => 'Ver todos los objetivos';

  @override
  String get todaySteps => 'Pasos para hoy';

  @override
  String get todayStepsDone => '¡Completaste los pasos de hoy! 🌟';

  @override
  String get linkedHabits => 'Hábitos vinculados';

  @override
  String get oneTimeTasks => 'Tareas únicas';

  @override
  String get addSmallStep => 'Añade un pequeño paso para este objetivo';

  @override
  String get addSmallStepSubtitle =>
      'Define una acción diaria que te acerque a tu objetivo';

  @override
  String get createNewHabit => 'Crear nuevo hábito';

  @override
  String get createNewHabitSubtitle =>
      'Crea una nueva rutina que apoye este objetivo';

  @override
  String get linkExistingHabit => 'Vincular hábito existente';

  @override
  String get linkExistingHabitSubtitle =>
      'Añade a este objetivo un hábito que ya sigues';

  @override
  String get skipForNow => 'Omitir por ahora';

  @override
  String get noLinkedHabits => 'Aún no hay hábitos vinculados';

  @override
  String get addHabitStep => 'Añadir hábito';

  @override
  String get selectHabitsToLink => 'Seleccionar hábitos para vincular';

  @override
  String get setGoal => 'Definir objetivo';

  @override
  String get swipeGoalsHint => 'Desliza para cambiar';

  @override
  String get notebookTapToOpen => 'Toca para abrir';

  @override
  String get closeNotebookCover => 'Cerrar portada';

  @override
  String get editDailyTask => 'Editar tarea';

  @override
  String get deleteDailyTask => 'Eliminar tarea';
}
