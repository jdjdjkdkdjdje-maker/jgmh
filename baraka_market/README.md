# Baraka Market — Flutter (Backendga ulangan, 2-bosqich)

Bu versiya endi mock ma'lumotlar emas, **NestJS backend API**'ga Dio orqali ulangan.

## Nima qo'shildi
- **Dio client** (`core/network/dio_client.dart`) — JWT tokenni avtomatik qo'shadi,
  401 kelsa refresh token orqali tokenni yangilab so'rovni qayta yuboradi
- **Xavfsiz saqlash** (`flutter_secure_storage`) — access/refresh tokenlar Keychain/EncryptedSharedPreferences'da
- **Repository qatlami** (`data/repositories/`) — Auth, Catalog, Cart, Favorites, Address, Order
- **Auth oqimi** — telefon raqam → OTP → login/register (`screens/auth/`)
- **Router guard** — sessiya holatiga qarab avtomatik `/login` ↔ `/home` yo'naltirish
- **WebSocket** (`order_socket_service.dart`) — buyurtma holatini real vaqtda kuzatish uchun tayyor (Socket.io)
- Barcha providerlar `FutureProvider`/`StateNotifierProvider<AsyncValue<...>>` ga o'tkazildi

## Backend manzilini sozlash
`lib/core/network/api_endpoints.dart` da default:
```
http://10.0.2.2:3000/api/v1   (Android emulyator uchun)
```
Boshqa muhit uchun ishga tushirishda o'zgartiring:
```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:3000/api/v1 \
             --dart-define=SOCKET_URL=http://192.168.1.10:3000/orders
```

## Ishga tushirish
```bash
flutter pub get
flutter run
```
Backend (`baraka_backend`) avval `docker compose up` bilan ishga tushirilgan bo'lishi kerak.

## Eslatma
- `screens/addresses/address_form_screen.dart` — soddalashtirilgan (shahar/tuman qattiq kodlangan);
  production'da `/cities` endpointidan dropdown bilan almashtiriladi.
- To'lov (Click/Payme) hali backend darajasida webhook sifatida qo'shilmagan — keyingi bosqichda amalga oshiriladi.
