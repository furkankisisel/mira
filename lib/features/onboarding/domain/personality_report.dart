/// The five sides the twelve questions ask about.
enum PersonalitySide { curiosity, structure, people, cooperation, calm }

enum SideLevel { low, middle, high }

/// What the answers say about one side.
class SideReading {
  const SideReading({
    required this.side,
    required this.name,
    required this.mean,
    required this.levelLabel,
    required this.text,
    required this.tip,
  });

  final PersonalitySide side;
  final String name;

  /// Mean of the answers, 0 (disagree) to 4 (agree).
  final double mean;
  final String levelLabel;
  final String text;
  final String tip;

  SideLevel get level => PersonalityReport.levelOf(mean);
}

/// A detailed test result made of ready texts, chosen by the answers alone.
/// It describes preferences; it is not a clinical assessment.
class PersonalityReport {
  const PersonalityReport({
    required this.title,
    required this.summary,
    required this.together,
    required this.sides,
    required this.leading,
  });

  final String title;
  final String summary;

  /// How the sides work together.
  final String together;

  /// All five sides, the strongest first.
  final List<SideReading> sides;

  /// The sides the person clearly agreed with, the strongest first, at most two.
  final List<PersonalitySide> leading;

  static const _questions = {
    PersonalitySide.curiosity: [0, 5, 10],
    PersonalitySide.structure: [1, 6, 9],
    PersonalitySide.people: [2, 7],
    PersonalitySide.cooperation: [3, 8],
    PersonalitySide.calm: [4, 11],
  };

  /// The side the question at [index] asks about.
  static PersonalitySide sideOfQuestion(int index) => _questions.entries
      .firstWhere((entry) => entry.value.contains(index))
      .key;

  static SideLevel levelOf(double mean) => mean >= 2.5
      ? SideLevel.high
      : mean <= 1.5
          ? SideLevel.low
          : SideLevel.middle;

  /// [answers] holds the twelve answers, 0 (disagree) to 4 (agree).
  factory PersonalityReport.of(List<int> answers,
      {required String languageCode}) {
    if (answers.length != 12 || answers.any((a) => a < 0 || a > 4)) {
      throw ArgumentError('Twelve answers in the range 0–4 are required.');
    }
    final tr = languageCode == 'tr';
    String pick((String, String) text) => tr ? text.$1 : text.$2;

    final means = {
      for (final MapEntry(key: side, value: questions) in _questions.entries)
        side: questions.map((q) => answers[q]).reduce((a, b) => a + b) /
            questions.length,
    };
    // Ties keep the order of the enum.
    final ordered = [...PersonalitySide.values]..sort((a, b) {
        final c = means[b]!.compareTo(means[a]!);
        return c != 0 ? c : a.index.compareTo(b.index);
      });
    final leading = [
      for (final side in ordered)
        if (levelOf(means[side]!) == SideLevel.high) side,
    ].take(2).toList();

    final (title, summary) = _headlines[_key(leading)]!;
    return PersonalityReport(
      title: pick(title),
      summary: pick(summary),
      together: pick(_together(means)),
      leading: leading,
      sides: [
        for (final side in ordered)
          SideReading(
            side: side,
            name: pick(_names[side]!),
            mean: means[side]!,
            levelLabel: pick(_levels[levelOf(means[side]!)]!),
            text: pick(_texts[side]![levelOf(means[side]!)]!.$1),
            tip: pick(_texts[side]![levelOf(means[side]!)]!.$2),
          ),
      ],
    );
  }

  /// Two sides give the same headline whichever of them is stronger.
  static String _key(List<PersonalitySide> sides) =>
      (sides.map((s) => s.index).toList()..sort()).join('-');

  static (String, String) _together(Map<PersonalitySide, double> means) {
    bool high(PersonalitySide s) => levelOf(means[s]!) == SideLevel.high;
    bool low(PersonalitySide s) => levelOf(means[s]!) == SideLevel.low;
    const curiosity = PersonalitySide.curiosity;
    const structure = PersonalitySide.structure;
    const people = PersonalitySide.people;
    const cooperation = PersonalitySide.cooperation;
    const calm = PersonalitySide.calm;

    if (high(structure) && low(calm)) {
      return (
        'Düzeni seviyorsun ama baskı seni yorabiliyor. Planın aksadığında bunu başarısızlık saymak kolay gelebilir. Planına baştan bir boşluk bırakırsan aksayan gün planın parçası olur.',
        'You like order, yet pressure can wear you out. When a plan slips, it may feel like failure. Leave a gap in the plan from the start and an off day becomes part of it.'
      );
    }
    if (high(curiosity) && low(structure)) {
      return (
        'Yeni şeylere hevesle başlıyor, rutine girince sıkılabiliyorsun. Alışkanlığın saatini sabit tutup içeriğini değiştirmek ikisini birden karşılar: aynı saatte her gün başka bir şey oku, çiz veya dene.',
        'You start new things with energy and may lose interest once they turn into routine. Keep the time fixed and change the content: read, draw or try something different at the same hour each day.'
      );
    }
    if (high(curiosity) && high(structure)) {
      return (
        'Hem keşfetmeyi hem düzeni seviyorsun. Merakın yeni fikirler getirir, düzenin onları bitirmene yardım eder. Dikkat etmen gereken şey aynı anda çok fazla plana başlamak.',
        'You enjoy both exploring and order. Curiosity brings the ideas and structure helps you finish them. The thing to watch is starting too many plans at once.'
      );
    }
    if (high(people) && low(calm)) {
      return (
        'İnsanlarla olmak sana enerji veriyor, stres ise seni daha çabuk etkiliyor. Zor bir günde güvendiğin biriyle kısa bir konuşma iyi gelebilir. Buna haftanda bilerek yer aç.',
        'Being with people gives you energy, while stress reaches you sooner. On a hard day, a short talk with someone you trust may help. Make room for it in your week on purpose.'
      );
    }
    if (low(people) && high(cooperation)) {
      return (
        'Başkalarını önemsiyorsun ama kalabalık seni yorabiliyor. Büyük gruplar yerine bir iki kişiyle yürüyen planlar sana daha uygun olabilir.',
        'You care about others, but crowds can tire you. Plans with one or two people may suit you better than large groups.'
      );
    }
    if (high(people) && high(cooperation)) {
      return (
        'İnsanlarla vakit geçirmek de birlikte iş yapmak da sana iyi geliyor. Bir alışkanlığı arkadaşınla paylaşmak onu sürdürmeni kolaylaştırabilir. Kendine ait zamanı da plana koymayı unutma.',
        'You enjoy both spending time and getting things done with others. Sharing a habit with a friend can make it easier to keep. Remember to plan some time of your own too.'
      );
    }
    if (high(structure) && high(calm)) {
      return (
        'Planlı ve sakin yanların birbirini destekliyor. Uzun soluklu hedeflerde bu büyük bir avantaj. Her şey yolundayken kendine ara sıra biraz daha zor bir hedef koyabilirsin.',
        'Your organized and calm sides support each other, which is a real advantage with long goals. When all is going well, set yourself a slightly harder goal now and then.'
      );
    }
    if (low(structure) && low(calm)) {
      return (
        'Sıkı bir program sana destek olmaktan çok baskı yapabilir. Tek bir küçük alışkanlıkla başla ve onu zaten yaptığın bir şeyin hemen ardına koy.',
        'A strict schedule may feel like pressure rather than support. Start with one small habit and place it right after something you already do.'
      );
    }
    final levels = means.values.map(levelOf).toSet();
    if (levels.length == 1 && levels.single == SideLevel.middle) {
      return (
        'Yanların birbirine yakın çıktı. Bu, duruma göre kolayca uyum sağladığını gösterebilir. Sana en uygun olanı bulmak için önerileri birer hafta deneyip karşılaştır.',
        'Your sides came out close to each other, which may mean you adapt easily. Try the suggestions for a week each and compare them to find what suits you.'
      );
    }
    return (
      'Güçlü yanını alışkanlığına başlamak için, diğerlerini onu kendine göre ayarlamak için kullan. Bir öneri sana uymazsa saatini, süresini veya içeriğini değiştir; hepsini birden bırakman gerekmez.',
      'Use your strongest side to get a habit going and the others to adjust it. If a suggestion does not fit, change its time, length or content instead of dropping it altogether.'
    );
  }

  static const _names = {
    PersonalitySide.curiosity: ('Merak', 'Curiosity'),
    PersonalitySide.structure: ('Düzen', 'Structure'),
    PersonalitySide.people: ('Sosyallik', 'Sociability'),
    PersonalitySide.cooperation: ('İş birliği', 'Cooperation'),
    PersonalitySide.calm: ('Sakinlik', 'Calm'),
  };

  static const _levels = {
    SideLevel.low: ('Daha geri planda', 'In the background'),
    SideLevel.middle: ('Dengeli', 'Balanced'),
    SideLevel.high: ('Öne çıkıyor', 'Stands out'),
  };

  /// For each side and level: what it means, and something to try.
  static const _texts = {
    PersonalitySide.curiosity: {
      SideLevel.high: (
        (
          'Yeni deneyimler, yaratıcı işler ve farklı yollar denemek ilgini çekiyor. Yeni bir alışkanlığa başlamak sana zor gelmez. Asıl zorluk, yenilik geçtikten sonra devam etmek olabilir.',
          'New experiences, creative work and different approaches attract you. Starting a habit comes easily. The harder part may be going on once the novelty fades.'
        ),
        (
          'Alışkanlığın için üç farklı seçenek belirle ve her gün birini yap. Örneğin hareket için yürüyüş, esneme ve dans.',
          'Choose three versions of your habit and do one each day, such as a walk, stretching or dancing for movement.'
        ),
      ),
      SideLevel.middle: (
        (
          'Yeniliğe açıksın ama her şeyin değişmesini de istemiyorsun. Bildiğin bir düzenin içine küçük yenilikler eklemek sana uyabilir.',
          'You are open to new things without wanting everything to change. Small additions to a familiar routine may suit you.'
        ),
        (
          'Haftada bir gün alışkanlığını başka bir yerde veya başka bir şekilde yap. Sevdiysen devam et, sevmediysen eskisine dön.',
          'One day a week, do your habit somewhere else or in another way. Keep it if you like it, or go back if you do not.'
        ),
      ),
      SideLevel.low: (
        (
          'Bildiğin ve işe yaradığını gördüğün yolları tercih ediyorsun. Bu, alışkanlık kurarken işine yarar: aynı şeyi aynı saatte yapmak seni sıkmaz.',
          'You prefer familiar ways that have proved to work. That helps with habits, since doing the same thing at the same time does not bore you.'
        ),
        (
          'Yeni bir şeye sıfırdan başlamak yerine eskiden iyi gelen bir alışkanlığına dön. Nasıl yapacağını zaten biliyorsun.',
          'Instead of starting something new, return to a habit that once did you good. You already know how it goes.'
        ),
      ),
    },
    PersonalitySide.structure: {
      SideLevel.high: (
        (
          'Düzenli bir gün, net hedefler ve önceden yapılmış planlar seni rahatlatıyor. Söz verdiğin işi bitirmek senin için önemli. Bir gün aksadığında kendine karşı sert davranabilirsin.',
          'An orderly day, clear goals and plans made in advance put you at ease. Finishing what you promised matters to you. When a day slips, you may be hard on yourself.'
        ),
        (
          'Her alışkanlığın için bir de kısa sürüm belirle. Yoğun bir günde onu yap ve günü tamamlanmış say.',
          'Set a short version of every habit. On a busy day, do that and count the day as done.'
        ),
      ),
      SideLevel.middle: (
        (
          'Plan yapmanın faydasını görüyorsun ama her saatin dolu olmasını istemiyorsun. Birkaç sabit nokta ve arada boşluk sana iyi gelebilir.',
          'You see the use of planning without wanting every hour filled. A few fixed points with free time between them may work well.'
        ),
        (
          'Güne tek bir sabit an koy, örneğin kahvaltıdan sonrası. Geri kalan saatleri serbest bırak.',
          'Give the day one fixed moment, such as after breakfast, and leave the other hours open.'
        ),
      ),
      SideLevel.low: (
        (
          'Sıkı programlar yerine günün akışına uymayı seçiyorsun. Bu seni esnek yapar ama küçük işler gözden kaçabilir. Senin için hatırlatan bir işaret, uzun bir listeden daha faydalı olabilir.',
          'You would rather follow the day than a tight schedule. That makes you flexible, though small things can slip by. One clear cue may help you more than a long list.'
        ),
        (
          'Alışkanlığını saate değil bir olaya bağla: "Dişimi fırçaladıktan sonra iki dakika esnerim" gibi.',
          'Tie your habit to an event rather than a time, such as "After I brush my teeth, I stretch for two minutes."'
        ),
      ),
    },
    PersonalitySide.people: {
      SideLevel.high: (
        (
          'Kalabalık ve grup etkinlikleri sana enerji veriyor. Tek başına sürdürmekte zorlandığın bir şeyi başkalarıyla yapınca daha kolay bulabilirsin.',
          'Company and group activities give you energy. Things that are hard to keep up alone may feel easier with others.'
        ),
        (
          'Mira’da bir oda aç veya bir arkadaşının odasına katıl ve aynı alışkanlığı birlikte takip edin.',
          'Open a room in Mira or join a friend’s, and follow the same habit together.'
        ),
      ),
      SideLevel.middle: (
        (
          'İnsanlarla olmayı da tek başına kalmayı da seviyorsun. Hangisine ihtiyacın olduğu güne göre değişebilir.',
          'You enjoy both company and time alone. Which one you need may change from day to day.'
        ),
        (
          'Haftana bir buluşma ve bir de kendine ait akşam koy. Hangisinden sonra daha dinlenmiş hissettiğini not et.',
          'Put one meeting and one evening of your own into the week. Note which one leaves you more rested.'
        ),
      ),
      SideLevel.low: (
        (
          'Enerjini çoğunlukla tek başına kaldığında topluyorsun. Sessiz ve kendi hızında ilerleyen alışkanlıklar sana uyar. Bu, insanları sevmediğin anlamına gelmez.',
          'You mostly recharge on your own. Quiet habits at your own pace suit you. It does not mean you dislike people.'
        ),
        (
          'Günün sana ait on dakikasını belirle ve telefonunu sessize al. Okumak, yazmak veya yürümek için kullan.',
          'Choose ten minutes of the day that are yours and silence your phone. Use them to read, write or walk.'
        ),
      ),
    },
    PersonalitySide.cooperation: {
      SideLevel.high: (
        (
          'Karar verirken başkalarının ne hissettiğini hesaba katıyor, birlikte çalışmayı yarışmaya tercih ediyorsun. İnsanlar sana güvenebilir. Kendi ihtiyaçların ise bazen sona kalabilir.',
          'You consider how others feel and prefer working together to competing. People can rely on you. Your own needs may sometimes come last.'
        ),
        (
          'Alışkanlığın için ayırdığın zamanı bir randevu gibi gör. Biri o saatte bir şey isterse başka bir zaman öner.',
          'Treat the time for your habit as an appointment. If someone needs you then, offer another time.'
        ),
      ),
      SideLevel.middle: (
        (
          'Hem başkalarını düşünüyor hem kendi fikrini koruyorsun. Birlikte çalışmak da tek başına karar vermek de sana yabancı değil.',
          'You think of others and hold on to your own view. Working together and deciding alone both come naturally.'
        ),
        (
          'Bir hedefini güvendiğin birine anlat ve bir hafta sonra nasıl gittiğini konuşmak için sözleş.',
          'Tell someone you trust about one goal and agree to talk about how it went in a week.'
        ),
      ),
      SideLevel.low: (
        (
          'Kararlarını kendi ölçülerinle vermeyi ve işini kendin yürütmeyi seviyorsun. Kendi kendine koyduğun hedefler sana başkalarının beklentisinden daha çok şey ifade edebilir.',
          'You like to decide by your own measure and run things yourself. Goals you set may mean more to you than what others expect.'
        ),
        (
          'Kendi rekorunla yarış: serini veya haftalık toplamını geçen haftayla karşılaştır.',
          'Compete with yourself by comparing your streak or weekly total with last week.'
        ),
      ),
    },
    PersonalitySide.calm: {
      SideLevel.high: (
        (
          'Baskı altında sakin kalıyor, aksiliklerden sonra çabuk toparlanıyorsun. Bir günü kaçırmak seni kolay kolay vazgeçirmez. Yorulduğunu ise geç fark edebilirsin.',
          'You stay calm under pressure and recover quickly. A missed day will not easily make you quit. You may notice late that you are tired, though.'
        ),
        (
          'Haftada bir kez ruh halini ve uykunu yan yana kontrol et. Sakin hissetsen de dinlenmeye ihtiyacın olabilir.',
          'Once a week, look at your mood and sleep side by side. You may need rest even when you feel calm.'
        ),
      ),
      SideLevel.middle: (
        (
          'Çoğu durumda sakin kalıyorsun, bazı günler ise seni daha çok zorluyor. Seni neyin yorduğunu bilmek o günlere hazırlanmana yardım eder.',
          'You stay calm most of the time, while some days are harder. Knowing what tires you helps you prepare for those days.'
        ),
        (
          'Zor geçen bir günün sonunda Mira’ya tek cümle yaz: bugün beni en çok ne yordu?',
          'At the end of a hard day, write one sentence in Mira: what tired me most today?'
        ),
      ),
      SideLevel.low: (
        (
          'Stresi ve aksilikleri yoğun yaşıyor olabilirsin. Bu bir kusur değil; neyin yolunda gitmediğini erken fark etmeni de sağlar. Küçük ve baskısız adımlar sana daha iyi gelir.',
          'You may feel stress and setbacks strongly. That is not a flaw; it also helps you notice early when something is off. Small steps without pressure will suit you better.'
        ),
        (
          'Gerildiğinde iki dakika boyunca nefesini verirken yavaşla. Sonra yalnızca sıradaki tek işe bak.',
          'When you feel tense, slow your out-breath for two minutes. Then look only at the next single thing.'
        ),
      ),
    },
  };

  /// Titles and summaries by the leading sides, see [_key].
  static const _headlines = {
    '': (
      ('Kendi ritminde', 'At your own pace'),
      (
        'Yanıtlarında tek bir yan diğerlerinin önüne belirgin biçimde geçmiyor. Seni bir kalıba sokmak yerine, hangi koşulda nasıl davrandığına bakmak daha çok şey söyler.',
        'No single side clearly stands out in your answers. How you act in different situations says more about you than any label.'
      ),
    ),
    '0': (
      ('Meraklı kâşif', 'The curious explorer'),
      (
        'Seni harekete geçiren şey merak. Yeni bir konu, yeni bir yer veya denenmemiş bir yöntem ilgini hemen çekiyor.',
        'Curiosity gets you moving. A new topic, a new place or an untried method catches your interest right away.'
      ),
    ),
    '1': (
      ('Düzen kuran', 'The organizer'),
      (
        'Ne yapacağını bilmek seni rahatlatıyor. Hedefini belirleyip ona adım adım ilerlemek sana doğal geliyor.',
        'Knowing what comes next puts you at ease. Setting a goal and moving toward it step by step comes naturally.'
      ),
    ),
    '2': (
      ('Sohbetin içindeki', 'The people person'),
      (
        'Enerjini insanlardan alıyorsun. Birlikte yapılan işler sana tek başına yapılanlardan daha kolay geliyor.',
        'You draw energy from people. Things done together come easier to you than things done alone.'
      ),
    ),
    '3': (
      ('Anlayışlı dost', 'The thoughtful friend'),
      (
        'Çevrendekilerin ne hissettiğini fark ediyor ve kararlarında buna yer veriyorsun. Birlikte başarmak sana kazanmaktan daha değerli geliyor.',
        'You notice how others feel and let it shape your decisions. Succeeding together matters more to you than winning.'
      ),
    ),
    '4': (
      ('Sakin liman', 'The calm harbor'),
      (
        'Zor anlarda soğukkanlı kalabiliyorsun. Bu sakinlik, yavaş ama kalıcı değişiklikler için iyi bir zemin.',
        'You keep your head in hard moments. That calm is good ground for slow, lasting change.'
      ),
    ),
    '0-1': (
      ('Planlı kâşif', 'The organized explorer'),
      (
        'Yeni şeyler denemeyi seviyorsun ama rastgele değil. Önce ne yapacağını belirliyor, sonra keşfe çıkıyorsun.',
        'You love trying new things, though not at random. You decide what to do first and then go exploring.'
      ),
    ),
    '0-2': (
      ('Sosyal kâşif', 'The social explorer'),
      (
        'Yeni deneyimler seni çekiyor, onları başkalarıyla yaşamak ise daha da keyif veriyor. Yeni insanlar da yeni yerler kadar ilgini çekiyor.',
        'New experiences attract you, and sharing them makes them better. New people interest you as much as new places.'
      ),
    ),
    '0-3': (
      ('Açık fikirli yol arkadaşı', 'The open-minded companion'),
      (
        'Farklı fikirlere ilgiyle yaklaşıyor, insanları anlamaya çalışıyorsun. Başkalarının bakışı senin merakını besliyor.',
        'You meet different ideas with interest and try to understand people. Other points of view feed your curiosity.'
      ),
    ),
    '0-4': (
      ('Sakin kâşif', 'The calm explorer'),
      (
        'Bilinmeyen seni germek yerine meraklandırıyor. Bir deneme tutmazsa üzerinde fazla durmadan başka bir yol arıyorsun.',
        'The unknown makes you curious rather than tense. If one attempt fails, you look for another way without dwelling on it.'
      ),
    ),
    '1-2': (
      ('Ekibi toplayan', 'The one who gathers people'),
      (
        'Hem insanlarla olmayı hem de işlerin planlı yürümesini seviyorsun. Buluşmayı ayarlayan ve herkese haber veren çoğu zaman sen olabilirsin.',
        'You enjoy people and like things to run to a plan. You may often be the one who sets the date and tells everyone.'
      ),
    ),
    '1-3': (
      ('Güvenilir ekip arkadaşı', 'The dependable teammate'),
      (
        'Verdiğin sözü tutuyor ve başkalarını düşünerek hareket ediyorsun. İnsanlar bir işi sana bırakınca içi rahat eder.',
        'You keep your word and act with others in mind. People feel at ease when something is in your hands.'
      ),
    ),
    '1-4': (
      ('Sakin planlayıcı', 'The steady planner'),
      (
        'Ne yapacağını biliyor ve acele etmeden ilerliyorsun. Uzun soluklu hedefler sana uygun.',
        'You know what to do and move ahead without rushing. Long goals suit you.'
      ),
    ),
    '2-3': (
      ('Bağ kuran', 'The connector'),
      (
        'İnsanları seviyor ve onları gerçekten dinliyorsun. Bir grubun içinde herkesin kendini rahat hissetmesi senin için önemli.',
        'You enjoy people and truly listen to them. It matters to you that everyone in a group feels at ease.'
      ),
    ),
    '2-4': (
      ('Rahat yol arkadaşı', 'The easygoing companion'),
      (
        'Kalabalıkta da zor anlarda da rahatlığını koruyorsun. Bu halin yanındakileri de sakinleştirebilir.',
        'You stay relaxed in company and in hard moments, which may calm the people around you too.'
      ),
    ),
    '3-4': (
      ('Sakin destekçi', 'The calm supporter'),
      (
        'Zor bir anda hem soğukkanlı kalıyor hem karşındakini düşünüyorsun. İnsanlar dertlerini sana anlatmayı seçebilir.',
        'In a hard moment you keep your head and think of the other person. People may choose to share their troubles with you.'
      ),
    ),
  };
}
