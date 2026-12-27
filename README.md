# Martı Koyu Tayfası

Android tablette, Chrome'da oynanan yatay platform oyunu. Plan: [PLAN.md](PLAN.md)

## İlk kurulum

```powershell
cd C:\dev\marti-koyu\app
flutter pub get
cd ..\tools
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
```

## Bilgisayarda deneme

```powershell
cd C:\dev\marti-koyu\app
flutter run -d chrome
```

Bilgisayarda ok tuşları yürütür, boşluk zıplatır. Adresin sonuna `?fps=1`
eklenirse saniyedeki kare sayısı görünür.

## Denetim ve derleme

```powershell
cd C:\dev\marti-koyu\app
dart format .
flutter analyze
flutter test
flutter build web --release --no-web-resources-cdn
cd ..\tools
.\.venv\Scripts\python.exe -m pytest
.\.venv\Scripts\python.exe validate_levels.py
```

Bölümler `app/assets/levels` içindedir. Denetleyici zıplama değerlerini
`app/lib/game/physics.dart` dosyasından okur ve her bölümün Kolay, Orta ve Zor
seviyelerde bitirilebildiğini, bütün kabukların alınabildiğini denetler.

## Karakter çizimleri

Karakterler `tools/characters` içinde kodla modellenir. Görünümü veya hareketi
değiştirdikten sonra kareleri yeniden al ve oyunun kullandığı sayfaya diz:

```powershell
cd C:\dev\marti-koyu
& "C:\Program Files\Blender Foundation\Blender 4.2\blender.exe" --background --factory-startup --python-exit-code 1 --python tools/render_sprites.py -- gulce
.\tools\.venv\Scripts\python.exe tools\build_sprites.py
```

`gulce` sözcüğünden sonra `run` gibi bir hareket adı yazılırsa yalnızca o çizilir.
`blender/gulce.blend` bakmak içindir; oradaki değişiklikler oyuna geçmez.

## GitHub Pages'te yayınlama

`main` dalına her gönderimde `.github/workflows/pages.yml` çalışır: testleri yapar,
oyunu derler ve yayınlar. Test geçmezse yeni sürüm yayınlanmaz.

İlk yayın:

1. GitHub'da boş bir depo aç (README ekleme). Ücretsiz hesapta Pages için depo
   herkese açık olmalıdır. Depo adı adreste görünür; çocuğun adını kullanma.
2. Depoda **Settings** > **Pages** > **Build and deployment** > **Source** altında
   **GitHub Actions** seç.
3. Projeyi gönder:

   ```powershell
   cd C:\dev\marti-koyu
   git remote add origin https://github.com/<kullanıcı>/<depo>.git
   git push -u origin main
   ```

4. **Actions** sekmesinde işlem yeşil olunca adres `https://<kullanıcı>.github.io/<depo>/` olur.

Yeni sürüm: commit al ve `git push` yap.

## Tablette Faz 0 kontrolü

Tam ekran ve yatay kilit yalnızca HTTPS adresinde denenmelidir.

- [ ] Adres tabletin Chrome'unda açılıyor
- [ ] "Oyna" tam ekranı açıyor ve ekran yatay kalıyor
- [ ] Ana ekranda tablet dik tutulunca "Tableti yan çevir" çıkıyor
- [ ] Yan çevrilince oyun kaldığı yerden sürüyor
- [ ] Chrome menüsünden "Ana ekrana ekle" ile yatay ve tam ekran açılıyor

## Tablette Faz 1 kontrolü

- [ ] Sağa basılı tutarken zıplanabiliyor
- [ ] Başparmak kaldırılmadan sağdan sola kaydırılınca karakter dönüyor
- [ ] Düğmeye uzun basınca menü çıkmıyor, sayfa kaymıyor
- [ ] 1, 2 ve 3 karelik boşluklar rahat geçiliyor
- [ ] `?fps=1` ile oyun akıcı (60'a yakın)
- [ ] Zıplama rahat hissettiriyor

## Tablette Faz 2 kontrolü

- [ ] Kabuklar toplanıyor ve sağ üstteki sayaç artıyor
- [ ] Bayrağa değdikten sonra düşünce bayraktan devam ediliyor
- [ ] Fenere varınca "Bölüm bitti!" çıkıyor, "Tekrar oyna" bölümü baştan başlatıyor

## Tablette Faz 3 kontrolü

- [ ] İlk açılışta ad ve zorluk soruluyor, klavye açılınca kutu görünür kalıyor
- [ ] Bölüm bitince yıldızlar haritada görünüyor
- [ ] Chrome tamamen kapatılıp açılınca ad ve yıldızlar duruyor
- [ ] 1-1 Kolay, Orta ve Zor'da bitiyor; Zor'dan sonra bölüm altın çerçeveli
- [ ] Ayarlardan yedek iniyor ve geri yüklenebiliyor

## Tablette Faz 4 kontrolü

- [ ] Gülce net görünüyor; koşma, zıplama ve sevinme akıcı
- [ ] `?fps=1` ile sayı hâlâ 60'a yakın
