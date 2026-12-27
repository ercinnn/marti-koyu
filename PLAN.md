# Martı Koyu Tayfası: Oyun Planı

> "Martı Koyu Tayfası" çalışma adıdır. Mağazaya çıkmadan önce isim ve marka araması yapılmalı.

## 1. Oyun özeti

- **Tür:** Yandan kaydırmalı, bölüm bölüm ilerleyen 2D macera/platform
- **Oyuncu:** Tek bir çocuk; oyun yalnızca ona özel
- **Cihaz:** Android tablet, Chrome tarayıcı, yatay geniş ekran, dokunmatik
- **Zorluk:** Kolay / Orta / Zor; varsayılan **Orta**
- **Dil:** Türkçe; kısa cümleler, büyük yazı, ekranda en fazla iki cümle
- **Bölüm süresi:** Yaklaşık 2-4 dakika
- **Hikâye:** Küçük bir sahil kasabasında fenerin ışığı söner. İki arkadaş ve köpekleri Yumak, fenerin kayıp parçalarını kasabanın farklı köşelerinden toplar.
- **Döngü:** Bölüme gir → engelleri aş, parça ve deniz kabuğu topla → mini görevi çöz → yıldız kazan → haritada yeni yer aç

### Karakterler (özgün)

| Karakter | Kim | Özel yetenek | Görsel ipucu |
|---|---|---|---|
| Gülce | Voleybolcu, ekibin kaptanı | Topla uzaktaki düğmeyi vurur | Bebek mavisi forma, dizlik, kıvırcık kısa saç |
| Eylül | Ressam, dikkatli | Fırçasıyla gizli platformları boyayıp görünür yapar | Boya lekeli önlük, dev fırça |
| Yumak | Ekibin köpeği | İpucu verir, gizli kabukları koklar | Beyaz kıvırcık tüy, bebek mavisi fular |

### Dünyalar

| Dünya | Bölüm | Yeni mekanik | Dünya sonu görevi |
|---|---|---|---|
| 1. İskele | 5 | Yürüme, zıplama, toplama | Kaçan sandalı yakala |
| 2. Çarşı | 5 | Hareketli platform, Gülce'nin top atışı | Saat kulesini çalıştır |
| 3. Zeytinlik | 5 | Rüzgâr, Yumak'la iz sürme | Fırtınadan önce tepeye çık |
| 4. Fener | 5 | Karanlık, Eylül'ün ışıklı boyası | Feneri yeniden yak |

**İlk sürüm yalnızca Dünya 1'dir.** Eğlenceli olduğu tablette görülmeden diğer dünyalara geçilmez.

### Ona özel dokunuşlar

- Ana renk bebek mavisi; menü, harita ve düğmeler bu tonda
- Mini görevler ders içermez: sahil voleybolu, desen boyama, Yumak'la iz sürme, eşleştirme
- **Resim köşesi:** Oyunda çizdiği resim, haritadaki kulübenin duvarına asılır ve yalnızca tablette saklanır
- Yıldızlarla Yumak'a yeni fular ve top desenleri açılır

### İlerleme kuralları

- Her bölümde 3 yıldız: bölümü bitir / tüm kabukları topla / hiç düşmeden bitir
- Bölüm bitince sonraki bölüm açılır
- Dünya kapısı için önceki dünyadaki 15 yıldızdan 9'u gerekir
- Düşünce son kontrol noktasından devam edilir; "oyun bitti" ekranı yoktur

### Zorluk seviyeleri

Seviye ilk açılışta seçilir, haritadan istendiği an değiştirilir. İlerleme silinmez.

| | Kolay | Orta (varsayılan) | Zor |
|---|---|---|---|
| Engel hızı | %70 | %100 | %130 |
| Yardımcı platform (`k`) | Var | Yok | Yok |
| Ek engel (`z`) | Yok | Yok | Var |
| Yumak'ın ipucu | 2 düşüşten sonra | 4 düşüşten sonra | Yalnızca dokununca |
| Mini görev | 2 adım | 3 adım | 4 adım |

- Karakterin hızı ve zıplaması üç seviyede aynıdır; böylece öğrendiği kontrol değişmez
- Yıldızlar ortaktır; Zor'da bitirilen bölüm haritada ayrıca altın çerçeve alır
- Aynı yerde 5 kez düşerse Yumak kolay seviyeyi nazikçe önerir, kendiliğinden değiştirmez

## 2. Teknoloji

| Katman | Araç | Görevi |
|---|---|---|
| Uygulama ve menüler | Flutter Web | Ana ekran, harita, ayarlar |
| Oyun motoru | Flame | Oyun döngüsü, sprite, çarpışma, kamera |
| Durum yönetimi | Riverpod | İlerleme, ayarlar, seçili karakter |
| Yerel kayıt | shared_preferences | İlerlemeyi tarayıcıda saklama |
| Yayın | GitHub Pages ve GitHub Actions | `main` dalına gönderilen sürümü denetleyip HTTPS adresinde yayınlama |
| Karakter üretimi | Blender ve Blender Python | Özgün 3D modelleri şeffaf PNG karelere dönüştürme |
| Görsel ve bölüm hazırlığı | Python (Pillow, pytest) | Sprite sayfası üretme, bölüm denetleme |
| Bulut (isteğe bağlı) | Supabase | Cihazlar arası kayıt |

- **Python tablette çalışmaz.** Bilgisayarda görselleri ve bölümleri hazırlar; çıktısı Flutter'ın `assets` klasörüne gider. Sunucu gerekmez.
- **Supabase ilk sürümde yoktur.** Tek oyuncu ve tek tablet için yerel kayıt yeterlidir. Tarayıcı verisi temizlenirse ilerleme silinir; buna karşı ayarlarda "yedeği indir / geri yükle" bulunur. İkinci cihaz gerekirse Supabase Faz 6'da eklenir.

## 3. Klasör yapısı

```
marti-koyu/
├── CLAUDE.md
├── PLAN.md
├── .github/workflows/pages.yml # denetim ve yayın
├── app/
│   ├── lib/
│   │   ├── main.dart
│   │   ├── game/
│   │   │   ├── tayfa_game.dart
│   │   │   ├── components/     # oyuncu, platform, kabuk, kontrol noktası
│   │   │   └── level_loader.dart
│   │   ├── screens/            # ana ekran, harita, bölüm sonu, ayarlar
│   │   ├── state/              # Riverpod sağlayıcıları
│   │   └── data/               # ilerleme deposu
│   ├── assets/{images,levels,audio}/
│   └── test/
├── tools/
│   ├── render_sprites.py      # Blender içinde çalışır
│   ├── build_sprites.py
│   ├── build_offline.py
│   ├── validate_levels.py
│   └── tests/
├── blender/                    # özgün .blend dosyaları
└── art_source/                 # Blender'dan çıkan kareler
```

## 4. Görseller

Karakterler Bölüm 1'deki tariflerden Blender'da sıfırdan modellenir. Var olan çizgi film karakterleri referans alınmaz. Zemin ve arka planda lisansı uygun paket de kullanılabilir; her dosyanın kaynağı `art_source/KAYNAKLAR.md` içine yazılır.

### Blender akışı

1. Önce yalnızca Gülce: basit, yuvarlak hatlı, düşük poligonlu model
2. İskelet ve animasyonlar: idle, run, jump, fall, happy
3. Yandan sabit ortografik kamera, tüm karakterlerde aynı ışık
4. `render_sprites.py` kareleri şeffaf 512×512 PNG olarak `art_source` içine yazar
5. Gülce tablette iyi görünürse aynı düzenle Eylül ve Yumak

### Dosya düzeni

| Tür | Ham dosya | Not |
|---|---|---|
| Karakter karesi | `gulce_run_01.png` | Şeffaf zemin, 512×512, ayaklar aynı hizada |
| Arka plan | `iskele_bg_far.png` | 3 katman: far, mid, near |
| Zemin | `iskele_tile_ground.png` | 128×128, yan yana dikişsiz |
| Nesne | `item_kabuk.png` | Şeffaf zemin, 256×256 |

Karakter başına kareler: `idle` 4, `run` 8, `jump` 2, `fall` 2, `happy` 4 = **20 kare**.

`build_sprites.py`:
1. Dosya adını, boyutu ve şeffaflığı denetler
2. Kareleri 256×256'ya küçültür
3. Her karakter için sprite sayfası ve kare bilgilerini içeren JSON üretir
4. Eksik kareleri listeler ve hata koduyla çıkar

Çizimler hazır olana kadar renkli kutularla çalışılır; kodlama görselleri beklemez.

## 5. Bölüm biçimi

Her bölüm 12 satırlık bir JSON haritasıdır. Bir kare 64 oyun birimidir.

```json
{
  "id": "1-1",
  "name": "İskelede Sabah",
  "world": "iskele",
  "character": "gulce",
  "hint": "Kenara gelince zıpla!",
  "map": [
    "........................",
    "........................",
    "........................",
    "........................",
    "........................",
    "........................",
    "........................",
    "........................",
    "............o...........",
    "......o....###......o...",
    ".S........C.....z.....F.",
    "########k.##############"
  ]
}
```

`.` boş, `#` zemin, `o` kabuk, `C` kontrol noktası, `S` başlangıç, `F` bitiş, `x` engel, `k` yalnızca Kolay'da platform, `z` yalnızca Zor'da engel

`hint` Yumak'ın ipucudur: tek kısa cümle, en fazla 60 harf.

Üç zorluk aynı haritayı kullanır; ayrı ayrı 60 bölüm çizmek gerekmez.

### Başlangıç fizik değerleri

| Ayar | Değer |
|---|---|
| Yürüme hızı | 260 birim/sn |
| Zıplama hızı | 800 birim/sn |
| Yerçekimi | 1800 birim/sn² |
| Zıplama yüksekliği | yaklaşık 178 birim (2,8 kare) |
| Zıplama mesafesi | yaklaşık 231 birim (3,6 kare) |

Buna göre bölümlerde **en geniş boşluk 3 kare, en yüksek basamak 2 kare** olur. Fizik değişirse bu sınırlar yeniden hesaplanır.

`validate_levels.py` denetimleri:
- 12 satır var ve satırlar eşit uzunlukta
- Tam bir `S`, tam bir `F`, en az bir `o` ve bir `C` var
- Bilinmeyen karakter yok
- Boşluk ve yükseklik sınırları içinde `S`'den `F`'ye ve her kabuğa ulaşılabiliyor
- Bu denetim Kolay, Orta ve Zor için ayrı ayrı geçiyor

## 6. Tablet ekranı ve kontroller

- Kamera yüksekliği sabit 768 birim; genişlik ekran oranına göre değişir (16:10 ve 4:3 desteklenir)
- Sol altta sol/sağ, sağ altta zıplama ve yetenek düğmesi
- Düğmeler en az 72 dp, aynı anda iki dokunuş çalışır
- Zıplama toleransı: kenardan ayrıldıktan sonra 0,1 sn, yere inmeden önce 0,1 sn
- Ses ve müzik ayrı ayrı kapanır
- Sekme arka plana geçince oyun ve müzik durur

### Tarayıcıya özel kurallar

- "Oyna" düğmesi tek dokunuşla tam ekranı açar, ekranı yataya kilitler ve sesi başlatır; tarayıcı bunlar için dokunuş ister
- Tablet dik tutulursa oyun durur ve "Tableti yan çevir" ekranı çıkar
- Sayfa kaydırma, iki parmakla yakınlaştırma ve uzun basma menüsü oyun alanında kapatılır
- Web manifesti `display: fullscreen` ve `orientation: landscape` olur; "Ana ekrana ekle" ile uygulama gibi açılır
- Geri tuşu oyunu kapatmaz, duraklatma menüsünü açar
- Hazır olana kadar yükleme çubuğu görünür; açılışta yalnızca gereken dünya belleğe alınır, diğerleri internetsiz oyun için arka planda indirilir
- Test boyutları: 1280×800, 1340×800, 1920×1200 ve adres çubuğu açıkken kısalan ekran

### İnternetsiz oynama

- İlk açılış internetle yapılır; dosyalar tablete indikten sonra "Artık internetsiz oynayabilirsin" yazısı çıkar
- `build_offline.py`, derlenen dosyaların listesinden sürümlü bir service worker üretir
- Derleme `flutter build web --release --no-web-resources-cdn` ile yapılır; oyun motoru dosyaları dış adresten istenmez
- Türkçe harfleri içeren yazı tipi projeye eklenir, internetten çekilmez
- Yeni sürüm oyun sırasında değil, sonraki açılışta devreye girer
- Test: tablet uçak modundayken oyun kapatılıp yeniden açılır

### Yalnızca ona özel

- İlk açılışta adını yazar; Yumak ona adıyla seslenir. Ad yalnızca tarayıcıda durur, koda yazılmaz
- Reklam, satın alma, sohbet, dış bağlantı ve izleme aracı yoktur
- Sayfaya `noindex` eklenir. Bu yalnızca arama motorlarını uzak tutar; adresi bilen açabilir. GitHub Pages sitesi depo gizli olsa da herkese açıktır; girişle korunması istenirse başka bir yayın yeri gerekir
- Yaklaşık 20 dakikada bir, bölüm sonunda kısa mola önerisi çıkar

## 7. Kayıt verisi

```json
{
  "schema_version": 1,
  "player_name": "",
  "levels": {
    "1-1": { "stars": [true, true, false], "best_time_ms": 148200, "hard_done": false }
  },
  "settings": { "difficulty": "medium", "music": true, "sfx": true }
}
```

Yıldızlar ayrı tutulur; farklı denemelerde kazanılanlar birleşir, kazanılan yıldız geri alınmaz.

### Supabase (yalnızca Faz 6)

```sql
create table public.progress (
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  level_id text not null,
  star_finish boolean not null default false,
  star_shells boolean not null default false,
  star_no_fall boolean not null default false,
  hard_done boolean not null default false,
  best_time_ms integer check (best_time_ms > 0),
  updated_at timestamptz not null default now(),
  primary key (user_id, level_id)
);

alter table public.progress enable row level security;

create policy "kendi ilerlemesi" on public.progress
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
```

- Yerel kayıt esastır; internet yokken oyun aynen çalışır
- Birleştirme: yıldızlarda ve `hard_done` alanında "biri doğruysa doğru", sürede en düşük değer
- Giriş ebeveyn hesabıyla yapılır; çocuğun adı, yaşı, fotoğrafı ve konumu buluta gönderilmez

## 8. Fazlar

Bir fazın bitiş ölçütü sağlanmadan sonrakine geçilmez.

| Faz | İş | Bitti sayılması için |
|---|---|---|
| 0. Kurulum | Flutter projesi, Flame, Riverpod, Python ortamı, CLAUDE.md | Boş oyun, GitHub Pages adresinden tabletin Chrome'unda yatay ve tam ekran açılıyor |
| 1. Hareket | Kutu karakter, zemin, kamera, dokunmatik kontrol | Zıplama tablette rahat hissettiriyor |
| 2. Bölüm | JSON yükleyici, kabuk, kontrol noktası, bitiş, denetleyici | 1-1 baştan sona oynanıyor |
| 3. İlerleme | Harita, yıldız, kilit, üç zorluk, yerel kayıt, yedek | Tarayıcı kapanıp açılınca ilerleme duruyor; 1-1 üç zorlukta da bitiyor |
| 4. Görsel, ses, internetsiz | Blender karakterleri, animasyon, arka plan, ses, service worker | Kutu kalmadı, oyun akıcı ve uçak modunda açılıyor |
| 5. Dünya 1 | 5 bölüm, Gülce'nin öğretici bölümü, dünya sonu görevi | Oyuncumuz Orta seviyede yardımsız bitiriyor ve devamını istiyor |
| 6. Bulut | Supabase girişi ve eşitleme | İki cihazda ilerleme birleşiyor |
| 7. Genişleme | Dünya 2, 3, 4 | Her dünya Faz 5 ölçütünü geçiyor |

## 9. CLAUDE.md içeriği

```markdown
# Martı Koyu Tayfası
Android tablette Chrome'da oynanan, yatay Flutter Web + Flame platform oyunu.
Oyuncu bir çocuk: metinler kısa, düğmeler büyük olmalı. Ayrıntılar PLAN.md dosyasında.

## Kurallar
- Yalnızca istenen fazı yap, sonraki faza geçme.
- Oyun mantığı app/lib/game, menüler app/lib/screens altında.
- Flame bileşenleri Supabase'e veya yerel kayda doğrudan erişmez; Riverpod üzerinden gider.
- Fizik değerleri tek dosyada, zorluk ayarları ayrı tek dosyada durur.
- Yalnızca web'i hedefle; web'de çalışmayan paket ekleme, dart:io kullanma.
- Çocuğun adını veya başka kişisel bilgisini koda ve depoya yazma.
- Reklam, izleme aracı ve dış bağlantı ekleme.
- Tüm karakter, isim, görsel ve müzikler özgün veya lisanslı olmalı.
- Ekran metinleri Türkçe, kod adları İngilizce.
- Anahtar ve şifreleri depoya ekleme.

## Her iş sonunda
- app içinde: dart format . && flutter analyze && flutter test && flutter build web --release --no-web-resources-cdn
- tools içinde: pytest
- Bölüm değiştiyse: python tools/validate_levels.py
```

## 10. Claude Code komutları

Her fazı ayrı oturumda ver, bitince commit al.

**Faz 0**
> PLAN.md dosyasını oku. Yalnızca Faz 0'ı yap. app klasöründe yalnızca web hedefli Flutter projesi oluştur, Flame ve Riverpod'un güncel uyumlu sürümlerini ekle. Bölüm 6'daki tarayıcı kurallarından tam ekran, yatay kilit, "Tableti yan çevir" ekranı ve web manifestini uygula. GitHub Pages yayın adımlarını README.md'ye yaz. Bölüm 9'daki CLAUDE.md dosyasını oluştur. Önce kısa planını göster, onayımdan sonra başla.

**Faz 1**
> PLAN.md Faz 1'i yap. Görsel kullanma, renkli kutularla çalış. Fizik değerlerini Bölüm 5'ten al ve tek dosyada topla. Zıplama toleranslarını ve çoklu dokunmayı ekle. Fizik için birim testleri yaz.

**Faz 2**
> PLAN.md Faz 2'yi yap. Önce validate_levels.py ve testlerini yaz, sonra Flame yükleyicisini. 1-1 bölümünü Bölüm 5'teki örnekten oluştur.

**Faz 3**
> PLAN.md Faz 3'ü yap. Kolay, Orta ve Zor seviyeleri Bölüm 1'deki tabloya göre ekle, varsayılan Orta olsun. Ayarlara yedek indirme ve geri yükleme koy. Yıldız birleştirme kuralı için test yaz. Bozuk veya eksik kayıt dosyasında uygulama çökmesin.

**Faz 4**
Bunu iki oturuma böl.

> PLAN.md Faz 4'ün görsel kısmını yap. Yalnızca Gülce'yi Bölüm 1'deki tarife göre Blender Python ile özgün, basit ve yuvarlak hatlı modelle; hiçbir çizgi film karakterine benzetme. render_sprites.py ile kareleri al, build_sprites.py ile işle. Önce tek bir duruş karesi göster, onayımdan sonra animasyonlara geç.

> PLAN.md Faz 4'ün ses ve internetsiz oynama kısmını yap. build_offline.py dosyasını ve testini yaz. Uçak modunda deneme adımlarını README.md'ye ekle.

**Faz 5**
> PLAN.md Faz 5'i yap. Beş bölümü zorluğu yavaş artacak şekilde tasarla, her bölümde tek yeni fikir öğret. Hepsini denetleyiciden geçir.

## 11. Riskler

| Risk | Önlem |
|---|---|
| Çizimlerin gecikmesi | Faz 4'e kadar kutularla ilerle; önce yalnızca Gülce'nin 20 karesini hazırla |
| Kapsamın büyümesi | İlk sürüm Dünya 1 ile sınırlı |
| Kontrolün kötü hissettirmesi | Faz 1'i emülatörde değil tablette onayla |
| Tarayıcıda takılma | Faz 1'den itibaren gerçek tablette ölç; arka planları gereğinden büyük tutma, `--wasm` ile normal derlemeyi karşılaştır |
| Uzun ilk açılış | Görselleri WebP yap, dünyaları ayrı ayrı yükle |
| Tarayıcı verisinin silinmesi | Yedek dosyası; gerekirse Faz 6 |
