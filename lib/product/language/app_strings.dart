class AppStrings {
  const AppStrings();

  final String caTitle = 'Coach AI Assistant';
  final String caBrief = 'Günlük salon brifingi';
  final String caAsk = 'Asistana sor';
  final String caOpen = 'Brifingi incele';
  final String caAthletes = 'İncelenecek sporcular';
  final String caMachines = 'Öncelikli teknik incelemeler';
  final String caPeak = 'Beklenen en yüksek doluluk';
  final String caMaintenance = 'Bakım uyarıları';
  final String caOccupancy = 'Salon yoğunluğu';
  final String caPriority = 'Öncelikli öneriler';
  final String caQuestions = 'Önerilen sorular';
  final String caAll = 'Tümü';
  final String caEmpty = 'Bu bölümde gösterilecek öneri yok.';
  final String caRefresh = 'Verileri yenile';
  final String caNew = 'Yeni sohbet';
  final String caCopy = 'Mesajı kopyala';
  final String caSend = 'Gönder';
  final String caInput = 'Bir soru yazın';
  final String caThinking = 'Analizler inceleniyor…';
  final String caLocal = 'Kural tabanlı asistan · Yalnızca inceleme önerir.';
  final String caForecast = 'Tahmin';
  final String caSource = 'Kaynak';
  final String caChat = 'Asistan sohbeti';
  final String caToday = 'Bugün';
  final String caCurrent = 'Şu anda';
  final String caNoHours = 'Bugün için saatlik tahmin bulunmuyor.';
  final String caNoAccess = 'Bu kayda artık erişilemiyor.';
  final String caPartial = 'Bazı kaynaklar eksik. Mevcut sonuçlar gösteriliyor.';
  final String caReview = 'İnceleme gerekçesi';
  final String caTrend = 'Dönem içindeki tahmini kuvvet (kg)';
  final String caRiskTrend = 'Risk göstergesi · Güncel ve tahmini';
  final String caBusy = 'Yoğun saatler';
  final String caEstimated = 'Tahmini kullanım';
  final String caHistory = 'Sohbet geçmişi';
  final List<String> caPrompts = const [
    'Günlük salon özetini göster.',
    'Öncelikli öneriler neler?',
    'Hangi makineler arızalı?',
    'Hangi makinelerin bakımı yaklaşıyor?',
    'Bugün salon ne zaman yoğun?',
    'Yarın salon ne kadar dolu?',
  ];
  String caPerformancePrompt(String id) => '$id son 30 gün performansı nasıl?';
  String caMachinePrompt(String code) => '$code makinesinin durumu nasıl?';
  String caRiskPrompt(String code) => '$code için önümüzdeki 15 günlük risk nasıl?';
  String caCostPrompt(String code) => '$code bakım maliyeti ne kadar?';
  String caStamp(DateTime value) =>
      miPair(numericDate(value.toLocal()), clockTime(value.toLocal()));
  String caHour(int hour) => '${hour.toString().padLeft(2, '0')}:00';
  String caCount(int count, String label) => '$count $label';
  final List<String> caCategories = const [
    'Performans', 'Devamlılık', 'Plateau', 'Antrenman yükü', 'Arızalar',
    'Risk göstergesi', 'Bakım', 'Bakım maliyetleri', 'Salon yoğunluğu',
    'Kapasite', 'Veri eksikliği',
  ];
  final List<String> caPriorities = const [
    'Acil teknik inceleme', 'Yüksek öncelik', 'Orta öncelik',
    'Normal takip', 'Bilgilendirme', 'Yetersiz veri',
  ];
  final List<String> caCoverage = const [
    'Yeterli veri', 'Kısmi veri', 'Eksik veri', 'Yüklenemedi', 'Kullanılamıyor',
  ];
  final List<String> caSources = const [
    'Sporcu analizi', 'Makine analizi', 'Salon ve kapasite', 'Program ekipmanı',
  ];
  String caReason(String key) => switch (key) {
    'progressing' => 'Kuvvet gelişimini takip edin.',
    'possiblePlateau' => 'İlerlemenin durduğu hareketi inceleyin.',
    'elevatedLoad' => 'Hacim ve antrenman sıklığı birlikte arttı.',
    'strength' || 'plateau' => 'Hareket performansındaki düşüşü inceleyin.',
    'untrained' || 'leastTrained' => 'Kas grupları arasındaki çalışma dağılımını inceleyin.',
    'fatigue' => 'Bildirilen yorgunluk göstergelerini inceleyin.',
    'recurringFaults' => 'Tekrarlayan arıza kayıtlarını inceleyin.',
    'indicatorRise' => 'Son ölçüme göre risk göstergesi yükseldi.',
    'projectedIndicatorRise' => 'Tahminde risk göstergesi artıyor.',
    'upcoming' => 'Yaklaşan bakım planını kontrol edin.',
    'overdue' => 'Gecikmiş bakım için teknik inceleme planlayın.',
    'recordedCosts' => 'Kayıtlı bakım giderlerini inceleyin.',
    'costReview' => 'Yüksek bakım giderlerini inceleyin.',
    'busyNow' => 'Salon doluluğu şu anda yüksek.',
    'occupancyNow' => 'Güncel salon doluluğunu izleyin.',
    'planCoachSupport' => 'Yoğun saatlerde antrenör desteğini değerlendirin.',
    'busyWithFaults' => 'Arızalar sürerse yoğun saatlerde kapasite azalabilir.',
    'possibleConstraint' => 'Beklenen ekipman talebini inceleyin.',
    'noAvailableEquipment' => 'Bu grupta müsait ekipman görünmüyor.',
    'programEquipmentUnavailable' => 'Programdaki ekipmanın uygunluğunu kontrol edin.',
    'missingData' => 'Bu değerlendirme için bazı veriler eksik.',
    'openFault' || 'criticalIndicator' || 'technicalReview' ||
    'attendanceDown' || 'movingAwayFromGoal' => coachChatLabel(key),
    _ => caReview,
  };

  final String coachChatPartial = 'Bazı analizler için veri sınırlı.';

  String coachChat(String code, Map<String, Object> parameters) => switch (code) {
    'chat.priority' => "${parameters['record']} · ${coachChatLabel(parameters['reason'] as String)}",
    'chat.plateauStatus' => "${parameters['exerciseId']} · ${coachChatLabel(parameters['status'] as String)}",
    'chat.briefing' => 'Bugünün salon özeti hazır.',
    'chat.priorities' => 'Öncelikli incelemeler',
    'chat.performance' => 'Üyenin dönem içindeki performansı',
    'chat.comparison' => 'Üyelerin kendi geçmişlerine göre değişimleri',
    'chat.plateau' => 'Hareketlere göre ilerleme durumu',
    'chat.attendance' => 'Planlanan antrenmanlara katılım',
    'chat.machine' => 'Makinenin güncel durumu',
    'chat.faults' => 'Açık arıza kayıtları',
    'chat.maintenance' => 'Kayıtlı bakım planı',
    'chat.risk' => 'Tahmini risk göstergesi arıza olasılığını ifade etmez.',
    'chat.costs' => 'Para birimine göre kayıtlı bakım maliyetleri',
    'chat.occupancy' => 'Salon doluluğu',
    'chat.equipment' => 'Makine türüne göre tahmini kullanım',
    'chat.askRisk' => 'Peki önümüzdeki 15 gün için risk nasıl?',
    'chat.askAttendance' => 'Peki son 30 gündeki devamlılığı nasıl?',
    'chat.askBriefing' => 'Günlük salon özetini göster.',
    'chat.clarify' => 'Lütfen sorguyu netleştirin. Aynı isimde kayıt varsa kimliğiyle seçin.',
    'chat.memberNotFound' => 'Erişebildiğiniz üyeler arasında eşleşme bulunamadı.',
    'chat.machineNotFound' => 'Bu salonda eşleşen makine bulunamadı.',
    'chat.insufficient' => 'Bu değerlendirme için yeterli kayıt bulunmuyor.',
    'chat.failed' => 'Analiz yüklenemedi. Tekrar deneyin.',
    'chat.denied' => 'Bu analiz için erişim doğrulanamadı.',
    'chat.invalidSession' => 'Oturum sona erdi. Yeni bir sohbet başlatın.',
    'chat.serviceDates' => 'Planlanan bakım ${parameters['planned'] ?? '—'} · '
        'Önerilen bakım ${parameters['recommended'] ?? '—'}',
    _ => 'Bu sorgu veya dönem henüz desteklenmiyor.',
  };

  String coachChatDays(int days) => '$days gün';

  String coachChatLabel(String key) => switch (key) {
    'openFault' => 'Açık arıza nedeniyle teknik inceleme gerekiyor.',
    'criticalIndicator' => 'Kritik risk göstergesini inceleyin.',
    'technicalReview' => 'Teknik inceleme öncelikli.',
    'attendanceDown' => 'Katılım düşüşünü inceleyin.',
    'movingAwayFromGoal' => 'Hedefe ilerlemeyi gözden geçirin.',
    'possiblePlateau' => 'Olası duraklama',
    'improving' => 'Gelişim var',
    'declining' => 'Gerileme var',
    'stable' => 'Performans sabit',
    'active' => 'Aktif',
    'faulty' => 'Arızalı',
    'underMaintenance' => 'Bakımda',
    'overdue' => 'Gecikmiş',
    'upcoming' => 'Yaklaşan bakım',
    'normal' => 'Normal takip',
    'priorityReview' => 'Öncelikli inceleme',
    'awaitingIntervention' => 'Müdahale bekliyor',
    'insufficientData' => 'Veri yetersiz',
    _ => key,
  };

  String coachChatMetric(String metric, String value) => switch (metric) {
    'reviews' => '$value öncelikli inceleme',
    'members' => '$value üye için inceleme',
    'faults' => '$value açık arıza kaydı',
    'maintenance' => '$value planlanmış bakım',
    'sessions' => '$value antrenman',
    'strengthChange' => 'Güç değişimi %$value',
    'attendance' => 'Katılım %$value',
    'attendanceChange' => 'Katılım değişimi $value yüzde puan',
    'plateau' => 'Son artıştan bu yana $value antrenman',
    'usageHours' => '$value saat kullanım',
    'indicator' => 'Güncel risk göstergesi $value',
    'projectedIndicator' => 'Tahmini risk göstergesi $value',
    'cost' => 'Kayıtlı maliyet $value',
    'people' => '$value kişi',
    'capacity' => 'Kapasite $value kişi',
    'occupancy' => 'Anlık doluluk %$value',
    'forecast' => 'Tahmini doluluk %$value',
    'occupied' => '$value kullanımda',
    'available' => '$value müsait',
    'unavailable' => '$value kullanım dışı',
    _ => value,
  };

  // Machine Intelligence
  final String miMore = 'Daha fazla göster';
  final String miTitle = 'Machine Intelligence';
  final String miOverview = 'Genel bakış';
  final String miGym = 'Salon özeti';
  final String miDemo = 'Demo · Örnek veriler';
  final String miDemoInfo = 'Demo · Kullanım sınırı örnektir. Değişiklikler bu oturumda saklanır.';
  final String miMissing = 'Yeterli veri yok';
  final String miNoForecast = 'Bu dönem için yeterli tahmin verisi yok.';
  final String miError = 'Analiz yüklenemedi.';
  final String miClosed = 'Bu oturumda erişim yok.';
  final String miDetails = 'Detayları incele';
  final String miRisk = 'Arıza risk göstergesi';
  final String miWarning = '0–100 inceleme göstergesidir. Arıza olasılığı veya güvenlik garantisi değildir.';
  final String miBlocked = 'Tahmin için yetkili kullanım onayı gerekiyor.';
  final String miToday = 'Bugün';
  final String miPast = 'Geçmiş';
  final String miFuture = 'Tahmin';
  final String miQuality = 'Veri yeterliliği';
  final String miEnd = 'Dönem sonu';
  final String miChange = 'Gösterge değişimi';
  final String miPriority = 'Öncelikli inceleme';
  final String miTech = 'Teknik inceleme';
  final String miOverdue = 'Gecikmiş bakım';
  final String miUpcoming = 'Yaklaşan bakım';
  final String miAvailability = 'Kullanılabilirlik';
  final String miUtilization = 'Kapasite kullanımı';
  final String miTotalUsage = 'Toplam kullanım';
  final String miMachines = 'Fiziksel makineler';
  final String miSearch = 'Ad, kod veya alan ara';
  final String miSort = 'Sıralama';
  final String miFilter = 'Durum filtresi';
  final String miNoMatch = 'Eşleşen makine yok.';
  final String miEmpty = 'Kayıt yok';
  final String miUsage = 'Kullanım analizi';
  final String miFaults = 'Arıza analizi';
  final String miForecast = 'Arıza tahmini';
  final String miMaintenance = 'Bakım yönetimi';
  final String miCosts = 'Maliyet ve verimlilik';
  final String miHistory = 'Geçmiş kayıtlar';
  final String miSim = 'Senaryo simülasyonu';
  final String miHypothetical = 'Varsayımsal sonuçlar · Gerçek bakım ve envanter kayıtları değişmez.';
  final String miIntensity = 'Kullanım yoğunluğu';
  final String miDelay = 'Bakım gecikmesi';
  final String miServiceDate = 'Varsayımsal bakım tarihi';
  final String miPeriod = 'Dönem';
  final String miFactors = 'Göstergeye katkılar';
  final String miActions = 'Önerilen işlemler';
  final String miEvents = 'Olaylar';
  final String miFault = 'Arıza';
  final String miService = 'Bakım';
  final String miDaily = 'Günlük kullanım';
  final String miWeekly = 'Haftalık kullanım';
  final String miMonthly = 'Aylık kullanım';
  final String miHourly = 'Saatlik dağılım';
  final String miWeekday = 'Haftanın günleri';
  final String miMean = 'Ortalama kullanım';
  final String miPeaks = 'Yoğun saatler';
  final String miPrevious = 'Önceki dönem';
  final String miSince = 'Son bakım sonrası kullanım';
  final String miCount = 'Kullanım sayısı';
  final String miPartial = 'Veri kapsamı eksik. Yalnızca kayıtlı süreler gösteriliyor.';
  final String miCategories = 'Arıza kategorileri';
  final String miRecurring = 'Tekrarlayan arızalar';
  final String miResolution = 'Ortalama çözüm süresi';
  final String miDown = 'Kullanım dışı süre';
  final String miMtbf = 'MTBF · Arızalar arası çalışma';
  final String miMttr = 'MTTR · Onarım süresi';
  final String miRelation = 'Kullanım ve bildirim ilişkisi';
  final String miBusy = 'Yoğun gün başına bildirim';
  final String miOther = 'Diğer gün başına bildirim';
  final String miInferred = 'Metinden çıkarılan kategoriler teknik teşhis değildir. İlişki, nedensellik göstermez.';
  final String miMonthlyFaults = 'Aylık arıza bildirimleri';
  final String miTimeline = 'Arıza geçmişi';
  final String miLast = 'Son tamamlanan bakım';
  final String miLimit = 'Kullanım limitine ilerleme';
  final String miEstimate = 'Tahmini bakım';
  final String miPlanned = 'Planlanan bakım';
  final String miCalendar = 'Bakım takvimi';
  final String miServiceHistory = 'Bakım geçmişi';
  final String miParts = 'Değişen parçalar';
  final String miNew = 'Bakım planla';
  final String miMove = 'Tarihi değiştir';
  final String miStart = 'Başlat';
  final String miComplete = 'Tamamla';
  final String miStop = 'Bakımı iptal et';
  final String miNotes = 'Bakım notları';
  final String miPartsHint = 'Parçaları virgülle ayırın';
  final String miPrice = 'Toplam maliyet';
  final String miCurrency = 'Para birimi';
  final String miInvalid = 'Tarih, maliyet ve para birimini kontrol edin.';
  final String miEdit = 'Bilgileri düzenle';
  final String miConfirm = 'Bakım kaydını iptal etmek istiyor musunuz?';
  final String miDone = 'Bakım kaydı güncellendi.';
  final String miSafety = 'Bakımı tamamlamak makineyi kullanıma açmaz.';
  final String miActual = 'Gerçekleşen bakım giderleri';
  final String miPerHour = 'Kullanım saati başına';
  final String miPerUse = 'Kullanım başına';
  final String miCostTrend = 'Aylık bakım giderleri';
  final String miProjection = 'Gelecek gider projeksiyonu';
  final String miKnown = 'Bilinen planlı';
  final String miProjected = 'Ek tahmin';
  final String miDistribution = 'Bakım türüne göre giderler';
  final String miPeers = 'Benzer makineler · Saat başına maliyet';
  final String miReview = 'Ekonomik inceleme';
  final String miUnknownCosts = 'Bazı maliyetler eksik. Yalnızca kayıtlı tutarlar gösteriliyor.';
  final String miReviewNote = 'İnceleme önerisidir. Tek başına yenileme kararı için yeterli değildir.';
  final String miArchived = 'Geçmiş gösterge için kayıt bulunmuyor.';
  final String miDemoLimit = 'Örnek bakım politikası';
  final String miHistoryUsage = 'Kullanım kayıtları';
  final String miHistoryStatus = 'Durum değişiklikleri';
  final String miScale = 'Gösterge';
  final String miTap = 'Bir noktaya dokunarak günü inceleyin.';
  final String miRefresh = 'Yenile';
  final String miSessionLimit = 'Kullanım sayısı sınırı';
  final String miNoPeers = 'Aynı türde karşılaştırılabilir kayıt yok.';
  final String miMachine = 'Makine';
  final String miRange = 'Son 90 gün';
  final String miSuggest = 'Önerilen tarih';
  final String miTodayValue = 'Bugünkü gösterge';
  final String miByRisk = 'Risk göstergesi';
  final String miCalm = 'İnceleme gerektiren ek bulgu yok.';
  final String miUsageSummary = 'Kullanım yoğunluğu';
  final String miServiceType = 'Bakım türü';
  final String miOpenFaults = 'Açık arızalar';
  final String miPriceHint = 'Para birimini üç harfle girin.';
  final String miAllRecords = 'Tüm kayıtlar';
  final String miUnitHour = 'Saat';
  final String miUnknown = '—';
  final String miRate = 'Kullanım değişimi';
  final String miForecastDisclaimer = 'Tahminler kesin gider değildir.';
  final String miPlanOnly = 'Planlanmış bakım kaydı yok.';
  final String miUnavailable = 'Bu senaryo için tahmin yok.';
  final String miChooseDate = 'Tarih seç';
  final String miScenarios = 'Senaryolar';
  final String miSelectedDay = 'Seçilen gün';
  final String miNoService = 'Bakım kaydı bulunmuyor.';
  final String miComparison = 'Önceki döneme göre';
  final String miPastService = 'Tamamlanan bakım';
  final String miMoneyType = 'Para birimi';
  final String miHourLabel = 'Saat';
  final String miOngoing = 'Devam ediyor';
  final List<String> miLevels = const [
    'Yetersiz veri',
    'Düşük',
    'Orta',
    'Yüksek',
    'Kritik inceleme',
  ];
  final List<String> miQualityLabels = const [
    'Yetersiz',
    'Sınırlı',
    'Yeterli',
  ];
  final List<String> miScenario = const [
    'Mevcut kullanım',
    'Artan kullanım',
    'Azalan kullanım',
    'Bakım yapılırsa',
    'Bakım gecikirse',
  ];
  final List<String> miActionsList = const [
    'Geçmiş verisi toplayın',
    'Takibi sürdürün',
    'Kullanımı inceleyin',
    'Bakım planını inceleyin',
    'Tekrarlayan arızaları inceleyin',
    'Teknik inceleme isteyin',
    'Yetkili kullanım onayını bekleyin',
  ];
  final List<String> miFactor = const [
    '7 günlük yoğunluk',
    '30 günlük yoğunluk',
    '90 günlük yoğunluk',
    'Kullanım artışı',
    'Birikimli kullanım',
    'Uzun kullanım sıklığı',
    'Bakım sonrası süre',
    'Aylık bildirim',
    'Kategori tekrarı',
    'Çalışma aralığı',
    'Bakım sonrası tekrar',
    'Bildirim artışı',
    'Bakım gecikmesi',
    'Bakım sınırı',
    'Son bakımdan geçen süre',
    'Bakım düzensizliği',
    'Parça tekrarı',
    'Kullanım dışı oranı',
    'Kullanılabilirlik',
    'Çözüm süresi',
    'MTBF',
    'MTTR',
  ];
  final List<String> miFilters = const [
    'Tümü',
    'Aktif',
    'Arızalı',
    'Bakımda',
    'Öncelikli inceleme',
    'Yetersiz veri',
  ];
  final List<String> miSorts = const [
    'Gösterge',
    'Makine adı',
    'Kullanım süresi',
  ];
  final List<String> miTypes = const [
    'Periyodik',
    'Önleyici',
    'Düzeltici',
    'İnceleme',
  ];
  final List<String> miStatuses = const [
    'Planlandı',
    'Devam ediyor',
    'Tamamlandı',
    'İptal edildi',
  ];
  final List<String> miCategory = const [
    'Mekanik',
    'Elektrik',
    'Motor',
    'Kablo ve makara',
    'Ağırlık mekanizması',
    'Ekran ve elektronik',
    'Aşınma',
    'Bağlantı elemanları',
    'Diğer',
    'Belirsiz',
  ];
  final List<String> miWeek = const [
    'Pzt',
    'Sal',
    'Çar',
    'Per',
    'Cum',
    'Cmt',
    'Paz',
  ];
  final List<String> miReasons = const [
    'Düzenli ve yoğun kullanım',
    'Düşük kullanım',
    'Yüksek bakım gideri',
    'Tekrarlayan yüksek gider',
    'Sık kesinti',
    'Uzun kesinti',
    'Azalan kullanım',
    'Tekrarlayan arıza',
    'Bakım sonrası tekrar',
    'Beklenen ömür doldu',
  ];
  final List<String> miPerformance = const [
    'Yetersiz veri',
    'Düzenli ve yoğun',
    'Düşük kullanım',
    'Yüksek maliyet',
    'Sık kesinti',
    'Tekrarlayan arıza',
    'Öncelikli inceleme',
    'Normal takip',
    'Teknik inceleme',
  ];
  final List<String> miEvent = const [
    'Arıza bildirimi',
    'Bakım tamamlandı',
    'Planlanan bakım',
    'Varsayımsal bakım',
    'Varsayımsal erteleme',
    'Koşullu açılış',
  ];
  String miDays(int days) => '$days gün';
  String miHours(num hours) => '${formatNumber(hours, decimalPlaces: 1)} sa';
  String miMinutes(num minutes) => '${formatNumber(minutes, decimalPlaces: 1)} dk';
  String miHour(int h) => '${h.toString().padLeft(2, '0')}:00';
  String miJoin(Iterable<String> items) => items.join(' · ');
  String miMoney(num n, String code) => '${formatNumber(n, decimalPlaces: 2, groupThousands: true)} $code';
  String miPoints(num n) => '${formatNumber(n, decimalPlaces: 1)} puan';
  String miPair(String label, String value) => '$label · $value';
  String miArrow(String from, String to) => '$from → $to';
  String miRepeats(int count) => '$count tekrar';
  String miLabel(String label, String text) => '$label\n$text';


  // Athlete Intelligence
  final String aiTitle = 'Athlete Intelligence';
  final String aiIntro = 'Kuvvet, antrenman yükü ve kişisel hedefler';
  final String aiOverview = 'Performans özeti';
  final String aiHistory = 'Antrenman geçmişi';
  final String aiStrength = 'Kuvvet gelişimi';
  final String aiMuscles = 'Kas grubu dağılımı';
  final String aiPlateau = 'Eğilim ve duraklama';
  final String aiRecovery = 'Yük ve toparlanma';
  final String aiAdherence = 'Program uyumu';
  final String aiForecast = 'Performans tahmini';
  final String aiGoals = 'Kuvvet hedefleri';
  final String aiScenario = 'Senaryo simülasyonu';
  final String aiNone = '—';
  final String aiEmpty = 'Henüz tamamlanmış antrenman yok. İlk antrenmanını kaydettiğinde analizler burada görünecek.';
  final String aiFew = 'Bu seçim için yeterli geçerli kuvvet ölçümü yok. Ağırlıklı 1–10 tekrarlı setler kullanılır.';
  final String aiError = 'Analiz yüklenemedi.';
  final String aiClosed = 'Bu oturumda erişim yok.';
  final String aiTemporary = 'Yalnızca bu oturumda saklanır. Çıkışta silinir.';
  final String aiDemo = 'DEMO · Örnek üye verileri';
  final String aiCoach = 'Sporcu analizleri';
  final String aiPrivate = 'Kişisel bildirimler paylaşılmadı.';
  final String aiSessions = 'Antrenman';
  final String aiReps = 'Tekrar';
  final String aiVolume = 'Ağırlık hacmi';
  final String aiSets = 'Set';
  final String aiLast = 'Son çalışma';
  final String aiPrevious = 'Önceki dönem';
  final String aiCurrent = 'Güncel';
  final String aiInitial = 'Başlangıç';
  final String aiBest = 'En iyi';
  final String aiChange = 'Değişim';
  final String aiWeeklyRate = 'Haftalık gelişim';
  final String aiEstimated = 'Tahmini maksimum kuvvet';
  final String aiActual = 'Kaldırılan yük';
  final String aiTrend = 'Performans eğilimi';
  final String aiAll = 'Tüm zamanlar';
  final String aiExercise = 'Egzersiz';
  final String aiChart = 'Kuvvet geçmişi • Bir ölçüm seç';
  final String aiUntrained = 'Bu dönemde çalışılmayanlar';
  final String aiUnknown = 'Kas grubu bilinmeyen';
  final String aiNoSets = 'Bu dönemde geçerli set yok.';
  final String aiDistribution = 'Setlerin dağılımı';
  final String aiEvaluated = 'Değerlendirme süresi';
  final String aiLastGain = 'Son anlamlı gelişim';
  final String aiFactors = 'İncelenebilecek gözlemler';
  final String aiNotCause = 'Gözlemler tek başına neden veya tanı göstermez.';
  final String aiPlateauMin = 'Değerlendirme için en az 5 antrenman ve 21 gün gerekir.';
  final String aiTrendMin = 'Eğilim için en az 6 ölçüm gerekir.';
  final String aiRest = 'Dinlenme aralıkları';
  final String aiDaily = 'Günlük yük';
  final String aiWeeks = 'Haftalık yük';
  final String aiLoad = 'Antrenman yükü';
  final String aiRpeLoad = 'Session-RPE yükü';
  final String aiMean = 'Ortalama aralık';
  final String aiSince = 'Son çalışmadan beri';
  final String aiWellness = 'Kişisel bildirim';
  final String aiEnter = 'Bildirim ekle';
  final String aiOptional = 'Tüm alanlar isteğe bağlıdır. Uyku süresini saat olarak, diğer değerleri 0–10 arasında gir.';
  final String aiInvalid = 'Geçerli bir değer gir.';
  final String aiMissing = 'Henüz bildirim yok.';
  final String aiNoRecovery = 'Geçen süre tek başına toparlanmayı göstermez.';
  final String aiRpeHelp = 'RPE için bir antrenman seç.';
  final String aiPlanMissing = 'Doğrulanmış geçmiş plan ve antrenman eşleşmesi eksik. Uyum hesaplanamıyor.';
  final String aiPlanned = 'Planlanan';
  final String aiCompleted = 'Tamamlanan';
  final String aiPartial = 'Kısmen tamamlanan';
  final String aiMissed = 'Kaçırılan';
  final String aiFree = 'Serbest antrenman';
  final String aiPlannedActual = 'Planlı antrenman kaydı';
  final String aiStreak = 'En uzun seri';
  final String aiMonth = 'Son 30 gün';
  final String aiWeek = 'Son 7 gün';
  final String aiPeriodChange = 'Değişim (yüzde puan)';
  final String aiCalendar = 'Kayıt takvimi';
  final String aiMethod = 'Tarih ağırlıklı regresyon';
  final String aiRange = 'Alt – üst tahmin sınırı';
  final String aiExpected = 'Beklenen kuvvet';
  final String aiAssume = 'Mevcut düzenin sürdüğü ve gelişim hızının zamanla azaldığı varsayılır. Tahmin garanti değildir.';
  final String aiForecastKey = 'Düz çizgi geçmişi, kesikli çizgi tahmini, gölgeli alan belirsizliği gösterir.';
  final String aiForecastMin = 'En az 6 farklı gün ve 21 günlük geçmiş gerekir. Uzun tahminler daha fazla ölçüm gerektirir.';
  final String aiTarget = 'Hedef kuvvet (kg)';
  final String aiRemaining = 'Kalan gelişim';
  final String aiEta = 'Tahmini ulaşma süresi';
  final String aiAddGoal = 'Hedef ekle';
  final String aiEditGoal = 'Hedefi düzenle';
  final String aiDeleteGoal = 'Hedefi sil';
  final String aiNoGoal = 'Bu egzersiz için hedef yok.';
  final String aiBase = 'Mevcut düzen';
  final String aiSimA = 'Senaryo A';
  final String aiSimB = 'Senaryo B';
  final String aiFrequency = 'Haftalık antrenman';
  final String aiVolShift = 'Antrenman başına hacim';
  final String aiPause = 'Ara süresi';
  final String aiHorizon = 'Tahmin süresi';
  final String aiSimNote = 'Antrenmanların döneme eşit dağıldığı varsayılır. Kesirli değerler dönem ortalamasıdır. Düzen değişirse kuvvet etkisi bilinmiyor. Programın değişmez.';
  final String aiSimMin = 'Senaryo için son 28 günde en az 2 antrenman ve 7 günlük geçmiş gerekir.';
  final String aiNoAdherence = 'Başlangıç uyumu bilinmediği için uyum değişikliğinin etkisi hesaplanamıyor.';
  final String aiSort = 'Sıralama';
  final String aiSearch = 'Üye ara';
  final String aiPriority = 'İnceleme önceliği';
  final String aiName = 'Ada göre';
  final String aiNoMember = 'Bu filtreye uygun üye yok.';
  final String aiReview = 'İncelenecek bulgular';
  final String aiDecline = 'Uyumu azalan';
  final String aiAnalyzable = 'Analiz edilebilir';
  final String aiPaired = 'Kuvvet düşüşü ve artan yorgunluk bildirimleri aynı dönemde gözlendi.';
  final String aiProgress = 'Hedef ilerlemesi';
  final String aiChoose = 'Seçim yok';
  final String aiNext = 'Sonraki ölçüm';
  final String aiBack = 'Önceki ölçüm';
  final String aiTodayData = 'Son 28 gün';
  final String aiSummary = 'Gelişim ve antrenman';
  final String aiPlan = 'Hedef ve simülasyon';
  final String aiShare = 'Set payı';
  final String aiCoachInfo = 'Yerel demo erişimi • Yalnızca atanmış üyeler';
  final String aiNoPlan = 'Bu tarihte kayıt yok.';
  final String aiRegistered = 'Kayıtlı antrenmanlar';
  final String aiTimeUTC = 'Günlük ve haftalık yük UTC tarihine göredir.';
  final String aiRecent = 'Son dönem';
  final String aiPeak = 'Zirve';
  final String aiExerciseCount = 'Egzersiz sayısı';
  final String aiUnknownRating = 'Bu dönemde yorgunluk bildirimi yok.';
  final String aiRateChange = 'Haftalık fark';
  final String aiEdit = 'Düzenle';
  final String aiCheck = 'Gözden geçir';
  final String aiReady = 'Analize hazır';
  final String aiMinGoal = 'Pozitif bir hedef gir.';
  final String aiSeeAll = 'Tümünü gör';
  final String aiWeekLoad = '7 günlük hacim';
  final String aiForecastTitle = 'Tahmin ve hedefler';
  final String aiSimLimit = 'Varsayımlar farklı. Sonuçlar verimlilik sıralaması değildir.';
  final String aiActive = 'Dönem';
  final String aiAim = 'Hedef';
  final String aiTotal = 'Toplam';
  final String aiPlannedSets = 'Planlanan set';
  final String aiActualSets = 'Tamamlanan set';
  final String aiRpe = 'Algılanan zorluk (RPE)';
  final String aiNoShare = 'Paylaşılmamış';
  final String aiSession = 'Antrenman seçimi';
  final String aiForecastData = 'Veri yeterliliği';
  final String aiWeekly = 'Haftalık';
  final String aiDay = 'gün';
  final String aiHour = 'sa';
  final String aiMinute = 'dk';
  final String aiNoHistory = 'Bu dönemde kayıt bulunmuyor.';
  final String aiBlank = 'Bilgi yok';
  final List<String> aiTrends = const [
    'Yükselen',
    'Düşen',
    'Stabil',
    'Yetersiz veri',
  ];
  final List<String> aiStatuses = const [
    'Gelişim sürüyor',
    'Stabil performans',
    'Olası duraklama',
    'Performans düşüşü',
    'Yetersiz veri',
  ];
  final List<String> aiReasons = const [
    'Antrenman sayısı yetersiz',
    'Gözlem süresi kısa',
    'Kuvvet artışı',
    'Aynı yükte daha fazla tekrar',
    'Benzer yük ve tekrarlar',
    'Süren düşüş',
    'Tek ölçümde düşüş',
    'Yakın dönemde anlamlı gelişim yok',
    'Sıklık azaldı',
    'Hacim azaldı',
    'Çalışma düzeni değişti',
    'Uzun ara',
    'Gelişim yavaşladı',
    'Değişken performans',
    'Geçersiz değişim',
  ];
  final List<String> aiRatings = const [
    'Yorgunluk',
    'Algılanan zorluk (RPE)',
    'Uyku süresi (saat)',
    'Uyku kalitesi',
    'Enerji',
    'Kas ağrısı',
  ];
  final List<String> aiFatigue = const [
    'Yetersiz veri',
    'Düşük',
    'Orta',
    'Yüksek',
  ];
  final List<String> aiLevels = const [
    'Yetersiz',
    'Sınırlı',
    'Yeterli',
  ];
  final List<String> aiLimits = const [
    'Antrenman sayısı yetersiz',
    'Ölçüm günleri seyrek',
    'Geçmiş süresi kısa',
    'Son kayıt güncel değil',
    'Desteklenmeyen süre',
    'Geçersiz ölçüm',
    'Program uyumu bilinmiyor',
    'Antrenman yükü değişti',
    'Duraklama nedeniyle yatay tahmin',
    'Aralık doğrulanmış bir güven aralığı değildir',
    'Geçmiş eğilim geleceğe taşındı',
  ];
  final List<String> aiGoalStates = const [
    'Geçersiz hedef',
    'Hedefe ulaşıldı',
    'Bu sürede tarih tahmini desteklenmiyor',
    'Tahmini tarih hesaplandı',
  ];
  String aiDays(int count) => '$count $aiDay';
  String aiDuration(Duration? value) {
    if (value == null) return aiNone;
    if (value.inDays > 0) return '${aiDays(value.inDays)} ${value.inHours % 24} $aiHour';
    return '${value.inHours} $aiHour ${value.inMinutes % 60} $aiMinute';
  }

  // Application and sign-in
  final String brandName = 'GymTact';
  final String brandAccent = 'X';
  String get appName => '$brandName$brandAccent';

  final String filterAll = 'Tümü';
  final String slogan = 'Gücünü keşfet.';
  final String username = 'Kullanıcı adı';
  final String password = 'Şifre';
  final String login = 'Giriş Yap';
  final String register = 'Üye Ol';

  final String usernameRequired = 'Kullanıcı adınızı giriniz.';
  final String invalidLoginCredentials = 'Kullanıcı adı veya şifre hatalı.';
  final String passwordRequired = 'Şifrenizi giriniz.';
  final String forgotPassword = 'Şifremi Unuttum?';

  // Registration
  final String registerTitle = 'Hesabını oluştur';
  final String personalInformation = 'Kişisel Bilgiler';
  final String gymInformation = 'Salon Bilgileri';
  final String optional = 'İsteğe bağlı';

  final String firstName = 'İsim';
  final String lastName = 'Soyisim';
  final String city = 'İl';
  final String district = 'İlçe';
  final String gym = 'Spor salonu';
  final String gymCode = 'Salon üyelik kodu';

  final String save = 'Kaydet';

  final String firstNameRequired = 'İsminizi giriniz.';
  final String lastNameRequired = 'Soyisminizi giriniz.';
  final String formValidated = 'Bilgiler doğrulandı.';
  final String email = 'E-posta';
  final String emailRequired = 'E-posta adresinizi giriniz.';
  final String invalidEmail = 'Geçerli bir e-posta adresi giriniz.';

  // Password reset
  final String resetPasswordTitle = 'Şifre Yenileme';
  final String resetEmailTitle = 'Şifreni mi unuttun?';
  final String resetEmailDescription = 'Hesabına kayıtlı e-posta adresini gir.';
  final String sendCode = 'Kod Gönder';

  final String verificationTitle = 'Kodunu doğrula';
  final String verificationDescription =
      'E-posta adresine gönderilen 6 haneli kodu gir.';
  final String verifyCode = 'Kodu Doğrula';
  final String resendCode = 'Tekrar Kod Gönder';
  final String resendCodeCountdown = 'Tekrar kod iste:';
  final String changeEmail = 'E-posta adresini değiştir';
  final String invalidVerificationCode = '6 haneli doğrulama kodunu giriniz.';
  final String incorrectVerificationCode = 'Doğrulama kodu hatalı.';

  final String newPasswordTitle = 'Yeni şifreni oluştur';
  final String newPasswordDescription = 'Hesabın için yeni bir şifre belirle.';
  final String newPassword = 'Yeni şifre';
  final String confirmPassword = 'Yeni şifre tekrar';
  final String resetPassword = 'Şifremi Yenile';
  final String passwordsDoNotMatch = 'Şifreler birbiriyle eşleşmiyor.';
  final String backToLogin = 'Giriş ekranına dön';

  String demoCodeMessage(String code) => 'Test doğrulama kodu: $code';
  final String demoResetSuccess =
      'Test başarılı. Henüz gerçek şifre değişikliği yapılmadı.';

  String resendCountdownLabel(String time) => '$resendCodeCountdown $time';

  // Measurements
  final String progressTitle = 'Değişimim';
  final String height = 'Boy';
  final String weight = 'Kilo';
  final String waist = 'Bel';
  final String chest = 'Göğüs';
  final String shoulder = 'Omuz';
  final String arm = 'Kol';
  final String leg = 'Bacak';
  final String hip = 'Kalça';

  final String kilogram = 'kg';
  final String centimeter = 'cm';

  final String addMeasurement = 'Yeni Ölçüm Ekle';
  final String newMeasurement = 'Yeni Ölçüm';
  final String measurementType = 'Ölçüm türü';
  final String measurementValue = 'Ölçüm değeri';
  final String measurementDate = 'Ölçüm tarihi';

  final String measurementRequired = 'Ölçüm değerinizi giriniz.';
  final String authRequestFailed = 'İşlem tamamlanamadı. Tekrar deneyin.';
  final String passwordResetSuccess = 'Şifreniz güncellendi.';
  final String saveFailed = 'Kaydedilemedi. Tekrar deneyin.';
  final String invalidMeasurement = 'Geçerli bir ölçüm değeri giriniz.';

  final String currentMeasurement = 'Güncel ölçüm';
  final String totalChange = 'Toplam değişim';
  final String firstMeasurement = 'İlk ölçüm';
  final String lastMeasurement = 'Son ölçüm';
  final String monthlyChange = 'Aylık değişim';
  final String measurementHistory = 'Ölçüm geçmişi';
  final String progressChart = 'Gelişim grafiği';

  final String noMeasurement = 'Henüz ölçüm bulunmuyor.';
  final String noMeasurementDescription =
      'İlk ölçümünü ekleyerek gelişimini takip etmeye başla.';

  final String threeMonths = '3 Ay';
  final String sixMonths = '6 Ay';
  final String allMeasurements = 'Tümü';

  final String insufficientMeasurements =
      'Grafiğin oluşması için en az iki ölçüm ekleyiniz.';

  // Gym and membership

  final String myGym = 'Salonum';
  final String address = 'Adres';
  final String contact = 'İletişim';
  final String instagram = 'Instagram';
  final String workingHours = 'Çalışma Saatleri';

  final String weekdays = 'Hafta içi';
  final String saturday = 'Cumartesi';
  final String sunday = 'Pazar';

  final String myMembership = 'Üyeliğim';
  final String activeMembership = 'Aktif';
  final String expiredMembership = 'Süresi doldu';
  final String remainingDays = 'GÜN KALDI';
  final String startDate = 'Başlangıç tarihi';
  final String endDate = 'Bitiş tarihi';

  final String gymStatistics = 'Salon İstatistikleri';
  final String totalMembers = 'Toplam üye';
  final String trainers = 'Antrenör';

  final String membershipPackages = 'Üyelik Paketleri';
  final String currentPackage = 'Mevcut üyelik paketin';
  final String monthly = 'Aylık';
  final String dailyMembership = 'günlük üyelik';
  final String currencySymbol = '₺';

  String membershipMonthsLabel(int count) => '$count $monthly $myMembership';
  String formatPrice(int price) =>
      '${formatNumber(price, groupThousands: true)} $currencySymbol';

  // Training program
  final String myProgram = 'Programım';
  final String activeProgram = 'Aktif programım';
  final String trainer = 'Antrenör';
  final String programDuration = 'Program süresi';
  final String week = 'Hafta';

  final String strength = 'Kuvvet';
  final String cardio = 'Kardiyo';
  final String core = 'Core';
  final String explosivePower = 'Patlayıcı Güç';
  final String mobility = 'Mobilite';

  final String back = 'Sırt';
  final String biceps = 'Biceps';
  final String triceps = 'Triceps';
  final String forearm = 'Ön Kol';

  final String exercise = 'hareket';
  final String exercises = 'Hareketleri';
  final String minute = 'dk';
  final String second = 'sn';
  final String noProgram = 'Henüz programın bulunmuyor.';
  final String noExercises = 'Bu kategoride hareket bulunmuyor.';
  final String exerciseVideo = 'Hareket videosu';
  final String videoPlaceholder = 'Video alanı';

  // Calendar
  final String myCalendar = 'Takvimim';
  final String today = 'Bugün';

  final String completedWorkout = 'Tamamlandı';
  final String plannedWorkout = 'Planlandı';
  final String missedWorkout = 'Yapılmadı';

  final String restDay = 'Dinlenme Günü';
  final String restDayDescription =
      'Bugün için planlanmış antrenman bulunmuyor.';

  final String estimatedDuration = 'Tahmini süre';
  final String totalSets = 'Toplam set';
  final String dailyProgram = 'Günün Programı';

  // Achievements

  final String myAchievements = 'Başarılarım';
  final String achievementProgress = 'BAŞARI İLERLEMEN';
  final String badgesEarned = 'Rozet kazanıldı';
  final String earned = 'Kazanılan';
  final String locked = 'Kilitli';
  final String bestStreak = 'En iyi seri';
  final String latestAchievement = 'Son Kazanılan Rozet';
  final String badgeCollection = 'Rozet Koleksiyonum';
  final String achievementMotivation = 'Her antrenman seni ileri taşır.';

  final String allAchievements = 'Tümü';
  final String achievementDetail = 'Rozet Detayı';
  final String achievementEarned = 'Bu rozeti kazandın!';
  final String achievementLocked = 'Henüz kazanılmadı';
  final String achievementProgressLabel = 'İlerleme';
  final String earnedDate = 'Kazanılma tarihi';
  final String noAchievements = 'Henüz rozet kazanılmadı.';
  final String noMatchingAchievements = 'Bu kategoride rozet bulunmuyor.';

  String earnedDateLabel(DateTime date) => '$earnedDate: ${longDate(date)}';

  // Rozet isimleri

  final String firstStep = 'İlk Adım';
  final String consistent = 'İstikrarlı';
  final String discipline = 'Disiplin';
  final String bronzeAthlete = 'Bronz Sporcu';
  final String silverAthlete = 'Gümüş Sporcu';
  final String goldAthlete = 'Altın Sporcu';
  final String newRecord = 'Yeni Rekor';
  final String breakLimits = 'Sınırları Aş';
  final String marathoner = 'Maratoncu';
  final String transformationStarted = 'Değişim Başladı';
  final String goalHunter = 'Hedef Avcısı';
  final String legend = 'Efsane';

  // Rozet kazanma şartları

  final String firstStepDescription = 'İlk antrenmanını tamamla.';
  final String consistentDescription = '7 planlı antrenmanı art arda tamamla.';
  final String disciplineDescription = '30 planlı antrenmanı art arda tamamla.';
  final String bronzeAthleteDescription = '25 antrenman tamamla.';
  final String silverAthleteDescription = '50 antrenman tamamla.';
  final String goldAthleteDescription = '100 antrenman tamamla.';
  final String newRecordDescription = 'İlk kişisel rekorunu kır.';
  final String breakLimitsDescription = '10 kişisel rekor kır.';
  final String marathonerDescription = 'Toplam 50 saat antrenman yap.';
  final String transformationStartedDescription = 'İlk vücut ölçümünü kaydet.';
  final String goalHunterDescription = 'İlk kişisel hedefini tamamla.';
  final String legendDescription = '365 antrenman tamamla.';

  // Profile

  final String myProfile = 'Profilim';
  final String editProfile = 'Profili Düzenle';
  final String settings = 'Ayarlar';
  final String athletePanel = 'Sporcu Panelim';
  final String earnedBadges = 'Kazanılan rozet';
  final String totalPoints = 'Toplam puan';
  final String noGymMembership = 'Bir salona kayıtlı değil';

  // Profile navigation cards

  final String programCardDescription = 'Aktif antrenman planın';

  final String progressCardDescription = 'Fiziksel gelişimin';

  final String calendarCardDescription = 'Antrenman günlerin';

  final String achievementsCardDescription = 'Rozet koleksiyonun';

  final String nutritionCardDescription = 'Beslenme ve kalori takibin';

  final String gymCardDescription = 'Salon bilgilerin ve üyeliğin';

  final String viewProgram = 'Programı incele';
  final String viewGym = 'Salonumu incele';

  // Nutrition

  final String myNutrition = 'Beslenmem';

  // Settings - Categories

  final String myAccount = 'Hesabım';
  final String appPreferences = 'Uygulama Tercihleri';
  final String supportAndInformation = 'Destek ve Bilgi';

  // Settings - Account

  final String personalDetails = 'Kişisel Bilgiler';
  final String personalDetailsDescription = 'Profil bilgilerini düzenle';

  final String changePassword = 'Şifre Değiştir';
  final String changePasswordDescription = 'Hesabının güvenliğini sağla';

  final String privacyAndSecurity = 'Gizlilik ve Güvenlik';
  final String privacyAndSecurityDescription = 'Verilerini ve izinlerini yönet';

  // Settings - Preferences

  final String notifications = 'Bildirimler';
  final String notificationDescription = 'Bildirim tercihlerini yönet';

  final String appLanguage = 'Uygulama Dili';
  final String measurementUnits = 'Ölçü Birimleri';
  final String appearance = 'Görünüm';

  final String turkish = 'Türkçe';
  final String english = 'English';
  final String metricUnits = 'kg / cm';
  final String imperialUnits = 'lb / in';

  String activeThemeLabel(String name) => '$activeTheme: $name';
  String versionLabel(String value) => '$version $value';

  // Settings - Appearance

  final String neonLime = 'Neon Lime';
  final String electricBlue = 'Electric Blue';
  final String crimsonRed = 'Crimson Red';
  final String cyberPurple = 'Cyber Purple';
  final String fireOrange = 'Fire Orange';
  final String arcticWhite = 'Arctic White';

  // Settings - Support

  final String helpCenter = 'Yardım Merkezi';
  final String sendFeedback = 'Geri Bildirim Gönder';
  final String privacyPolicy = 'Gizlilik Politikası';
  final String termsOfUse = 'Kullanım Koşulları';
  final String aboutApp = 'Uygulama Hakkında';

  // Settings - Account actions

  final String logout = 'Çıkış Yap';
  final String deleteAccount = 'Hesabımı Sil';
  final String cancel = 'Vazgeç';
  final String confirm = 'Onayla';

  final String logoutConfirmation =
      'Hesabından çıkış yapmak istediğine emin misin?';

  final String deleteAccountConfirmation =
      'Hesabını silmek kalıcı bir işlemdir.';

  final String version = 'Sürüm';

  // Workout

  final String workout = 'Antrenman';
  final String todayWorkout = 'BUGÜNÜN ANTRENMANI';
  final String trainerPlanned = 'Antrenörün tarafından planlandı';
  final String startWorkout = 'Antrenmana Başla';
  final String resumeWorkout = 'Antrenmana Devam Et';
  final String tomorrow = 'Yarın';

  String exerciseCount(int count) => '$count $exercise';
  String selectedExerciseTotal(int count) => '$count $selectedExerciseCount';
  String selectedExercisesTitle(int count) => '$selectedExercises ($count)';
  String exerciseProgress(int current, int total) =>
      '$movementCount $current / $total';
  String completedSetTotal(int count) => '$completedSets: $count';
  String remainingSetTotal(int count) => '$remainingSets: $count';
  String setCountLabel(int count) => '$setCount: $count';
  String repetitionRange(int min, int max) => '$repetition ($min-$max)';
  String setNumber(int number) => '$set $number';
  String setProgress(int completed, int total) => '$completed/$total $set';
  String completedSetProgress(int completed, int total) =>
      '$completed/$total $completedSets';
  String workoutSubtitle(String label, int minutes) =>
      '$label · ${minutesLabel(minutes)}';
  String workoutProgressLabel(num percent) =>
      '$workoutProgress · ${formatPercentage(percent)}';
  String restDuration(int seconds) => '$restTime: ${secondsLabel(seconds)}';
  final String workoutContent = 'Antrenman İçeriği';
  final String lastWorkout = 'Son Antrenmanın';
  final String workoutHistory = 'Antrenman Geçmişi';
  final String workoutActive = 'Antrenman aktif';
  final String workoutPaused = 'Duraklatıldı';
  final String workoutProgress = 'Antrenman ilerlemesi';
  final String workoutDuration = 'Antrenman süresi';
  final String workoutVolume = 'Hacim';
  final String totalVolume = 'Toplam hacim';
  final String movementCount = 'Hareket';
  final String set = 'Set';
  final String repetition = 'Tekrar';
  final String duration = 'Süre';

  // Workout - Active

  final String trainerRecommendation = 'ANTRENÖRÜNÜN ÖNERİSİ';
  final String workoutLog = 'Antrenman Kaydın';
  final String setCount = 'Set sayısı';
  final String previous = 'Önceki';
  final String done = 'Bitti';
  final String finishWorkout = 'Bitir';
  final String exerciseList = 'Hareket Listesi';
  final String restTimer = 'Dinlenme Süresi';
  final String skip = 'Atla';
  final String workoutNote = 'Antrenman Notu';
  final String restSettings = 'Dinlenme Ayarı';

  String setsLabel(int count) => '$count $set';
  String setsByMinutes(int sets, int minutes) =>
      '$sets × ${minutesLabel(minutes)}';
  String setsBySeconds(int sets, int seconds) =>
      '$sets × ${secondsLabel(seconds)}';
  String setsByDistance(int sets, num distance) =>
      '$sets × ${measurementLabel(distance, kilometer)}';
  String distanceAndDuration(num distance, int seconds) =>
      '${measurementLabel(distance, kilometer)} · ${secondsLabel(seconds)}';
  String weightAndDuration(num weight, int seconds) =>
      '${formatWeight(weight)} · ${secondsLabel(seconds)}';
  String weightAndRepetitions(num weight, int repetitions) =>
      '${formatWeight(weight)} × $repetitions';

  // Workout - States

  final String ongoingWorkout = 'Antrenmanın Devam Ediyor';
  final String freeWorkout = 'Serbest Antrenman';
  final String createFreeWorkout = 'Serbest Antrenman Oluştur';
  final String noWorkoutProgram = 'Henüz Programın Yok';
  final String noWorkoutProgramDescription =
      'Antrenörün tarafından henüz bir antrenman programı oluşturulmadı.';
  final String nextWorkout = 'Sıradaki Antrenmanın';
  final String restDayMotivation = 'Dinlenmek de gelişimin bir parçası.';

  // Workout - Summary

  final String workoutSummary = 'Antrenman Özeti';
  final String workoutFinished = 'Antrenman Bitti!';
  final String completedSets = 'Tamamlanan set';
  final String performedExercises = 'Çalışılan hareket';
  final String workoutDetails = 'Antrenman Detayları';
  final String saveWorkout = 'Antrenmanı Kaydet';

  final String todayRecommendations = 'Bugün İçin Öneriler';
  final String lightWalking = 'Hafif yürüyüş';
  final String stretching = 'Esneme ve mobilite';
  final String waterConsumption = 'Yeterli su tüketimi';
  final String qualitySleep = 'Kaliteli uyku';

  final String freeWorkoutDescription =
      'Programın hazır olana kadar serbest antrenman yapabilirsin.';
  final String editSetCount = 'Set Sayısını Düzenle';
  final String plannedSets = 'Planlı set';
  final String completedSetWarning = 'Tamamlanmış setler kaldırılamaz.';
  final String invalidSetValues = 'Geçerli antrenman değerleri giriniz.';
  final String decreaseSetCount = 'Set sayısını azalt';
  final String increaseSetCount = 'Set sayısını artır';
  final String completeSet = 'Seti tamamla';
  final String undoSet = 'Seti geri al';
  final String noPreviousRecord = '—';
  final String kilometer = 'km';
  final String apply = 'Uygula';
  final String restTimeCompleted = 'Dinlenme tamamlandı';
  final String reduceRestTime = '-15 sn';
  final String increaseRestTime = '+15 sn';
  final String restTimeDescription =
      'Setler arasındaki dinlenme süreni belirle.';
  final String workoutNoteHint = 'Antrenman hakkında notlarını yaz...';
  final String restTimeDisabled = 'Kapalı';
  final String completedExercises = 'Tamamlanan hareket';
  // Workout - Finish and Summary

  final String finishWorkoutConfirmation =
      'Antrenmanı bitirmek istediğine emin misin?';

  final String remainingSets = 'Tamamlanmayan set';

  final String minimumCompletedSet =
      'Antrenmanı bitirmek için en az bir set tamamlamalısın.';

  final String noCompletedSets = 'Tamamlanan set bulunmuyor.';

  final String workoutSaved = 'Antrenmanın kaydedildi.';

  final String workoutCompletedMessage =
      'Bugün de hedeflerine bir adım daha yaklaştın!';
  // Workout - History

  final String workoutHistoryTitle = 'ANTRENMAN GEÇMİŞİN';
  final String totalWorkouts = 'Antrenman';
  final String totalWorkoutDuration = 'Toplam süre';
  final String plannedWorkoutType = 'Planlı';
  final String freeWorkoutType = 'Serbest';

  final String noWorkoutHistory = 'Henüz antrenman kaydın bulunmuyor.';

  final String noWorkoutHistoryDescription =
      'Tamamladığın antrenmanlar burada görüntülenecek.';

  final String noFilteredWorkouts = 'Bu kategoride antrenman bulunmuyor.';

  final String hour = 'sa';
  // Workout - Free workout

  final String workoutName = 'Antrenman Adı';
  final String exerciseLibrary = 'Hareket Kütüphanesi';
  final String searchExercise = 'Hareket ara...';
  final String selectedExercises = 'Seçtiğin Hareketler';
  final String selectedExerciseCount = 'hareket seçildi';
  final String selectAtLeastOneExercise = 'En az bir hareket seçmelisin.';
  final String workoutNameRequired = 'Antrenman adını giriniz.';
  final String noMatchingExercises = 'Aramana uygun hareket bulunamadı.';
  final String removeExercise = 'Hareketi kaldır';
  // Theme selection
  final String carbonWhite = 'Carbon White';
  final String selectTheme = 'Uygulama temasını seç';
  final String darkTheme = 'Koyu tema';
  final String lightTheme = 'Açık tema';
  final String activeTheme = 'Aktif tema';
  final String themePreview = 'Tema ön izlemesi';

  // Statistics - General

  final String statistics = 'İstatistikler';
  final String overview = 'Genel Bakış';
  final String performance = 'Performans';
  final String records = 'Rekorlar';

  final String weekly = 'Haftalık';
  final String yearly = 'Yıllık';
  final String allTime = 'Tümü';

  final String yourPerformance = 'Performansın';
  final String statisticsDescription = 'Antrenman verilerini keşfet.';

  final String totalRepetitions = 'Toplam tekrar';
  final String averageWorkoutDuration = 'Ort. antrenman';

  // Statistics - Analysis

  final String workoutAnalysis = 'Antrenman Analizi';
  final String muscleDistribution = 'Kas Grubu Dağılımı';
  final String showAllMuscleGroups = 'Tüm kas gruplarını göster';

  final String showLess = 'Daha az göster';
  final String frequentExercises = 'En Çok Yaptığın Hareketler';

  final String times = 'kez';
  final String previousPeriod = 'Önceki dönem';

  String previousPeriodChange(num percent) {
    final percentage = formatPercentage(
      percent,
      decimalPlaces: 1,
      showPositiveSign: true,
    );
    return '$previousPeriod: ${percent == 0 ? '+' : ''}$percentage';
  }

  // Statistics - Performance

  final String exerciseAnalysis = 'Hareket Analizi';
  final String exerciseAnalysisDescription =
      'Kuvvet gelişimini hareket bazında incele.';

  final String firstWeight = 'İlk ağırlık';
  final String maximumWeight = 'Maks. ağırlık';
  final String strengthChange = 'Kuvvet değişimi';
  final String estimatedOneRepMax = 'Tahmini 1RM';
  final String oneRepMax = '1RM';

  final String performanceChart = 'Performans Grafiği';
  final String performanceSummary = 'Performans Özeti';

  final String bestSet = 'En iyi set';
  final String highestSetVolume = 'En yüksek set hacmi';
  final String highestWorkoutVolume = 'En yüksek antrenman hacmi';

  final String firstRecord = 'İlk kayıt';
  final String lastRecord = 'Son kayıt';

  // Statistics - Personal records

  final String personalRecords = 'Kişisel Rekorların';
  final String personalRecordsDescription = 'Kendi sınırlarını ne kadar aştın?';

  final String exercisesWithRecords = 'Rekor bulunan hareket';

  final String newRecordsThisMonth = 'Bu ay yeni rekor';

  final String allTimeBest = 'Tüm Zamanların En İyileri';

  final String previousRecord = 'Önceki rekor';
  final String recordCelebrationTitle = 'YENİ REKOR!';
  final String recordCelebrationDescription = 'Bir kez daha sınırlarını aştın.';
  final String recordCelebrationNewWeight = 'Yeni rekor';

  String recordImprovement(num weight, num percent) =>
      '+${formatWeight(weight)} · ${formatPercentage(percent)} gelişim';
  final String currentRecord = 'Güncel rekor';

  final String noStatistics = 'Henüz yeterli antrenman verisi bulunmuyor.';

  final String noPersonalRecords = 'Henüz kişisel rekorun bulunmuyor.';
  final String muscleGroup = 'Kas grubu';
  final String muscleGroupDetails = 'Kas Grubu Detayları';
  final String noMuscleStatistics = 'Henüz kas grubu verisi bulunmuyor.';

  // Explore - General

  final String explore = 'Keşfet';
  final String exploreTitle = 'Sınırlarını keşfet.';
  final String exploreDescription = 'Öğren, geliş ve daha güçlü ol.';

  final String exploreSearchHint = 'Hareket, program veya bilgi ara...';

  final String categories = 'Kategoriler';
  final String seeAll = 'Tümünü gör';
  final String favorites = 'Favoriler';
  final String addToFavorites = 'Favorilere ekle';
  final String removeFromFavorites = 'Favorilerden çıkar';

  String matchingExercises(int count) => '$count $exercisesFound';
  String matchingPrograms(int count) => '$count $programsFound';
  String matchingArticles(int count) => '$count $articlesFound';
  String matchingResults(int count) => '$count $resultsFound';
  String readingDuration(int minutes) => '$minutes $minuteRead';
  String programExerciseCount(int count) => '$count $exercises';
  String programSchedule(int days, int weeks) =>
      '$days $daysPerWeek · $weeks $week';
  String articleMetadata(String category, int minutes) =>
      '$category · ${readingDuration(minutes)}';

  // Explore - Gym announcements

  final String gymNews = 'Salonumdan Haberler';
  final String gymAnnouncements = 'Salon Haberleri';
  final String readNews = 'Haberi oku';

  final String announcement = 'Duyuru';
  final String equipment = 'Ekipman';
  final String event = 'Etkinlik';
  final String maintenance = 'Bakım';
  final String campaign = 'Kampanya';
  final String importantAnnouncement = 'Önemli duyuru';

  final String noGymMembershipDescription =
      'Salon üyeliğini bağladığında güncel haberleri '
      'burada görebilirsin.';

  final String noGymAnnouncements = 'Henüz yayımlanmış bir duyuru bulunmuyor.';

  // Explore - Exercise library

  final String muscleGroups = 'Kas Grupları';
  final String primaryMuscles = 'Birincil kaslar';
  final String secondaryMuscles = 'İkincil kaslar';

  final String exerciseInstructions = 'Uygulama tekniği';
  final String commonMistakes = 'Sık yapılan hatalar';
  final String alternativeExercises = 'Alternatif hareketler';

  final String beginner = 'Başlangıç';
  final String intermediate = 'Orta seviye';
  final String advanced = 'İleri seviye';

  final String barbell = 'Barbell';
  final String dumbbell = 'Dumbbell';
  final String machine = 'Makine';
  final String cable = 'Kablo';
  final String bodyWeight = 'Vücut ağırlığı';
  final String resistanceBand = 'Direnç bandı';

  // Explore - Workout templates

  final String readyPrograms = 'Hazır Antrenman Programları';
  final String popularPrograms = 'Popüler Programlar';
  final String programDescription = 'Program açıklaması';
  final String programContent = 'Program içeriği';
  final String daysPerWeek = 'gün / hafta';

  final String muscleGain = 'Kas geliştirme';
  final String fatLoss = 'Yağ yakımı';
  final String strengthGain = 'Kuvvet geliştirme';
  final String generalFitness = 'Genel fitness';

  // Explore - Fitness guide

  final String fitnessGuide = 'Fitness Rehberi';
  final String fitnessGuideDescription = 'Öğren ve geliş';

  final String nutrition = 'Beslenme';
  final String recovery = 'Toparlanma';
  final String trainingTechniques = 'Antrenman teknikleri';
  final String readingTime = 'Okuma süresi';

  // Explore - Calculators

  final String calculators = 'Hesaplayıcılar';
  final String fitnessTools = 'Fitness araçları';
  final String calorieCalculator = 'Günlük kalori';
  final String bmiCalculator = 'Vücut kitle indeksi';
  final String macroCalculator = 'Makro besin';
  final String oneRepMaxCalculator = 'Tahmini 1RM';

  // Explore - Empty states and exercise browsing

  final String noFavorites = 'Henüz kaydedilen içerik bulunmuyor.';

  final String noSearchResults = 'Aramana uygun içerik bulunamadı.';
  // Explore - Exercise filters and details

  final String exerciseLibraryTitle = 'Yeni hareketler keşfet.';

  final String exerciseLibraryDescription =
      'Hedeflerine uygun egzersizleri bul.';

  final String filters = 'Filtreler';
  final String clearFilters = 'Temizle';
  final String difficultyLevel = 'Zorluk seviyesi';
  final String exercisesFound = 'hareket bulundu';

  final String exerciseDetail = 'Hareket Detayı';
  final String workingMuscles = 'Çalışan Kaslar';
  final String exerciseDescription = 'Hareket açıklaması';
  final String exerciseMediaUnavailable = 'Hareket görseli henüz eklenmedi.';
  // Explore - Template filters and details

  final String workoutTemplatesTitle = 'Hedefine uygun programı bul.';

  final String workoutTemplatesDescription =
      'Seviyene uygun antrenman programlarını keşfet.';

  final String programSearchHint = 'Program ara...';
  final String programDetail = 'Program Detayı';
  final String programsFound = 'program bulundu';
  final String workoutDays = 'Antrenman Günleri';
  final String programGoal = 'Program hedefi';
  final String workoutDay = 'Gün';
  final String restTime = 'Dinlenme';

  final String noProgramsFound = 'Aramana uygun program bulunamadı.';
  // Explore - Article filters and details

  final String fitnessGuideTitle = 'Bilgiyle güçlen.';
  final String fitnessGuideSubtitle = 'Öğren, uygula ve geliş.';

  final String articleSearchHint = 'Makale ara...';
  final String articleDetail = 'Makale Detayı';
  final String articles = 'Makaleler';
  final String articlesFound = 'makale bulundu';
  final String readArticle = 'Makaleyi oku';
  final String minuteRead = 'dk okuma';
  final String sources = 'Kaynaklar';

  final String noArticlesFound = 'Aramana uygun makale bulunamadı.';
  // Explore - Calculator inputs and results

  final String calculatorsTitle = 'Hedeflerini hesapla.';
  final String calculatorsDescription =
      'Fitness yolculuğunu verilerle destekle.';

  final String calorieCalculatorDescription =
      'Günlük enerji ihtiyacını hesapla.';

  final String bmiCalculatorDescription = 'Vücut kitle indeksini hesapla.';

  final String macroCalculatorDescription = 'Besin dağılımını hesapla.';

  final String oneRepMaxCalculatorDescription = 'Maksimum kuvvetini tahmin et.';

  final String calculate = 'Hesapla';
  final String calculationResult = 'Hesaplama Sonucu';

  final String invalidCalculatorInput = 'Lütfen geçerli bir değer gir.';

  final String activityLevel = 'Aktivite seviyesi';
  final String sedentary = 'Hareketsiz';
  final String lightlyActive = 'Az aktif';
  final String moderatelyActive = 'Orta aktif';
  final String veryActive = 'Çok aktif';
  final String extraActive = 'Çok yoğun aktif';

  final String restingEnergy = 'Dinlenme enerji ihtiyacı';
  final String dailyEnergy = 'Günlük enerji ihtiyacı';
  final String dailyCalories = 'Günlük kalori';

  final String protein = 'Protein';
  final String carbohydrate = 'Karbonhidrat';
  final String fat = 'Yağ';

  final String gram = 'g';
  final String kcal = 'kcal';
  final String bmiUnit = 'kg/m²';
  final String male = 'Erkek';
  final String female = 'Kadın';
  final String age = 'Yaş';

  final String liftedWeight = 'Kaldırılan ağırlık';

  final String calculatorDisclaimer =
      'Bu değerler tahminidir ve kişisel sağlık '
      'veya beslenme önerisi değildir.';

  final String adultCalculatorNotice =
      'Kalori ve BMI hesaplayıcıları yetişkinlere yöneliktir.';

  final String bmiNotice = 'BMI, kas ve yağ kütlesini birbirinden ayıramaz.';

  final String oneRepMaxNotice =
      'Bu hesaplama 1-10 tekrar aralığı için tahmin '
      'üretir. Maksimum ağırlık denemesi önerisi değildir.';

  final String formulaSex = 'Cinsiyet (formül seçimi)';
  // Explore favorites

  final String favoritesTitle = 'Kaydedilen içerikler';

  final String favoritesDescription =
      'Favori içeriklerine tek bir yerden ulaş.';

  final String savedExercises = 'Hareketler';
  final String savedPrograms = 'Programlar';
  final String savedArticles = 'Makaleler';

  final String noFavoriteExercises =
      'Henüz favorilere eklenen hareket bulunmuyor.';

  final String noFavoritePrograms =
      'Henüz favorilere eklenen program bulunmuyor.';

  final String noFavoriteArticles =
      'Henüz favorilere eklenen makale bulunmuyor.';
  // Explore search

  final String searchResults = 'Arama Sonuçları';
  final String resultsFound = 'sonuç bulundu';
  final String searchAgain = 'Farklı bir kelimeyle tekrar ara.';
  final String noResultsFound = 'Sonuç bulunamadı.';

  // Home

  final String home = 'Ana Sayfa';
  final String greeting = 'Merhaba';
  String greetingFor(String name) => '$greeting, $name! 👋';
  String homeDate(DateTime date) =>
      '${dayNames[date.weekday - 1]}, ${date.day} ${monthNames[date.month - 1]}';
  final String athlete = 'Sporcu';

  final String homeMotivation = 'Bugün daha güçlü olmak için yeni bir fırsat.';

  final String demoData = 'Demo veri';

  // Gym occupancy

  final String liveGymOccupancy = 'Anlık salon yoğunluğu';
  final String occupancy = 'Doluluk';
  final String capacity = 'Kapasite';
  final String person = 'kişi';

  final String gymOpen = 'Açık';
  final String gymClosed = 'Kapalı';

  final String lowOccupancy = 'Düşük yoğunluk';
  final String mediumOccupancy = 'Orta yoğunluk';
  final String highOccupancy = 'Yüksek yoğunluk';

  final String quiet = 'Sakin';
  final String moderate = 'Orta';
  final String busy = 'Yoğun';

  String lastUpdatedLabel(String time) => '$lastUpdated: $time';
  String occupancyUpdate(String time, {required bool isEstimated}) =>
      isEstimated
      ? '$estimatedData · ${lastUpdatedLabel(time)}'
      : lastUpdatedLabel(time);
  String forecastTooltip(String time, num percent, int? people) =>
      '$time\n${formatPercentage(percent)}'
      '${people == null ? '' : '\n${peopleLabel(people)}'}';
  String peopleLabel(int count) => '$count $person';
  String availableEquipmentLabel(int count) => '$count $availableEquipment';

  // Occupancy forecast

  final String occupancyForecast = 'Yoğunluk Tahmini';
  final String occupancyForecastDescription = 'Günlere ve saatlere göre';

  final String smartSuggestion = 'Akıllı öneri';
  final String gymtactAi = 'GymTactX AI';

  // Live usage

  final String liveUsage = 'Anlık Kullanım';

  final String liveUsageDescription = 'Salondaki mevcut antrenmanlar';

  final String liveExercisesDescription = 'Şu anda en çok yapılan hareketler';

  final String liveEquipmentDescription =
      'Şu anda en yoğun kullanılan ekipmanlar';

  final String activeExercise = 'Aktif hareket';
  final String fullyOccupied = 'Tamamen dolu';
  final String availableEquipment = 'ekipman müsait';

  final String noLiveUsage = 'Şu anda kullanım verisi bulunmuyor.';

  // Smart progress

  final String smartProgressAnalysis = 'Akıllı Gelişim Analizi';

  final String lastFourWeeks = 'Son 4 hafta';
  String analysisPeriodLabel() => '$gymtactAi · $lastFourWeeks';
  final String positiveProgress = 'Olumlu gelişim';

  final String progressWarning = 'Dikkat edilmesi gerekenler';

  final String insufficientAnalysisData =
      'Analiz için henüz yeterli antrenman verisi yok.';

  // Gym conditions

  final String gymConditions = 'Salon Koşulları';
  final String temperature = 'Sıcaklık';
  final String humidity = 'Nem oranı';
  final String airQuality = 'Hava kalitesi';
  final String lastCleaning = 'Son temizlik';
  final String normal = 'Normal';
  final String good = 'İyi';

  final String ventilationActive = 'Havalandırma aktif';

  final String cleaningCompleted = 'Temizlik tamamlandı';

  // Gym feedback

  final String improveYourGym = 'Salonunu İyileştir';

  final String improveYourGymDescription =
      'Daha iyi bir salon deneyimi için görüşlerini paylaş.';

  final String brokenEquipment = 'Arızalı ekipman';
  final String cleaningIssue = 'Temizlik sorunu';
  final String ventilationIssue = 'Havalandırma';
  final String securityIssue = 'Güvenlik sorunu';
  final String equipmentRequest = 'Ekipman talebi';
  final String otherSuggestions = 'Diğer öneriler';

  final String reportIssue = 'Sorun bildir';

  final String feedbackDescriptionHint = 'Yaşadığın sorunu açıkla...';

  final String feedbackTitle = 'Bildirim başlığı';
  final String feedbackHistory = 'Bildirimlerim';
  final String lastFeedback = 'Son Bildirimim';

  final String feedbackPending = 'Beklemede';
  final String feedbackInReview = 'İnceleniyor';
  final String feedbackResolved = 'Çözüldü';
  final String feedbackRejected = 'Reddedildi';

  final String feedbackCreated = 'Bildirimin oluşturuldu.';

  final String noFeedback = 'Henüz bir sorun bildirimin bulunmuyor.';

  final String managementResponse = 'Salon yönetiminin yanıtı';

  final String noGymData = 'Salon bilgilerine şu anda ulaşılamıyor.';
  final String lastUpdated = 'Son güncelleme';
  final String estimatedData = 'Tahmini veri';
  final String noOccupancyForecast = 'Henüz yoğunluk tahmini bulunmuyor.';

  final String forecastDemoData = 'Demo tahmin verileri';
  final String expectedPeople = 'Tahmini kişi sayısı';
  final String quietestHour = 'Tahmini en sakin saat';
  String forecastSuggestion(String day, String time) =>
      '$day günü saat $time civarında salonun daha sakin olması bekleniyor.';
  final String liveUsageDemoData = 'Demo kullanım verileri';

  final String equipmentUnavailable = 'Kullanım dışı';

  final String noActiveExercises = 'Şu anda aktif hareket bulunmuyor.';

  final String noEquipmentUsage = 'Henüz ekipman kullanım verisi bulunmuyor.';
  // Smart progress analysis

  final String progressAnalysisDemoData = 'Demo analiz verileri';

  final String performanceChange = 'Performans değişimi';

  final String neutralProgress = 'Performans değerlendirmesi';

  final String analysisWeek = 'hafta';
  // Gym conditions

  final String gymConditionsDemoData = 'Demo salon koşulları verileri';

  final String noConditionData = 'Veri bulunmuyor';

  final String poorAirQuality = 'Düşük';
  final String moderateAirQuality = 'Orta';

  final String ventilationInactive = 'Havalandırma kapalı';

  final String minutesAgo = 'dk önce';
  final String hoursAgo = 'sa önce';
  final String daysAgo = 'gün önce';

  final String temperatureUnit = '°C';
  // Gym feedback pages

  final String feedbackTitleHint = 'Sorunu kısaca özetle';

  final String feedbackDescription = 'Açıklama';

  final String feedbackTitleRequired = 'Lütfen bir başlık girin.';

  final String feedbackDescriptionRequired = 'Lütfen bildiriminizi açıklayın.';

  final String feedbackDemoNotice =
      'Demo modunda oluşturulan bildirimler '
      'salon yönetimine gönderilmez.';

  final String feedbackSavedLocally = 'Bildirimin demo olarak kaydedildi.';

  final String totalFeedbacks = 'Toplam bildirim';
  final String openFeedbacks = 'Açık bildirim';

  final String noFilteredFeedbacks = 'Bu durumda bildirim bulunmuyor.';

  final String feedbackAccountRequired =
      'Bildirim oluşturmak için salon üyeliği '
      've kullanıcı hesabı gereklidir.';
  // Bottom navigation

  final String profile = 'Profilim';

  // Notifications

  final String notificationCenter = 'Bildirimlerin';
  final String unreadNotifications = 'Okunmamış bildirim';
  final String markAllAsRead = 'Tümünü okundu işaretle';

  final String unread = 'Okunmamış';
  final String gymNotifications = 'Salon';
  final String personalNotifications = 'Kişisel';

  final String notificationYesterday = 'Dün';
  final String olderNotifications = 'Daha Önce';

  final String noNotifications = 'Henüz bildirimin yok.';
  final String noUnreadNotifications = 'Okunmamış bildirimin yok.';
  final String noFilteredNotifications = 'Bu kategoride bildirim bulunmuyor.';

  final String notificationSettings = 'Bildirim Ayarları';
  final String notificationSettingsDescription =
      'Almak istediğin bildirimleri yönet.';

  final String gymAnnouncementNotifications = 'Salon duyuruları';
  final String workoutReminders = 'Antrenman hatırlatmaları';
  final String membershipReminders = 'Üyelik hatırlatmaları';
  final String personalRecordNotifications = 'Kişisel rekorlar';
  final String aiAnalysisNotifications = 'Yapay zekâ analizleri';
  final String gymFeedbackNotifications = 'Geri bildirim güncellemeleri';
  final String campaignNotifications = 'Kampanyalar';

  final String gymAnnouncementNotificationDescription =
      'Salonundaki yeniliklerden ve duyurulardan haberdar ol.';

  final String workoutNotificationDescription =
      'Antrenmanlarını ve program güncellemelerini takip et.';

  final String membershipNotificationDescription =
      'Üyelik sürenle ilgili hatırlatmalar al.';

  final String personalRecordNotificationDescription =
      'Yeni kişisel rekorlarından haberdar ol.';

  final String aiNotificationDescription =
      'Performans analizlerini ve haftalık raporlarını takip et.';

  final String feedbackNotificationDescription =
      'Salonuna ilettiğin geri bildirimlerin durumunu takip et.';

  final String campaignNotificationDescription =
      'Kampanyalardan ve özel fırsatlardan haberdar ol.';

  final String notificationJustNow = 'Şimdi';
  String unreadNotificationTotal(int count) => '$count $unreadNotifications';
  String minutesAgoLabel(int count) => '$count $minutesAgo';
  String hoursAgoLabel(int count) => '$count $hoursAgo';
  String daysAgoLabel(int count) => '$count $daysAgo';
  final String systemNotification = 'Sistem';
  // Splash Screen
  final String splashLoading = 'Hazırlanıyor...';

  // Shared calendar vocabulary

  final List<String> monthNames = const [
    'Ocak',
    'Şubat',
    'Mart',
    'Nisan',
    'Mayıs',
    'Haziran',
    'Temmuz',
    'Ağustos',
    'Eylül',
    'Ekim',
    'Kasım',
    'Aralık',
  ];

  final List<String> shortDayNames = const [
    'Pzt',
    'Sal',
    'Çar',
    'Per',
    'Cum',
    'Cmt',
    'Paz',
  ];

  final List<String> dayNames = const [
    'Pazartesi',
    'Salı',
    'Çarşamba',
    'Perşembe',
    'Cuma',
    'Cumartesi',
    'Pazar',
  ];

  // Shared display formatting
  String minutesLabel(num count) => '$count $minute';
  String hoursLabel(num count, {int? decimalPlaces}) =>
      '${formatNumber(count, decimalPlaces: decimalPlaces)} $hour';
  String secondsLabel(num count) => '$count $second';
  String measurementLabel(num value, String unit, {int? decimalPlaces}) =>
      '${formatNumber(value, decimalPlaces: decimalPlaces)} $unit';

  String monthAndYear(DateTime date) =>
      '${monthNames[date.month - 1]} ${date.year}';
  String dayAndMonth(int day, int month) => '$day ${monthNames[month - 1]}';
  String longDate(DateTime date) => '${date.day} ${monthAndYear(date)}';
  String numericDate(DateTime date) =>
      '${_twoDigits(date.day)}.${_twoDigits(date.month)}.${date.year}';
  String numericShortDate(DateTime date) =>
      '${_twoDigits(date.day)}.${_twoDigits(date.month)}';
  String clockTime(DateTime date) =>
      '${_twoDigits(date.hour)}:${_twoDigits(date.minute)}';

  String _twoDigits(int value) => value.toString().padLeft(2, '0');

  static final _thousandsPattern = RegExp(r'\B(?=(\d{3})+(?!\d))');

  String formatNumber(
    num value, {
    int? decimalPlaces,
    bool groupThousands = false,
  }) {
    final digits = decimalPlaces ?? (value == value.truncateToDouble() ? 0 : 1);
    final parts = value.toStringAsFixed(digits).split('.');
    final integer = groupThousands
        ? parts.first.replaceAll(_thousandsPattern, '.')
        : parts.first;
    return parts.length == 1 ? integer : '$integer,${parts.last}';
  }

  String formatWeight(
    num weight, {
    int? decimalPlaces,
    bool groupThousands = false,
  }) =>
      '${formatNumber(weight, decimalPlaces: decimalPlaces, groupThousands: groupThousands)} $kilogram';

  String formatPercentage(
    num percent, {
    int? decimalPlaces,
    bool showPositiveSign = false,
  }) {
    final sign = percent < 0
        ? '-'
        : (showPositiveSign && percent > 0 ? '+' : '');
    return '$sign%${formatNumber(percent.abs(), decimalPlaces: decimalPlaces)}';
  }

  //coach
  // Coach navigation

  final String coachNavGym = 'Salon';
  final String coachNavMembers = 'Üyeler';
  final String coachNavPrograms = 'Program';
  final String coachBrandLabel = 'COACH';

  final String coach = 'Koç';

  final String coachHomeMotivation = 'Salonunu yönet, sporcularına yön ver.';
  final String coachDashboardLoadError = 'Salon bilgileri yüklenemedi.';

  final String coachDashboardRetry = 'Tekrar Dene';
  // Coach priority actions

  final String coachPriorityActions = 'Öncelikli İşlemler';
  final String coachProgramRequests = 'Program Talepleri';
  final String coachFaultyMachines = 'Arızalı Makine';
  final String coachRequestsPending = 'İnceleme bekliyor';
  final String coachMachinesPending = 'Müdahale bekliyor';
  final String coachNoPendingRequests = 'Bekleyen talep yok';
  final String coachNoFaultyMachines = 'Arızalı makine yok';
  final String coachActiveMembers = 'Aktif Üyeler';

  final String coachActiveMembersDescription = 'Salona kayıtlı aktif üyeler';

  final String coachEditTemperature = 'Sıcaklığı Güncelle';
  final String coachEditHumidity = 'Nem Oranını Güncelle';
  final String coachEditAirQuality = 'Hava Kalitesini Güncelle';
  final String coachEditCleaning = 'Temizlik Zamanı';

  final String coachSaveChanges = 'Kaydet';
  final String coachCancelChanges = 'İptal';

  final String coachInvalidTemperature = 'Geçerli bir sıcaklık giriniz.';

  final String coachInvalidHumidity = 'Nem oranı 0 ile 100 arasında olmalıdır.';

  final String coachFutureCleaningError = 'Temizlik zamanı gelecekte olamaz.';

  final String coachUnknownCondition = 'Bilinmiyor';
  final String coachVentilation = 'Havalandırma';
  // Program requests

  final String programRequestPending = 'Bekleyen';
  final String programRequestInProgress = 'Hazırlanan';
  final String programRequestCompleted = 'Tamamlanan';

  final String programRequestReview = 'Talebi İncele';
  final String programRequestContinue = 'Programa Devam Et';
  final String programRequestView = 'Programı Görüntüle';

  final String programRequestGoal = 'Hedef';
  final String programRequestExperience = 'Deneyim';
  final String programRequestWeeklyDays = 'Haftalık antrenman';

  final String programRequestEmpty = 'Bu kategoride talep bulunmuyor.';

  final String programGoalWeightLoss = 'Kilo verme';
  final String programGoalMuscleGain = 'Kas kazanımı';
  final String programGoalStrengthGain = 'Kuvvet kazanımı';
  final String programGoalEndurance = 'Dayanıklılık';
  final String programGoalGeneralFitness = 'Genel fitness';

  final String programExperienceBeginner = 'Başlangıç';
  final String programExperienceIntermediate = 'Orta seviye';
  final String programExperienceAdvanced = 'İleri seviye';

  String programRequestDays(int count) => '$count gün';
  // Machine faults

  final String machineFaultsTitle = 'Makine Arızaları';

  final String machineFaultReported = 'Arızalı';
  final String machineFaultMaintenance = 'Bakımda';
  final String machineFaultResolved = 'Çözülen';

  final String machineFaultDescription = 'Arıza açıklaması';
  final String machineFaultUpdateStatus = 'Durumu Güncelle';

  final String machineFaultViewPhotos = 'Fotoğrafları Gör';
  final String machineFaultNoPhotos = 'Fotoğraf bulunmuyor';

  final String machineFaultEmpty = 'Bu kategoride arıza kaydı bulunmuyor.';

  String machineFaultPhotoCount(int count) => '$count adet fotoğraf';
  final String coachGymManagementTitle = 'Salon Yönetimi';
  final String gymWorkingHoursToday = 'Bugünkü çalışma saatleri';
  final String gymOpenAction = 'Salonu Aç';
  final String gymCloseAction = 'Salonu Kapat';
  final String gymOpenStatus = 'Salon açık';
  final String gymClosedStatus = 'Salon kapalı';
  final String gymInventoryTitle = 'Makine Envanteri';
  final String gymMachineTotal = 'Toplam';
  final String gymMachineActive = 'Aktif';
  final String gymMachineFaulty = 'Arızalı';
  final String gymMachineMaintenance = 'Bakımda';
  final String gymMachineViewImage = 'Makine fotoğrafını gör';
  final String gymMachineNoImage = 'Makine fotoğrafı bulunmuyor';
  final String imageLoadError = 'Görsel yüklenemedi.';
  final String imageNotAvailable = 'Görsel bulunmuyor.';
  final String announcementsTitle = 'Duyurular';
  final String announcementCreate = 'Yeni Duyuru';
  final String announcementPublished = 'Yayında';
  final String announcementDraft = 'Taslak';
  final String announcementArchived = 'Arşivlendi';
  final String announcementEmpty = 'Henüz duyuru bulunmuyor.';
  final String announcementEdit = 'Düzenle';
  final String announcementDelete = 'Sil';
  final String announcementPublish = 'Yayınla';
  final String announcementArchive = 'Arşivle';
  final String gymInventoryViewAll = 'Tümünü Gör';
  final String gymInventoryShowLess = 'Daha Az Göster';
  final String gymInventoryEmpty = 'Henüz makine bulunmuyor.';
  final String gymInformationLoadError = 'Salon bilgileri yüklenemedi.';
  final String coachMembersTitle = 'Üye Yönetimi';
  final String coachMemberList = 'Üye Listesi';
  final String coachAddMember = 'Yeni Üye Ekle';

  final String memberTotal = 'Toplam Üye';
  final String memberActive = 'Aktif';
  final String memberExpiringSoon = 'Süresi Azalan';
  final String memberExpired = 'Süresi Dolmuş';
  final String memberFrozen = 'Dondurulmuş';
  final String memberPending = 'Bekleyen';
  final String memberFilterAll = 'Tümü';

  final String memberSearchHint = 'Üye adı veya üye numarası...';
  final String memberSearchEmpty = 'Üye bulunamadı.';

  String memberResultCount(int count) => '$count üye bulundu';
  final String memberProgramAssigned = 'Program mevcut';
  final String memberNoProgram = 'Program bekliyor';

  final String memberAccountLinked = 'Hesap bağlı';
  final String memberAccountNotLinked = 'Hesap bağlanmadı';

  final String memberLastVisit = 'Son ziyaret';
  final String memberNoVisit = 'Henüz ziyaret yok';

  String memberRemainingDays(int days) => '$days gün kaldı';
  final String memberDetailTitle = 'Üye Detayı';
  final String memberMembershipInfo = 'Üyelik Bilgileri';
  final String memberMembershipStart = 'Başlangıç tarihi';
  final String memberMembershipEnd = 'Bitiş tarihi';
  final String memberMembershipDuration = 'Üyelik süresi';
  final String memberMembershipRemaining = 'Kalan üyelik süresi';

  final String memberTrainingProgram = 'Antrenman Programı';
  final String memberViewProgram = 'Programı İncele';
  final String memberCreateProgram = 'Program Oluştur';

  final String memberTracking = 'Üye Takibi';
  final String memberBodyMeasurements = 'Vücut Ölçümleri';
  final String memberWorkoutHistory = 'Antrenman Geçmişi';
  final String memberVisitHistory = 'Salon Ziyaretleri';
  final String memberCoachNotes = 'Antrenör Notları';
  final String memberPersonalInformation = 'Kişisel Bilgiler';

  final String memberLinkCodeTitle = 'Üyelik Bağlantı Kodu';
  final String memberGenerateLinkCode = 'Bağlantı Kodu Oluştur';

  String memberDurationMonths(int months) => '$months Ay';
  final String memberRegistrationTitle = 'Yeni Üye Kaydı';
  final String memberRegistrationPersonalStep = 'Üye Bilgileri';
  final String memberRegistrationMembershipStep = 'Üyelik';
  final String memberRegistrationProgramStep = 'Program';

  final String memberFirstName = 'Ad';
  final String memberLastName = 'Soyad';
  final String memberPhoneNumber = 'Telefon';
  final String memberEmail = 'E-posta';
  final String memberBirthDate = 'Doğum tarihi';
  final String memberGenderTitle = 'Cinsiyet';

  final String memberGenderMale = 'Erkek';
  final String memberGenderFemale = 'Kadın';
  final String memberGenderUnspecified = 'Belirtilmedi';

  final String memberFirstNameRequired = 'Ad alanı zorunludur.';
  final String memberLastNameRequired = 'Soyad alanı zorunludur.';
  final String memberInvalidEmail = 'Geçerli bir e-posta adresi giriniz.';

  final String memberSelectBirthDate = 'Tarih seç';
  final String memberOptionalProfilePhoto = 'Profil fotoğrafı (isteğe bağlı)';
  final String memberRegistrationContinue = 'Devam Et';

  final String memberSelectMembershipDuration = 'Üyelik Süresi Seç';
  final String memberMembershipDurationHint =
      'Üyenin satın aldığı üyelik süresini seçiniz.';
  final String memberMonthlyMembership = 'Aylık Üyelik';
  final String memberCalculatedEndDate = 'Otomatik hesaplanan bitiş tarihi';
  final String memberSelectStartDate = 'Başlangıç Tarihi Seç';
  final String memberRegistrationBack = 'Geri';
  final String programTrainingDays = 'Antrenman Günleri';
  final String programAddDay = 'Gün Ekle';
  final String programSelectMuscleGroup = 'Kas Bölgesi Seç';
  final String programAvailableExercises = 'Hareketler';
  final String programSelectedExercises = 'Eklenen Hareketler';
  final String programEmptyDay = 'Bu güne henüz hareket eklenmedi.';
  final String programNoExercises = 'Bu kategoride hareket bulunmuyor.';
  final String programSetCount = 'Set';
  final String programRepetitionCount = 'Tekrar';
  final String programExerciseDuration = 'Süre';
  final String programRemoveExercise = 'Hareketi Kaldır';
  final String programEditExercise = 'Hareketi Düzenle';
  final String programInvalidExerciseValue = 'Pozitif bir sayı giriniz.';

  String programDayTitle(int day) => '$day. Gün';
  String programDayExercises(int day) => '$day. Gün Programı';
  final String programSaveExercise = 'Kaydet';
  final String programRemoveDay = 'Günü Sil';
  final String programRemoveDayConfirmation =
      'Bu gün ve içerisindeki hareketler silinecektir.';
  final String memberLinkCodeDescription =
      'Üye, bu kodu kullanarak hesabını salon kaydıyla eşleştirebilir.';

  final String memberRegenerateCode = 'Yeni Kod';
  final String memberCopyCode = 'Kopyala';
  final String memberCodeCopied = 'Bağlantı kodu kopyalandı.';
  final String memberRegistrationSummary = 'Kayıt Özeti';
  final String memberSaveRegistration = 'Üyeyi Kaydet';

  final String memberLinkCodeValidity =
      'Bağlantı kodu 7 gün boyunca geçerlidir.';
  final String memberRegistrationCancelTitle = 'Üye kaydı iptal edilsin mi?';

  final String memberRegistrationCancelMessage =
      'Girilen bilgiler kaydedilmeyecektir.';

  final String memberRegistrationSuccess = 'Üye başarıyla kaydedildi.';

  final String memberRegistrationError = 'Üye kaydedilemedi.';

  final String memberRegistrationProgramOptional =
      'Antrenman programı oluşturmadan da üye kaydedebilirsiniz.';

  final String memberProgramDuration = 'Program süresi';

  String memberProgramWeeks(int weeks) => '$weeks hafta';
  final String memberEmailRequired = 'E-posta alanı boş bırakılamaz.';
  final String programAddExercise = 'Hareket Ekle';
  final String programExerciseSearchHint = 'Hareket ara...';
  final String programSelectRegionHint =
      'Hareket eklemek istediğiniz bölgeyi seçin.';
  final String programChooseAnotherRegion = 'Başka Bölge Seç';
  final String programPickerDone = 'Tamam';
  final String programNoExerciseSelected = 'Henüz hareket eklenmedi.';

  String programRegionExercises(String region) => '$region Hareketleri';
  final String memberEditProgram = 'Programı Düzenle';
  final String memberProgramNotFound = 'Antrenman programı bulunamadı.';
  final String programWeekLabel = 'Hafta';
  final String programDayLabel = 'Gün';
  final String programExerciseLabel = 'Hareket';
  final String programSaveChanges = 'Değişiklikleri Kaydet';
  final String programSave = 'Programı Kaydet';
  final String programEmptyWarning =
      'Programa en az bir hareket eklemelisiniz.';
  final String programUpdateSuccess = 'Antrenman programı güncellendi.';
  final String programCreateSuccess = 'Antrenman programı oluşturuldu.';
  final String programSaveError = 'Antrenman programı kaydedilemedi.';
  final String memberViewLinkCode = 'Bağlantı Kodunu Görüntüle';

  final String memberLinkCodeExpired = 'Bağlantı kodunun süresi doldu.';

  final String memberRegenerateCodeTitle =
      'Yeni bağlantı kodu oluşturulsun mu?';

  final String memberRegenerateCodeMessage =
      'Mevcut bağlantı kodu geçersiz hale gelecektir.';

  final String memberLinkCodeError = 'Bağlantı kodu oluşturulamadı.';
  final String readyTrainingPrograms = 'Hazır Antrenman Programları';
  final String inspectTrainingProgram = 'Programı incele';
  final String templateFullBody = 'Full Body';
  final String templateFullBodyDescription = 'Tüm Vücut';

  final String templateStrength = 'Güç';
  final String templateStrengthDescription = 'Kuvvet Antrenmanı';

  final String templateCardio = 'Kardiyo';
  final String templateCardioDescription = 'Dayanıklılık';

  final String templateHypertrophy = 'Hipertrofi';
  final String templateHypertrophyDescription = 'Kas Geliştirme';

  final String templatePushPullLegs = 'Push Pull Legs';
  final String templatePushPullLegsDescription = 'Bölgesel Program';

  final String templateTrainerName = 'GymtactX';
  final String coachProgramsTitle = 'Programlar';
  final String templateSaveChanges = 'Değişiklikleri Kaydet';
  final String templateDurationLabel = 'Hafta';
  final String templateTrainingDaysLabel = 'Antrenman Günü';
  final String templateExerciseCountLabel = 'Hareket';
  final String libraryAddExercise = 'Yeni Hareket Ekle';
  final String librarySearchExercise = 'Hareket ara...';
  final String libraryExerciseName = 'Hareket Adı';
  final String libraryExerciseDescription = 'Hareket Açıklaması';
  final String libraryExerciseInstructions = 'Uygulama Adımları';
  final String libraryExerciseEquipment = 'Ekipman';
  final String libraryExerciseDifficulty = 'Zorluk Seviyesi';
  final String libraryExerciseCategory = 'Hareket Türü';
  final String libraryMuscleGroup = 'Kas Bölgesi';
  final String librarySaveExercise = 'Hareketi Kaydet';
  final String libraryExerciseNameRequired = 'Hareket adını giriniz.';
  final String libraryExerciseAdded = 'Hareket başarıyla eklendi.';
  final String libraryExerciseExists = 'Bu hareket zaten kayıtlı.';
  final String libraryExerciseSaveError = 'Hareket kaydedilemedi.';
  final String libraryEmptyExercises = 'Hareket bulunamadı.';
  final String libraryCreateProgram = 'Yeni Program Oluştur';
  final String libraryCreateCategory = 'Yeni Kategori Oluştur';
  final String libraryProgramName = 'Program Adı';
  final String libraryCategoryName = 'Kategori Adı';
  final String libraryProgramDescription = 'Program Açıklaması';
  final String libraryProgramWeeks = 'Program Süresi (Hafta)';
  final String libraryNameRequired = 'Bu alan zorunludur.';
  final String libraryInvalidDuration = 'Geçerli bir süre giriniz.';
  final String libraryContinue = 'Devam Et';
  final String libraryCancel = 'İptal';
  final String libraryCategoryAdded = 'Kategori başarıyla eklendi.';
  final String libraryCategorySaveError = 'Kategori kaydedilemedi.';
  final String libraryNameAlreadyExists = 'Bu isim zaten kayıtlı.';
  final String coachIndividualLessons = 'Birebir Dersler';
  final String coachGroupLessons = 'Grup Dersleri';
  final String coachLessonCount = 'Ders';
  final String coachTotalLessons = 'Toplam';
  final String coachActiveLessons = 'Aktif';
  final String coachPassiveLessons = 'Pasif';
  final String coachAddLesson = 'Yeni Ders Ekle';
  final String coachEditLesson = 'Dersi Düzenle';
  final String coachDeleteLesson = 'Dersi Sil';
  final String coachEmptyLessons = 'Henüz ders eklenmedi.';
  final String coachLessonMinutes = 'dakika';
  final String coachLessonCapacity = 'kişilik';
  final String coachLessonStudent = 'Öğrenci';
  final String coachDeleteLessonConfirmation =
      'Bu dersi silmek istediğinize emin misiniz?';
  final String coachCancelAction = 'İptal';
  final String coachConfirmDelete = 'Sil';
  final String coachMyLessons = 'Derslerim';
  // Antrenör profil metinleri

  final String coachProfileRole = 'Antrenör';
  final String coachProfessionalInformation = 'Mesleki Bilgiler';
  final String coachProfileGym = 'Bağlı Olduğum Salon';
  final String coachSpecialization = 'Uzmanlık Alanlarım';
  final String coachCertifications = 'Sertifikalarım';
  final String coachBiography = 'Hakkımda';
  final String coachEditProfile = 'Profili Düzenle';
  final String coachAccountSettings = 'Hesap ve Ayarlar';
  // Antrenör ders oluşturma

  final String coachLessonName = 'Ders adı';
  final String coachLessonDescription = 'Ders açıklaması';
  final String coachLessonDuration = 'Süre (dakika)';
  final String coachLessonParticipantCapacity = 'Katılımcı kapasitesi';

  final String coachStudentUsername = 'Öğrenci kullanıcı adı';
  final String coachStudentFirstName = 'Öğrenci adı';
  final String coachStudentLastName = 'Öğrenci soyadı';

  final String coachCreateLesson = 'Dersi Oluştur';
  final String coachSaveLesson = 'Değişiklikleri Kaydet';

  final String coachLessonRequiredField = 'Bu alan zorunludur.';
  final String coachLessonInvalidDuration = 'Geçerli bir süre giriniz.';
  final String coachLessonInvalidCapacity = 'Kapasite en az 2 kişi olmalıdır.';

  final String coachStudentNotFound = 'Öğrenci bilgileri eşleşmedi.';

  final String coachIndividualNotificationInfo =
      'Bildirim hedefi: Seçilen öğrenci';

  final String coachGroupNotificationInfo =
      'Duyuru hedefi: Salona kayıtlı tüm üyeler';

  final String coachLessonCreated = 'Ders oluşturuldu.';
  final String coachLessonUpdated = 'Ders güncellendi.';
  final String coachLessonSaveError = 'Ders kaydedilemedi.';
  // Ders bildirimleri

  final String coachIndividualLessonNotificationTitle = 'Yeni Birebir Ders';

  final String coachGroupLessonNotificationTitle = 'Yeni Grup Dersi';

  final String coachIndividualLessonNotificationBody =
      'Antrenörünüz sizin için yeni bir birebir ders oluşturdu:';

  final String coachGroupLessonNotificationBody =
      'Salonunuzda yeni bir grup dersi oluşturuldu:';

  final String coachNotificationPrepared =
      'Ders oluşturuldu ve demo bildirimi kaydedildi.';

  final String coachNotificationPreview = 'Bildirim Önizlemesi';

  final String coachSelectPreviewStudent = 'Öğrenci hesabı seçiniz';

  final String coachNoLessonNotifications =
      'Bu öğrenciye ait ders bildirimi bulunmuyor.';

  final String coachClosePreview = 'Kapat';
  // Antrenör profil düzenleme

  final String coachProfileFirstName = 'Ad';
  final String coachProfileLastName = 'Soyad';
  final String coachProfileEmail = 'E-posta';
  final String coachProfilePhone = 'Telefon Numarası';
  final String coachProfilePersonalInformation = 'Kişisel Bilgiler';

  final String coachProfileSaveChanges = 'Değişiklikleri Kaydet';

  final String coachProfileUpdated = 'Profil bilgileriniz güncellendi.';

  final String coachProfileRequiredField = 'Bu alan zorunludur.';

  final String coachProfileInvalidEmail = 'Geçerli bir e-posta adresi giriniz.';
  // Antrenör mesleki bilgiler

  final String coachAddSpecialization = 'Uzmanlık Ekle';
  final String coachAddCertification = 'Sertifika Ekle';

  final String coachSpecializationName = 'Uzmanlık Alanı';
  final String coachCertificationName = 'Sertifika Adı';
  final String coachCertificationIssuer = 'Belgeyi Veren Kurum';

  final String coachEditProfessionalItem = 'Düzenle';
  final String coachDeleteProfessionalItem = 'Kaydı Sil';

  final String coachProfessionalEmpty = 'Henüz kayıt eklenmedi.';

  final String coachProfessionalDuplicate = 'Bu kayıt zaten mevcut.';

  final String coachProfessionalDeleteConfirmation =
      'Bu kaydı silmek istediğinize emin misiniz?';

  final String coachProfessionalSave = 'Kaydet';
  final String coachProfessionalRecordCount = 'kayıt';
  final String coachLiveMachineUsage = 'Anlık Makine Yoğunluğu';
  final String coachOperationalMachines = 'Toplam';
  final String coachOccupiedMachines = 'Kullanımda';
  final String coachAvailableMachines = 'Müsait';
  final String coachMachineDemoData = 'Örnek veri';
  final String coachMachineForecastTitle = 'Tahmini Makine Yoğunluğu';

  final String coachMachineForecastDescription = 'Gün ve saat seçerek incele.';

  final String coachMachineForecastHour = 'Tahmini saat';
  final String coachMachineHourlyForecast = 'Makineye Özel Saatlik Yoğunluk';

  final String coachMachineForecastDemo = 'Örnek tahmin verileri';

  final List<String> coachForecastWeekdays = const [
    'Pzt',
    'Sal',
    'Çar',
    'Per',
    'Cum',
    'Cmt',
    'Paz',
  ];
}
