# Mini Katalog

Flutter ile hazırlanmış, ürün listeleme ve detay akışını gösteren eğitim uygulaması. Katalog verisi uygulama içindeki JSON dosyasından yüklenir; arama, kategori filtreleme, sayfa navigasyonu ve yerel sepet sayacı içerir.

**Kaynak kod:** https://github.com/Ethemkizilyer/software-persona-20-mini-katalog  
**Flutter:** 3.50.1 · **Dart:** 3.14

## Çalıştırma

```bash
flutter pub get
flutter run
```

Doğrulama:

```bash
flutter analyze
flutter test
flutter build apk
```

## Ekran görüntüleri

| Ekran | Dosya |
|---|---|
| Ana sayfa ve öne çıkan katalog | [`screenshots/01-ana-sayfa.png`](screenshots/01-ana-sayfa.png) |
| Ürün listesi | [`screenshots/02-urun-listesi.png`](screenshots/02-urun-listesi.png) |
| Ürün detayı | [`screenshots/03-urun-detayi.png`](screenshots/03-urun-detayi.png) |

Görüntüler Android emülatörde çalışan uygulamadan alınmıştır. `mini-katalog-web.png` ayrıca mobil boyutlu web önizlemesidir.

## Yapı

- `assets/products.json` ve `assets/images/`: çevrimdışı demo kataloğu ve görseller
- `lib/models/product.dart`: JSON dönüştürme ve ürün modeli
- `lib/screens/product_detail_page.dart`: ürün detay sayfası
- `lib/main.dart`: katalog, filtreler, navigasyon ve sepet durumu
- `test/widget_test.dart`: ürün yükleme ve detay ekranı widget testi

Üçüncü taraf Flutter paketi kullanılmaz. Sepet yalnızca uygulama içi bir simülasyondur; ödeme veya sunucu entegrasyonu içermez.
