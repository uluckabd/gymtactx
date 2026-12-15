# GymtactX Social

Bu dizin aynı salon içindeki sosyal işlemleri ve uygulama dışına kullanıcı
tarafından başlatılan kart ve kod paylaşımlarını içerir. Gerçek bir sunucuya
bağlanmaz. **Demo denetimleri sunucu güvenliğinin yerini tutmaz.**

## Katmanlar ve yaşam döngüsü

| Katman | Sorumluluk |
| --- | --- |
| model | SocialProfile, Friendship, SocialPreferences, SocialActivity, SocialReaction, SocialNotice, GymStory, TogetherEvent, GymBattle, GymInvite ve bunların durumları |
| data | Oturuma bağlı asenkron repository sözleşmeleri, demo kayıtları ve Story kaynakları |
| service | Salon ve oturum denetimi, adaptörler, takvim projeksiyonu, puanlama, dışa aktarım ve yerel bildirim köprüsü |
| controller | ChangeNotifier ile bekleme, hata, sonuç, arama ve önizleme durumları |
| view | SocialHubPage, ana sayfa ve takvim girişleri, modül sayfaları ve alt paneller |

AppSession kimlik, oturum türü, generation, WorkoutHistoryStore ve
NotificationController sahibidir. DemoSocialBridge aktif WorkoutController
durumlarını izler. Kaydedilmiş antrenman, rekor ve başarı olaylarını mevcut
geçmiş üzerinden işler. Oturum sonunda köprü, zamanlayıcılar ve dinleyiciler
kapatılır. Önceki neslin asenkron sonuçları atılır. Yeni hesap için yeni
controller oluşturulur. Route kapanırken oluşturduğu controller'ları dispose eder.

DemoSocialRepository içindeki ortak bellek deposu aynı süreçteki demo
hesaplarını birleştirir. Üye ve antrenör kimlikleri DemoAccount ve salonun
örnek üye dizininden çözülür. İlişkilerin anahtarı salon ve sıralı kullanıcı
çiftidir. Akış dizini her salon için tarih ve benzersiz olay kimliğine göre
sıralanır. Puan tabloları ve davetler süreç kapanınca kaybolur. Demo kişileri
gerçek hesaplarla eşleştirmeyin. Doğrulanmış oturumlara demo deposu bağlamayın.

| Sözleşme | Controller ve kullanım |
| --- | --- |
| SocialRepository | SocialController aramayı SearchDebounce ile geciktirir, arkadaşları, istekleri, tercihleri ve sayfalı akışı yönetir. |
| StorySources, TeamStorySource, BattleStorySource | GymStoryController geçmişi ve doğrulanmış sonuçları alan seçimi ile önizler. StoryPngEncoder ve StoryShareSheet ayrı yeteneklerdir. |
| TogetherRepository | TogetherController tarih aralığı ve davetleri yönetir. TogetherCalendar mevcut ScheduledWorkout türünü döndürür. Aynı kaydı kişisel takvime yeniden yazmaz. |
| BattleRepository | BattleController mücadeleleri ve Achievement rozetlerini sunar. BattleLedger kişi bazında doğrulanmış günleri ve hedef oranını önbelleğe alır. |
| InviteRepository | InviteController oluşturucunun kodlarını ve geçerlilik değişimlerini izler. InviteService paylaşım öncesi yetkiyi yeniden okur. |

## Yetkilendirme ve gizlilik

1. Her istek, canlı abonelik, medya okuması ve bildirim tesliminde kullanıcıyı
   sunucudaki kimlik bilgisinden çözün. Gövdedeki kullanıcı, rol ve gymId
   değerlerine güvenmeyin. Her iki tarafın aktif, dondurulmamış üyeliğini,
   salonunu, işlem kapsamını ve karşılıklı engelleri doğrulayın. Eski üyelikle
   oluşturulmuş abonelikleri kapatın. Önbellek anahtarına üyelik sürümünü ekleyin.
2. İstek gönderen kendisi olamaz. Ters yönlü bekleyen istek ikinci bir satır
   oluşturamaz. Yalnız alıcı kabul veya ret, yalnız gönderen iptal edebilir.
   Engeli yalnız koyan kaldırır. Engel kalkınca arkadaşlık otomatik geri gelmez.
   Favoriler tek yönlüdür. Engellemede akış, arama, tepkiler, ortak planlar ve
   bildirimler yeniden süzülür. Arkadaşlık yönetim yetkisi vermez.
3. Profil görünürlüğü, istek kabulü, olay paylaşımı ve bildirim izni ayrı
   denetimlerdir. Arkadaş aktivite bildirimleri açık izin ister. Konum, sağlık,
   iletişim bilgileri, notlar ve kişisel setler akışa girmez. Etkinlik
   başlangıcı salonda bulunulduğunun kanıtı değildir.
4. Antrenman başlatma olayı en fazla altı saat görünür. İptal, bitiş ve
   oturumun kapanması aktif durumu kapatır. Tamamlama için kaydedilmiş geçerli
   geçmiş gerekir. Olay anahtarı salon, kişi, olay türü ve kaynak kimliğidir.
   Tepkide kullanıcı ve aktivite başına tek kayıt bulunur. Sayfalama sırası
   azalan tarih ve kimliktir. İmleç hiçbir zaman erişim yetkisi sağlamaz.
5. Buluşmayı yalnız sahibi değiştirir. Zaman değişince tekrar onay alınır.
   Haftalık serilerde değişen tarihleri istisna olarak saklayın. Saat
   belirtilmeyen planlarda olası çakışma bildirin. İstemcinin saatine
   güvenmeyin. Sunucuda UTC anı, salon saat dilimi ve tekrar kuralını saklayın.
   Katılım için kişiye ait, zaman aralığıyla eşleşen tamamlanmış antrenman
   gerekir. Ortak kart için en az iki doğrulanmış katılımcı gerekir.
6. Mücadele gönüllüdür. Antrenör sadece atandığı salon ve yetkili olduğu
   üyeler için işlem yapabilir. Hedef ve başlangıçtaki takım büyüklüğü
   sabitlenir. Ham ağırlık, süre veya sağlık verisiyle sıralama yapılmaz.
   Kişisel katkı oranı izne bağlıdır. Aynı gün tek katkı, yedi günlük
   dönemde en fazla altı gün sayılır. Dinlenme kanıtı için BattleRestArchive
   tam gün kapsamı sağlamalıdır. Boş takvim tek başına kanıt değildir.
7. Harici kişisel kartlar için oturumun kendi geçmişini kullanın. Başka
   kullanıcıların ad ve fotoğraflarını eklemeyin. Kartın gösterilecek alanları
   izin listesiyle seçilir. Yalnız kullanıcının incelediği önizleme paylaşılır.
   Android geçici PNG dosyasını sınırlı FileProvider üzerinden salt okunur
   paylaşır. iOS sistem menüsünü açar. Menünün açılması teslim kanıtı değildir.

## Önerilen sunucu yüzeyi

Aşağıdaki yollar taslaktır. Bu projede çalışan HTTP endpoint'i yoktur.

| İşlem | Önerilen yol | İlişki ve kısıt |
| --- | --- | --- |
| Profil ve arama | GET /social/people, PATCH /social/me/preferences | accounts → memberships → gyms, tek kullanıcı adı, alan düzeyinde izin |
| Arkadaşlık | POST /friendships, PATCH /friendships/{id}, PUT /blocks/{peer}, PUT /favorites/{peer} | benzersiz salon ve kullanıcı çifti, yönlü engel ve favori |
| Akış | GET /activities?cursor=…, PUT veya DELETE /activities/{id}/reaction | kaynak doğrulaması, olay başına tek kayıt, tepki sahibi |
| Buluşmalar | POST /meetings, PATCH /meetings/{id}, PUT /meetings/{id}/attendance | series → occurrences → participants → workouts, sürüm karşılaştırması |
| Mücadeleler | POST /battles, PUT /battles/{id}/participation, GET /battles/{id}/result | kurallar → takım ve katılımcı → kanıt → sonuç, benzersiz rozet |
| Davet | POST /invites, POST /invites/reservations, POST /invites/{id}/revoke | oluşturucu, onay, kampanya, kullanım ve kaynak olayı |
| Bildirim ve şikâyet | GET /notifications, PUT /devices/{id}, POST /reports | cihaz sahibi, hedef kişi, engel, kanıt ve denetim kaydı |

Sunucuda kaynak olayını ve sahipliği tekrar okuyun. Katılım kontenjanını,
eşzamanlı kabulü, antrenman bağlantısını, sonuç ve ödül anahtarlarını veritabanı
işlemi içinde doğrulayın. Tekrarlanan yazmalarda idempotency anahtarını ve
kaynak sürümünü denetleyin. Çakışmada istemciye güncel sürümü yeniden okutun.
Canlı akış yalnız erişilebilir değişiklikleri bildirmeli. Bağlantı geri gelince
son imleçten devam edin ve eski izinleri yeniden doğrulayın.

## Referanslar, medya ve işletim

- Demo kodu üyelik kodundan ayrıdır. Paylaşım, tıklama, kod kullanımı,
  hesap oluşturma, salon doğrulama ve üyelik aktivasyonu ayrı olaylardır.
  InviteRegistrationGateway anonim rezervasyonu kayıt işlemiyle ilişkilendirir.
  InviteMembershipGateway mevcut GymMember, MemberLinkCode ve GymMembership
  sürecinin sonuçlarını doğrular. Üyelik ve arkadaşlık otomatik açılmaz.
- Gerçek kodu sunucu üretmeli, güvenli özetini saklamalı ve arama denemelerini
  hesap, ağ ve kod bazında sınırlamalıdır. Kendi kodunu kullanma, aynı kişinin
  ikinci kullanımı, iptal, süre ve kullanım sınırını işlem içinde denetleyin.
  Misafir için ayrı salon onayı ve giriş kontrolü gerekir. RewardKey başına
  tek hak kaydı tutulur. Ödeme veya otomatik süre uzatma yapılmaz.
- InviteDestinations ve StoryAppLinks sadece doğrulanmış alan adı, mağaza ve
  uygulama bağlantılarını kabul etmeli. Deep link verisini sunucuda doğrulayın.
  Kod ve kullanıcı bilgilerini analiz günlüklerine koymayın.
- SocialPushGateway için işlemle birlikte bildirim kuyruğuna yazın. Tekrar
  denemelerinde olay, alıcı ve türü tekilleştirin. Teslimden önce izinleri
  kontrol edin. Cihaz belirtecini çıkışta kaldırın. Hassas yük göndermeyin.
- Profil medyasını özel depoda süreli erişimle saklayın. MIME, boyut ve
  içerik doğrulaması yapın, konum metadata'sını temizleyin. Yerel hikâyeleri
  ayrıca sunucuya yüklemek gerekmez. Geçici paylaşımları süre sonunda temizleyin.
- Silme taleplerinde profil, medya, sosyal bağlar, abonelik, puan kanıtları
  ve türetilmiş önbellekleri ele alın. Şikâyet incelemesini ayrı yetkilendirin.
  Kötüye kullanım raporunda gerekli en az kanıtı, denetim izini ve saklama
  süresini belirleyin. Demo ortamında moderasyon ve sunucu silme servisi yoktur.

## Doğrulama

Önce `flutter analyze --no-pub`, ardından `flutter test --no-pub` çalıştırın.
Odaklı testler `test/features/social/` altında bulunur. Sistem paylaşımı,
uygulama arka plan geçişleri ve gerçek cihaz izinleri ayrıca denenmelidir.
