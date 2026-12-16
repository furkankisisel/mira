# Mira: Google Play adı ve kullanıcı kazanma planı

Hazırlandığı tarih: 16 Aralık 2026. Bu belge yalnızca bir öneridir: Play Console'da hiçbir şey değiştirilmedi, reklam hesabı açılmadı, hiçbir şey yayımlanmadı.

## 0. Şu anki durum (repodan)

| Yer | Başlık | Kısa açıklama |
|---|---|---|
| `store/tr/metinler.md` | Mira - Alışkanlık Takibi (24) | Alışkanlıkların, ruh halin, bütçen ve hedeflerin sakin, tek bir yerde. |
| `store/en/metinler.md` | Mira: Habit & Mood Tracker (26) | Your habits, mood, budget and goals together in one calm place. |
| `store/i18n/listings.json` | 12 dil daha, ör. "Mira: Gewohnheiten & Stimmung", "Mira: hábitos y ánimo" | — |

Göze çarpanlar:

- **Kısa açıklamada hiç arama kelimesi yok.** "sakin, tek bir yer" güzel ama kimse bunu aramıyor. Play, başlık + kısa açıklama + uzun açıklamayı indeksler; kısa açıklama, başlıktan sonra en güçlü alandır.
- **Telefon ekran görüntülerinde vizyon panosu yok.** `telefon_1_bugun … telefon_8_temalar` arasında vizyon yalnızca tablette (`tablet_1_vizyon`). Aralık–Ocak'ta insanların en çok aradığı şey tam olarak bu.
- **Uzun açıklama Canlı Ritim'i anlatmıyor.** "Beş soruluk kısa test" var ama Premium'un baş özelliği olan "alışkanlıklarını ne zaman yaptığından öğrenip saatleri yerleştirme" yok. Vizyon panosunu 9:16 / 4:5 resim olarak paylaşma da yok.
- TR başlığında tire (`-`), EN'de iki nokta var; ikisini de `Mira:` biçimine getirmek tutarlı olur.

## 1. Rakiplerin başlıkları (16 Aralık 2026, Play araması)

- **"alışkanlık takibi" (TR):** Alışkanlık Takip, Hedef ve Alışkanlık Takvimi, Habit Pixel: Alışkanlık Takibi, Fun Habit - Alışkanlık Takibi, Halo: Alışkanlık Takibi, Loop Alışkanlık Takip, ShineDay: Alışkanlık Takibi, Wipepp - Alışkanlık Takibi, Dailies: Alışkanlık Takibi…
- **"ruh hali günlüğü" (TR):** Peacefy: Ruh Hali Günlüğü, Daylio Günlük & Ruh Hali Takip, Ruh Hali Stres Günlüğü, Günlük Ruh Hali Takibi…
- **"habit tracker" (EN):** Loop Habit Tracker, Disciplined - Habit Tracker, HabitKit, HabitNow Daily Routine Planner, Habitica: Gamify Your Tasks, LifeUp: Gamify Tasks & Habits…
- **"mood tracker" (EN):** Daylio Journal - Mood Tracker, Moodpress - Mood Diary Tracker, How We Feel, Moodflow: Mood Tracker & Diary…
- **"vision board" (EN):** Vision Board 2027: Manifest, Vision Board 2027: Visbo, Visionara: Vision Board 2027, Tapestry: Vision Board & Goals…

Çıkarım: "Marka: Alışkanlık Takibi" kalıbı Türkçede çok kalabalık; on uygulamadan sekizi aynı kelimeyle bitiyor. "Ruh hali" tarafı daha az kalabalık ve Mira'nın 13 renkli ruh hali şeridi gerçek bir artı. "vision board 2027" İngilizcede şu an çok sıcak; rakiplerin yarısı başlığa yılı koymuş.

## 2. Başlık önerileri (en fazla 30 karakter)

Play kuralları: 30 karakter sınırı; "en iyi", "#1", "best", "top", "ücretsiz/free", "indirim", emoji, gereksiz büyük harf ve başka uygulamaların adları yasak. Aşağıdakilerin hepsi buna uyuyor. Karakter sayıları sayılarak kontrol edildi.

| # | Türkçe | Kr. | İngilizce | Kr. | Kelime mantığı |
|---|---|---|---|---|---|
| **A (önerilen)** | **Mira: Alışkanlık ve Ruh Hali** | 28 | **Mira: Habit & Mood Tracker** | 26 | İki büyük arama havuzuna ("alışkanlık" + "ruh hali", "habit" + "mood tracker") aynı anda girer. Mira'yı yalnızca alışkanlık uygulamalarının kalabalığından ayırır. İngilizce zaten bu; değiştirmeye gerek yok. |
| B | Mira: Alışkanlık ve Hedefler | 28 | Mira: Habit Tracker & Goals | 27 | "hedef" / "goals" yeni yılda çok aranır, vizyon panosunu da kapsar. Ruh hali aramalarını kaybeder. |
| C | Mira: Alışkanlık Takibi | 23 | Mira: Habits & Vision Board | 27 | TR: en çok aranan kalıbı tam eşleşmeyle yakalar ama kalabalığın içinde kaybolur. EN: Aralık–Ocak'ta "vision board" dalgasını yakalar; Şubat'tan sonra zayıflar. |
| D | Mira: Alışkanlık ve Ritim | 25 | Mira: Habits, Mood & Rhythm | 27 | Premium'un baş özelliğini öne koyar, ayırt edicidir. Ama "ritim" pek aranan bir kelime değil; marka bilinirliği oluşunca daha anlamlı. |
| E | Mira: Günlük Rutin Planlayıcı | 29 | Mira: Daily Routine Planner | 27 | "rutin", "planlayıcı", "daily routine" aramaları; "that girl" ve sabah rutini içerikleriyle uyumlu. "alışkanlık" kelimesini başlıktan çıkarır, risklidir. |

### Öneri: A

- Türkçe: **Mira: Alışkanlık ve Ruh Hali**
- İngilizce: **Mira: Habit & Mood Tracker** (aynen kalsın)

Neden: Başlık, Play'in sıralamada en çok ağırlık verdiği alan. A seçeneği iki arama grubunu birden kapsar, kalabalık "…: Alışkanlık Takibi" sırasından çıkar, ve uygulamanın gerçekten güçlü olduğu iki şeyi söyler. "takip/takibi" ve "vizyon panosu" kelimelerini kısa açıklamaya taşıyoruz, böylece onları da kaybetmiyoruz.

Ad değişikliğini bir kez yapın ve en az 4–6 hafta dokunmayın; sık değişiklik sıralama verisini bulandırır.

### Kısa açıklama (en fazla 80 karakter)

- **TR (79):** `Alışkanlık takibi, ruh hali günlüğü ve vizyon panosu; sakin bir doğa temasıyla.`
- **EN (76):** `Habit tracker, mood journal and vision board in one calm, nature-themed app.`

Yeni yıl dönemi için bir deneme sürümü (aşağıdaki "mağaza deneyi" ile karşılaştırın):

- **TR (76):** `2027 vizyon panonu kur, alışkanlıklarına bağla; ruh halini her gün takip et.`
- **EN (77):** `Build your 2027 vision board, link it to habits and track your mood each day.`

## 3. Kullanıcı kazanma planı (düşük bütçe)

### 3.1 Mağaza sayfası (ASO): önce burası, çünkü reklam da buraya gelir

**Ekran görüntüleri (telefon, 8 adet).** İlk üçü indirme kararının çoğunu verir. Aralık–Ocak sırası:

1. **Vizyon panosu** — üst yazı: "2027'yi tek bir panoya koy". Paylaşılan 9:16 poster görünümünü de göster.
2. **Bugün** — "Günün alışkanlıkları, saat sırasıyla".
3. **Canlı Ritim** — "Alışkanlıkların en uygun saatlere yerleşir" (Premium rozetiyle).
4. **Ruh hali** — 13 renkli şerit: "Hangi günler sana iyi geliyor?"
5. **Odalar** — "Arkadaşlarınla birlikte, dağa tırman".
6. **Örgü sepeti** — "Her alışkanlık bir ilmek".
7. **Bütçe** — 8. **Temalar/manzaralar**.

Her görüntüde: büyük, 3–5 kelimelik bir üst başlık; yazı ekranın üçte birini geçmesin; Türkçe ve İngilizce ayrı setler (zaten `store/tr` ve `store/en` var).

**Öne çıkan görsel (1024×500).** Manzara + ortada telefon + "Alışkanlık, ruh hali ve 2027 vizyonun" yazısı. Play bu görseli bazı yerlerde video oynatma kapağı olarak da kullanır; ortadaki alanı boş bırakın.

**Tanıtım videosu (isteğe bağlı, 15–30 sn).** Ekran kaydı: alışkanlık işaretle → örgüye ilmek düşer → vizyon panosu posteri. YouTube'a "listelenmemiş" olarak yükleyip linkini verin.

**Uzun açıklama.** İlk iki cümleye ana kelimeler: "alışkanlık takibi", "ruh hali günlüğü", "vizyon panosu", "hedef", "rutin". "VİZYON PANOSU" bölümüne "panonu hikâye (9:16) ya da gönderi (4:5) resmi olarak paylaş" cümlesini, "SENİN RİTMİN" bölümüne Canlı Ritim'i (alışkanlıklarını ne zaman yaptığından öğrenip saatleri yerleştirir) ekleyin. Kelimeleri doğal cümlelerde 3–5 kez geçirin; liste halinde doldurmak Play kurallarına aykırıdır.

**Play Console araçları (ücretsiz):**

- **Mağaza girişi denemeleri (Store listing experiments):** kısa açıklama (yukarıdaki iki sürüm) ve ilk ekran görüntüsü için A/B testi. Başlık bu deneylerde test edilemez.
- **Özel mağaza girişleri (Custom store listings):** Türkiye için TR, ABD/İngiltere için EN vizyon panosu ağırlıklı sayfa; reklam kampanyalarını bu sayfalara bağlayabilirsiniz.
- **Tanıtım içeriği (Promotional content / LiveOps):** hesap uygunsa "Yeni yıl: 2027 vizyon panonu kur" etkinlik kartı (ör. 26 Aralık – 7 Ocak). Play bunu Uygulamalar sekmesinde ve aramada gösterebilir.
- **Yorumlara yanıt:** ilk haftalarda her yoruma 24 saat içinde yanıt verin; puan ve sıralamaya etkisi var.

### 3.2 Organik kanallar: TikTok, Instagram Reels, Pinterest

Aralık sonu – Ocak ortası, "vision board", "that girl", "habit tracker", "2027 goals" içeriklerinin yılın en çok izlendiği dönemi. Mira'nın elinde bunun için hazır bir araç var: vizyon panosunu **9:16 hikâye** ya da **4:5 gönderi** resmi olarak dışa aktarma, üzerinde "mira ile hazırlandı" yazısıyla.

**Hesaplar:** TikTok + Instagram (@mira.app benzeri bir ad) + Pinterest. Türkçe ana hesap; İngilizce içerikleri aynı hesapta altyazıyla.

**Haftada 5–7 kısa video, 10 tekrar edilebilir kalıp:**

1. "2027 vizyon panomu 60 saniyede kuruyorum" — ekran kaydı + sonda 9:16 poster.
2. "Vizyon panosu yapıp unutuyorsan bunu izle" — her hedefi alışkanlığa bağlama.
3. "That girl sabah rutinim, ama gerçekçi" — Bugün ekranı, saat sırası.
4. "Sabah insanı mısın, akşam insanı mı? 5 soru" — ritim testi, sonucu ekrana yazdır; yorumlara "ben akşamım" türü katılım gelir.
5. "Ruh halimi 30 gün renklerle kaydettim" — 13 renkli şeridin dolması (time-lapse).
6. "Her alışkanlık bir ilmek: ocakta ördüğüm atkı" — örgü sepeti, bu uygulamayı en çok ayıran şey.
7. "Arkadaşlarımla alışkanlık yarışı" — odalar, dağa tırmanma.
8. "Kararsız kaldığımda yumurta kırıyorum" — karar yumurtaları, kısa ve eğlenceli.
9. "Asgari ücretle ay sonunu getirme: günlük harcama sınırı" — bütçe (Türkiye'de çok ilgi görür).
10. "Bu manzaralar uygulamanın içinde" — 8 tema, ASMR tarzı sakin müzik.

Kurallar: ilk 1 saniyede sonuç (bitmiş poster ya da dolu şerit), 7–20 saniye, ekranda yazı, trend sesler. Etiketler: `#vizyonpanosu #2027hedeflerim #yeniyılhedefleri #alışkanlık #thatgirl #visionboard #visionboard2027 #habittracker #2027goals`.

**Pinterest:** Vizyon panosu Pinterest'in en güçlü konularından biri ve pinler aylarca trafik getirir. Her gün 3–5 pin: dışa aktarılan posterler (4:5 ve 9:16 kabul edilir, 2:3 en iyisidir), "2027 vizyon panosu fikirleri", "that girl rutini" panoları. Pin açıklamasında Play linki.

**Kullanıcıların paylaşması:** Uygulama içinde 26 Aralık – 7 Ocak arası vizyon ekranında "Panonu paylaş, #mira2027 etiketiyle" daveti; en güzel 10 panoyu hesaptan paylaşıp sahiplerine 1 ay Premium verin (Play promosyon kodlarıyla).

**Mikro içerik üreticileri (1–30 bin takipçi):** Türkçe "studytok", ders motivasyonu, planlama, bullet journal ve kişisel gelişim hesapları. Para yerine 1 yıllık Premium kodu + erken erişim önerin; 15–20 kişiye yazın, 3–5'i kabul eder. Türkiye'de ticari iş birlikleri `#işbirliği` / `#reklam` ile belirtilmeli (Reklam Kurulu kılavuzu).

**Diğer ücretsiz yerler:** Ekşi Sözlük / Reddit'te (r/getdisciplined, r/habits, r/productivity, r/AndroidApps) dürüst "ben yaptım" paylaşımı; üniversite kulüpleri ve sınav dönemi (Ocak finalleri) için odalar.

### 3.3 Ücretli: Google App Campaigns mı, Meta mı?

| | Google App Campaigns (Play) | Meta (Instagram/Facebook) |
|---|---|---|
| Kurulum | Firebase Analytics zaten uygulamada; Google Ads'e bağlayıp `purchase` gibi olayları içe aktarmak yeterli. Kod değişikliği yok. | Kurulum ve dönüşüm optimizasyonu için Meta SDK (ya da bir MMP) uygulamaya eklenmeli. Bu bir kod değişikliği. |
| Hedefleme | Otomatik: Play araması, YouTube, Discover, AdMob. Arama niyeti yüksek. | İlgi alanı, görsel; vizyon panosu gibi "güzel görünen" içerik için çok iyi. |
| Kreatif | Metin + görsel + video verirsiniz, Google birleştirir. | 9:16 Reels videoları, yukarıdaki organik videolar doğrudan reklam olur. |
| Öğrenme | Kampanya başına ~100 kurulum/olay sonrası oturur. | Benzer; küçük bütçede daha yavaş. |

**Öneri:** Google App Campaigns ile başlayın. Organik videolardan biri tutarsa (izlenme ve kayıtlar normalin 3–5 katı) onu Meta'da "Advantage+ uygulama kampanyası" ile büyütün; bunun için önce Meta SDK eklemek gerekir.

**Başlangıç bütçesi ve hedef kurulum başına maliyet (tahmin).** Rakamlar Aralık 2026 için genel piyasa tahminidir; gerçek değerleri ilk 7 günün verisi gösterir. Türkiye'de Ocak'ın ilk haftasında yeni yıl rekabeti yüzünden maliyetler artabilir.

| Pazar | Günlük bütçe | Hedef CPI (kurulum başı) | Not |
|---|---|---|---|
| Türkiye (TR sayfa) | 10–15 $ | 0,20–0,40 $ | Ana pazar; önce burası. Google, günlük bütçenin hedef CPI'nin ~50 katı olmasını önerir. |
| ABD/İngiltere (EN, "vision board") | 15–20 $, yalnızca 2. haftadan sonra ve TR verisi iyiyse | 1,50–3,00 $ | Premium dönüşümü genelde daha yüksek; küçük bütçede pahalı. |

- 4 haftalık toplam: **yalnızca Türkiye ile ~300–450 $**, ABD testi eklenirse ~650–900 $.
- Kampanya 1: "Kurulum" hedefli, tCPI 0,30 $. 7–10 gün öğrenmeye bırakın, her gün değiştirmeyin.
- Kampanya 2 (kurulum sayısı haftada 100+ olunca): "Uygulama içi işlem" hedefli, olay `purchase` (deneme başlangıcı dahil). Hedef: deneme başı ≤ 3–5 $.
- Durdurma kuralı: 7 gün sonra CPI hedefin 2 katıysa ya da 1. gün geri dönüş oranı (D1) %25'in altındaysa önce mağaza sayfasını ve ilk açılışı düzeltin, bütçeyi artırmayın.

### 3.4 Uygulamanın içindeki büyüme özellikleri (zaten kodda)

`lib/services/growth_service.dart` ve `lib/features/social/data/room_service.dart`:

- **Davet ve ödül:** Oda daveti Play linkiyle paylaşılıyor. Katılan kişi **3 gün Premium**, odayı kuran kişi her yeni arkadaş için **3 gün Premium** alıyor (en fazla 30 gün ileri). Bunu mağaza metninde ve videolarda söyleyin: "Arkadaşını odana davet et, ikiniz de 3 gün Premium kazanın."
- **Puan isteme:** Örgüde bir parça bittiğinde ve odaya katılınca; en az 3 gün ve 5 açılıştan sonra, en çok 3 kez, aralarında 90 gün olacak şekilde. İyi bir kurulum.
- **Analitik (Firebase):** `room_create`, `room_join`, `invite_share`, `invite_reward`, `knit_finished`, `paywall_open`, `paywall_prompt`, `purchase_start`, `purchase`, `share`, `review_prompt`. Google Ads'e `purchase` olayını içe aktarın; dönüşüm hunisi için Firebase'de `paywall_open → purchase_start → purchase` hunisi kurun.
- **Vizyon panosu paylaşımı:** `vision_share.dart` posteri "mira ile hazırlandı" yazısıyla, `#visionboard #2027` etiketleriyle paylaşıyor.

**Koddaki boşluklar (16 Aralık'ta `vision_share.dart`'ta kapatıldı: `share` olayı `what: vision_board`, biçim, görünüm, hedef sayısı ve sonuçla kaydediliyor; metne Play linki ve `#mira2027` eklendi; paylaşım iptal edilmediyse puan isteniyor):**

1. Vizyon panosu paylaşımı **analitikte kaydedilmiyor** (`GrowthService.log` çağrılmıyor); kampanyanın işe yarayıp yaramadığını ölçemezsiniz.
2. Paylaşım metninde **Play linki yok** (oda davetinde ve `sharePicture`'da var). Poster yazısı markayı gösteriyor ama tıklanabilir bir yol yok.
3. Paylaşımdan sonra **puan isteme yok**; panosunu paylaşan kişi en mutlu anındadır, `maybeAskForReview('vision_share')` için iyi bir an.
4. Etiketlere `#mira2027` eklemek, kullanıcı içeriklerini toplamayı kolaylaştırır.

### 3.5 Neye bakılacak

| Ölçü | Nereden | İlk hedef |
|---|---|---|
| Mağaza sayfası dönüşümü (ziyaret → kurulum) | Play Console > Edinme raporları | TR'de %30+ |
| D1 / D7 geri dönüş | Firebase | %30 / %12 |
| Deneme başlatma oranı | `purchase` / kurulum | %3–5 |
| Denemeden ücretliye geçiş | Play Console abonelikler | %25+ |
| Paylaşım başına kurulum | `share` olayı + Play'deki "Paylaşılan linkler" kaynağı | Ölçmeye başlamak |
| Ortalama puan | Play Console | 4,5+ |

## 4. Dört haftalık takvim

**1. hafta — 16–22 Aralık: sayfayı hazırla**
- Başlığı "Mira: Alışkanlık ve Ruh Hali" yap, yeni kısa açıklamaları gir (TR + EN; `listings.json`'daki dillerin çoğunda "alışkanlık + ruh hali" kalıbı zaten var).
- Vizyon panosu ekran görüntüsünü telefon setinde 1. sıraya koy, Canlı Ritim görüntüsünü ekle; uzun açıklamaya Canlı Ritim ve paylaşımı yaz.
- Kısa açıklama için mağaza deneyini başlat.
- 3.4'teki paylaşım düzeltmelerini (kodda hazır) içeren yeni sürümü yayımla.
- TikTok/Instagram/Pinterest hesaplarını aç; 10 video çek, 30 pin hazırla. İçerik üreticilerine yaz.

**2. hafta — 23–29 Aralık: vizyon panosu dalgası**
- Günde 1 video, 3–5 pin. Kalıp 1, 2 ve 4'e ağırlık ver.
- Google App Campaign (Türkiye, kurulum, 10–15 $/gün) başlasın.
- Uygunsa Play tanıtım içeriği: "2027 vizyon panonu kur" (26 Aralık – 7 Ocak).
- #mira2027 paylaşım çağrısı başlasın.

**3. hafta — 30 Aralık – 5 Ocak: zirve**
- 1 Ocak civarı en yoğun arama. Günde 1–2 video; içerik üreticisi paylaşımları bu haftaya.
- En iyi videoyu Google kampanyasına video öğesi olarak ekle. Meta SDK eklendiyse o videoyla küçük bir Meta testi (10 $/gün, 5 gün).
- Mağaza deneyinin sonucuna bak; kazananı uygula.
- Yorumların hepsine yanıt ver.

**4. hafta — 6–12 Ocak: tut ve dönüştür**
- Mesaj "kur"dan "sürdür"e döner: "2027'nin 10. günü, hâlâ devam ediyor musun?" Odalar ve arkadaş daveti (ikinize 3 gün Premium) öne çıksın; sınav dönemi için çalışma odaları.
- Kampanya 2'yi (`purchase` hedefli) aç, kurulum kampanyasını ancak CPI hedefteyse sürdür.
- #mira2027 kazananlarını açıkla.
- Toplam sonuç: kurulum, CPI, D7, deneme, puan. Şubat için karar: ABD/İngilizce testi mi, Türkiye'de büyümek mi.

## 5. Kullanıcının vermesi gereken kararlar

- Başlık A onaylandı (16 Aralık); `store/tr` ve `store/en` metinleri güncellendi, Play Console'a girilmesi bekleniyor.
- Reklam bütçesi (öneri: ilk 4 hafta ~300–450 $, yalnız Türkiye).
- Meta SDK eklensin mi (kod değişikliği ve gizlilik politikasının güncellenmesi gerekir)?
