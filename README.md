# IlgorUz — mobil ilova (Flutter)

[Ilgor-Uz-Backend](https://github.com/Odilov02/Ilgor-Uz-Backend) API si bilan ishlaydigan Android / iOS ilovasi.
Ma'lumotlar serverda saqlanadi — veb-sayt va mobil ilova bitta bazani ko'radi.

## Imkoniyatlar

| Bo'lim            | Nima qilish mumkin                                                            | Kimga ko'rinadi                 |
|-------------------|-------------------------------------------------------------------------------|---------------------------------|
| Asosiy            | Boshliqqa — oy ko'rsatkichlari, kassa, qarzlar; sotuvchiga — o'z savdolari    | hammaga                         |
| Savdo             | Savatcha orqali chakana savdo (chegirma, to'lov turi)                         | «Yangi savdo» ruxsati (sotuvchi) |
| Savdolar          | Cheklar va jo'natmalar tarixi, savdo tafsiloti, o'chirish                     | savdo ruxsatlari                |
| Mahsulotlar       | Narxlar, ombor qoldig'i, kam qolganlar                                        | hammaga                         |
| Hamkorlar         | Qarzlar, hisob varaqasi, to'lov qabul qilish, jo'natma, hamkor qo'shish       | «Hamkorlar» ruxsati             |
| Kassa             | Hisoblar qoldig'i, pul harakati, o'tkazma                                     | «Kassa» ruxsati                 |
| Xarajatlar        | Ro'yxat, qo'shish, tahrirlash, o'chirish                                      | «Xarajatlar» ruxsati            |
| Ishlab chiqarish  | Kunlik ishlarni yozish (ishbay / kunbay / oylik)                              | «Ishlab chiqarish» ruxsati      |
| Hodimlar          | Ish haqi qoldig'i, hisob varaqasi, pul berish                                 | «Hodimlar» ruxsati              |
| Mening hisobim    | Sotuvchining o'z ish haqi hisobi                                              | hodimga bog'langan sotuvchi     |
| Murojaatlar       | Saytdan kelgan so'rovlar: holat, izoh, o'chirish                              | «Murojaatlar» ruxsati           |
| Profil            | Ism / telefon, parol, qorong'i mavzu, server manzili, chiqish                 | hammaga                         |

Qoidalar backenddagi bilan bir xil: savdo va jo'natmani sotuvchi kiritadi (boshliq nazorat qiladi),
o'chirish — boshliq yoki «o'chirish» ruxsati bor foydalanuvchiga. Barcha tekshiruvlar serverda bajariladi;
server rad etsa, uning xabari ekranda ko'rsatiladi.

Veb-ilovadagi ba'zi bo'limlar (hisobotlar, materiallar, sayt kontenti, foydalanuvchilar, sozlamalar)
mobil ilovaga kiritilmagan — ular uchun veb-saytdan foydalaning.

## Ishga tushirish

Kerak: [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.50+ va Android Studio (Android SDK) yoki Xcode.

```bash
flutter pub get
flutter run                 # ulangan telefon yoki emulyatorda
flutter build apk           # Android uchun o'rnatish fayli (build/app/outputs/flutter-apk/)
```

### Server manzili

Telefon backendga tarmoq orqali ulanadi, shuning uchun `localhost` ishlamaydi:

- **Sukut bo'yicha** — ishlab turgan server: `https://ilgor-uz-backend.onrender.com` (hech narsa sozlash shart emas).
  Tekin hostingda server 15 daqiqa so'rovsiz qolsa uxlaydi: birinchi kirish bir daqiqagacha cho'zilishi mumkin.
- **Android emulyator + mahalliy backend** — `http://10.0.2.2:5080` (emulyatorda kompyuterning `localhost`i).
- **Haqiqiy telefon** — kompyuterning tarmoqdagi manzili, masalan `http://192.168.1.10:5080`.
  Telefon va kompyuter bitta Wi-Fi da bo'lsin, backend esa barcha manzillarda tinglasin:
  `dotnet run --project src/IlgorUz.Api --urls http://0.0.0.0:5080` (Windows xavfsizlik devorida portni oching).
- **Ishlab chiqarish** — server domeni, masalan `https://api.example.uz`.

Manzilni ilovaning o'zida o'zgartirish mumkin: kirish oynasining yuqori o'ng burchagidagi tugma yoki
Profil → «Server manzili». Yig'ish paytida boshqa sukut manzil berish: `flutter build apk --dart-define=API_URL=https://api.example.uz`.

Namuna hisoblar (backend `Seed:DemoData=true` bilan ishga tushganda): Boshliq `90 000 00 01` / `1111`,
Sotuvchi `90 000 00 02` / `2222`.

> `android/app/src/main/AndroidManifest.xml` dagi `usesCleartextTraffic="true"` ichki tarmoqda `http://` bilan
> ishlash uchun qo'yilgan. Server `https` ga o'tgach, uni olib tashlang.

## Tuzilishi

```
lib/
  main.dart, app.dart     ishga tushirish; kirish holatiga qarab kirish oynasi yoki asosiy qobiq
  core/                   api_client.dart (HTTP mijoz: tokenlar, avtomatik yangilash, xatolik xabarlari),
                          auth_controller.dart (kirish / chiqish / seansni tiklash), token_store.dart,
                          app_config.dart (server manzili, mavzu), format.dart, theme.dart
  models/                 server javoblarining Dart modellari
  data/api.dart           bo'limlar bo'yicha so'rovlar: CatalogApi, SalesApi, PartnersApi, CashApi, StaffApi...
  widgets/                umumiy vidjetlar: AsyncView (yuklash / xatolik / yangilash), forma maydonlari, kartalar
  features/               ekranlar: auth, home, dashboard, pos, sales, products, partners, cashbox,
                          expenses, production, staff, leads, profile
test/                     birlik va ekran testlari; fixtures/ — backendning namuna javoblari
```

- Kirish tokeni faqat xotirada turadi, yangilash tokeni qurilmaning himoyalangan xotirasida
  (Android Keystore / iOS Keychain) saqlanadi — ilova qayta ochilganda seans tiklanadi.
- Holat boshqaruvi — `provider`; har bir ekran o'z ma'lumotini `AsyncView` orqali yuklaydi va pastga tortib yangilanadi.

## Testlar

```bash
flutter analyze
flutter test                                   # birlik va ekran testlari (serversiz)
ILGORUZ_API=http://localhost:5080 flutter test test/live_api_test.dart   # ishlab turgan backendga qarshi
```

Oxirgi buyruq haqiqiy serverga yozadi (savdo, to'lov, xarajat yaratadi) — faqat namuna ma'lumotli bazada ishlating.

## Chiqarishdan oldin (release)

- `android/app/build.gradle.kts` da release yig'masi hozircha **debug kaliti** bilan imzolanadi. Do'konga
  yoki mijozlarga tarqatishdan oldin o'z kalitingizni yarating va `signingConfig` ni almashtiring.
- `usesCleartextTraffic` (Android) va `NSAllowsLocalNetworking` (iOS) faqat lokal tarmoqdagi `http://`
  serverga ulanish uchun yoqilgan. Server `https` da ishlasa, ularni o'chirib qo'ying.
