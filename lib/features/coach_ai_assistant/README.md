# GymtactX Coach AI Assistant

Antrenörün yetkili olduğu sporcuları, salonun fiziksel envanterini ve kapasite tahminlerini tek brifingde toplar. Türkçe soruları cihazda kurallarla yönlendirir. Eğitilmiş bir model, harici servis veya arka planda işlem yapan bir ajan içermez.

## Katmanlar ve veri akışı

| Dizin | Görev |
| --- | --- |
| model | Oturum kapsamı, kaynak sonuçları, bulgular, öneriler, brifing ve sohbet kayıtları |
| data | Kaynak sözleşmeleri, mevcut analizleri okuyan adaptörler, sağlayıcı sınırı |
| service | Kaynakları birleştirme, öneri kuralları, sorgu çözümleme ve sıralı sohbet |
| controller | Brifing, kategori, yükleme, hata, sohbet ve yaşam döngüsü bildirimleri |
| view | Brifing ve sohbet sayfaları |
| widget | Ana sayfa kartı, erişim kontrolü, ayrıntı bağlantıları, yanıt ve grafikler |

CoachDashboardPage, CoachMainPage tarafından sağlanan dashboard deposu ve MachineController ile CoachAssistantController oluşturur. Ana sayfadaki mevcut doluluk ve makine kartları kendi veri akışlarını korur. CoachAssistantService kaynakları bağımsız okur. Günlük brifingde bir kaynağın hatası diğer bölümlerin gösterilmesine engel olmaz. Oturum geçersizliği bu kuralın dışındadır.

### Sporcu

CoachAthleteDemoRepository atamayı doğrular. Geçici AthleteController üzerinden mevcut Athlete Intelligence değerlendirmesi, kuvvet, kas dağılımı, plateau, devamlılık, yük, toparlanma, yorgunluk, hedef ve tahminler okunur. Controller okuma sonunda kapatılır. Brifing ham antrenman geçmişi saklamaz. Grafikler için hareket başına son 12 kuvvet noktası alınır.

Üye ve dönem anahtarlı değerlendirme aynı isteği paylaşır. Beş dakika, tarih veya oturum değişimi önbellek sınırıdır. Atama her okumada yeniden kontrol edilir. Değişebilir bir üye kaynağı bağlandığında kayıt veya yetki değişiminde invalidateMember çağrılmalıdır. Bu çağrı bekleyen eski sonucu da reddeder. Demo sporcu deposu canlı üye yönetimi değişikliklerine abone değildir.

### Makine ve bakım

MachineController, ortak GymMachineRepository, MachineHistoryStore ve MachineFaultStore kullanılır. Asistan ikinci bir envanter oluşturmaz. Controller değişiklikleri topladıktan sonra en son tamamlanan analiz okunur. Fiziksel kimlikler kullanılır. Geçmiş puan farkı ile 7, 15 ve 30 günlük senaryolar ayrı saklanır. Bakım senaryosu için plan ve uygun tahmin gerekir. Gösterge arıza olasılığı değildir. Para birimleri ayrı tutulur. Eksik maliyetler sıfır sayılmaz.

### Kapasite

Anlık kişi sayısı ve kapasite dashboard üzerinden gelir. Geçersiz kapasitede oran boştur. HomeMockData haftalık saat örneklerini, GymMachineUsageMockData mevcut envanterden tür bazlı kullanım tahminlerini, CoachMachineForecastMockData tür tahminlerini sağlar. Envanter veya haftalık örnek değişirse grup sonuçları yenilenir. Canlı dashboard çağrıları yalnızca eşzamanlı istekler arasında paylaşılır.

Haftalık örnekler gerçekleşmiş ziyaretçi serisi değildir. Ara saat, kuyruk süresi ve kesin ekipman talebi üretilmez. Yoğun saatte kapasite daralması mevcut kesintinin sürmesi varsayımına bağlıdır. Sakin saatler yalnızca rutin planlama içindir. Program ekipmanı için yetkili CoachProgramEquipmentSource ve açık grup kimliği gerekir. Ad benzerliğinden ilişki veya nedensellik çıkarılmaz.

## Öneriler ve ekranlar

CoachRecommendationEngine önerileri kapsam, konu, kayıt ve kanıt türüne göre birleştirir. Gerekçe ve kaynak zamanı korunur. Açık arıza acil teknik inceleme alır. Kritik gösterge ve gecikmiş bakım yüksek önceliklidir. Yalnızca tahmini puan artışı normal takibe girer. Yetersiz veri ayrı işaretlenir. Yük artışı kişinin önceki dönemindeki hacim ve sıklıkla karşılaştırılır. Bulgular teşhis veya otomatik program değişikliği değildir.

Karttan brifinge veya sohbete geçilebilir. Brifing kategori filtreleri, kaynak eksikleri ve ilgili analizlere bağlantılar sunar. Oturum ve kayıt uygunluğu ayrıntı açılmadan kontrol edilir. Yeni sohbet önceki isteği iptal eder. Ekranlar uygulamanın renk şemasını, AppStrings metinlerini ve ortak grafik bileşenlerini kullanır.

## Sorgu ve oturum

AssistantQueryRouter Türkçe harfleri normalleştirir ve izinli kayıtlar içinde kimlik, kod, isim, dönem ve senaryo arar. Çakışan adlarda seçim gerekir. Desteklenmeyen tarihlerde geçmiş veri uydurulmaz. Sporcu dönemleri 7, 30 ve 90 günle sınırlıdır. Bazı alt analizler yalnızca kendi dönemlerini destekler.

AssistantChatService istekleri sohbet başına sıraya alır. Son başarılı sorgunun hedefi ve dönemi sınırlı takip sorularında kullanılabilir. Bellekte en fazla 100 mesaj tutulur. Oturum sonunda geçmiş temizlenir ve bekleyen yanıtlar reddedilir. Kapsam AppSession generation, salon, antrenör ve demo türünü denetler. Kapsam dışına kopyalanmış veriler geri alınamaz. Çağıran kod mesajları ayrıca kalıcılaştırmamalıdır.

Yerel kontroller sunucu yetkilendirmesi sağlamaz. Demo üyeler ve tahminler doğrulanmış oturuma taşınmaz. Doğrulanmış oturumlarda bağlanmamış kaynaklar kullanılamaz. Mevcut yerel kaynaklar saat ve takvim için uygulamanın cihaz zamanını kullanır.

## Sağlayıcı sınırı ve backend planı

1. Yönlendirici izinli ChatIntent seçer. AssistantAnalysisTool yalnızca okuma yapar. AssistantQueryAnalysis erişim denetimli servisleri çağırır. Kullanıcı metni ve sağlayıcı yanıtı araç çalıştırma yetkisi taşımaz.
2. AssistantSummaryInput şema sürümü 1, niyet, veri yeterliliği, en fazla 12 metrik türü ve sayısal değer ile yerel iptal sinyali taşır. İptal sinyali ağ verisine serileştirilmemelidir. Ham soru, sohbet, üye ve makine kimlikleri, resimler, sağlık notları ve arıza açıklamaları sağlayıcıya aktarılmaz.
3. RuleBasedAssistantProvider sürümü local-rules-v1 olarak döner. AssistantExplanation eşleşen niyet ve sınırlı sürüm kimliği gerektirir. Metin anahtarı, rakamlar, kaynaklar ve ekran hedefleri yerelde üretilir. Serbest model metni şu anda kabul edilmez. İleride açıklama eklenirse yanıt şeması sürümlenmeli, kanıt referansları doğrulanmalı ve desteklenmeyen ifadeler reddedilmelidir.
4. Analiz zaman aşımı 45 saniye, sağlayıcı zaman aşımı 15 saniyedir. Sohbet kapanınca veya süre dolunca sağlayıcı iptal sinyalini izlemeli ve taşıma isteğini sonlandırmalıdır. Yerel ortak analizler başka tüketiciler için tamamlanabilir. Geç gelen yanıtlar yeni sohbete yazılmaz.
5. Gerçek bağlantı yalnızca uygulama backend'i üzerinden kurulmalıdır. **AI API anahtarları mobil uygulamada, uygulama paketinde veya kaynak kodunda tutulmamalıdır.** Sunucu anahtarları gizli bilgi yönetiminde saklanmalı ve döndürülmelidir. Sunucu her istek ve araç çağrısında kimliği, rolü, salonu, aktif atamayı ve kayıt iznini yeniden doğrulamalıdır.
6. Sunucu giriş ve çıkış şemasını kısıtlamalı, izinli araçları ve parametreleri doğrulamalı, metinleri güvenilmeyen veri olarak işlemelidir. Prompt injection ile rol yükseltme, yeni araç seçme veya farklı salona erişim kabul edilmemelidir. Yazma, mesaj gönderimi ve bakım işlemleri asistan kapsamı dışındadır. Böyle bir işlem için ayrı yetkili ekran, açık insan onayı ve sunucu denetimi gerekir.
7. Kullanıcı ve salon başına hız, eşzamanlı istek, token ve günlük harcama sınırları belirlenmelidir. Tekrar denemeler sınırlanmalı, kota aşımında yerel yanıt korunmalıdır. Maliyet, gecikme, hata ve model sürümü kişisel içerik kaydetmeden ölçülmelidir. Aktarım ve saklama güvenliği, veri minimizasyonu, silme süresi ve sağlayıcının veri kullanım koşulları dağıtımdan önce gözden geçirilmelidir.

## Test kapsamı

Testler test/features/coach_ai_assistant altında yer alır. analysis_test.dart kapsam, kaynak hatası, sporcu tutarlılığı, ortak makine geçmişi, bakım, tahmin, kapasite ve önerileri sınar. chat_test.dart Türkçe eşleştirme, belirsizlik, sıralama, oturum, sağlayıcı ve sınırlı geçmişi kontrol eder. assistant_ui_test.dart antrenör kartları, sekmeler, brifing, sohbet, dört tema, klavye, grafik, iptal, zaman aşımı ve tekrar denemeyi sınar. fixture.dart mevcut Machine Intelligence test verilerini paylaşır.

Proje kökünde flutter analyze --no-pub ve flutter test --no-pub çalıştırılır. Widget testleri fiziksel cihaz, üretim backend'i veya gerçek model doğrulaması sağlamaz.
