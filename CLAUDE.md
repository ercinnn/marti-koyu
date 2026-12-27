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
