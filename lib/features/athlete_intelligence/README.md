# Athlete Intelligence

## Akış ve dosyalar

Üyenin İstatistikler ekranından açtığı AthleteIntelligencePage, AthleteController üzerinden oturuma ait WorkoutHistoryStore kayıtlarını izler. Antrenör panelindeki ve üye detayındaki CoachAnalysisLink, CoachAthleteRepository ile yetkili demo üyelerini açar. Demo deposu her üye için ayrı sentetik geçmiş üretir. Kişisel geçmişe yazmaz.

| Dizin | Sorumluluk |
| --- | --- |
| data | AthleteHistorySource setleri, AthleteSessionHistorySource süre ve uyum için tam seansları sağlar. AthleteLocalHistorySource oturumu sınırlar. AthleteWorkoutAdapter tamamlanmış kayıtları tekilleştirip setlere dönüştürür. AthleteWellnessSource bildirimleri okur. |
| model | SetSample, StrengthPoint, StrengthProgress, MuscleAnalysis, PlateauAnalysis, Wellness, Assessment ve StrengthForecast dosyaları ölçüm, politika ve sonuç tiplerini tanımlar. Dosya adları athlete_ ile başlar. |
| service | AthleteAnalysisService kaynakları çağırır. AthleteAssessmentAnalyzer kuvvet, kas, plato, yük, yorgunluk, toparlanma ve uyumu birleştirir. AthleteForecastAnalysis tahmin, doğrulama, hedef, tepki ve senaryo hesaplarını yönetir. |
| controller | AthleteController yükleme, hata, tekrar deneme, kapalı oturum ve hazır durumlarını yönetir. AthleteNotes hedef ve bildirimleri yalnızca ilgili geçmiş nesnesinin ömrü boyunca bellekte tutar. |
| view | athlete_intelligence_page özet ve bağlantıları, athlete_performance_pages kuvvet, kas ve platoyu, athlete_recovery_pages toparlanma ve uyumu, athlete_forecast_pages tahmin, hedef ve senaryoları gösterir. coach_athlete_intelligence_page liste ve üye detayında aynı analiz ekranlarını kullanır. |
| widget | athlete_widgets ortak ekran, metin, filtre ve durumları, athlete_chart çizgi, seçim ve tahmin bandını yönetir. Metin kaynağı AppStrings'tir. |

Servis üye, salon ve oturum kapsamına bağlıdır. Tek bir UTC referans anı ve yerel veri sürümü için hazırlanan seans ve set listeleri paylaşılır. Kayıt sayısı yalnızca ekleme yapılan değişmez geçmiş için sürüm olarak kullanılabilir. Düzenleme ve silme desteklenirse monoton sürüm gerekir. Sürümsüz kaynakta bu önbellek kullanılmaz. Controller hareket ve dönem bazında sonuçları saklar. Kayıt, katalog veya bildirim değişikliği yenilemeyi tetikler. Hedef değişikliği ilgili hareketin tahminlerini geçersiz kılar. AppSession.generation, isCurrent ve yenileme sayacı eski sonuçları engeller. Ekran kapanırken dinleyiciler kaldırılır.

## Hesaplar ve varsayılan kurallar

- Bitişi referansı geçmeyen tamamlanmış seanslarda ilk geçerli seans kimliği alınır. Başlangıç bitişten sonra olamaz. Bir seanstaki özdeş setler ayrı sayılır. Süre, mesafe ve kardiyo kayıtları kg × tekrar hacmine girmez. Dönem karşılaştırmalarında başlangıç dahil, bitiş hariçtir. Günler UTC, hafta başlangıcı pazartesidir.
- AthleteStrengthAnalyzer tek tekrarda ağırlığı, 2–10 tekrarda Epley tahminini (kg × (1 + tekrar / 30)) kullanır. Pozitif ağırlık gerekir. Hareket ve seans başına en yüksek tahmin alınır. İki noktada fark ve 100 × fark / başlangıç hesaplanır. Haftalık hız için en az yedi gün gerekir. AthleteTrendPolicy son iki ayrı üçlü grubun medyanlarını %2 eşiğiyle karşılaştırır.
- AthleteMuscleAnalyzer katalogdaki birincil kası kullanır. Eşlenmeyen setleri ayrı gösterir. Hacim setlerin kg × tekrar toplamıdır. Sıfır dış yükle yapılan tekrarlar set sayısına girebilir. Set payı ile hacim farklı ölçümlerdir.
- AthletePlateauAnalyzer ve PlateauPolicy en az beş seans ve 21 gün ister. Beş gözlemde ilk iki ve son üç ölçümü, devamında üçlü grupları karşılaştırır. %2 eşiği, son anlamlı gelişimden geçen süre, tutarlı yön ve 14 gün veya daha uzun ara değerlendirilir. Sabit seyir tek başına plato kanıtı değildir.
- AthleteTrainingLoadAnalyzer günlük ve haftalık toplamları, son 7 ve 28 günü ve eş uzunluktaki önceki dönemleri izler. Session-RPE, seansa bağlı bitiş sonrası veya bitiş anındaki RPE × gerçek dakika olarak hesaplanır. Eksik süre veya RPE bilinmeyen yük demektir. Kg hacmiyle toplanmaz.
- AthleteFatigueAnalyzer son 28 gündeki günlük son yorgunluk bildirimini kullanır. 0–10 ölçeğinde 4 ve 7 orta ve yüksek düzeylerin alt sınırlarıdır. Son üç farklı bildirim gününde kesintisiz artış aranır. AthleteRecoveryAnalyzer son çalışma, aralık, hacim ve isteğe bağlı bildirimleri sunar. Bu veriler klinik sonuç veya tam toparlanma zamanı sağlamaz.
- AthleteAdherenceAnalyzer tarihsel plan gerçekleşmesini seans kimliğiyle eşler. Hareket başına tamamlanan setler hedefle sınırlanır. Tamamlanan plan / planlanan ve karşılanan set / hedef set ayrı yüzdelerdir. Eksik geçmiş, belirsiz bağlantı veya sıfır payda güvenilir oran sağlamaz. Üye akışında doğrulanmış plan geçmişi bağlı değildir.
- AthletePerformanceForecaster için ForecastPolicy en az 6 seans, en az max(6, 1 + tavan(ufuk / 7)) farklı gün ve max(21, ufuk + son kayıttan geçen gün) günlük geçmiş gerektirir. Son kayıt en fazla 21 günlük, ufuk pozitif ve en çok 90 gündür.
- Genel doğrusal eğim ile 30 gün yarı ömürlü ağırlıklı eğim 1 ve 2 ağırlıklarıyla birleşir. Olası platoda eğim sıfırlanır, düşüşte pozitif olamaz, sabit eğilimde yakın eğimin yarısı kullanılır. Değişim eğim × 30 × (1 − exp(−gün / 30)) olup son değerin ±%20'siyle sınırlıdır. Bant genişliğinde artık standart sapması ve son değerin %5 / √n kadarı arasından büyük olan kullanılır. Ufuk, gözlem aralığı, yük değişimi ve bilinen uyum genişliği etkiler. Alt sınır en az sıfırdır. Bant kalibre edilmiş güven aralığı değildir.
- AthleteForecastValidator her denemede yalnız geçmiş kısmı yeniden analiz eder. Aynı sonraki gözlem için son değer ve model karşılaştırılır. En çok 20 deneme, hata özeti için en az 3 geçerli sonuç gerekir. MAE mutlak kg hatalarının, MAPE pozitif gerçeğe bölünen mutlak hataların yüzde ortalamasıdır.
- AthleteGoalAnalyzer desteklenen yükselişte ve tahmin ufku içinde eğriyi tersine çevirir. AthleteTrainingResponseAnalyzer 14 günlük pencerelerde en az dört kullanılabilir çift ve iki değişkende varyans varsa Pearson korelasyonu üretir. Nedensellik çıkarılamaz. AthleteScenarioEngine başlangıç sıklığı, seans hacmi, ara ve uyum varsayımlarını uygular. Değişen koşullara kuvvet veya hedef tarihi uydurmaz. Program kaydetme işlemi yoktur.

## Gelecekteki veri sözleşmesi

Aşağıdaki taşıma kuralları entegrasyon önerisidir. Ağ istemcisi, kalıcı depo ve model eğitimi yoktur.

| Kayıt | Gerekli bağlam ve alanlar |
| --- | --- |
| Kapsam | Sunucunun doğruladığı hesap, salon, üye ve gerekiyorsa antrenör ataması. Kaynak türü, şema sürümü, veri revizyonu ve UTC RFC 3339 zaman damgası. |
| Geçmiş ve katalog | Benzersiz sessionId, durum, başlangıç, bitiş, gerçek süre (saniye), katalog sürümü, exerciseId, birincil kas ve ölçüm tipi. Set sırası, tamamlanma, kg, tekrar, saniye ve km ayrı alanlar. |
| Hedef ve bildirim | Üye, hareket, hedef kg ve isteğe bağlı son tarih. Bildirimde kayıt anı, isteğe bağlı seans, kaynak, 0–10 yorgunluk, RPE, ağrı, enerji ve uyku kalitesi ile uyku süresi (saniye). Eksik değer null kalır. |
| Plan ve uyum | Plan sürümü, occurrenceId, tarih, o tarihteki hedef setler, seans bağlantısı ve geçmişin tamlık bilgisi. Sonuçla birlikte pay, payda ve belirsizlik nedenleri aktarılır. |
| Analiz, tahmin ve senaryo | Veri kesim anı, algoritma sürümü, yöntem, hareket, dönem, ufuk, girdi sürümleri, yeterlilik, varsayımlar, sınırlar, beklenen kg, alt ve üst kg, başlangıç ve alternatif koşullar. |

StrengthForecastEngine eşzamanlı veya asenkron bir uygulamayla değiştirilebilir. ForecastInput hareket geçmişi, referans, ufuk, politika ve varsa uyumu taşır. AthleteAssessment ve kaynak kayıtları set, tekrar, hacim, kuvvet, sıklık, dinlenme, eğilim ve izinli bildirimler için ek girdiler sağlar. Hepsi mevcut regresyona girmez. Yeni yöntem için yöntem tanımı, kaynak ve model sürümleri ile zaman sıralı doğrulama korunmalıdır.

Sunucu her okuma ve yazmada üyeliği, rolü, salonu, atamayı ve hassas veri iznini yeniden doğrulamalıdır. Erişim iptali, saklama süresi, şifreleme ve hassas içerik içermeyen denetim kaydı gerekir. Yerel kontroller sunucu yetkilendirmesi sağlamaz. Gerçek katalog, hedef yazımı, plan geçmişi ve kaynak sürümleri için adaptörler gerekir. Demo verileri eğitime veya gerçek geçmişe taşınmamalıdır.

## Kontroller

Proje kökünde çalıştırın.

```sh
flutter analyze --no-pub
flutter test --no-pub
flutter test --no-pub test/athlete_performance_test.dart
flutter build apk --debug --no-pub
```

Performans testi 100, 1.000 ve 10.000 sentetik seans için bir ısınma ve üç ölçümün medyanını mikrosaniye olarak verir. Veri üretimi ve ekran çizimi ölçüme girmez. Cihaz profili, gerçek sporcu doğrulaması ve erişilebilirlik incelemesi ayrıca yapılmalıdır.
