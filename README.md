# Diamond Fit & Beauty Center

Modern ve şık bir **Pilates & Spor Salonu Yönetim Uygulaması**. Flutter ile geliştirilmiştir ve Android platformu için optimize edilmiştir.

## Özellikler

### 1. Kullanıcı Yönetimi
- ✅ Kullanıcı girişi ve kayıt sistemi
- ✅ Firebase Authentication entegrasyonu
- ✅ Multi-user desteği (aynı cihazda farklı kullanıcılar)
- ✅ Rol bazlı yetkilendirme (Admin, Staff)

### 2. Müşteri Yönetimi
- ✅ Müşteri kayıt ve düzenleme
- ✅ Temel bilgiler: Ad-Soyad, TC, Telefon, Email, Cinsiyet
- ✅ Adres ve doğum tarihi bilgileri
- ✅ Müşteri durumu takibi (Aktif, Pasif, Askıda)
- ✅ Müşteri arama ve filtreleme
- ✅ Detaylı müşteri profili

### 3. Seans Planlama
- ✅ Haftalık seans planı oluşturma
- ✅ Günlük ve saatlik seans yönetimi
- ✅ Seans durumu takibi
- ✅ Spontane seans ekleme

### 4. Ödeme Yönetimi
- ✅ Ödeme planı oluşturma
- ✅ Ödeme durumu takibi (Ödendi/Ödenmedi)
- ✅ Vade tarihi takibi
- ✅ Gecikmiş ödeme bildirimleri
- ✅ Ödeme yöntemi kayıtları (Nakit, Kredi Kartı, Havale)
- ✅ Müşteri bazlı ödeme geçmişi

### 5. Yoklama Sistemi
- ✅ Günlük yoklama takibi
- ✅ Geldi/Gelmedi işaretleme
- ✅ Planlanan seanslar görüntüleme
- ✅ Yoklama istatistikleri

### 6. Takvim
- ✅ Aylık takvim görünümü
- ✅ Günlük seans listesi
- ✅ Seans durumu görselleştirme
- ✅ Tarih bazlı filtreleme

### 7. Raporlama
- ✅ Bekleyen ödemeler raporu
- ✅ Aylık gelir raporu
- ✅ Kar-zarar analizi
- ✅ Grafiksel veri gösterimi
- ✅ Son 6 ay gelir trendi

## Teknoloji Stack

- **Framework:** Flutter 3.0+
- **Dil:** Dart
- **State Management:** Provider
- **Backend:** Firebase
  - Firebase Authentication
  - Cloud Firestore
- **UI Components:**
  - Material Design 3
  - Google Fonts (Poppins)
  - Custom Theme
- **Charts:** FL Chart
- **Calendar:** Table Calendar
- **Input Formatting:** Mask Text Input Formatter

## Proje Yapısı

```
lib/
├── core/
│   ├── constants/      # Uygulama sabitleri
│   ├── theme/          # Tema ve stil tanımlamaları
│   ├── utils/          # Yardımcı fonksiyonlar
│   └── routes/         # Route tanımlamaları
├── data/
│   ├── models/         # Data modelleri
│   ├── repositories/   # Repository katmanı
│   └── services/       # Servis katmanı (Firebase)
├── domain/
│   ├── entities/       # Domain entities
│   └── usecases/       # Business logic
└── presentation/
    ├── screens/        # Ekranlar
    └── widgets/        # Reusable widget'lar
```

## Kurulum

### Gereksinimler
- Flutter SDK 3.0 veya üzeri
- Dart 3.0 veya üzeri
- Android Studio / VS Code
- Firebase projesi

### Adımlar

1. **Repository'yi klonlayın**
```bash
git clone <repository-url>
cd diamond
```

2. **Bağımlılıkları yükleyin**
```bash
flutter pub get
```

3. **Firebase Yapılandırması**
```bash
# FlutterFire CLI kurulumu
dart pub global activate flutterfire_cli

# Firebase projesi yapılandırması
flutterfire configure
```

4. **Uygulamayı çalıştırın**
```bash
flutter run
```

## Firebase Yapılandırması

### Firestore Collections

1. **users**
   - id (auto)
   - email
   - fullName
   - phoneNumber
   - role
   - createdAt
   - updatedAt

2. **customers**
   - id (auto)
   - firstName
   - lastName
   - tcNumber
   - phoneNumber
   - email
   - gender
   - address
   - birthDate
   - registrationDate
   - status
   - notes

3. **sessions**
   - id (auto)
   - customerId
   - startDate
   - endDate
   - weeklySessions
   - totalSessions
   - status
   - notes

4. **payments**
   - id (auto)
   - customerId
   - sessionPlanId
   - amount
   - dueDate
   - paidDate
   - status
   - paymentMethod
   - notes

5. **attendance**
   - id (auto)
   - customerId
   - sessionPlanId
   - scheduledDate
   - actualDate
   - status
   - notes

### Firestore Security Rules (Öneri)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null;
    }

    match /customers/{customerId} {
      allow read, write: if request.auth != null;
    }

    match /payments/{paymentId} {
      allow read, write: if request.auth != null;
    }

    match /attendance/{attendanceId} {
      allow read, write: if request.auth != null;
    }

    match /sessions/{sessionId} {
      allow read, write: if request.auth != null;
    }
  }
}
```

## Renk Paleti

- **Primary:** #6C63FF (Mor)
- **Secondary:** #4CAF50 (Yeşil)
- **Accent:** #FF6B6B (Kırmızı)
- **Background:** #F8F9FA (Açık Gri)
- **Surface:** #FFFFFF (Beyaz)
- **Error:** #D32F2F (Kırmızı)

## Ekran Görüntüleri

(Firebase yapılandırması tamamlandıktan sonra ekran görüntüleri eklenecek)

## Yapılacaklar (Future Updates)

- [ ] Push notification desteği
- [ ] Excel/PDF export özelliği
- [ ] SMS entegrasyonu (hatırlatma)
- [ ] QR kod ile check-in
- [ ] Müşteri mobil uygulaması
- [ ] iOS desteği
- [ ] Dark mode
- [ ] Çoklu dil desteği

## Lisans

Bu proje Diamond Fit & Beauty Center için özel olarak geliştirilmiştir.

## İletişim

Sorular ve öneriler için: [info@diamondfit.com](mailto:info@diamondfit.com)
