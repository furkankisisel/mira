// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get onboardingPlanLocal => 'Стартовый план на основе ваших ответов';

  @override
  String get onboardingPlanAi =>
      'План на основе ваших ответов, составленный с помощью ИИ';

  @override
  String get onboardingPlanAdvice => 'Ваш план на первую неделю';

  @override
  String get onboardingPlanReason => 'Почему мы это рекомендуем?';

  @override
  String get onboardingPlanChooseOne =>
      'Начните с одной привычки в первую неделю. Добавляйте новые, когда поймёте, что вам подходит.';

  @override
  String get onboardingPlanSaveError =>
      'Не удалось сохранить ваши привычки. Ваш выбор не потерян; попробуйте ещё раз.';

  @override
  String get onboardingStoryWelcomeTitle =>
      'Немного больше вас.\nВаш собственный ритм.';

  @override
  String get onboardingStoryWelcomeBody =>
      'Давайте познакомимся. С Mira вы сможете превращать цели в небольшие привычки, планировать день и отмечать, как вы себя чувствуете.';

  @override
  String get onboardingStoryNote => '12 коротких вопросов · В вашем темпе';

  @override
  String get onboardingStoryVisionTitle => 'Дайте место своим мечтам.';

  @override
  String get onboardingStoryVisionBody =>
      'Соберите вдохновляющие вас цели на доске визуализации.';

  @override
  String get onboardingStoryRoutineTitle =>
      'Маленькие шаги — прогресс каждый день.';

  @override
  String get onboardingStoryRoutineBody =>
      'Пусть привычки и план на неделю освободят место для того, что для вас важно.';

  @override
  String get onboardingStoryBalanceTitle => 'Прислушайтесь к себе.';

  @override
  String get onboardingStoryBalanceBody =>
      'Отслеживайте настроение и замечайте моменты, от которых вам становится лучше.';

  @override
  String get onboardingStoryConnectionTitle => 'Растите вместе.';

  @override
  String get onboardingStoryConnectionBody =>
      'Делитесь целями в комнатах и поддерживайте друг друга на этом пути.';

  @override
  String get onboardingStoryAnswerHint => 'Насколько это похоже на вас?';

  @override
  String get onboardingStoryResult => 'Узнать мой профиль';

  @override
  String get onboardingStoryLoading =>
      'Превращаем ваши ответы в персональные рекомендации…';

  @override
  String get onboardingStoryError =>
      'Сейчас не удалось подготовить рекомендации. Ваши ответы на месте; попробуйте ещё раз.';

  @override
  String get about => 'О приложении';

  @override
  String get account => 'Аккаунт';

  @override
  String get achievements => 'Достижения';

  @override
  String get active => 'Активно';

  @override
  String get activeDays => 'Активные дни';

  @override
  String get adFreeExperience => 'Без рекламы';

  @override
  String get add => 'Добавить';

  @override
  String get addDate => 'Добавить дату';

  @override
  String get addEvent => 'Добавить событие';

  @override
  String get addFabTooltip => 'Добавить';

  @override
  String get addFirstTransaction => 'Добавить первую транзакцию';

  @override
  String get addHabit => 'Добавить привычку';

  @override
  String get addHabitToRoomPrompt =>
      'Добавьте привычку в комнату с помощью кнопки +!';

  @override
  String get addImage => 'Добавить изображение';

  @override
  String get addMoodNoteHint =>
      'Добавьте заметку, чтобы запомнить\nэто чувство или момент';

  @override
  String get addNew => 'Добавить новый';

  @override
  String get addNewHabit => 'Добавить новую привычку';

  @override
  String get addOptionHint => 'Добавить вариант...';

  @override
  String get addOptionsToStart => 'Добавьте варианты, чтобы начать';

  @override
  String get addRoomButton => 'Добавить комнату';

  @override
  String get addSpecialDays => 'Добавить особые дни';

  @override
  String get addSubtask => 'Добавить подзадачу';

  @override
  String get addTask => 'Добавить задачу';

  @override
  String get addText => 'Добавить текст';

  @override
  String get addToList => 'Добавить в список';

  @override
  String addedToRoomSnackbar(Object title) {
    return '$title добавлено в комнату! 🎯';
  }

  @override
  String get advancedAnalysis => 'Расширенный анализ';

  @override
  String get advancedAnalysisAndReports => 'Расширенный анализ и отчеты';

  @override
  String get advancedHabit => 'Продвинутая привычка';

  @override
  String get advancedHabitSubtitle =>
      'Premium • Создайте привычку с детальными настройками';

  @override
  String get advancedHabitTitle => 'Сложная привычка';

  @override
  String get advancedHabitTypeDescription =>
      'Числовые цели, таймеры и детальное отслеживание.';

  @override
  String get advancedTimer => 'Продвинутый таймер';

  @override
  String get aiAssistantOnline => 'В сети';

  @override
  String get aiAssistantTitle => 'Ассистент Мира';

  @override
  String aiContextMessage(Object tip) {
    return 'Здравствуйте! Я заметила, что вас заинтересовал этот совет:\n\n\"$tip\"\n\nХотите, я покажу вам, как применить это в Mira?';
  }

  @override
  String aiHabitAddedMessage(int count) {
    return '$count привычек добавлено через ИИ';
  }

  @override
  String get aiInputHint => 'Опишите привычку, которую хотите сформировать...';

  @override
  String get aiPoweredRecommendations => 'Рекомендации на основе ИИ';

  @override
  String get aiPreviewTitle => 'Предложения ИИ';

  @override
  String get aiQuickFinance => 'Советы по бюджету';

  @override
  String get aiQuickGamification => 'Что такое система XP?';

  @override
  String get aiQuickHabit => 'Создать новую привычку';

  @override
  String get aiQuickMood => 'Анализ моего настроения';

  @override
  String get aiQuickMotivation => 'Дай мне мотивацию';

  @override
  String get aiQuickProfile => 'Мой ИИ-персонаж';

  @override
  String get aiQuickTimer => 'Как пользоваться таймером?';

  @override
  String get aiQuickVision => 'Помощь с доской визуализации';

  @override
  String get aiRetry => 'Повторить (строгие правила)';

  @override
  String get aiShowMeHow => 'Да, покажи как';

  @override
  String get aiTip0 =>
      'А вы знали? Вы можете создать доску визуализации для своих долгосрочных целей.';

  @override
  String get aiTip1 =>
      'Совет: Используйте таймер для сеансов сосредоточенной работы.';

  @override
  String get aiTip2 =>
      'Отслеживайте свое настроение ежедневно, чтобы видеть динамику.';

  @override
  String get aiTip3 =>
      'Привычки лучше закрепляются, если выполнять их в одно и то же время каждый день.';

  @override
  String get aiTip4 =>
      'Разбивайте большие Видения на более мелкие, выполнимые Задачи.';

  @override
  String get aiTip5 =>
      'Используйте вкладку Финансы для контроля ежедневных расходов.';

  @override
  String get aiTip6 =>
      'Нужна помощь? Нажмите здесь, чтобы спросить ИИ-ассистента!';

  @override
  String get aiTip7 => 'Постоянство — залог успеха! Не разрывайте цепь.';

  @override
  String get aiWelcomeMessage =>
      'Привет! Я ваш ассистент Мира. Чем я могу вам сегодня помочь? Вы можете спросить меня о видениях, привычках, таймерах или других функциях.';

  @override
  String get allDataDeleted => 'Все данные удалены';

  @override
  String get allHabitsLabel => 'Все привычки';

  @override
  String get allLabel => 'Все';

  @override
  String get alsoDeleteLinkedHabits => 'Также удалить связанные привычки';

  @override
  String get amount => 'Количество';

  @override
  String get amountLabel => 'Сумма';

  @override
  String get analysis => 'Анализ';

  @override
  String get analysisTooltip => 'Анализ';

  @override
  String get analyzingHabit => '🔍 Анализ вашей привычки...';

  @override
  String get annualPlanDesc => 'Непрерывный доступ на 12 месяцев';

  @override
  String get anythingElseToAdd => 'Хотите что-нибудь добавить?';

  @override
  String get appTitle => 'Mira';

  @override
  String get appearance => 'Внешний вид';

  @override
  String get apply => 'Применить';

  @override
  String get applyCode => 'Применить код';

  @override
  String get applying => 'Применение...';

  @override
  String approxVisionDurationDays(Object days) {
    return 'Это видение длится около $days дней';
  }

  @override
  String get assetsReloadHint =>
      'Для загрузки некоторых ресурсов может потребоваться полный перезапуск приложения.';

  @override
  String get atLeast => 'Минимум';

  @override
  String get atMost => 'Максимум';

  @override
  String get autoBackupSubtitle =>
      'Автоматически копируйте свои данные на Google Диск каждые 24 часа.';

  @override
  String get autoBackupTitle => 'Автоматическое резервное копирование';

  @override
  String get averageMood => 'Среднее настроение';

  @override
  String get back => 'Назад';

  @override
  String get backgroundPlate => 'Фновая подложка';

  @override
  String get backupError => 'Ошибка резервного копирования';

  @override
  String get backupFailed => 'Сбой резервного копирования';

  @override
  String get backupNow => 'Создать копию сейчас';

  @override
  String get backupRestore => 'Бэкап и восстановление';

  @override
  String backupSuccess(Object id) {
    return 'Копия создана: $id';
  }

  @override
  String get backupTitle => 'Резервное копирование';

  @override
  String get backupToDrive => 'Бэкап на Диск';

  @override
  String get badgeActive100dDesc => 'Будьте активны в течение 100 дней';

  @override
  String get badgeActive100dTitle => 'Спутник';

  @override
  String get badgeActive30dDesc => 'Будьте активны в течение 30 дней';

  @override
  String get badgeActive30dTitle => 'Приверженец';

  @override
  String get badgeActive7dDesc => 'Будьте активны в течение 7 дней';

  @override
  String get badgeActive7dTitle => 'Разминка';

  @override
  String get badgeCategoryActivity => 'Активность';

  @override
  String get badgeCategoryFinance => 'Финансы';

  @override
  String get badgeCategoryHabit => 'Привычка';

  @override
  String get badgeCategoryLevel => 'Уровень';

  @override
  String get badgeCategoryVision => 'Видение';

  @override
  String get badgeCategoryXp => 'Опыт';

  @override
  String get badgeFin100Desc => 'Запишите 100 транзакций';

  @override
  String get badgeFin100Title => 'Гуру финансов';

  @override
  String get badgeFin10Desc => 'Запишите 10 транзакций';

  @override
  String get badgeFin10Title => 'Бережливый';

  @override
  String get badgeFin250Desc => 'Запишите 250 транзакций';

  @override
  String get badgeFin250Title => 'Банкир';

  @override
  String get badgeFin50Desc => 'Запишите 50 транзакций';

  @override
  String get badgeFin50Title => 'Экономист';

  @override
  String get badgeHabit100Desc => 'Завершите 100 привычек';

  @override
  String get badgeHabit100Title => 'Эксперт';

  @override
  String get badgeHabit10Desc => 'Завершите 10 привычек';

  @override
  String get badgeHabit10Title => 'Новичок';

  @override
  String get badgeHabit200Desc => 'Завершите 200 привычек';

  @override
  String get badgeHabit200Title => 'Легенда';

  @override
  String get badgeHabit50Desc => 'Завершите 50 привычек';

  @override
  String get badgeHabit50Title => 'Постоянный';

  @override
  String get badgeLevel10Desc => 'Достигните 10 уровня';

  @override
  String get badgeLevel10Title => 'Подмастерье';

  @override
  String get badgeLevel20Desc => 'Достигните 20 уровня';

  @override
  String get badgeLevel20Title => 'Мастер';

  @override
  String get badgeLevel5Desc => 'Достигните 5 уровня';

  @override
  String get badgeLevel5Title => 'Ученик';

  @override
  String get badgeVision10Desc => 'Создайте 10 видений';

  @override
  String get badgeVision10Title => 'Футурист';

  @override
  String get badgeVision1Desc => 'Создайте 1 видение';

  @override
  String get badgeVision1Title => 'Мечтатель';

  @override
  String get badgeVision5Desc => 'Создайте 5 видений';

  @override
  String get badgeVision5Title => 'Провидец';

  @override
  String get badgeVisionHabits3Desc => 'Свяжите 3 привычки с видением';

  @override
  String get badgeVisionHabits3Title => 'Целеустремленный';

  @override
  String get badgeXp1000Desc => 'Соберите 1000 XP';

  @override
  String get badgeXp1000Title => 'Мудрец';

  @override
  String get badgeXp500Desc => 'Соберите 500 XP';

  @override
  String get badgeXp500Title => 'Опытный';

  @override
  String get badges => 'Значки';

  @override
  String balanceParenthesis(Object balance) {
    return '(Баланс: $balance)';
  }

  @override
  String get becomePremium => 'Стать Premium';

  @override
  String get becomePremiumShort => 'Получить Premium';

  @override
  String get between1And360 => 'От 1 до 360';

  @override
  String get billingHistory => 'История платежей';

  @override
  String get bio => 'О себе';

  @override
  String get bioHint => 'Краткая биография о себе';

  @override
  String get breakLabel => 'ПЕРЕРЫВ';

  @override
  String get breakTime => 'Перерыв';

  @override
  String get breakdownByCategory => 'Разбивка по категориям';

  @override
  String get bringForward => 'На передний план';

  @override
  String bugReportFailedError(Object error) {
    return 'Не удалось отправить отчет об ошибке: $error';
  }

  @override
  String bugReportFailedStatus(Object statusCode) {
    return 'Не удалось отправить отчет об ошибке: $statusCode';
  }

  @override
  String get bugReportSentSuccess =>
      'Ваш отчет об ошибке успешно отправлен. Спасибо!';

  @override
  String get buyPremium => 'Купить Premium';

  @override
  String get calculatingLifeRhythm => '🧠 Расчет вашего жизненного ритма...';

  @override
  String get canIGetRefund => 'Могу ли я получить возврат?';

  @override
  String get cancel => 'Отмена';

  @override
  String get cancelButton => 'Отмена';

  @override
  String get cancelEffect =>
      'Вы продолжите пользоваться премиум-функциями до окончания срока подписки.';

  @override
  String get cancelInstructions =>
      'Google Play Store → Подписки → Mira Plus → Отменить';

  @override
  String get cannotOpenPlayStore => 'Не удается открыть Play Store';

  @override
  String get category => 'Категория';

  @override
  String get categoryName => 'Название категории';

  @override
  String get characterDescBalancedMindful =>
      'Вы спокойны, стабильны и цените внутренний мир. Вы умеете сохранять равновесие и подходить к жизни с осознанностью и выдержкой.';

  @override
  String get characterDescExplorer =>
      'Вы любознательны, креативны и любите разнообразие. Вам нравится узнавать новое и пробовать разные подходы к жизненным задачам.';

  @override
  String get characterDescPlanner =>
      'Вы организованны, целеустремленны и цените структуру. Вы отлично превращаете мечты в конкретные планы и дисциплинированно следуете им.';

  @override
  String get characterDescSocialConnector =>
      'Вы теплый, эмпатичный человек и черпаете энергию в общении. Для вас важно устанавливать связи с другими и создавать крепкие сообщества.';

  @override
  String get characterTypeBalancedMindful => 'Сбалансированный осознанный';

  @override
  String get characterTypeExplorer => 'Исследователь';

  @override
  String get characterTypePlanner => 'Планировщик';

  @override
  String get characterTypeSocialConnector => 'Социальный связующий';

  @override
  String get checkboxType => 'Чекбокс';

  @override
  String get checkboxTypeDesc => 'Простая отметка';

  @override
  String get checkingPurchases => 'Проверка покупок...';

  @override
  String get chooseBestCategory =>
      'Выберите лучшую категорию для вашей привычки';

  @override
  String get chooseColor => 'Выбрать цвет:';

  @override
  String get chooseEmoji => 'Выбрать эмодзи:';

  @override
  String get choosePhoto => 'Выбрать фото';

  @override
  String get choosePhotoDesc => 'Выберите вдохновляющее фото';

  @override
  String get choosePhotoSubtitle => 'Выберите фото, которое вас мотивирует';

  @override
  String get clear => 'Очистить';

  @override
  String get clearFilters => 'Сбросить фильтры';

  @override
  String get clearHistory => 'Очистить историю';

  @override
  String get close => 'Закрыть';

  @override
  String get closeButton => 'Закрыть';

  @override
  String get cloudBackup => 'Облачный бэкап';

  @override
  String get coinFlipDescription => 'Выбор между двумя вариантами';

  @override
  String get coinFlipInstruction => 'Введите два варианта и подбросьте монету!';

  @override
  String get coinFlipTitle => 'Орел или Решка';

  @override
  String get colorLabel => 'Цвет';

  @override
  String get colorTheme => 'Цветовая тема';

  @override
  String get completeAllSubtasksToFinish =>
      'завершите всё, чтобы закончить привычку';

  @override
  String get completedSelectedDay => 'Завершено (выбранный день)';

  @override
  String get completedTableHeader => 'ГОТОВО';

  @override
  String get completionPercentLabel => '% выполнения';

  @override
  String completionsCount(Object count) {
    return 'Завершено: $count';
  }

  @override
  String get confirmDeleteAccount => 'Подтвердите удаление аккаунта';

  @override
  String get confirmHabits => 'Подтвердить привычки';

  @override
  String get continueAsGuest => 'Продолжить как гость';

  @override
  String get continueButton => 'Продолжить';

  @override
  String get continueText => 'Продолжить';

  @override
  String get copyButton => 'Копировать';

  @override
  String get copyCodeTitle => 'Копировать код';

  @override
  String costTokens(Object cost) {
    return 'Стоимость: $cost токенов';
  }

  @override
  String get cottonCandy => 'Сахарная вата';

  @override
  String get cottonCandyDesc => 'Сахарная вата — розовый и голубой';

  @override
  String get countdownConfigureTitle => 'Настроить обратный отсчет';

  @override
  String get countdownLabel => 'ОБРАТНЫЙ ОТСЧЕТ';

  @override
  String get cozyJournal => 'Уютный дневник';

  @override
  String get cozyJournalDesc => 'Коричневые тона и временная шкала';

  @override
  String get crashReports => 'Отчеты о сбоях';

  @override
  String get crashReportsSubtitle =>
      'Отправлять анонимные отчеты при сбоях приложения';

  @override
  String get create => 'Создать';

  @override
  String get createAdvancedHabit => 'Создать сложную привычку';

  @override
  String get createButton => 'Создать';

  @override
  String get createDailyTask => 'Создать задачу на день';

  @override
  String get createFirstHabit => 'Создать привычку';

  @override
  String get createFirstReportPrompt =>
      'Нажмите на +, чтобы создать свой первый еженедельный отчет';

  @override
  String get createFirstVision => 'Создайте свое первое Видение';

  @override
  String get createHabit => 'Создать привычку';

  @override
  String get createHabitAction => 'Создать привычку';

  @override
  String get createHabitTemplateTitle => 'Создать шаблон привычки';

  @override
  String get createHabitTitle => 'Создать привычку';

  @override
  String get createList => 'Создать список';

  @override
  String get createNewCategory => 'Создать новую категорию';

  @override
  String get createNewList => 'Создать новый список';

  @override
  String get createReport => 'Создать отчет';

  @override
  String get createRoomSubtitle => 'Создайте новую комнату и пригласите друзей';

  @override
  String get createRoomSuccessSnackbar => 'Комната создана! 🎉';

  @override
  String get createRoomTitle => 'Создать комнату';

  @override
  String get createVision => 'Создать видение';

  @override
  String get createVisionTemplateTitle => 'Создать шаблон видения';

  @override
  String get createVisionWithAI => 'Создать видение с помощью ИИ';

  @override
  String get createWithAi => 'Создать с ИИ';

  @override
  String get creatingBackup => 'Создание резервной копии...';

  @override
  String get currentStreak => 'Текущая серия';

  @override
  String get custom => 'Свой вариант';

  @override
  String get customCategories => 'Свои категории';

  @override
  String get customEmoji => 'Свой эмодзи';

  @override
  String get customEmojiHint => 'Напр: ✨';

  @override
  String get customEmojiOptional => 'Свой эмодзи (опционально)';

  @override
  String get customEvent => 'Свое событие';

  @override
  String get customFrequency => 'Своя частота';

  @override
  String get customUnit => 'Своя единица';

  @override
  String get customUnitHint => 'Напр: порция, сет, км...';

  @override
  String get daily => 'Ежедневно';

  @override
  String get dailyCheck => 'Ежедневная проверка';

  @override
  String get dailyDesc => 'Каждый день';

  @override
  String get dailyHabitInfo => 'Ежедневно';

  @override
  String get dailyLimit => 'Дневной лимит';

  @override
  String get dailyTask => 'Задача на день';

  @override
  String dailyTaskCreatedMessage(Object title) {
    return 'Задача на день создана: $title';
  }

  @override
  String get dailyTaskSubtitle => 'Добавьте задачу специально на сегодня';

  @override
  String get dailyTaskTitle => 'Задача на день';

  @override
  String get dailyTasksSection => 'Задачи на день';

  @override
  String get darkTheme => 'Темная тема';

  @override
  String get dashboard => 'Панель';

  @override
  String get date => 'Дата';

  @override
  String get dateRangeLabel => 'Диапазон дат';

  @override
  String get dayFriShort => 'Пт';

  @override
  String get dayMonShort => 'Пн';

  @override
  String dayRangeShort(Object end, Object start) {
    return 'День $start–$end';
  }

  @override
  String get daySatShort => 'Сб';

  @override
  String dayShort(Object day) {
    return 'День $day';
  }

  @override
  String get daySunShort => 'Вс';

  @override
  String get dayThuShort => 'Чт';

  @override
  String get dayTueShort => 'Вт';

  @override
  String get dayWedShort => 'Ср';

  @override
  String get days => 'дней';

  @override
  String daysAgo(Object days) {
    return '$days дн. назад';
  }

  @override
  String daysAverageShort(Object days) {
    return 'ср. $daysд';
  }

  @override
  String daysCount(Object count) {
    return '$count дн.';
  }

  @override
  String get daysInterval => 'дн. интервал';

  @override
  String get daysIntervalLabel => 'дн. интервал';

  @override
  String daysLater(Object days) {
    return 'через $days дн.';
  }

  @override
  String get daysLeft => 'дней осталось';

  @override
  String get daysRemaining => 'Дней осталось';

  @override
  String get daysSuffixShort => 'д';

  @override
  String get decisionEggDescription => 'Выберите мистическое яйцо для ответа';

  @override
  String get decisionEggTitle => 'Яйцо решения';

  @override
  String get defaultUnit => 'шт';

  @override
  String get delete => 'Удалить';

  @override
  String get deleteAccountFailed => 'Сбой удаления аккаунта';

  @override
  String get deleteAccountRequestSuccess =>
      'Ваш запрос на удаление аккаунта успешно принят';

  @override
  String get deleteAccountSubtitle =>
      'Запросить удаление вашего аккаунта и данных';

  @override
  String get deleteAccountWarning =>
      'Это действие нельзя отменить. Пожалуйста, подтвердите email, связанный с вашим аккаунтом.';

  @override
  String get deleteAction => 'Удалить';

  @override
  String get deleteAllData => 'Удалить все данные';

  @override
  String get deleteAllDataConfirmContent =>
      'Вы уверены, что хотите удалить все данные приложения? Это действие нельзя отменить.';

  @override
  String get deleteButton => 'Удалить';

  @override
  String deleteCategoryConfirmNamed(Object name) {
    return 'Удалить категорию \"$name\"?';
  }

  @override
  String get deleteCategoryTitle => 'Удалить категорию';

  @override
  String get deleteCustomCategoryConfirm => 'Удалить эту категорию?';

  @override
  String get deleteEntryConfirm => 'Вы уверены, что хотите удалить эту запись?';

  @override
  String get deleteEvent => 'Удалить событие';

  @override
  String deleteHabitConfirm(Object title) {
    return 'Удалить \'$title\' из комнаты?';
  }

  @override
  String get deleteHabitTitle => 'Удалить привычку';

  @override
  String get deleteListMessage =>
      'Этот список будет удален. Выберите действие для связанных элементов:';

  @override
  String get deleteListTitle => 'Удалить список';

  @override
  String get deleteMyAccount => 'Удалить мой аккаунт';

  @override
  String get deleteRoomTitle => 'Удалить комнату';

  @override
  String get deleteRoomWarning =>
      'Эта комната и всё её содержимое будут удалены навсегда. Продолжить?';

  @override
  String get deleteTaskConfirm => 'Вы уверены, что хотите удалить эту задачу?';

  @override
  String get deleteTaskConfirmMessage =>
      'Удалить эту ежедневную задачу? Это действие можно отменить.';

  @override
  String get deleteTaskConfirmTitle => 'Удалить задачу?';

  @override
  String deleteTransactionConfirm(Object title) {
    return 'Удалить запись \"$title\"?';
  }

  @override
  String get deleteVisionMessage => 'Удалить это видение?';

  @override
  String get deleteVisionTitle => 'Удалить видение';

  @override
  String get descHint => 'Детали вашей привычки (опционально)';

  @override
  String get descriptionHintOptional => 'Добавить описание (опционально)';

  @override
  String get descriptionLabel => 'Описание';

  @override
  String get detailedCharts => 'Подробные графики и статистика';

  @override
  String get determiningBestReminder =>
      '⏰ Определение лучшего времени для напоминания...';

  @override
  String get determiningBestSettings =>
      'Мы определяем лучшие настройки для вас';

  @override
  String get diagnosticsData => 'Диагностические данные';

  @override
  String get diagnosticsDataSubtitle =>
      'Делиться анонимной статистикой использования';

  @override
  String get difficulty => 'Уровень сложности';

  @override
  String get drinkWater => 'Пить воду';

  @override
  String get duration => 'Длительность';

  @override
  String get durationAutoLabel => 'Длительность (авто)';

  @override
  String get durationIndefinite => 'Бессрочно';

  @override
  String durationMonths(Object count) {
    return '$count мес.';
  }

  @override
  String get durationSelection => 'Выбор длительности';

  @override
  String get durationType => 'Тип длительности';

  @override
  String get earthTheme => 'Земля';

  @override
  String get earthThemeDesc => 'Земляные цвета';

  @override
  String get easy => 'Легко';

  @override
  String get edit => 'Изменить';

  @override
  String get editButton => 'Правка';

  @override
  String get editCategory => 'Изменить категорию';

  @override
  String get editDeleteTooltip => 'Правка / Удаление';

  @override
  String get editEvent => 'Изменить событие';

  @override
  String get editHabit => 'Изменить привычку';

  @override
  String get editListTitle => 'Изменить список';

  @override
  String get editOnlyPersonalHabits =>
      'Вы можете редактировать только привычки, добавленные в ваш личный список.';

  @override
  String get education => 'Образование';

  @override
  String get eggRevealMessage => 'Мистическое яйцо дало ответ! ✨';

  @override
  String get eggSelectMessage => 'Загадайте вопрос и коснитесь яйца 🥚';

  @override
  String get emojiAndColor => 'Эмодзи и цвет';

  @override
  String get emojiCategoryAnimals => 'Животные';

  @override
  String get emojiCategoryCare => 'Уход';

  @override
  String get emojiCategoryFood => 'Еда';

  @override
  String get emojiCategoryHealth => 'Здоровье';

  @override
  String get emojiCategoryLife => 'Жизнь';

  @override
  String get emojiCategoryNature => 'Природа';

  @override
  String get emojiCategoryPopular => 'Популярное';

  @override
  String get emojiCategoryProductivity => 'Продуктивность';

  @override
  String get emojiCategorySport => 'Спорт';

  @override
  String get emojiLabel => 'Эмодзи';

  @override
  String get emotionBlessed => 'Благословенный';

  @override
  String get emotionBored => 'Скучающий';

  @override
  String get emotionConfident => 'Уверенный';

  @override
  String get emotionConfused => 'Сбитый с толку';

  @override
  String get emotionDescription =>
      'Эмоция — это кратковременная реакция, например радость,\nгнев или грусть, вызванная событием или переживанием.';

  @override
  String get emotionDistracted => 'Отвлеченный';

  @override
  String get emotionEuphoric => 'Эйфоричный';

  @override
  String get emotionGuilty => 'Виноватый';

  @override
  String get emotionHopeful => 'Полный надежд';

  @override
  String get emotionInsecure => 'Неуверенный';

  @override
  String get emotionLonely => 'Одинокий';

  @override
  String get emotionNumb => 'Онемевший';

  @override
  String get emotionOverwhelmed => 'Подавленный';

  @override
  String get emotionProud => 'Гордый';

  @override
  String get emotionRegretful => 'Сожалеющий';

  @override
  String get emotionUnstoppable => 'Неудержимый';

  @override
  String get emptyHabitSubtitle =>
      'Создайте свою первую привычку, чтобы начать отслеживать прогресс.';

  @override
  String get emptyHabitTitle => 'Начните свое путешествие';

  @override
  String get enableNotifications => 'Включить уведомления';

  @override
  String get enableReminder => 'Включить напоминание';

  @override
  String get endDate => 'Дата окончания';

  @override
  String get endDateLabel => 'Конец';

  @override
  String get endDayOptionalLabel => 'День окончания (опционально)';

  @override
  String get endTime => 'Время окончания';

  @override
  String get enterBothOptions => 'Пожалуйста, введите оба варианта';

  @override
  String get enterMonthlyPlanToComputeDailyLimit =>
      'Введите месячный план для расчета дневного лимита.';

  @override
  String get enterNameAndDesc => 'Введите название и описание привычки';

  @override
  String get enterPromoCode => 'Пожалуйста, введите промокод';

  @override
  String get enterValueTitle => 'Введите значение';

  @override
  String get enterYourName => 'Введите ваше имя';

  @override
  String get entries => 'Записи';

  @override
  String get entryCountLabel => 'Количество записей';

  @override
  String get entrySaved => 'Запись успешно сохранена!';

  @override
  String get errorPrefix => 'Ошибка: ';

  @override
  String get eventDescription => 'Описание';

  @override
  String get eventDetails => 'Детали события';

  @override
  String get eventTitle => 'Название события';

  @override
  String get every => 'Каждый';

  @override
  String get everyDay => 'Каждый день';

  @override
  String get everyLabel => 'Каждый';

  @override
  String everyNDays(Object days) {
    return 'Каждые $days дн.';
  }

  @override
  String everyNDaysInfo(Object days) {
    return 'Происходит каждые $days дн.';
  }

  @override
  String get everyNDaysQuestion => 'Через сколько дней?';

  @override
  String everyXDays(Object periodicDays) {
    return 'Каждые $periodicDays дн.';
  }

  @override
  String get everyday => 'Ежедневно';

  @override
  String get exact => 'Точно';

  @override
  String get exactAlarmPermission =>
      'Разрешение на точные будильники (Android 12+)';

  @override
  String examplePrefix(Object example) {
    return 'Пример: $example';
  }

  @override
  String get expenseDelta => 'Дельта расходов Δ';

  @override
  String get expenseDistributionPie => 'Распределение расходов (круговая)';

  @override
  String get expenseEditTitle => 'Редактировать расход';

  @override
  String get expenseLabel => 'Расход';

  @override
  String get expenseNewTitle => 'Новый расход';

  @override
  String failedToLoad(Object error) {
    return 'Не удалось загрузить: $error';
  }

  @override
  String get featureAdvancedFinance => 'Расширенные финансовые функции';

  @override
  String get featureAdvancedFinanceDesc => 'Задайте месячный бюджет расходов';

  @override
  String get featureAdvancedHabits => 'Создание сложных привычек';

  @override
  String get featureAdvancedHabitsDesc =>
      'Привычки с целями по количеству, времени и подзадачам';

  @override
  String get featureAiBioClock => 'Биологические часы';

  @override
  String get featureAiBioClockDesc =>
      'Оптимальное время на основе ваших биоритмов';

  @override
  String get featureAiWeeklyReport => 'Еженедельный отчет ИИ';

  @override
  String get featureAiWeeklyReportDesc =>
      'Детальный ИИ-анализ вашего прогресса';

  @override
  String get featureBackup => 'Функция бэкапа';

  @override
  String get featureBackupDesc =>
      'Ручное или автоматическое копирование на Google Диск';

  @override
  String get featurePremiumThemes => 'Premium темы';

  @override
  String get featurePremiumThemesDesc => '4 дополнительные цветовые темы';

  @override
  String get featureVisionCreation => 'Создание Видений';

  @override
  String get featureVisionCreationDesc =>
      'Соберите свои цели на визуальной доске';

  @override
  String get feelingMoreSpecific => 'Давайте опишем это чувство точнее';

  @override
  String get filterTitle => 'Фильтр';

  @override
  String get filterTooltip => 'Фильтр';

  @override
  String get finalizingSettingsProgress => '✨ Выполнение последних настроек...';

  @override
  String get finance => 'Финансы';

  @override
  String get financeAddAiStatementOption => 'Загрузить выписку/чек через ИИ';

  @override
  String get financeAddAiStatementSubtitle =>
      'Автоматически добавит из фото или PDF';

  @override
  String get financeAddManualOption => 'Добавить вручную';

  @override
  String financeAnalysisTitle(Object month) {
    return 'Финансовый анализ · $month';
  }

  @override
  String get financeLast7Days => 'Финансы · Последние 7 дней';

  @override
  String get financeNet => 'Чистый итог';

  @override
  String get finish => 'Завершить';

  @override
  String get fitness => 'Фитнес';

  @override
  String get fixedDuration => 'Фиксированная';

  @override
  String get flexiblePlan => 'Гибкий план, отмена в любое время';

  @override
  String get flipCoin => 'Бросить монету';

  @override
  String get focusLabel => 'ФОКУС';

  @override
  String get focusedZen => 'Сфокусированный Дзен';

  @override
  String get focusedZenDesc => 'Минимализм, одна точка фокуса';

  @override
  String get font => 'Шрифт';

  @override
  String get forestTheme => 'Лес';

  @override
  String get forestThemeDesc => 'Натуральная зеленая тема';

  @override
  String get forever => 'Навсегда';

  @override
  String get fortuneDisclaimer => 'Только для развлечения.';

  @override
  String fortuneEggSemantic(int index) {
    return 'Яйцо $index';
  }

  @override
  String get fortuneEggsSubtitle => 'Выберите одно яйцо ниже';

  @override
  String get fortuneNoQuestion => 'Вы не написали вопрос';

  @override
  String get fortunePlay => 'Яйца судьбы';

  @override
  String get fortuneProceedToEggs => 'Перейти к яйцам';

  @override
  String get fortuneQuestionHint =>
      'Напр: Стоит ли мне попробовать что-то новое на этой неделе?';

  @override
  String get fortuneQuestionPrompt => 'Напишите ваш вопрос';

  @override
  String get fortuneResultTitle => 'Ваш ответ';

  @override
  String get fortuneSwipeInstruction =>
      'Листайте влево/вправо, чтобы сменить яйцо, коснитесь для ответа';

  @override
  String get fortuneTitle => 'Яйца судьбы';

  @override
  String get freeTrial14Days => '14 дней бесплатного периода';

  @override
  String get frequency => 'Частота';

  @override
  String get frequencyLabel => 'Частота';

  @override
  String get fridayShort => 'Пт';

  @override
  String get fullName => 'Полное имя';

  @override
  String get fullScreen => 'Весь экран';

  @override
  String get gallery => 'Галерея';

  @override
  String get gamesDescription =>
      'Трудно решиться? Пусть веселые игры помогут вам!';

  @override
  String get gamesTitle => 'Игры';

  @override
  String get general => 'Общие';

  @override
  String get generalNotifications => 'Общие уведомления';

  @override
  String get generalRoomStatsHeader => 'ОБЩАЯ СТАТИСТИКА КОМНАТЫ';

  @override
  String get generate => 'Создать';

  @override
  String generatedAtDate(Object date) {
    return 'Создано: $date';
  }

  @override
  String get generating => 'Создание...';

  @override
  String get glasses => 'Стаканы';

  @override
  String get goToPlayStore => 'В Play Store';

  @override
  String get goldenTheme => 'Золото';

  @override
  String get goldenThemeDesc => 'Теплая золотая тема';

  @override
  String get goodMorning => 'Доброе утро! ☀️';

  @override
  String get googleDrive => 'Google Диск';

  @override
  String get granted => 'Разрешено';

  @override
  String get greatDayAhead => 'Сегодня отличный день, у тебя всё получится!';

  @override
  String get greetingAfternoon => 'Добрый день';

  @override
  String get greetingEvening => 'Добрый вечер';

  @override
  String get greetingMorning => 'Доброе утро';

  @override
  String get guestAccount => 'Гостевой аккаунт';

  @override
  String get guidedJourney => 'Путешествие с гидом';

  @override
  String get guidedJourneyDesc => 'Пошаговый процесс';

  @override
  String get habit => 'Привычка';

  @override
  String habitAddError(Object error) {
    return 'Ошибка при добавлении привычек: $error';
  }

  @override
  String habitAddSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавлено $count привычек',
      one: 'Добавлена 1 привычка',
      zero: 'Привычки не добавлены',
    );
    return '$_temp0';
  }

  @override
  String get habitBlock => 'Привычка';

  @override
  String habitCreatedMessage(Object title) {
    return 'Привычка создана: $title';
  }

  @override
  String habitDeletedMessage(Object title) {
    return 'Привычка удалена: $title';
  }

  @override
  String get habitDescription => 'Описание';

  @override
  String get habitDescriptionHint => 'Добавьте краткое описание...';

  @override
  String get habitDetails => 'Детали привычки';

  @override
  String get habitExplorerCreativeProject => 'Время творческого проекта';

  @override
  String get habitExplorerCreativeProjectDesc =>
      'Поработайте над творческим проектом, который разжигает ваше воображение.';

  @override
  String get habitExplorerExplorePlace => 'Исследовать новое место';

  @override
  String get habitExplorerExplorePlaceDesc =>
      'Посетите новый район, парк или место в вашем городе.';

  @override
  String get habitExplorerLearnNewSkill => 'Научиться новому';

  @override
  String get habitExplorerLearnNewSkillDesc =>
      'Уделяйте время каждую неделю изучению нового навыка или темы.';

  @override
  String get habitExplorerReadDiverse => 'Читать разный контент';

  @override
  String get habitExplorerReadDiverseDesc =>
      'Читайте книги или статьи разных жанров и точек зрения.';

  @override
  String get habitExplorerTryNewActivity => 'Попробовать новое занятие';

  @override
  String get habitExplorerTryNewActivityDesc =>
      'Выйдите из зоны комфорта и получите новый опыт.';

  @override
  String get habitMindfulBreathing => 'Глубокое дыхание';

  @override
  String get habitMindfulBreathingDesc =>
      'Практикуйте техники глубокого дыхания для центрирования.';

  @override
  String get habitMindfulGratitude => 'Практика благодарности';

  @override
  String get habitMindfulGratitudeDesc =>
      'Запишите три вещи, за которые вы благодарны сегодня.';

  @override
  String get habitMindfulJournaling => 'Рефлексивный дневник';

  @override
  String get habitMindfulJournalingDesc =>
      'Записывайте свои мысли и размышления для самопознания.';

  @override
  String get habitMindfulMeditation => 'Медитация';

  @override
  String get habitMindfulMeditationDesc =>
      'Занимайтесь осознанной медитацией в течение 10–15 минут.';

  @override
  String get habitMindfulNatureWalk => 'Прогулка на природе';

  @override
  String get habitMindfulNatureWalkDesc =>
      'Совершите осознанную прогулку на природе, обращая внимание на окружение.';

  @override
  String get habitName => 'Название привычки';

  @override
  String get habitNameHint => 'Напр: Читать книгу, Пить воду...';

  @override
  String get habitNameHintNumerical => 'Напр: Пить воду, Читать страницы...';

  @override
  String get habitNameHintTimer => 'Напр: Медитация, Упражнения...';

  @override
  String get habitNamePlaceholder => 'Название привычки';

  @override
  String get habitNotFound => 'Привычка не найдена.';

  @override
  String get habitOfThisVision => 'Привычка этого видения';

  @override
  String get habitPlannerGoalSetting => 'Месячное планирование целей';

  @override
  String get habitPlannerGoalSettingDesc =>
      'Установите конкретные измеримые цели на следующий месяц.';

  @override
  String get habitPlannerMorningRoutine => 'Утренняя рутина';

  @override
  String get habitPlannerMorningRoutineDesc =>
      'Начинайте каждый день со структурированного утра для продуктивности.';

  @override
  String get habitPlannerTaskPrioritization => 'Приоритеты на день';

  @override
  String get habitPlannerTaskPrioritizationDesc =>
      'Каждое утро выделяйте 3 главные задачи дня.';

  @override
  String get habitPlannerTimeBlocking => 'Тайм-блокинг';

  @override
  String get habitPlannerTimeBlockingDesc =>
      'Планируйте день сфокусированными блоками для глубокой работы.';

  @override
  String get habitPlannerWeeklyReview => 'Еженедельный обзор';

  @override
  String get habitPlannerWeeklyReviewDesc =>
      'Каждое воскресенье анализируйте прогресс недели и планируйте следующую.';

  @override
  String get habitReminderBody => 'Пора выполнить привычку!';

  @override
  String get habitReminders => 'Напоминания о привычках';

  @override
  String get habitRemindersSubtitle =>
      'Ежедневные напоминания для ваших привычек';

  @override
  String get habitSocialCallFriend => 'Позвонить другу';

  @override
  String get habitSocialCallFriendDesc =>
      'Свяжитесь с другом или членом семьи для душевного разговора.';

  @override
  String get habitSocialCompliment => 'Сделать искренний комплимент';

  @override
  String get habitSocialComplimentDesc =>
      'Сделайте чьё-то утро лучше добрым словом.';

  @override
  String get habitSocialFamilyTime => 'Качественное время с семьей';

  @override
  String get habitSocialFamilyTimeDesc =>
      'Проведите время с близкими, не отвлекаясь ни на что другое.';

  @override
  String get habitSocialGroupActivity => 'Групповое занятие';

  @override
  String get habitSocialGroupActivityDesc =>
      'Примите участие в групповом или общественном мероприятии.';

  @override
  String get habitSocialVolunteer => 'Волонтерство';

  @override
  String get habitSocialVolunteerDesc =>
      'Помогите своему сообществу через волонтерскую деятельность.';

  @override
  String get habitTypeLabel => 'Тип привычки';

  @override
  String get habitTypePickerSubtitle => 'Какую привычку вы хотите создать?';

  @override
  String get habitTypePickerTitle => 'Выбрать тип привычки';

  @override
  String get habitUpdatedMessage => 'Привычка обновлена.';

  @override
  String get habits => 'Привычки';

  @override
  String get habitsSection => 'Привычки';

  @override
  String get hard => 'Тяжело';

  @override
  String get hardMode => 'Сложный режим';

  @override
  String get headerFocusLabel => 'Фокус';

  @override
  String get headerFocusReady => 'Готов';

  @override
  String get headerHabitsLabel => 'Привычка';

  @override
  String get health => 'Здоровье';

  @override
  String get helpAndSupport => 'Помощь и поддержка';

  @override
  String get history => 'История';

  @override
  String get historyTitle => 'История';

  @override
  String get historyTooltip => 'История';

  @override
  String get hourShort => 'ч';

  @override
  String get hours => 'Часы';

  @override
  String get hoursSuffixShort => 'ч';

  @override
  String get howAreYouFeeling => 'Как вы себя чувствуете?';

  @override
  String get howDoYouFeel => 'Как вы сегодня себя чувствуете?';

  @override
  String get howOftenDoHabit =>
      'Решите, как часто вы будете выполнять привычку';

  @override
  String get howToCancel => 'Как отменить?';

  @override
  String get howToEarn => 'Как заработать';

  @override
  String get howToTrackHabit => 'Выберите способ отслеживания привычки';

  @override
  String get ifCondition => 'Если';

  @override
  String get ifTrialCancelled => 'Что если отменить пробный период?';

  @override
  String get importFromLink => 'Импорт по ссылке';

  @override
  String get importantNotice => 'Важное уведомление';

  @override
  String get inactive => 'Неактивно';

  @override
  String get incomeDelta => 'Дельта доходов Δ';

  @override
  String get incomeEditTitle => 'Редактировать доход';

  @override
  String get incomeLabel => 'Доход';

  @override
  String get incomeNewTitle => 'Новый доход';

  @override
  String get incompleteSelectedDay => 'Не выполнено (выбранный день)';

  @override
  String get input => 'Ввод';

  @override
  String get insights => 'Инсайты';

  @override
  String get insufficientTokensWatchAd =>
      'Недостаточно токенов! Посмотрите рекламу, чтобы заработать их.';

  @override
  String get invalidCodeLengthError => 'Код должен состоять из 6 символов';

  @override
  String get invalidLink => 'Неверная ссылка.';

  @override
  String get invalidValue => 'Неверное значение';

  @override
  String get inviteCodeCopiedSnackbar => 'Код приглашения скопирован!';

  @override
  String get inviteCodeTooltip => 'Код приглашения';

  @override
  String get issueDescription => 'Описание проблемы';

  @override
  String get issueDescriptionHint => 'Опишите проблему подробно...';

  @override
  String get joinButton => 'Присоединиться';

  @override
  String get joinRoomCodeMessage =>
      'Введите 6-значный код приглашения от вашего друга:';

  @override
  String get joinRoomSubtitle =>
      'Присоединяйтесь к существующей комнате по коду приглашения';

  @override
  String joinRoomSuccessSnackbar(Object roomName) {
    return 'Вы присоединились к комнате $roomName! 🎉';
  }

  @override
  String get joinRoomTitle => 'Присоединиться к комнате';

  @override
  String joinedAtLabel(Object date) {
    return 'Участник с: $date';
  }

  @override
  String get journalEntry => 'Запись в дневнике';

  @override
  String get journalEntryDesc => 'Хотите что-нибудь записать сегодня?';

  @override
  String get journalHint => 'Что-нибудь о вашем дне...';

  @override
  String get jsonDataExample => 'JSON данные (пример):';

  @override
  String get justNow => 'Только что';

  @override
  String get keepItUp => 'Отлично! Так держать! 💪';

  @override
  String get language => 'Язык';

  @override
  String get languageSelection => 'Выбор языка';

  @override
  String get last7DaysProgressLabel => 'Прогресс за 7 дней';

  @override
  String lastBackup(String date) {
    return 'Последний бэкап: $date';
  }

  @override
  String get later => 'Позже';

  @override
  String get lavenderDreams => 'Лавандовые сны';

  @override
  String get lavenderDreamsDesc => 'Элегантные лавандовые и фиолетовые тона';

  @override
  String get leaderboardDetailsTitle => 'Детали рейтинга';

  @override
  String get leaveButton => 'Выйти';

  @override
  String get leaveRoomTitle => 'Выйти из комнаты';

  @override
  String get leaveRoomWarning =>
      'Вы уверены, что хотите выйти из этой комнаты?';

  @override
  String get letsPlayGame => 'Давайте поиграем! 🎮';

  @override
  String get letsStart => 'Начать';

  @override
  String levelLabel(Object level) {
    return 'Уровень $level';
  }

  @override
  String levelShort(Object level) {
    return 'Ур$level';
  }

  @override
  String get lightTheme => 'Светлая тема';

  @override
  String get likertAgree => 'Согласен';

  @override
  String get likertDisagree => 'Не согласен';

  @override
  String get likertNeutral => 'Нейтрально';

  @override
  String get likertStronglyAgree => 'Полностью согласен';

  @override
  String get likertStronglyDisagree => 'Категорически не согласен';

  @override
  String get linkHabits => 'Связать привычки';

  @override
  String listCreated(Object title) {
    return 'Список создан: $title';
  }

  @override
  String listCreatedMessage(Object title) {
    return 'Список создан успешно';
  }

  @override
  String get listLabel => 'Список';

  @override
  String get listNameHint => 'Введите название списка';

  @override
  String get listNameLabel => 'Название списка';

  @override
  String get loadingHabits => 'Загрузка привычек...';

  @override
  String get logout => 'Выйти';

  @override
  String get longestStreak => 'Самая длинная серия';

  @override
  String get longestStreakLabel => 'Макс. серия';

  @override
  String get manageLists => 'Управление списками';

  @override
  String get manageListsSubtitle =>
      'Добавляйте, переименовывайте или удаляйте списки.';

  @override
  String get manageOnGooglePlay => 'Управление в Google Play';

  @override
  String get manageSubscription => 'Управление подпиской';

  @override
  String get manageSubscriptionDesc =>
      'Сменить план, отменить или посмотреть счета';

  @override
  String get manageSubscriptionSubtitle =>
      'Управление подпиской Mira Plus через Google Play';

  @override
  String get manageVisionTasks => 'Управление задачами';

  @override
  String get manualFallback => 'Создать вручную';

  @override
  String get maxOptionsReached => 'Можно добавить не более 12 вариантов';

  @override
  String get meditation => 'Медитация';

  @override
  String get medium => 'Средне';

  @override
  String memberCountText(Object count) {
    return '$count участников';
  }

  @override
  String get memberHabitsLabel => 'Привычки участника';

  @override
  String get memberProfileTitle => 'Профиль участника';

  @override
  String get memberTableHeader => 'УЧАСТНИК';

  @override
  String membersCompletedStatus(Object completed, Object total) {
    return 'Завершили $completed/$total участников';
  }

  @override
  String membersCountText(Object count) {
    return '$count чел.';
  }

  @override
  String get minLabel => 'мин';

  @override
  String get mindfulness => 'Осознанность';

  @override
  String get mintFresh => 'Мятная свежесть';

  @override
  String get mintFreshDesc => 'Свежие мятные и бирюзовые тона';

  @override
  String get minutes => 'Минуты';

  @override
  String get minutesSuffixShort => 'мин';

  @override
  String get miraPlusActive => 'Mira Plus активна';

  @override
  String get miraPlusInactive => 'Mira Plus не активна';

  @override
  String get miraPremium => 'Mira Premium';

  @override
  String get mondayShort => 'Пн';

  @override
  String get monthCount => 'Кол-во месяцев';

  @override
  String get monthCountHint => 'Напр: 12';

  @override
  String get monthSuffixShort => 'мес';

  @override
  String get monthly => 'Ежемесячно';

  @override
  String monthlyDays(Object days) {
    return '$days-е числа месяца';
  }

  @override
  String get monthlyDesc => 'В определенные дни месяца';

  @override
  String get monthlyProgress => 'Прогресс за месяц';

  @override
  String get monthlyTrend => 'Тренд за месяц';

  @override
  String get monthsShort => 'Янв,Фев,Мар,Апр,Май,Июн,Июл,Авг,Сен,Окт,Ноя,Дек';

  @override
  String get mood => 'Настроение';

  @override
  String get moodAnalytics => 'Анализ эмоций';

  @override
  String get moodBad => 'Плохо';

  @override
  String get moodBadDesc => 'Тяжелые времена';

  @override
  String get moodDeclining => 'Кажется, ваше настроение ухудшается';

  @override
  String get moodDistribution => 'Распределение настроения';

  @override
  String get moodExcellent => 'Отлично';

  @override
  String get moodExcellentDesc => 'Чувствую себя великолепно';

  @override
  String get moodFlow => 'Настроение';

  @override
  String get moodFlowSubtitle => 'Ваше эмоциональное благополучие';

  @override
  String get moodFlowTitle => 'Как вы себя чувствуете?';

  @override
  String get moodGood => 'Хорошо';

  @override
  String get moodGoodDesc => 'Чувствую себя позитивно';

  @override
  String get moodGreat => 'Замечательно';

  @override
  String get moodImproving => 'Ваше настроение улучшается!';

  @override
  String get moodLevelDescription =>
      'Настроение — это ваше общее эмоциональное состояние на протяжении длительного времени.';

  @override
  String get moodNeutral => 'Нормально';

  @override
  String get moodNeutralDesc => 'Чувствую себя обычно';

  @override
  String get moodNext => 'Далее';

  @override
  String get moodOk => 'Нормально';

  @override
  String get moodSave => 'Сохранить';

  @override
  String get moodScreenTitle => 'Дневник настроения';

  @override
  String get moodSelection => 'Выбор настроения';

  @override
  String get moodStable => 'Ваше настроение относительно стабильно';

  @override
  String get moodTerrible => 'Ужасно';

  @override
  String get moodTerribleDesc => 'Чувствую себя очень плохо';

  @override
  String get moodTracker => 'Дневник настроения';

  @override
  String get moodTrend => 'Тренд настроения (последние 30 дней)';

  @override
  String get moreChartsButton => 'Больше графиков';

  @override
  String get mostActiveMemberLabel => 'Самый активный участник';

  @override
  String get mostCommonEmotion => 'Частая эмоция';

  @override
  String get mostCommonMood => 'Частое настроение';

  @override
  String get mostCommonReason => 'Частая причина';

  @override
  String get motivation => 'Мотивация';

  @override
  String motivationBody(Object percent, Object period) {
    return 'Отлично! Ваш уровень успеха составил $percent% за $period.';
  }

  @override
  String motivationDayStart(Object title) {
    return 'Отличный день для $title! 🌟';
  }

  @override
  String get motivationJourneyStart => 'Каждый путь начинается с одного шага!';

  @override
  String get motivationSmallSteps => 'Начните с малых шагов к большим целям 💪';

  @override
  String motivationWaiting(Object title) {
    return '$title ждет вас 🚀';
  }

  @override
  String get mtdAverageShort => 'ср. с нач. мес.';

  @override
  String get multiple => 'Несколько';

  @override
  String get multipleSubItems => 'Несколько подпунктов';

  @override
  String get multipleSubItemsDesc => 'Несколько подпунктов';

  @override
  String get mustBePremiumToUse =>
      'Вы должны быть Premium-подписчиком, чтобы использовать это.';

  @override
  String get myBigGoal => 'Моя большая цель';

  @override
  String get myBoard => 'Моя доска';

  @override
  String get mysticTheme => 'Мистика';

  @override
  String get mysticThemeDesc => 'Мистическая фиолетовая тема';

  @override
  String nDays(Object days) {
    return '$days дн.';
  }

  @override
  String nDaysLabel(Object count) {
    return '$count дн.';
  }

  @override
  String get nameHint => 'Напр: Ежедневная тренировка';

  @override
  String get nameLabel => 'Имя';

  @override
  String get nameRequired => 'Имя обязательно';

  @override
  String get nameYourVision => 'Назовите ваше Видение';

  @override
  String get nameYourVisionDesc => 'Дайте видению значимое название';

  @override
  String get nameYourVisionSubtitle => 'Дайте видению значимое название';

  @override
  String get needAtLeastTwoOptions => 'Нужно минимум 2 варианта';

  @override
  String get newCategory => 'Новая категория';

  @override
  String get newHabit => 'Новая привычка';

  @override
  String get newHabits => 'Новые привычки';

  @override
  String get newList => 'Новый список';

  @override
  String get next => 'Далее';

  @override
  String get nextLabel => 'След.';

  @override
  String get nextWeek => 'След. неделя';

  @override
  String get nextYear => 'След. год';

  @override
  String get noActiveHabitsForMember =>
      'У участника пока нет активных привычек.';

  @override
  String get noBackups => 'Бэкапы не найдены';

  @override
  String get noBackupsFound => 'Бэкапы не найдены.';

  @override
  String get noBadgesEarned => 'Значки пока не получены.';

  @override
  String get noDataLast7Days => 'Нет данных за последние 7 дней';

  @override
  String get noDataThisMonth => 'Нет данных за этот месяц';

  @override
  String get noEndDate => 'Нет даты окончания';

  @override
  String get noEndDayDefaultsDaily =>
      'Если день окончания не задан, привычка будет появляться ежедневно.';

  @override
  String get noEntriesYet => 'Записей пока нет';

  @override
  String get noEvents => 'Событий пока нет';

  @override
  String get noExpenseInThisCategory => 'В этой категории нет расходов';

  @override
  String get noExpenses => 'Нет расходов';

  @override
  String get noExpensesThisMonth => 'В этом месяце расходов нет';

  @override
  String get noHabitsAdded => 'Привычки пока не добавлены';

  @override
  String get noHabitsAddedYet => 'Привычки пока не добавлены.';

  @override
  String get noHabitsInRoom => 'В комнате пока нет привычек';

  @override
  String get noHistory => 'История пуста';

  @override
  String get noIncomeThisMonth => 'В этом месяце доходов нет';

  @override
  String get noItemsMatchFilters => 'Нет элементов, соответствующих фильтрам';

  @override
  String get noLeaderboardData => 'Рейтинг не найден';

  @override
  String get noLinkedHabitsInVision => 'С этим видением не связано привычек.';

  @override
  String get noMeasurableDataForMember =>
      'Для этого участника пока нет измеримых данных.';

  @override
  String get noMemberDataYet => 'Данных об участниках пока нет.';

  @override
  String get noMoodData => 'Данных о настроении пока нет';

  @override
  String get noNotesYet => 'Заметок пока нет';

  @override
  String get noPlansAvailable => 'В данный момент планов нет.';

  @override
  String get noProgressYet => 'Прогресса пока нет';

  @override
  String get noReadyVisionsFound => 'Готовых видений не найдено.';

  @override
  String get noRecordsThisMonth => 'Записей в этом месяце нет';

  @override
  String get noReportsYet => 'Отчетов пока нет';

  @override
  String get noRoomsJoinedMessage =>
      'Создайте комнату или вступите по коду.\nДостигайте целей вместе с друзьями!';

  @override
  String get noRoomsJoinedTitle => 'Вы еще не вступили ни в одну комнату';

  @override
  String get noStatsAvailable => 'Статистика недоступна';

  @override
  String get noTasksYet => 'Задач пока нет';

  @override
  String get noTrendData => 'Недостаточно данных для тренда';

  @override
  String get notAddedYet => 'Еще не добавлено.';

  @override
  String get notGranted => 'Не разрешено';

  @override
  String get notSelected => 'Не выбрано';

  @override
  String get notUnlocked => 'Заблокировано';

  @override
  String get noteOptional => 'Заметка (опционально)';

  @override
  String get noteSharedSnackbar => 'Заметка опубликована! ✨';

  @override
  String get notesSection => '📝 Заметки';

  @override
  String get notificationBehavior => 'Поведение уведомлений';

  @override
  String get notificationPermission => 'Разрешение на уведомления';

  @override
  String get notificationSettings => 'Настройки уведомлений';

  @override
  String get notificationSettingsSubtitle =>
      'Настройте ваши предпочтения для уведомлений';

  @override
  String get notificationTroubleshooting =>
      'Чтобы уведомления работали:\n\n• ВЫКЛЮЧИТЕ оптимизацию батареи (Настройки → Приложения → Mira → Батарея → Не ограничено)\n• РАЗРЕШИТЕ работу в фоновом режиме\n• Проверьте, что уведомления ВКЛЮЧЕНЫ\n• Проверьте режим \'Не беспокоить\'';

  @override
  String get notificationTypes => 'Типы уведомлений';

  @override
  String get notifications => 'Уведомления';

  @override
  String get notificationsMasterSubtitle =>
      'Управление всеми уведомлениями приложения';

  @override
  String get nudgeButtonLabel => 'Подтолкнуть';

  @override
  String get nudgeDefaultMessage =>
      '👊 Давай, друг, еще немного усилий сегодня! Выполни свои привычки.';

  @override
  String nudgeNotification(Object name) {
    return '👊 $name подталкивает вас!';
  }

  @override
  String nudgeSuccessSnackbar(Object displayName) {
    return '$displayName подтолкнут! 👊';
  }

  @override
  String nudgeTitle(Object displayName) {
    return 'Подтолкнуть $displayName 👊';
  }

  @override
  String get numberLabel => 'Число';

  @override
  String get numericExample => 'Пить 8 стаканов воды в день';

  @override
  String get numericSettings => 'Настройки числовой цели';

  @override
  String get numericTypeDesc => 'Учет чисел';

  @override
  String get numericalDescription => 'Отслеживание числовой цели';

  @override
  String get numericalGoalShort => 'Числовая цель';

  @override
  String get numericalType => 'Числовое значение';

  @override
  String get oceanTheme => 'Океан';

  @override
  String get oceanThemeDesc => 'Спокойная синяя тема';

  @override
  String get off => 'Выкл';

  @override
  String get offLabel => 'Выкл';

  @override
  String get ok => 'ОК';

  @override
  String get onDailyLimit => 'Вы достигли дневного лимита.';

  @override
  String get onPeriodic => 'Через интервалы';

  @override
  String get onSpecificMonthDays => 'В дни месяца';

  @override
  String get onSpecificWeekdays => 'В дни недели';

  @override
  String get onSpecificYearDays => 'В дни года';

  @override
  String get onboardingQ1 =>
      'Мне нравится пробовать новое и исследовать неизведанное.';

  @override
  String get onboardingQ10 => 'Я заранее планирую важные события и задачи.';

  @override
  String get onboardingQ11 =>
      'Мне нравится пробовать разные подходы, а не придерживаться одного метода.';

  @override
  String get onboardingQ12 =>
      'Я остаюсь спокойным под давлением и быстро оправляюсь от неудач.';

  @override
  String get onboardingQ2 =>
      'Я содержу свое пространство в порядке и предпочитаю четкий распорядок дня.';

  @override
  String get onboardingQ3 =>
      'Я чувствую прилив энергии в окружении людей и люблю общественные мероприятия.';

  @override
  String get onboardingQ4 =>
      'Я предпочитаю работать с другими и считаю сотрудничество эффективнее конкуренции.';

  @override
  String get onboardingQ5 =>
      'Я спокойно справляюсь со стрессовыми ситуациями и редко беспокоюсь.';

  @override
  String get onboardingQ6 =>
      'Мне нравятся творческие занятия: искусство, музыка, писательство.';

  @override
  String get onboardingQ7 =>
      'Я ставлю перед собой четкие цели и усердно работаю над их достижением.';

  @override
  String get onboardingQ8 => 'Я предпочитаю групповые занятия уединению.';

  @override
  String get onboardingQ9 =>
      'Я часто учитываю чувства других людей перед принятием решений.';

  @override
  String get onboardingQuizIntro =>
      'Ответьте на несколько вопросов, чтобы мы могли лучше понять ваш тип личности. Это основано на научных психологических исследованиях.';

  @override
  String get onboardingWelcomeDesc =>
      'Ваш личный трекер привычек, который растет вместе с вами. Давайте откроем вашу уникальную личность и предложим привычки именно для вас.';

  @override
  String get onboardingWelcomeTitle => 'Добро пожаловать в Mira';

  @override
  String get once => 'Один раз';

  @override
  String get open => 'Открыть';

  @override
  String get openBatteryOptimization => 'Оптимизация батареи';

  @override
  String get openNotificationSettings => 'Настройки уведомлений';

  @override
  String get openSystemSettings => 'Системные настройки';

  @override
  String get option1 => 'Вариант 1';

  @override
  String get option2 => 'Вариант 2';

  @override
  String get optional => 'опционально';

  @override
  String get optionalLabel => 'опционально';

  @override
  String get other => 'Другое';

  @override
  String get outline => 'Контур';

  @override
  String get outlineColor => 'Цвет контура';

  @override
  String get overall => 'Общий';

  @override
  String get overallProgress => 'Общий прогресс';

  @override
  String get overview => 'Обзор';

  @override
  String get pages => 'Страницы';

  @override
  String get pastelColors => 'Пастельные тона';

  @override
  String get pause => 'Пауза';

  @override
  String get perMonth => '/мес.';

  @override
  String get perYear => '/год';

  @override
  String get periodic => 'Периодически';

  @override
  String get periodicDesc => 'Каждые X дней';

  @override
  String get periodicSelection => 'Выбор периода';

  @override
  String get personalizedInsights => 'Персональные инсайты';

  @override
  String get photo => 'Фото';

  @override
  String get pickFromCalendar => 'Выбрать в календаре';

  @override
  String get pickTime => 'Выбрать время';

  @override
  String get pickTodaysMood => 'Какое настроение сегодня?';

  @override
  String get plannedMonthlySpend => 'План расходов на месяц';

  @override
  String plansLoadError(Object error) {
    return 'Ошибка загрузки планов: $error';
  }

  @override
  String get plateColor => 'Цвет плашки';

  @override
  String get playAgain => 'Играть снова';

  @override
  String get pleaseEnterEmail => 'Введите email';

  @override
  String get pleaseFillAllFields => 'Заполните все поля';

  @override
  String get pointsTableHeader => 'ОЧКИ';

  @override
  String get pomodoroAndCustomTimers => 'Помодоро и свои таймеры';

  @override
  String get premiumBenefits => 'Преимущества Mira Plus:';

  @override
  String get premiumFeature => 'Premium функция';

  @override
  String get premiumFeatureLabel => 'Premium функция';

  @override
  String get premiumFeatures => 'Premium функции';

  @override
  String get premiumPlans => 'Premium планы';

  @override
  String get previous => 'Назад';

  @override
  String get previousYear => 'Прошлый год';

  @override
  String get prioritizeTaskSubtitle => 'Сделать задачу приоритетной';

  @override
  String get privacyPolicy => 'Политика конфиденциальности';

  @override
  String get privacyPolicyTitle => 'Политика конфиденциальности';

  @override
  String get privacySecurity => 'Конфиденциальность и безопасность';

  @override
  String get privacySecuritySubtitle =>
      'Управление настройками и удаление данных';

  @override
  String get processingWait => 'Обработка, пожалуйста, подождите...';

  @override
  String get productivity => 'Продуктивность';

  @override
  String get profile => 'Профиль';

  @override
  String get profileInfo => 'Данные профиля';

  @override
  String get profileUpdated => 'Профиль обновлен';

  @override
  String get progressJourneyMessage =>
      'По мере выполнения привычек этот график будет строиться на ваших успехах ✨';

  @override
  String get progressJourneyStarts => 'Начало пути к успеху';

  @override
  String get promoCodeActiveMessage =>
      'Premium доступ активирован по промокоду ✨';

  @override
  String get promoCodeAlreadyUsed =>
      'Промокод уже использовался на этом аккаунте.';

  @override
  String get promoCodeHint => 'Введите ваш промокод';

  @override
  String get promoCodeInvalid =>
      'Неверный промокод. Проверьте и попробуйте снова.';

  @override
  String get promoCodeLabel => 'Промокод';

  @override
  String get promoCodeSuccess =>
      '🎉 Промокод успешно применен! Premium доступ активирован.';

  @override
  String get quickSuggestions => 'Быстрые советы';

  @override
  String get rankingAndHabitsSection => '🏆 Рейтинг и привычки';

  @override
  String get readBook => 'Читать книгу';

  @override
  String get readyVisionsLoadFailed => 'Не удалось загрузить готовые видения.';

  @override
  String get reasonAcademic => 'Учеба';

  @override
  String get reasonFinance => 'Финансы';

  @override
  String get reasonHealth => 'Здоровье';

  @override
  String get reasonOther => 'Другое';

  @override
  String get reasonPersonalGrowth => 'Личный рост';

  @override
  String get reasonRelationship => 'Отношения';

  @override
  String get reasonSelection => 'В чем причина такого состояния?';

  @override
  String get reasonSocial => 'Социум';

  @override
  String get reasonTitle => 'Причина';

  @override
  String get reasonWeather => 'Погода';

  @override
  String get reasonWork => 'Работа';

  @override
  String get recommendedHabits => 'Рекомендуемые привычки для вас';

  @override
  String get recurringMonthlyDesc =>
      'Автоматически добавлять каждый месяц в выбранную дату';

  @override
  String get recurringMonthlyTitle => 'Повторяющийся (ежемесячно)';

  @override
  String get refreshList => 'Обновить список';

  @override
  String get refundPolicy =>
      'Запросы на возврат регулируются политикой Google Play. Вы можете подать заявку в Play Store.';

  @override
  String get reload => 'Перезагрузить';

  @override
  String get remainingToday => 'Осталось на сегодня';

  @override
  String get reminder => 'Напоминание';

  @override
  String get reminderDisabled => 'Напоминание выкл';

  @override
  String get reminderEnabled => 'Напоминание вкл';

  @override
  String get reminderFrequency => 'Частота напоминаний';

  @override
  String get reminderLabel => 'Напоминание';

  @override
  String get reminderSettings => 'Настройки напоминаний';

  @override
  String get reminderTime => 'Время напоминания';

  @override
  String get removeFromList => 'Убрать из списка';

  @override
  String get repeatEveryDay => 'Повторять каждый день';

  @override
  String repeatEveryNDays(Object days) {
    return 'Повторять каждые N дней';
  }

  @override
  String get reportAlreadyExists => 'Отчет за эту неделю уже существует.';

  @override
  String get reportBug => 'Сообщить об ошибке';

  @override
  String get reportBugDescription =>
      'Опишите проблему, с которой вы столкнулись.';

  @override
  String get reportBugSubtitle => 'Сообщайте о возникающих проблемах';

  @override
  String get reportCreatedSuccess => 'Отчет создан! ✨';

  @override
  String get reset => 'Сброс';

  @override
  String get resetAction => 'Сбросить';

  @override
  String get resetOnboarding => 'Сбросить введение';

  @override
  String get resetOnboardingDescription =>
      'Это удалит текущие результаты теста личности и позволит пройти его заново.';

  @override
  String get resetOnboardingTitle => 'Сбросить введение?';

  @override
  String get restore => 'Восстановить';

  @override
  String get restoreError => 'Ошибка восстановления';

  @override
  String get restoreFailed => 'Сбой восстановления';

  @override
  String get restoreLatest => 'Восстановить последний бэкап';

  @override
  String get restorePurchases => 'Восстановить покупки';

  @override
  String restoreSuccess(Object content) {
    return 'Загружено: $content';
  }

  @override
  String get restoreSuccessMessage =>
      'Ваши данные успешно восстановлены. Мы рекомендуем перезапустить приложение для полного вступления изменений в силу.';

  @override
  String get retakePersonalityTest => 'Перепройти тест личности';

  @override
  String get retakePersonalityTestDesc => 'Узнайте свой тип заново';

  @override
  String get retakeRhythmTest => 'Перепройти тест ритмов';

  @override
  String get retakeRhythmTestDesc => 'Перенастройте свои биоритмы';

  @override
  String get retry => 'Повторить';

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
  String get rhythmA2_1 => 'Очень сильную';

  @override
  String get rhythmA2_2 => 'Довольно сильную';

  @override
  String get rhythmA2_3 => 'Небольшую';

  @override
  String get rhythmA2_4 => 'Никакой усталости';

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
  String get rhythmA5_1 => 'Точно жаворонок';

  @override
  String get rhythmA5_2 => 'Скорее жаворонок';

  @override
  String get rhythmA5_3 => 'Скорее сова';

  @override
  String get rhythmA5_4 => 'Точно сова';

  @override
  String get rhythmAnalyzing => 'Live Rhythm анализирует...';

  @override
  String get rhythmBenefit1 => 'Нужное дело в нужное время';

  @override
  String get rhythmBenefit2 => 'Нет усталости от решений';

  @override
  String get rhythmBenefit3 => 'Персонализация каждую неделю';

  @override
  String get rhythmChronoEvening => 'Вечерний тип (Сова)';

  @override
  String get rhythmChronoIntermediate => 'Промежуточный тип (Сбалансированный)';

  @override
  String get rhythmChronoMorning => 'Утренний тип (Жаворонок)';

  @override
  String get rhythmDisclaimer =>
      'Это не окончательные результаты. Live Rhythm подстроится под вас со временем.';

  @override
  String get rhythmEnergyHint => 'Тренировка, активность';

  @override
  String get rhythmFocusHint => 'Умственный труд, учеба';

  @override
  String get rhythmHabitSuggestionTitle => 'Рекомендуемые интервалы для вас:';

  @override
  String get rhythmLightHint => 'Почта, соцсети, мелкие дела';

  @override
  String get rhythmQ1 =>
      'Если бы всё зависело только от вас и на следующий день не было дел, во сколько бы вы встали?';

  @override
  String get rhythmQ2 =>
      'Насколько сильную усталость вы обычно чувствуете в первые полчаса после пробуждения?';

  @override
  String get rhythmQ3 =>
      'Вечер свободен, и на следующий день нет дел. Во сколько бы вы легли спать?';

  @override
  String get rhythmQ4 =>
      'В какое время дня вы чувствуете себя лучше всего (энергичнее)?';

  @override
  String get rhythmQ5 => 'Вы считаете себя «утренним» или «вечерним» типом?';

  @override
  String get rhythmReflectionHint => 'Дневник, чтение, отдых';

  @override
  String get rhythmResultGotIt => 'Понятно, начнем';

  @override
  String get rhythmResultSubtitle =>
      'Мы распланировали ваш день на основе ваших природных ритмов.';

  @override
  String get rhythmResultTitle => 'Ваш профиль биоритмов';

  @override
  String get rhythmTeaserCta => 'Посмотреть пакеты';

  @override
  String get rhythmTeaserSkip => 'Пропустить';

  @override
  String get rhythmTeaserSubtitle =>
      'Live Rhythm изучает ваши продуктивные часы и ставит привычки в нужное время.';

  @override
  String get rhythmTeaserTitle =>
      'Максимизируйте привычки согласно вашим биоритмам';

  @override
  String get rhythmWindowEnergy => 'Время энергии';

  @override
  String get rhythmWindowEnergyDesc => 'Движение, спорт, экшн';

  @override
  String get rhythmWindowFocus => 'Время фокуса';

  @override
  String get rhythmWindowFocusDesc => 'Ясность ума, обучение, анализ';

  @override
  String get rhythmWindowLight => 'Легкое время';

  @override
  String get rhythmWindowLightDesc => 'Низкие усилия, рутина';

  @override
  String get rhythmWindowNoProfileHint =>
      'Пройдите тест ритмов для получения советов';

  @override
  String get rhythmWindowReflection => 'Время рефлексии';

  @override
  String get rhythmWindowReflectionDesc => 'Дневник, раздумья, итоги';

  @override
  String get rhythmWindowStepSubtitle =>
      'В какой интервал времени вы хотите выполнять эту привычку?';

  @override
  String get rhythmWindowStepTitle => 'Лучшее временное окно';

  @override
  String get roomFabLabel => 'Комната';

  @override
  String get roomMembersLabel => 'УЧАСТНИКИ КОМНАТЫ';

  @override
  String get roomNameHint => 'Напр: Команда утренней рутины';

  @override
  String get roomNameLabel => 'Название комнаты';

  @override
  String get roomNotFoundError => 'Комната с таким кодом не найдена';

  @override
  String get roomSummaryHeader => 'ОБЗОР КОМНАТЫ';

  @override
  String get roundCorners => 'Скругление углов';

  @override
  String ruleEnteredDurationAtLeast(Object target) {
    return 'Правило: Длительность ≥ $target';
  }

  @override
  String ruleEnteredDurationAtMost(Object target) {
    return 'Правило: Длительность ≤ $target';
  }

  @override
  String ruleEnteredDurationExactly(Object target) {
    return 'Правило: Длительность = $target';
  }

  @override
  String ruleEnteredValueAtLeast(Object target) {
    return 'Правило: Значение ≥ $target';
  }

  @override
  String ruleEnteredValueAtMost(Object target) {
    return 'Правило: Значение ≤ $target';
  }

  @override
  String ruleEnteredValueExactly(Object target) {
    return 'Правило: Значение = $target';
  }

  @override
  String get runningLabel => 'В ПРОЦЕССЕ';

  @override
  String get saturdayShort => 'Сб';

  @override
  String get save => 'Сохранить';

  @override
  String get saveButton => 'Сохранить';

  @override
  String get saveChanges => 'Сохранить изменения';

  @override
  String get saveEntry => 'Сохранить запись';

  @override
  String get saveError => 'Ошибка при сохранении';

  @override
  String get saved => 'Сохранено';

  @override
  String get saving => 'Сохранение...';

  @override
  String get savingsBudgetPlan => 'Сбережения / Бюджет';

  @override
  String get scheduleHabit => 'Настройте график вашей привычки';

  @override
  String get scheduleLabel => 'График';

  @override
  String get schedulingOptions => 'Варианты расписания';

  @override
  String get seconds => 'Секунды';

  @override
  String get seeFullSubscriptionInfo => 'Полная информация о подписке';

  @override
  String get select => 'Выбрать';

  @override
  String get selectAll => 'Выбрать всё';

  @override
  String get selectAtLeastOneDay => 'Пожалуйста, выберите хотя бы один день';

  @override
  String get selectCategory => 'Выбрать категорию';

  @override
  String get selectDate => 'Выбрать дату';

  @override
  String get selectDay => 'Выбрать день';

  @override
  String get selectDuration => 'Выбрать длительность';

  @override
  String get selectEmoji => 'Выбрать эмодзи';

  @override
  String get selectEndDate => 'Выбрать дату окончания';

  @override
  String get selectFrequency => 'Выбрать частоту';

  @override
  String get selectHabitLabel => 'Выбрать привычку';

  @override
  String get selectHabitType => 'Выбрать тип привычки';

  @override
  String get selectHabitsToAdd =>
      'Выберите привычки для добавления в ваш день:';

  @override
  String get selectMonthTooltip => 'Выбрать месяц';

  @override
  String get selectReason => 'Выбрать причину';

  @override
  String get selectReasonDesc =>
      'Какой фактор больше всего повлиял на ваш день?';

  @override
  String get selectReportType => 'Выберите тип отчета:';

  @override
  String get selectSubEmotion => 'Выбрать под-эмоцию';

  @override
  String get selectSubEmotionDesc =>
      'Какая эмоция точнее описывает ваше состояние?';

  @override
  String get selectTime => 'Выбрать время';

  @override
  String get selectYourCurrentMood => 'Выберите ваше текущее настроение';

  @override
  String get selectYourMood => 'Выберите настроение';

  @override
  String selectedDaysOfMonth(Object sorted) {
    return '$sorted-е числа месяца';
  }

  @override
  String get send => 'Отправить';

  @override
  String get sendBackward => 'На задний план';

  @override
  String get setAsTodayFocus => 'Сделать фокусом дня';

  @override
  String get setVisionTimeline => 'Установите временную шкалу вашего Видения';

  @override
  String get settings => 'Настройки';

  @override
  String get shareAsLink => 'Поделиться ссылкой';

  @override
  String get shareBoard => 'Поделиться доской';

  @override
  String get shareButton => 'Поделиться';

  @override
  String get shareDashboard => 'Поделиться панелью';

  @override
  String get shareInviteCodeMessage => 'Поделитесь этим кодом с друзьями:';

  @override
  String get shareLinkCopied => 'Ссылка скопирована в буфер обмена.';

  @override
  String get shareNoteHint => 'Поделитесь мыслями...';

  @override
  String get shareNoteTitle => 'Поделиться заметкой';

  @override
  String get shareNoteTooltip => 'Поделиться заметкой';

  @override
  String get shareVision => 'Поделиться видением';

  @override
  String get showProgress => 'Показать прогресс';

  @override
  String get showText => 'Показать текст';

  @override
  String get shuffle => 'Перемешать';

  @override
  String get signInFailed => 'Ошибка входа. Попробуйте еще раз.';

  @override
  String get signInToSaveData => 'Войдите, чтобы сохранить данные';

  @override
  String get signInWithGoogle => 'Войти через Google';

  @override
  String get signInWithGoogleButton => 'Войти через Google';

  @override
  String get signInWithGoogleDesc =>
      'Свяжите аккаунт Google для продолжения. Данные профиля заполнятся автоматически.';

  @override
  String get signInWithGoogleTitle => 'Войдите в аккаунт Google';

  @override
  String get signOut => 'Выйти';

  @override
  String get signOutConfirmation => 'Вы уверены, что хотите выйти?';

  @override
  String get simpleHabit => 'Простая привычка';

  @override
  String get simpleHabitColorSubtitle => 'Отразите характер вашей привычки';

  @override
  String get simpleHabitColorTitle => 'Выберите цвет';

  @override
  String get simpleHabitEmojiSubtitle => 'Сделайте привычку веселее!';

  @override
  String get simpleHabitEmojiTitle => 'Выберите эмодзи-символ';

  @override
  String get simpleHabitFrequencySubtitle => 'Установите цели';

  @override
  String get simpleHabitFrequencyTitle => 'Как часто вы хотите это делать?';

  @override
  String get simpleHabitMonthDaysSubtitle => 'Выберите активные дни';

  @override
  String get simpleHabitMonthDaysTitle => 'В какие дни месяца?';

  @override
  String get simpleHabitNameSubtitle => 'Что вы хотите превратить в привычку?';

  @override
  String get simpleHabitNameTitle => 'Дайте имя привычке';

  @override
  String get simpleHabitPeriodicSubtitle => 'Интервал повторения';

  @override
  String get simpleHabitPeriodicTitle => 'Раз во сколько дней?';

  @override
  String get simpleHabitPreviewSubtitle => 'Все верно?';

  @override
  String get simpleHabitPreviewTitle => 'Отлично! Ваша привычка готова';

  @override
  String get simpleHabitReminderSubtitle =>
      'Напоминания помогут не пропустить привычку';

  @override
  String get simpleHabitReminderTitle => 'Напоминать вам?';

  @override
  String get simpleHabitStartDateSubtitle => 'Выберите точку старта';

  @override
  String get simpleHabitStartDateTitle => 'Когда начнете?';

  @override
  String get simpleHabitSubtitle => 'Быстро создать привычку';

  @override
  String get simpleHabitTargetOne => 'Простая привычка (цель = 1)';

  @override
  String get simpleHabitTitle => 'Простая привычка';

  @override
  String get simpleHabitTypeDescription =>
      'Для ежедневных чек-инов. Сделано или нет.';

  @override
  String get simpleHabitWeekdaysSubtitle => 'Выберите активные дни';

  @override
  String get simpleHabitWeekdaysTitle => 'В какие дни?';

  @override
  String get simpleHabitWizardDesc =>
      'Я проведу вас по шагам. Создадим классную привычку вместе!';

  @override
  String get simpleHabitWizardTitle => 'Готовы к новой привычке?';

  @override
  String get simpleTypeShort => 'Простая';

  @override
  String get skip => 'Пропустить';

  @override
  String get skipOnboarding => 'Пропустить';

  @override
  String get skipTest => 'Пропустить тест';

  @override
  String get social => 'Соцсети';

  @override
  String get socialFeaturesGuestMessage =>
      'Войдите через Google, чтобы создавать комнаты и следить за успехами друзей.';

  @override
  String get socialFeaturesTitle => 'Социальные функции';

  @override
  String get socialFeedTitle => 'Лента';

  @override
  String get socialRoomsTitle => 'Социальные комнаты';

  @override
  String get softCloud => 'Нежное облако';

  @override
  String get softCloudDesc => 'Как облако, мягкое и мечтательное';

  @override
  String get softPeach => 'Нежный персик';

  @override
  String get softPeachDesc => 'Теплые персиковые и кремовые тона';

  @override
  String get sound => 'Звук';

  @override
  String get soundAlerts => 'Звуковые оповещения';

  @override
  String get soundSubtitle => 'Проигрывать звук при уведомлениях';

  @override
  String get specificDaysOfMonth => 'Дни месяца';

  @override
  String get specificDaysOfWeek => 'Дни недели';

  @override
  String get specificDaysOfYear => 'Дни года';

  @override
  String get spendingAdvisorNoBudget =>
      'Установите бюджет, чтобы получать советы.';

  @override
  String get spendingAdvisorOnTrack => 'Отлично! Вы идете в рамках бюджета.';

  @override
  String get spendingAdvisorOverBudget =>
      'Бюджет превышен. Приостановите траты.';

  @override
  String spendingAdvisorSafe(Object amount) {
    return 'Вы можете тратить $amount в день.';
  }

  @override
  String get spendingAdvisorTitle => 'Помощник по расходам';

  @override
  String spendingAdvisorWarning(Object amount) {
    return 'Снизьте дневные расходы на $amount, чтобы не выйти за лимит.';
  }

  @override
  String spendingLessThanDailyAvg(Object amount) {
    return 'Здорово! Вы тратите на $amount меньше среднего за день.';
  }

  @override
  String spendingMoreThanDailyAvg(Object amount) {
    return 'Внимание! Вы тратите на $amount больше среднего за день.';
  }

  @override
  String get spin => 'КРУТИТЬ';

  @override
  String get spinAgain => 'Еще раз';

  @override
  String get start => 'Старт';

  @override
  String get startDate => 'Дата начала';

  @override
  String get startDateLabel => 'Начало';

  @override
  String get startDayLabel => 'День начала (1-365)';

  @override
  String get startJourney => 'Начать путь';

  @override
  String get startTest => 'Начать тест';

  @override
  String get startTestDesc =>
      'Тест поможет дать персональные рекомендации. Можно пропустить.';

  @override
  String get startTestTitle => 'Хотите пройти тест личности?';

  @override
  String get startTime => 'Время начала';

  @override
  String get startTrackingFinances =>
      'Начните следить за финансами и контролируйте расходы.';

  @override
  String get startTrackingMood =>
      'Записывайте настроение, чтобы видеть аналитику';

  @override
  String get startsOn => 'Начинается';

  @override
  String get statsActiveDays => 'Активные дни';

  @override
  String get statusLabel => 'Статус';

  @override
  String get step => 'Шаг';

  @override
  String stepOf(Object current, Object total) {
    return 'Шаг $current из $total';
  }

  @override
  String get steps => 'Шаги';

  @override
  String get stopwatchLabel => 'СЕКУНДОМЕР';

  @override
  String streakDays(Object count) {
    return '$count дн. серия';
  }

  @override
  String get streakIndicator => 'Индикатор серии';

  @override
  String get streakIndicatorDesc => 'Эффекты огня и льда';

  @override
  String get subEmotionAmazing => 'Потрясающе';

  @override
  String get subEmotionAngry => 'Злой';

  @override
  String get subEmotionAnxious => 'Тревожный';

  @override
  String get subEmotionBlessed => 'Благословенный';

  @override
  String get subEmotionBored => 'Скучающий';

  @override
  String get subEmotionCalm => 'Спокойный';

  @override
  String get subEmotionCheerful => 'Бодрый';

  @override
  String get subEmotionConfident => 'Уверенный';

  @override
  String get subEmotionConfused => 'Растерянный';

  @override
  String get subEmotionDemoralized => 'Деморализованный';

  @override
  String get subEmotionDetermined => 'Решительный';

  @override
  String get subEmotionDistracted => 'Рассеянный';

  @override
  String get subEmotionDrained => 'Истощенный';

  @override
  String get subEmotionEmpty => 'Пустой';

  @override
  String get subEmotionEnergetic => 'Энергичный';

  @override
  String get subEmotionEnthusiastic => 'Полный энтузиазма';

  @override
  String get subEmotionEuphoric => 'Эйфоричный';

  @override
  String get subEmotionExcited => 'Взволнованный';

  @override
  String get subEmotionExhausted => 'Вымотанный';

  @override
  String get subEmotionGrateful => 'Благодарный';

  @override
  String get subEmotionGuilty => 'Виноватый';

  @override
  String get subEmotionHappy => 'Счастливый';

  @override
  String get subEmotionHelpless => 'Беспомощный';

  @override
  String get subEmotionHopeful => 'Надеющийся';

  @override
  String get subEmotionHopeless => 'Безнадежный';

  @override
  String get subEmotionHurt => 'Обиженный';

  @override
  String get subEmotionIndecisive => 'Нерешительный';

  @override
  String get subEmotionInsecure => 'Неуверенный';

  @override
  String get subEmotionLonely => 'Одинокий';

  @override
  String get subEmotionLoving => 'Любящий';

  @override
  String get subEmotionMotivated => 'Мотивированный';

  @override
  String get subEmotionNumb => 'Безучастный';

  @override
  String get subEmotionOrdinary => 'Обычный';

  @override
  String get subEmotionOverwhelmed => 'Подавленный';

  @override
  String get subEmotionPeaceful => 'Мирный';

  @override
  String get subEmotionProud => 'Гордый';

  @override
  String get subEmotionRegretful => 'Сожалеющий';

  @override
  String get subEmotionSad => 'Грустный';

  @override
  String get subEmotionSelection => 'Опишите чувство подробнее';

  @override
  String get subEmotionStressed => 'В стрессе';

  @override
  String get subEmotionTired => 'Уставший';

  @override
  String get subEmotionUnstoppable => 'Неудержимый';

  @override
  String get subscribeToEnjoyPremium =>
      'Подпишитесь для доступа к Premium функциям';

  @override
  String get subscription => 'Подписка';

  @override
  String get subscriptionDetails => 'Детали подписки';

  @override
  String subtaskIndex(Object index) {
    return 'Подзадача $index';
  }

  @override
  String get subtasks => 'Подзадачи';

  @override
  String get subtasksTitle => 'Подзадачи';

  @override
  String get subtasksType => 'Подзадачи';

  @override
  String get subtasksTypeDesc => 'Многозадачность';

  @override
  String get success => 'Успех';

  @override
  String get successfulDayLegend => 'Успешный день';

  @override
  String successfulDaysCount(Object count) {
    return '$count успешных дней';
  }

  @override
  String get sundayShort => 'Вс';

  @override
  String get systemInfo => 'Системная информация';

  @override
  String get systemTheme => 'Системная тема';

  @override
  String get tapFabToCreate => 'Нажмите +, чтобы начать';

  @override
  String get tapSpinToStart => 'Нажмите на центр, чтобы крутить';

  @override
  String get tapToPickImage => 'Нажмите, чтобы выбрать фото';

  @override
  String get target => 'Цель';

  @override
  String get targetDurationMinutes => 'Целевое время (мин)';

  @override
  String targetShort(Object value) {
    return 'Цель: $value';
  }

  @override
  String get targetType => 'Тип цели';

  @override
  String get targetValue => 'Целевое значение';

  @override
  String get targetValueLabel => 'Целевое значение';

  @override
  String get taskAdded => 'Задача добавлена';

  @override
  String taskAddedSnackbar(Object title) {
    return 'Задача $title добавлена! ✅';
  }

  @override
  String get taskCompleted => 'Выполнено';

  @override
  String taskDeletedMessage(Object title) {
    return 'Задача удалена: $title';
  }

  @override
  String get taskDescription => 'Описание (опционально)';

  @override
  String get taskPending => 'Ожидает';

  @override
  String get taskTitle => 'Название задачи';

  @override
  String get taskTitleRequired => 'Название задачи обязательно';

  @override
  String get tellMeYourDream =>
      'Расскажите о мечте. Я помогу составить доску визуализации.';

  @override
  String get tellUsMore => 'Расскажите подробнее';

  @override
  String get templateDetailsNotFound => 'Детали шаблона не найдены';

  @override
  String get templatesTabManual => 'Вручную';

  @override
  String get templatesTabReady => 'Готово';

  @override
  String get testsSection => 'Тесты';

  @override
  String get textLabel => 'Текст';

  @override
  String get theWinnerIs => 'Победитель:';

  @override
  String get theme => 'Тема';

  @override
  String get themeAbyss => 'Бездна';

  @override
  String get themeAbyssDesc => 'Темная и утонченная';

  @override
  String get themeBlush => 'Румянец';

  @override
  String get themeBlushDesc => 'Милая и нежная';

  @override
  String get themeCotton => 'Хлопок';

  @override
  String get themeCottonDesc => 'Нейтральная и теплая';

  @override
  String get themeCream => 'Крем';

  @override
  String get themeCreamDesc => 'Теплая и мягкая';

  @override
  String get themeCrimson => 'Багрянец';

  @override
  String get themeCrimsonDesc => 'Смелая и страстная';

  @override
  String get themeDetails => 'Детали темы';

  @override
  String get themeForest => 'Лес';

  @override
  String get themeForestDesc => 'Насыщенная и природная';

  @override
  String get themeLavender => 'Лаванда';

  @override
  String get themeLavenderDesc => 'Спокойная сиреневая';

  @override
  String get themeMatcha => 'Матча';

  @override
  String get themeMatchaDesc => 'Свежая зеленая';

  @override
  String get themeMauve => 'Лиловый';

  @override
  String get themeMauveDesc => 'Элегантная и романтичная';

  @override
  String get themeMidnight => 'Полночь';

  @override
  String get themeMidnightDesc => 'Глубокая и таинственная';

  @override
  String get themeOcean => 'Океан';

  @override
  String get themeOceanDesc => 'Глубокая и безмятежная';

  @override
  String get themeRose => 'Роза';

  @override
  String get themeRoseDesc => 'Теплая розовая';

  @override
  String get themeSelection => 'Выбор темы';

  @override
  String get themeSky => 'Небо';

  @override
  String get themeSkyDesc => 'Легкая и воздушная';

  @override
  String get themeSlate => 'Сланец';

  @override
  String get themeSlateDesc => 'Современная серая';

  @override
  String get themeSunset => 'Закат';

  @override
  String get themeSunsetDesc => 'Теплая и золотистая';

  @override
  String get themeVintageRed => 'Винтажный красный';

  @override
  String get themeVintageRedDesc => 'Классический и вечный красный';

  @override
  String get thisFeatureIsPremium => 'Эта функция доступна в Premium';

  @override
  String get thisMonth => 'Этот месяц';

  @override
  String get thisWeek => 'Эта неделя';

  @override
  String get thisYear => 'Этот год';

  @override
  String get thursdayShort => 'Чт';

  @override
  String get timer => 'Таймер';

  @override
  String get timerCreateTimerHabitFirst => 'Сначала создайте привычку-таймер';

  @override
  String get timerDescription => 'Учет по времени';

  @override
  String get timerExample => '30-минутная тренировка';

  @override
  String get timerHabitLabel => 'Привычка-таймер';

  @override
  String get timerPause => 'Пауза';

  @override
  String timerPendingDurationLabel(Object duration) {
    return 'Оставшееся время: $duration';
  }

  @override
  String timerPendingLabel(Object duration) {
    return 'Ожидает: $duration';
  }

  @override
  String get timerPomodoroBreakPhase => 'Перерыв';

  @override
  String timerPomodoroCompletedWork(Object count) {
    return 'Завершено сессий: $count';
  }

  @override
  String get timerPomodoroLongBreakIntervalLabel =>
      'Цикл длинного перерыва (напр: 4)';

  @override
  String get timerPomodoroLongBreakMinutesLabel => 'Длинный перерыв (мин)';

  @override
  String get timerPomodoroSettings => 'Настройки Помодоро';

  @override
  String get timerPomodoroShortBreakMinutesLabel => 'Короткий перерыв (мин)';

  @override
  String get timerPomodoroSkipPhase => 'Пропустить фазу';

  @override
  String get timerPomodoroWorkMinutesLabel => 'Работа (мин)';

  @override
  String get timerPomodoroWorkPhase => 'Работа';

  @override
  String get timerQuickPresets => 'Быстрые настройки';

  @override
  String get timerResume => 'Продолжить';

  @override
  String get timerSaveDurationTitle => 'Сохранить время';

  @override
  String get timerSaveSessionTitle => 'Сохранить сессию';

  @override
  String get timerSessionAlreadySaved => 'Эта сессия уже сохранена';

  @override
  String get timerSetDurationFirst => 'Сначала задайте время';

  @override
  String get timerSettings => 'Настройки таймера';

  @override
  String get timerStop => 'Стоп';

  @override
  String get timerTabCountdown => 'Таймер';

  @override
  String get timerTabPomodoro => 'Помодоро';

  @override
  String get timerTabStopwatch => 'Секундомер';

  @override
  String get timerTracking => 'Учет времени';

  @override
  String get timerType => 'Таймер';

  @override
  String get times => 'раз';

  @override
  String get timezone => 'Часовой пояс';

  @override
  String get titleHint => 'Напр: Продукты, Фриланс и т.д.';

  @override
  String get titleOptional => 'Заголовок (опционально)';

  @override
  String get today => 'Сегодня';

  @override
  String get todaysHabits => 'Привычки на сегодня';

  @override
  String get tokenEarnedSuccess => 'Заработан +1 токен! 🎉';

  @override
  String get tomorrow => 'Завтра';

  @override
  String get topCategories => 'Топ категорий';

  @override
  String get totalDuration => 'Общее время';

  @override
  String get totalEntries => 'Всего записей';

  @override
  String get totalMembersLabel => 'Всего участников';

  @override
  String get totalProgress => 'Общий прогресс';

  @override
  String get totalSuccessfulDays => 'Всего успешных дней';

  @override
  String get totalUnsuccessfulDays => 'Всего неуспешных дней';

  @override
  String get trackEarnings => 'Следите за доходами';

  @override
  String get trackSpending => 'Следите за расходами';

  @override
  String get trends => 'Тренды';

  @override
  String get trialCancelEffect =>
      'При отмене во время пробы деньги не спишутся сразу.';

  @override
  String get trialInfo => '14 дней пробы, отмена в любое время.';

  @override
  String get tuesdayShort => 'Вт';

  @override
  String get typeEmoji => 'Введите эмодзи';

  @override
  String get typeEmojiHint => 'Введите эмодзи с клавиатуры';

  @override
  String get typeLabel => 'Тип';

  @override
  String get typeNotChangeable => 'Тип нельзя изменить';

  @override
  String get unassignLinkedDailyTasks => 'Отвязать связанные задачи на день';

  @override
  String get unassignLinkedHabits => 'Отвязать связанные привычки';

  @override
  String get undo => 'Отмена';

  @override
  String get uninterruptedUsage => 'Пользование без ограничений';

  @override
  String get unit => 'Ед. изм.';

  @override
  String get unitAdet => 'шт';

  @override
  String get unitAdim => 'шаг';

  @override
  String get unitBardak => 'стакан';

  @override
  String get unitHint => 'Ед. изм. (стакан, шаг, стр...)';

  @override
  String get unitKalori => 'ккал';

  @override
  String get unitKez => 'раз';

  @override
  String get unitKm => 'км';

  @override
  String get unitLitre => 'л';

  @override
  String get unitSayfa => 'стр';

  @override
  String get unknownList => 'Неизвестный список';

  @override
  String get unlimitedDataStorage => 'Безлимитное хранилище';

  @override
  String get unlistedItems => 'Вне списка';

  @override
  String get unlockAllFeatures => 'Откройте всё без ограничений.';

  @override
  String get unnamedBackup => 'без названия';

  @override
  String get update => 'Обновить';

  @override
  String get usePlayStoreToManage => 'Управляйте подпиской в Google Play.';

  @override
  String get validity => 'Срок действия';

  @override
  String get valueLabel => 'Значение';

  @override
  String get vibration => 'Вибрация';

  @override
  String get vibrationSubtitle => 'Вибрация при уведомлениях';

  @override
  String get viewInvoicesOnPlayStore => 'Просмотр счетов в Play Store';

  @override
  String get vision => 'Видение';

  @override
  String visionAutoDurationInfo(Object day) {
    return 'Будет использован последний день шаблона: $day.';
  }

  @override
  String get visionBoard => 'Доска визуализации';

  @override
  String get visionBoardDesc => 'Организуйте цели и следите за путем к мечте';

  @override
  String get visionBoardViewTooltip => 'Вид доски';

  @override
  String get visionCreateTitle => 'Создать Видение';

  @override
  String get visionDurationDaysLabel => 'Срок (дней)';

  @override
  String get visionDurationNote =>
      'Примечание: срок может сократиться, если день окончания превысит общую длительность.';

  @override
  String get visionEditTitle => 'Правка Видения';

  @override
  String get visionEmptyDescription =>
      'Визуализируйте цели, чтобы воплотить мечты.';

  @override
  String get visionEndDayInvalid => 'День окончания от 1 до 365';

  @override
  String get visionEndDayLess => 'Конец не может быть раньше начала';

  @override
  String get visionEndDayQuestion => 'На какой день видения оно завершится?';

  @override
  String get visionEndDayRequired => 'Введите день окончания';

  @override
  String get visionFreeformTooltip => 'Свободная доска';

  @override
  String get visionNoEndDurationInfo =>
      'Конец не задан, видение будет бессрочным.';

  @override
  String get visionPlural => 'Видения';

  @override
  String get visionSettingsTooltip => 'Настройки свободной доски';

  @override
  String get visionStartDayInvalid => 'День начала от 1 до 365';

  @override
  String get visionStartDayQuestion => 'На какой день видения оно начнется?';

  @override
  String get visionStartFailed => 'Не удалось запустить Видение.';

  @override
  String get visionStartLabel => 'Начало видения: ';

  @override
  String visionStartedMessage(Object title) {
    return 'Видение запущено: $title';
  }

  @override
  String get visionTasks => 'Задачи видения';

  @override
  String get visual => 'Визуал';

  @override
  String get warmJournal => 'Теплый дневник';

  @override
  String get warmJournalDesc => 'Уютный дневник и чувства';

  @override
  String get watchAdForToken => 'Смотреть рекламу (+1 токен)';

  @override
  String get wednesdayShort => 'Ср';

  @override
  String get weekDaysShort => 'Пн,Вт,Ср,Чт,Пт,Сб,Вс';

  @override
  String get weekdaysShortFri => 'Пт';

  @override
  String get weekdaysShortMon => 'Пн';

  @override
  String get weekdaysShortSat => 'Сб';

  @override
  String get weekdaysShortSun => 'Вс';

  @override
  String get weekdaysShortThu => 'Чт';

  @override
  String get weekdaysShortTue => 'Вт';

  @override
  String get weekdaysShortWed => 'Ср';

  @override
  String get weekly => 'Еженедельно';

  @override
  String get weeklyDesc => 'В определенные дни недели';

  @override
  String get weeklyEmailSummary => 'Недельная сводка по почте';

  @override
  String get weeklyProgress => 'Недельный прогресс';

  @override
  String get weeklyReportsTitle => 'Еженедельные отчеты';

  @override
  String get weeklySchedule => 'Еженедельно';

  @override
  String get weeklySummaryEmail => 'Недельная email-рассылка';

  @override
  String get whatHappensIfCancel => 'Что будет при отмене?';

  @override
  String get whatsTheCause => 'Какая причина?';

  @override
  String get wheelOfFortuneDescription => 'Напишите варианты и крутите';

  @override
  String get wheelOfFortuneTitle => 'Колесо фортуны';

  @override
  String get whichDays => 'В какие дни';

  @override
  String get whichDaysActive => 'Какие дни активны?';

  @override
  String get whichEmotionsExpress =>
      'Какие эмоции лучше всего выражают\nваши чувства?';

  @override
  String get whichMonthDays => 'Какие числа месяца?';

  @override
  String get whichWeekdays => 'Какие дни недели?';

  @override
  String get whichYearDays => 'Какие дни года?';

  @override
  String get whyDoYouFeelThisWay => 'По какой причине вы\nтак себя чувствуете?';

  @override
  String get wizardFinish => 'Завершить';

  @override
  String get wizardNext => 'Далее';

  @override
  String get wizardOptional => 'Необязательно';

  @override
  String get wizardSkip => 'Пропустить';

  @override
  String get worldTheme => 'Мир';

  @override
  String get worldThemeDesc => 'Гармония всех цветов';

  @override
  String get writeMessage => 'Написать...';

  @override
  String xpEarned(Object amount) {
    return 'Получено $amount XP';
  }

  @override
  String xpProgressSummary(Object current, Object toNext, Object total) {
    return '$current / $total XP • $toNext XP до уровня';
  }

  @override
  String xpToNextLevel(Object toNext) {
    return 'до след. уровня';
  }

  @override
  String get yearly => 'Ежегодно';

  @override
  String get yearlyProgress => 'Годовой прогресс';

  @override
  String get yesNoDescription => 'Просто Да/Нет';

  @override
  String get yesNoExample => 'Я медитировал сегодня?';

  @override
  String get yesNoType => 'Да/Нет';

  @override
  String get yesterday => 'Вчера';

  @override
  String get youLabel => 'Вы';

  @override
  String get yourCharacterType => 'Ваш тип личности';

  @override
  String get yourEmail => 'Ваш email';

  @override
  String get yourEmailAddress => 'Ваш email адрес';

  @override
  String get yourMoodToday => 'Ваше настроение сегодня';

  @override
  String get activeGoal => 'Активная цель';

  @override
  String get goals => 'Цели';

  @override
  String todayStepsCount(Object count) {
    return 'Шагов на сегодня: $count';
  }

  @override
  String todayTasksCount(Object count) {
    return 'Задач на сегодня: $count';
  }

  @override
  String percentCompleted(Object percent) {
    return 'Выполнено $percent%';
  }

  @override
  String get goalSummary => 'Обзор цели';

  @override
  String get goToGoal => 'Перейти к цели';

  @override
  String get viewAllGoals => 'Посмотреть все цели';

  @override
  String get todaySteps => 'Шаги на сегодня';

  @override
  String get todayStepsDone => 'Вы выполнили все шаги на сегодня! 🌟';

  @override
  String get linkedHabits => 'Связанные привычки';

  @override
  String get oneTimeTasks => 'Разовые задачи';

  @override
  String get addSmallStep => 'Добавьте небольшой шаг к этой цели';

  @override
  String get addSmallStepSubtitle =>
      'Выберите ежедневное действие, которое приближает вас к цели';

  @override
  String get createNewHabit => 'Создать новую привычку';

  @override
  String get createNewHabitSubtitle =>
      'Создайте новый ритуал, который поддержит эту цель';

  @override
  String get linkExistingHabit => 'Привязать существующую привычку';

  @override
  String get linkExistingHabitSubtitle =>
      'Добавьте к этой цели привычку, которую вы уже отслеживаете';

  @override
  String get skipForNow => 'Пока пропустить';

  @override
  String get noLinkedHabits => 'Пока нет связанных привычек';

  @override
  String get addHabitStep => 'Добавить привычку';

  @override
  String get selectHabitsToLink => 'Выберите привычки для привязки';

  @override
  String get setGoal => 'Поставить цель';

  @override
  String get swipeGoalsHint => 'Проведите, чтобы переключить';

  @override
  String get notebookTapToOpen => 'Нажмите, чтобы открыть';

  @override
  String get closeNotebookCover => 'Закрыть обложку';

  @override
  String get editDailyTask => 'Редактировать задачу';

  @override
  String get deleteDailyTask => 'Удалить задачу';
}
