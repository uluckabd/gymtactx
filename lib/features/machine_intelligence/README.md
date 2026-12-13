# Machine Intelligence

Antrenörün fiziksel makinelerin kullanımını, arızalarını, bakımını ve giderlerini incelemesi için yerel analiz modülü. **0–100 göstergesi bir arıza olasılığı veya güvenlik onayı değildir. Teknik servis incelemesinin yerini tutmaz.** Bakım ve arıza kayıtlarını kapatmak fiziksel makineyi etkinleştirmez.

## Katmanlar ve veri akışı

- `model/` kayıtları, değiştirilemez analiz sonuçlarını, politikaları ve grafik noktalarını tanımlar.
- `data/` içindeki MachineHistoryStore, GymMachineRepository ile aynı fiziksel kimlikleri kullanır. Arızaları MachineFaultStore üzerinden okur. MachineHistorySnapshot tek makinenin geçmişini kapsar.
- `service/` içinde MachineAnalysisService.analyze bir makineyi, summarize tek salonu aynı referans anında değerlendirir. Her makine için geçmiş bir kez yüklenir. Farklı dönemlerin özetleri aynı görüntüden hesaplanır.
- `controller/` içindeki MachineController oturuma bağlıdır. Envanter, durum, kullanım, bakım ve arıza bildirimlerini dinler. Aynı mikro görevdeki yenilemeleri birleştirir. Nesil değiştiğinde eski sonuçları atar. Günlük gösterge arşivi bellektedir.
- `view/` antrenör kartını, salon, detay, kullanım, arıza, simülasyon, bakım ve gider ekranlarını barındırır. `widget/` seçicileri, kartları, etkileşimli sütunları ve tahmin grafiğini içerir. Metinler AppStrings, renkler etkin ColorScheme üzerinden gelir.

## Analizler

MachineUsageAnalyzer başlangıcı dahil, bitişi hariç aralıklarla çalışır. Kesişen süreler birleştirilir. Gece yarısı ve dönem sınırlarındaki süreler bölünür. Sayımda sınırı geçen bir oturum iki farklı ayda görünebilir. Dönem toplamı aylık sayıların toplamı olarak alınmaz. Takvim cihazın yerel saatini veya sağlanan sabit UTC farkını kullanır. Veri kapsamı bilinmediğinde boşluklar sıfırla doldurulmaz.

MachineFaultAnalyzer bildirimleri kimliğe göre tekilleştirir. MachineFaultClassifier yapılandırılmış kategoriyi tercih eder. Türkçe sözcük eşleştirmesi teknik teşhis değildir. MTBF doğrulanmış arızalar arasındaki kapsanmış çalışma süresini, MTTR tamamlanmış gerçek onarım aralıklarını kullanır. Bildirim ve çözüm süresi ayrı tutulur. MachineDowntimeAnalyzer fiziksel durum değişikliklerini kullanır. Arızadan bakıma geçiş tek kesintidir.

MachineMaintenancePlanner kriter bazında üretici, teknik servis, yetkili ve demo sırasını kullanır. Planlı tarih, hesaplanan öneri ve projeksiyon farklı alanlardır. MachineMaintenanceCalendar aynı işe ait öneriyi planlı kayıtla birleştirir. MachineCostAnalyzer tamamlanmış kayıtları para birimine göre ayırır. Parça payı toplamın içindedir. MachineCostProjector en az üç fiyatlı ve aynı türde bakım, en az 30 günlük geçmiş ve güncel döngü ister. Düzeltici giderleri gelecekte kesinleşmiş kabul etmez. 30, 90 ve 180 günlük bilinen ve tahmini giderler ayrıdır. MachineEfficiencyAnalyzer yalnızca sağlanan tür ve ekonomik eşiklerle karşılaştırır.

## Gösterge ve grafikler

MachineRiskInputs kullanım, bakım ve arıza verilerini toplar. MachineRiskConfig içindeki eşikler ve ağırlıklar başlangıç varsayımlarıdır. Bunlar eğitimle veya saha verileriyle kalibre edilmedi. rules-1 için grup ağırlıkları aşağıdadır.

| Grup | Ağırlık | Varsayılan doygunluk veya ölçü |
| --- | ---: | --- |
| Yoğunluk | 10 | 7, 30, 90 gün için 8 saat/gün |
| Kullanım artışı | 6 | 0,5 |
| Birikimli kullanım | 4 | 2000 saat |
| Uzun oturum | 4 | Oturumların yarısı |
| Arıza sıklığı | 10 | 30 günde 3 bildirim |
| Tekrar | 12 | 3 tekrar |
| Bildirim artışı | 6 | 1,0 |
| Çalışma aralığı | 6 | 500 saat, ters yön |
| Bakım ihtiyacı | 16 | 500 saat, 30 gün gecikme, limitin tamamı veya 180 gün |
| Düzensizlik | 4 | Ortalama mutlak sapma / ortalama 0,5 |
| Parça tekrarı | 4 | 3 tekrar |
| Kesinti | 12 | 0,1 kesinti payı veya ters kullanılabilirlik |
| Onarım | 6 | 48 saat |

MachineRiskScorer her grup için en güçlü normalleştirilmiş faktörü bir kez kullanır. Mevcut grupların ağırlıklı ortalaması 100 ile çarpılır. Eksik değerlerin katkısı bilinmiyor olarak saklanır. Varsayılan alt sınırlar 30, 55 ve 75 puandır. Yetersiz veri ayrı bir durumdur. En az 10 oturum, 30 günlük kullanım kapsamı, en fazla 7 günlük veri yaşı ve yoğunluk dahil en az üç grup gerekir. Yeterlilik istatistiksel güven aralığı değildir. Ağırlık veya eşik değişiminde sürümü değiştirin.

MachineRiskProjection son hafta ve ay hızlarını birleştirir. Eğilim düzeltmesi ±%25 ile sınırlıdır. Mevcut, %20 artış, %20 azalış, planlı bakım ve 7 günlük erteleme varsayımlarıyla 7, 15 veya 30 günlük noktalar üretir. Varsayımsal bakım yalnızca ilgili sayaçları yeniler. Arızalı veya bakımda olan makine için yetkili açılış zamanı gerekir. MachineRiskChart geçmiş arşivini, bugünkü değerlendirmeyi, gelecek serilerini ve olayları gösterir. Arşivde olmayan tarihler boş kalır. Kullanım sütunları MachineUsageAnalysis, arıza grafikleri MachineFaultAnalysis, gider grafikleri CurrencyMaintenanceCosts verisini kullanır.

## Kapsam, erişim ve sınırlamalar

CoachMainPage salon, antrenör, AppSession nesli ve demo ayrımını kontrol eder. Bir makine anahtarı salon, fiziksel kimlik ve veri ortamı ile birlikte değerlendirilir. Kaldırılmış kimlikler aynı envanterde tekrar kullanılamaz. Değişikliği yapan aktör envanter güncellemesinden gelir. Bilinmeyen aktör boş kalır. Oturumdaki görüntüleyici işlemi yapan kişi sayılmaz.

Demo 100 günlük sentetik geçmiş ve örnek 200 saat politikası kullanır. Demo tutarları muhasebe verisi değildir. Doğrulanmış oturuma demo envanteri aktarılmaz. Geçmiş, kapsam ve arşiv kalıcı değildir. Çalışma saatleri, gerçek makine türü, doğrulanmış bakım politikaları, sensörler ve satın alma bilgileri eksik olabilir. Yerel kontroller sunucu yetkilendirmesinin yerine geçmez.

## Sağlayıcı ve gelecekteki eğitim sözleşmesi

MachinePredictionProvider.predict senkron veya asenkron MachinePredictionRequest alır ve MachineRiskForecast döndürür. Varsayılan sağlayıcı RuleBasedMachineRiskEngine. MachineAnalysisService içine başka sağlayıcı verilebilir. Sonuç kabulünden önce kapsam, tahmin anı, fiziksel durum, sürüm, dönem, senaryolar ve tarihler denetlenir. Erişim reddi, hizmet kesintisi ve geçersiz yanıt PredictionFailure ile ayrılır. Eksik veri bir hizmet hatası değildir. Gerçek ağ bağlantısı veya eğitilmiş model yoktur.

| Girdi | Kaynak ve anlam |
| --- | --- |
| gymId, machineId, machineType, isDemo | Fiziksel varlık ve ortam. Tür isteğe bağlıdır. Kimlikler birleştirme ve bölme içindir. |
| asOf, period | UTC kesim anı ve ileriye dönük gün sayısı |
| inputs.values, trailingHours | Faktör değerleri ve en yeniden eskiye günlük saatler. Eksik kapsamı evidence ve gaps ile birlikte kullanın. |
| inputs.plan.progress | Bakım sonrası süre, oturum sayısı ve politika oranları |
| inputs.plan.faults.events | Bildirim anı, kategori, çıkarım işareti, o anda bilinen çözüm ve onarım süreleri |
| inputs.plan.parts, intervals | Parça değişimleri ve tamamlanmış bakım aralıkları |
| inputs.plan.faults.downtime | Kesinti aralıkları, kapsanan süre ve kullanılabilirlik |
| Sensörler | Henüz yok. İleride yalnızca doğrulanmış ölçüm, birim, kalite, ölçüm ve alınma zamanı ile ekleyin. |

Sunucu adaptörü yalnızca izin verilen özellikleri aktarır. Ham notları, fotoğrafları, kullanıcı adlarını ve tüm nesne ağacını göndermeyin. Model sürümünü, yöntemini, değerlendirme anını, kapsamı, veri kalitesini, faktör katkılarını ve her senaryonun günlük tarihlerini yanıtla saklayın. Sunucuda salon üyeliği, rol ve makine erişimini her istekte doğrulayın. Sürüm çakışmalarını, tekrarlı yazmaları, bağlantı kesintilerini ve iptal edilen oturumları ele alın.

1. Her eğitim satırı için fiziksel makine ve UTC kesim anını sabitleyin. Olay zamanı ve sisteme ulaşma zamanı kesimden sonra olan bilgileri özelliklere almayın. Güncel kayıt geçmiş sürüm yerine kullanılamaz. Gerçek tekrar oynatma için değiştirilemez sürümlü görüntüler ve politika geçmişi gerekir.
2. Etiketi ayrı tabloda tutun. Kesimden sonraki seçili ufukta doğrulanmış yeni arızayı etiketleyin. Mevcut açık arızaları, yinelenen bildirimleri ve planlı bakımı yeni arıza saymayın. İzlem eksikse negatif etiket vermeyin.
3. Eski tarihlerle eğitin, daha yeni dönemle doğrulayın ve en son dönemi bağımsız test için ayırın. Çakışan etiket ufuklarını ayırın. Ölçekleme ve eksik değer dönüşümlerini yalnızca eğitim bölümünde öğrenin. Makine ve salon bazında dış doğrulama yapın. Demo kayıtlarını gerçek eğitimden çıkarın.
4. Zaman içinde ileri yürüyen doğrulama ile mevcut kurallara karşı karşılaştırın. Sınıf dengesizliği, yanlış alarm, yakalama oranı ve uyarı süresini inceleyin. Olasılık verilecekse kalibrasyonu ayrı doğrulama bölümünde öğrenin. Brier skoru, güvenilirlik eğrileri ve dağılım değişimini izleyin. Mevcut puanı olasılık etiketi olarak kullanmayın.

## Doğrulama

`test/features/machine_intelligence/` içinde veri kapsamı, durum aktörü, zaman aralıkları, güvenilirlik, bakım, maliyet, senaryo, sağlayıcı ve widget testleri bulunur. `flutter analyze --no-pub` ve `flutter test --no-pub` proje kökünde çalıştırılır. Widget testleri cihazdaki dokunma hissi, ekran okuyucu deneyimi, gerçek ekran kontrastı veya üretim performansı ölçümü değildir.
