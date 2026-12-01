class AppStrings {
  const AppStrings();
  //login_page
  final String appName = 'GymTactX';
  final String slogan = 'Gücünü keşfet.';
  final String username = 'Kullanıcı adı';
  final String password = 'Şifre';
  final String login = 'Giriş Yap';
  final String register = 'Üye Ol';

  final String usernameRequired = 'Kullanıcı adınızı giriniz.';
  final String passwordRequired = 'Şifrenizi giriniz.';
  final String forgotPassword = 'Şifremi Unuttum?';

  //member_register_page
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

  //şifre yenileme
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

  final String demoCodeMessage = 'Test doğrulama kodu: 123456';
  final String demoResetSuccess =
      'Test başarılı. Henüz gerçek şifre değişikliği yapılmadı.';

  //ölcüm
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

  //mygym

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

  //program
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

  //takvim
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

  //basarılarım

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

  //ayarlar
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
}
