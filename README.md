# Mini Katalog

Flutter/Dart egitim projesi: JSON verisini model sinifina donusturur, urunleri `GridView` ile listeler, arama/kategori filtreleri sunar ve secilen urunu Navigator argument'iyle detay ekranina tasir. Sepet sayaci `setState` ile guncellenen bir egitim simulasyonudur; odeme veya backend baglantisi yoktur.

## Gereksinimler

- Flutter SDK (proje `pubspec.yaml` icinde belirtilen Dart SDK araligini kullanir)
- Android Studio ve Android Emulator ya da fiziksel Android cihaz
- VS Code veya Android Studio

## Calistirma

```bash
flutter pub get
flutter run
```

Testler: `flutter test`; analiz: `flutter analyze`. Uygulama yalnizca Flutter'in temel `material.dart` widget'larini kullanir, ucuncu taraf paket bagimliligi yoktur.

## Proje yapisi

- `assets/products.json` - egitim amacli yerel urun verisi
- `assets/images/` - uygulamayla gelen yerel katalog gorselleri
- `lib/models/product.dart` - `fromJson` / `toJson` veri modeli
- `lib/screens/product_detail_page.dart` - urun detay sayfasi
- `lib/main.dart` - katalog, filtreler, `GridView` ve sepet state'i

Yerel JSON, egitim sirasinda dis demo servisi kullanilamadiginda uygulamanin cevrimdisi calismasini saglar. Yonergede gecen demo kaynaklari (wantapi, Fake Store API, DummyJSON) gercek e-ticaret altyapisi degildir; bu proje varsayilan olarak onlara baglanmaz.
