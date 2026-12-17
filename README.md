# Metro Asistanı 1.0.19

Bu ZIP, Flutter kaynak kodunu içerir. Derlenmiş Web uygulaması içermez; yayın öncesi npm run build zorunludur. Cloudflare Workers Static Assets yalnızca `build/web` dizinini yayınlar. Worker adı `metro` olarak ayarlandı. Bu arşivi safePof klasörüyle birleştirmeyin.

## Yayınlama

ZIP'i yeni bir klasöre çıkarın. Node.js 24 ile `metro` klasöründe (package.json ve wrangler.jsonc yanında) Windows terminalini açın. Flutter SDK kurulumu gerekir.

```bat
npm ci
npm run build
npx wrangler whoami
```

Mevcut Metro Worker'ının bulunduğu hesabı doğrulayın. Gerekirse `npx wrangler login` ile giriş yapın. Doğru hesaptaysanız aşağıdaki komut mevcut metro Worker'ını günceller. Önce dosya bütünlüğü kontrolü ve Wrangler deneme dağıtımı çalışır.

```bat
npm run deploy
```

Canlıya göndermeden kontrol etmek için `npm run check`, yerelde açmak için `npm run dev` kullanın. Yerel denemede de Firebase'e erişilebilir. Gönderilen bildirimler, e-posta işlemleri ve hesap değişiklikleri gerçek projeyi etkiler.

## Profil ve yolculuklar

- **Profil → Profili düzenle** ile ad, misafir e-postası ve profil fotoğrafı ekleyin. En fazla 8 MB boyutunda JPG, PNG veya WebP seçin. Fotoğraf tarayıcıda 256 × 256 piksele kırpılarak saklanır.
- **Profil → Ayarlar** üzerinden hesap, dil, görünüm, bildirim türü filtreleri ve yerel gizlilik tercihlerini yönetin. Bildirim filtreleri son 50 paylaşımdan hangilerinin listeleneceğini belirler. Push bildirimi gönderilmez.
- **Rota bul** ile yapılan aramalar sayaçları artırmaz. Rota sonucunda sağ üstteki yer imi rotayı kaydeder. **Yolculuğu tamamladım** ile geçmişe ekleyin. Aynı ekrandan geri alabilirsiniz. Süre ve mesafe rotanın tahmini değerleridir. Gerçek konum takibi yapılmaz.
- **Favori istasyonlar** listesinde yıldızla favori ekleyin. İstasyon adına dokunarak başlangıç durağını seçin. Eski yolculuk veya kaydedilmiş rotaya dokunduğunuzda rota tekrar hesaplanır.
- **Bildirimlerim**, cihazdan gönderildiği doğrulanan bildirimlerin yerel kopyalarını gösterir. Gönderim zaman aşımında tekrar denemeden önce listeyi kontrol edin.

## Hesap ve veri kapsamı

- Misafir profili giriş gerektirmez. Firebase Authentication kullanmak için mevcut `metro-planner-2413c` projesinde e-posta ve şifre sağlayıcısı etkin olmalıdır. Oturum açtıktan sonra Ayarlar'dan doğrulama e-postası isteyin. Bağlantıyı açtıktan sonra **Doğrulamayı kontrol et** seçeneğini kullanın. Yalnızca Firebase'in doğruladığı oturumlar doğrulandı rozeti alır.
- Firebase Authentication oturumu ve e-posta doğrulamasını yönetir. Tarayıcıdaki ad, fotoğraf, geçmiş, favoriler, kayıtlı rotalar, kişisel bildirim listesi ve ayarlar misafir ile her hesap için ayrı localStorage anahtarında tutulur. Buluta eşitlenmez. Site verileri temizlenirse bunlar kaybolur. Paylaşılan cihazlarda çıkmadan önce yerel verileri temizleyin.
- Ortak bildirimler mevcut Firestore `reports` koleksiyonundadır. Yerel kayıt veya hesap silme işlemi anonim paylaşımları kaldırmaz. Firestore güvenlik kurallarını ve Firebase erişim ayarlarını proje sahibinin kontrol etmesi gerekir. Dağıtım bunları değiştirmez. Firebase erişilemezse temel rota ve misafir profili çalışır.
- Harita zemini OpenStreetMap'e bağlıdır. Canlı bildirimler rota hesaplamasını değiştirmez. Ana sayfa ve rota sonucundaki grafikler Firestore verisini kullanır.

## Geliştirme

Projenin hedef araçları Flutter 3.47.9, Dart 3.13.7 ve Node.js 24. 1.0.19 bu ortamda Flutter ile derlenmedi veya cihazda test edilmedi. `npm ci` sonrasında `npm run build` Glisse bileşenini paketler, Flutter bağımlılıklarını kilitli sürümlerden çözer, analiz ile testleri çalıştırır, Web çıktısını ve release.sha256 dosyasını yeniler. Kaynak değişikliklerinden sonra bu komutu çalıştırın.

Web sürümünde `ui/navigation.jsx` React ve Glisse TabBar'ı yerel bir paket olarak yükler. `lib/widgets/tab_web.dart` Flutter ile seçimleri senkronize eder. Web bileşeni kullanılamadığında Flutter menüsü devreye girer. Lisanslar `web/metro-licenses.txt` içindedir. Bu sürüm Web için hazırlanmıştır. Yerel mobil ve masaüstü uygulama derlemeleri test edilmedi. Fotoğraf seçimi ve kalıcı depolama Web'e özeldir.

## 1.0.3 source update
Rebuild before deployment: `npm ci` then `npm run build`, then `npm run deploy`.
The old compiled web output was removed intentionally. Flutter SDK was unavailable in the editing environment; compilation and device testing remain pending.

## 1.0.4
Source update: history swipe, route bar confirmation and persistence, rounded cards, report alignment, merged dashboard, wider settings switches and language selector. Build and tests must be run locally.

## 1.0.5
- Cupertino wheel picker, line filters, station search and web GPS/address lookup. Address search uses OpenStreetMap Nominatim on explicit submission; nearest station is straight-line distance, not walking distance. Native location is not implemented.
- Floating route header, horizontal route summary, corrected route glyph, system font preference and transparent bottom navigation backdrop.
- Fixed SwipeTrip undefined child. Flutter analysis and device tests must be run locally. Run npm run build to regenerate the web UI bundle.

## 1.0.6
- Global light/dark surface colors, subtle borders and reduced card shadows.
- Map station tap details, selection highlight and dismissal on background tap.
- Reports station and type wheel pickers; recent reports heading aligned.
- TR/ENG animated capsule and proportional Cupertino switches.
- Single route input card with swap control, existing route calculation preserved.
- Floating rounded sheets for station selection, report type and profile editing.
- Active tab filled glyphs; scrolling down/up compacts/expands bottom navigation (420 ms outer animation), labels fade. Map panning is not treated as vertical page scrolling.
- Wheel selected station is painted independently over the center; device verification pending.
- Flutter tests updated for ENG and new station picker regression test. JS syntax checked. Run the complete npm run build locally before deployment. No live deployment performed.

## 1.0.8
- iOS Safari: an iOS-only `hostElement` follows `visualViewport` changes via the Flutter engine's ResizeObserver. The bridge preserves keyboard insets, accounts for safe-area CSS values, ignores pinch zoom and handles width changes. Other browsers retain standard embedding. Safari system chrome is not removable in ordinary browser mode.
- Floating Glisse tabs use an overlay rather than injecting bottom padding into nested Scaffolds. Scroll pages reserve space at the end; map background remains full height. Keyboard hides the tab overlay.
- Selected station callout is a camera-linked map layer, with line colors, edge clamping and below-marker fallback near the top. It disappears when its anchor is outside the usable map; the map tap-to-dismiss behavior is retained.
- Main overview: approved blue/neutral header, original bilingual text, right-side train icon, shared statistics surface, thin dividers, and refresh underneath. Missing data still displays dashes, not invented counts.
- No changes to Wheel Picker, station data, route logic, Firestore configuration or dependency versions. Run `npm ci`, `npm run build`, `npm run deploy` (use `npm.cmd` in Windows PowerShell). Node viewport regression checks were run; Flutter SDK and physical iPhone Safari were unavailable. Flutter analysis, Dart tests, release build and actual Safari/PWA verification remain required before declaring the layout fixed.

## 1.0.9
Route station picker: searchable grouped list, favorites and five recent selections stored in the existing web profile. GPS/address lookup retained. Fixed ambiguous Path and nullable marker list. Flutter analysis and widget tests require local SDK.

## 1.0.10
- Route home redesigned: destination search, animated capsule, gradient/blur hero, expandable network-backed line lists, origin picker and existing route calculation.
- Hero randomly selects one of two Anitkabir photographs from Wikimedia Commons. Remote images require connectivity; a gradient fallback is provided. Sources: https://commons.wikimedia.org/wiki/File:Anitkabir_Ankara.jpg (Lethiciasouza, CC BY-SA 4.0) and https://commons.wikimedia.org/wiki/File:Anitkabir.jpg (Kuzminaos, CC BY-SA 3.0). Display crop/blur only. Licenses: https://creativecommons.org/licenses/by-sa/4.0/ and https://creativecommons.org/licenses/by-sa/3.0/.
- Flutter and Glisse navigation request Roboto with Arial fallback. Platform font availability may still affect rendering.
- Viewport regression script passed; Flutter SDK unavailable in editing environment, so Flutter analysis/build and browser visual tests remain required.

## 1.0.11
- iOS viewport: visible height is authoritative outside keyboard editing; large toolbar changes no longer masquerade as keyboard insets. Recheck on orientation and focus changes.
- Edge-to-edge home hero with safe-area offsets for text; standalone iOS status bar translucent.
- Safari browser chrome cannot be forcibly hidden; use Add to Home Screen for standalone mode.
- Source-only release; run npm run build before deployment. Physical iPhone validation pending.

## 1.0.12

Search glow respects reduced motion and is disabled in Flutter widget tests. Updated startup assertion for the new home title.


## 1.0.19 — Canlı yoğunluk ve grafikler

- Bildirim Merkezi: üç seviyeli (1 düşük, 2 orta, 3 yüksek) yuvarlak sürüklenebilir seçici; kart büyüme/küçülme animasyonu, erişilebilir slider, isteğe bağlı en fazla 250 karakter açıklama. Arıza ve gecikme türleri korunur.
- Mevcut `metro-planner-2413c` Firebase projesi ve `reports` koleksiyonu korunur. Eski `station`, `type`, `description`, `timestamp` alanları değişmez. Yeni kayıtlarda `stationId`, `lineIds`, tek hatlı istasyonda `lineId`, `userId` ve yoğunluk bildiriminde `densityLevel` bulunur. Ortak istasyonlar istasyon düzeyinde değerlendirilir.
- Giriş yapanlarda Firebase UID, misafirlerde rastgele tarayıcı kimliği (depolama kapalıysa oturumluk) kullanılır. Grafiklerde aynı kimliğin aynı istasyondaki son geçerli bildirimi sayılır; bu istemci taraflı tekilleştirme, güvenli bir spam önleme garantisi değildir. UID veya misafir kimliği diğer rapor alanları gibi Firestore okuma kurallarına tabidir; arayüzde gösterilmez.
- Rota sonucu: rotadaki istasyonlar, son 30 dakika, yakın zamandaki bildirimlere daha fazla ağırlık, toplam ve istasyon başına bildirim adedi, yatay kaydırılabilir grafik, gri veri-yok çubukları. Yüzdelik dağılım yok. Rota seçimi ve tahmini süre algoritması değişmedi.
- Ana sayfa: son altı saat dilimine göre bildirim sayısı ve üç renk, ayrıca son 30 dakikadaki istasyon yoğunluğu. Aynı kimliğin aynı istasyondaki son bildirimi her saat diliminde ayrı değerlendirilir. Saatler Ankara (UTC+3) saatidir.
- Rota altındaki açılır Yolculardan bildirimler alanında ilgili istasyonlara ait yeni yazılı açıklamalar ve arıza/gecikme uyarıları; en güncel 20 kayıt. Belirsiz eski istasyon adları yanlış hatta atanmaz; yoğunluk seviyesi olmayan eski kayıtlar grafiğe katılmaz. Kayıt silme veya veritabanı göçü yok.
- Zaman penceresi Firestore `timestamp` alanı üzerinden dinlenir, 30 saniyede bir eskime kontrolü; rota için 5, ana sayfa için 30 dakikada bir sorgu yenilemesi yapılır. 50 kayıt sınırı yalnızca eski genel bildirim listesine aittir. Grafikte sahte veri yok; yükleme, hata ve önbellek durumları ayrıdır.
- `firebase.json`, `lib/firebase_options.dart`, Android Firebase ayarları ve `wrangler.jsonc` aynen korundu. Firebase sunucu kuralları değiştirilmedi ve canlı veritabanı test edilmedi. Dağıtımdan önce proje sahibinin kurallarda yeni alanlara yazma ve timestamp aralığı okuma izinlerini doğrulaması gerekir. Mevcut uygulama misafir bildirimine izin veriyorsa misafir akışı korunur. Kimlik sahteciliğini ve spam'i önlemek için üretimde doğrulanmış kullanıcı/anonim oturum, sunucu taraflı sınırlama ve güvenlik kuralları gerekir. Açıklamalar için sunucu moderasyonu bu sürümde eklenmemiştir; herkese açık yayından önce uygulanmalıdır.
- Kaynak paketidir, derlenmiş Web çıktısı içermez. `npm ci`, `npm run build`, `npm run deploy`. Flutter SDK bu düzenleme ortamında mevcut olmadığından Flutter analiz, widget testleri, release build ve Firebase canlı testleri yerelde çalıştırılmalıdır.
