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

## Denetim ve derleme

```powershell
cd C:\dev\marti-koyu\app
dart format .
flutter analyze
flutter test
flutter build web --release --no-web-resources-cdn
cd ..\tools
.\.venv\Scripts\python.exe -m pytest
```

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
