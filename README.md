# 🌸 Perfume Collection

แอปพลิเคชันจัดการคอลเลกชันน้ำหอมส่วนตัว พร้อม AI วิเคราะห์รูปภาพ

![Flutter](https://img.shields.io/badge/Flutter-3.10+-blue.svg)
![Dart](https://img.shields.io/badge/Dart-3.10+-blue.svg)
![License](https://img.shields.io/badge/License-MIT-green.svg)

---

## ✨ ฟีเจอร์หลัก

- 📱 **จัดการน้ำหอม** - บันทึกและจัดการคอลเลกชันน้ำหอมส่วนตัว
- 🤖 **AI วิเคราะห์รูป** - วิเคราะห์ขวดน้ำหอมจากรูปภาพ (แบรนด์, โทนกลิ่น)
- 📝 **AI สร้างคำอธิบาย** - สร้างคำอธิบายน้ำหอมอัตโนมัติ
- 📥 **นำเข้าข้อมูล** - รองรับ JSON และ CSV
- 💻 **รองรับ Windows & Web** - ใช้งานได้ทั้งบน Desktop และ Browser

---

## 🚀 การติดตั้ง

### ความต้องการระบบ

- Flutter SDK 3.10.0 ขึ้นไป
- Dart SDK 3.10.0 ขึ้นไป
- Visual Studio 2022 (สำหรับ Windows Desktop) - เลือก "Desktop development with C++"

### 1. โคลนโปรเจกต์

```bash
git clone https://github.com/yourusername/perfume-collection.git
cd perfume-collection
```

### 2. ติดตั้ง Dependencies

```bash
flutter pub get
```

### 3. ตั้งค่า Environment Variables

1. สร้างไฟล์ `.env` จาก `.env.example`:
```bash
cp .env.example .env
```

2. แก้ไขไฟล์ `.env` และใส่ Groq API Key:
```
GROQ_API_KEY=your_groq_api_key_here
```

3. สร้าง API Key ได้ที่: https://console.groq.com/keys

**⚠️ สำคัญ:** ไฟล์ `.env` จะถูก ignore โดย Git และไม่ถูกอัปโหลดไป GitHub

---

## ▶️ การรันแอป

### บน Windows
```bash
flutter run -d windows
```

### บน Web (Chrome)
```bash
flutter run -d chrome
```

### บน Web (Edge)
```bash
flutter run -d edge
```

---

## 📖 วิธีใช้งาน

### 1. หน้าหลัก (รายการน้ำหอม)
- แสดงรายการน้ำหอมทั้งหมดในคอลเลกชัน
- แตะที่รายการเพื่อดูรายละเอียด
- กดไอคอน 🗑️ เพื่อลบรายการ
- กดปุ่ม ➕ เพื่อเพิ่มน้ำหอมใหม่

### 2. เพิ่มน้ำหอมใหม่
1. กดปุ่ม ➕ ที่มุมขวาล่าง
2. กรอกข้อมูลที่จำเป็น:
   - ชื่อน้ำหอม
   - แบรนด์
   - ขนาด (ml)
   - โทนกลิ่น (เช่น ดอกไม้, ผลไม้, วนิลา)
   - รายละเอียด
3. เลือกรูปภาพ (ถ้ามี)
4. กด "บันทึก"

### 3. ใช้ AI วิเคราะห์รูปภาพ 💡
> สำหรับ Windows Desktop เท่านั้น

1. ที่หน้าเพิ่มน้ำหอม กด "🔍 วิเคราะห์รูปด้วย AI"
2. เลือกรูปภาพน้ำหอมจากเครื่อง
3. AI จะวิเคราะห์และกรอกข้อมูลอัตโนมัติ:
   - ชื่อน้ำหอม
   - แบรนด์
   - โทนกลิ่น
   - รายละเอียด
4. ตรวจสอบและแก้ไขข้อมูลตามต้องการ
5. กด "บันทึก"

> **หมายเหตุ:** บน Web จะให้ใส่ URL รูปภาพแทน

### 4. ใช้ AI สร้างคำอธิบาย ✨
1. กรอกชื่อน้ำหอมและแบรนด์
2. กด "✨ สร้างคำอธิบายด้วย AI"
3. AI จะสร้างคำอธิบายอัตโนมัติ
4. แก้ไขหรือใช้งานได้ทันที

### 5. นำเข้าข้อมูล 📥
1. ที่หน้าหลัก กดปุ่ม "📥 นำเข้า" (มุมขวาบน)
2. เลือกไฟล์ JSON หรือ CSV
3. ระบบจะนำเข้าข้อมูลทั้งหมด

---

## 📄 รูปแบบไฟล์นำเข้า

### JSON Format
```json
[
  {
    "id": "1",
    "name": "Miss Dior",
    "brand": "Dior",
    "volumeMl": 100,
    "scentNotes": "ดอกพีโอนี่ กุหลาบ",
    "description": "น้ำหอมกลิ่นหอมสดชื่น",
    "imagePath": "path/to/image.jpg",
    "createdAt": "2024-01-01T00:00:00.000",
    "updatedAt": "2024-01-01T00:00:00.000"
  }
]
```

### CSV Format
```csv
id,name,brand,volumeMl,scentNotes,description,imagePath
1,Miss Dior,Dior,100,"ดอกพีโอนี่ กุหลาบ","น้ำหอมกลิ่นหอมสดชื่น",
```

---

## 🏗️ Architecture ที่ใช้

โปรเจกต์นี้ใช้ **Clean Architecture** แบ่งเป็น 3 ชั้นหลัก:

### 1. Domain Layer (Core Business Logic)
- **Entities:** `Perfume` - โมเดลข้อมูลหลัก
- **Repositories (Interfaces):** กำหนด contract สำหรับ data operations
- **Use Cases:** Business logic แยกตาม feature (GetPerfumes, AddPerfume, etc.)

### 2. Data Layer (Data Access)
- **Models:** Data transfer objects สำหรับ JSON/Database
- **Repositories (Implementation):** จัดการ local (SQLite/Hive) และ remote (Dio/Groq API)
- **Data Sources:** 
  - Local: Hive (Windows/Web), SQLite (Desktop)
  - Remote: Groq AI API

### 3. Presentation Layer (UI)
- **BLoC Pattern:** State management ด้วย flutter_bloc
- **Pages:** UI Screens (PerfumeListPage, PerfumeFormPage, etc.)
- **Widgets:** Reusable UI components

### Dependency Flow
```
Presentation → Use Cases → Repository Interface → Data Implementation
                                    ↓
                              Local / Remote
```

### โครงสร้างโปรเจกต์

```
lib/
├── core/                     # Core components
│   ├── di/                   # Dependency Injection (GetIt)
│   ├── errors/               # Error handling
│   ├── network/              # Dio HTTP client
│   └── routes/               # Auto Route navigation
├── features/
│   └── hardware_stash/       # Perfume feature module
│       ├── data/
│       │   ├── datasources/  # Local (Hive) & Remote (Groq API)
│       │   ├── models/       # Data models
│       │   └── repositories/ # Repository implementations
│       ├── domain/
│       │   ├── entities/     # Perfume entity
│       │   ├── repositories/ # Repository interfaces
│       │   └── usecases/     # Use cases
│       └── presentation/
│           ├── bloc/         # BLoC state management
│           ├── pages/        # UI pages
│           └── widgets/      # UI components
└── main.dart                 # Entry point
```

---

## 📦 Build ไฟล์ EXE (Windows)

### Build Release
```bash
flutter build windows --release
```

### ไฟล์ที่ได้
```
build/windows/x64/runner/Release/flutter_test1.exe
```

### แจกจ่าย
คัดลอกโฟลเดอร์ `Release` ทั้งหมดไปยังเครื่องผู้ใช้

---

## ⚠️ ข้อควรระวัง

- 🔗 **Web:** ไม่สามารถเลือกไฟล์รูปภาพได้ ให้ใช้ URL แทน
- 🌐 **Internet:** AI วิเคราะห์รูปต้องเชื่อมต่อ Internet (ใช้ Groq API)
- 💾 **Storage:** ข้อมูลจัดเก็บใน Hive (Windows) หรือ LocalStorage (Web)

---

## 🔧 การแก้ปัญหาเบื้องต้น

### แอปไม่รัน (SDK version error)
```bash
# ตรวจสอบ Flutter version
flutter --version

# แก้ไขใน pubspec.yaml
environment:
  sdk: ^3.10.0
```

### Build Windows ไม่ได้
- ติดตั้ง Visual Studio 2022 พร้อม "Desktop development with C++"
- ลบ build cache แล้วรันใหม่:
```bash
flutter clean
flutter pub get
flutter run -d windows
```

### Dependencies มีปัญหา
```bash
flutter clean
flutter pub get
```

---

## 🛠️ เทคโนโลยีที่ใช้

| Technology | Purpose |
|------------|---------|
| Flutter | UI Framework |
| Dart | Programming Language |
| BLoC Pattern | State Management |
| GetIt | Dependency Injection |
| Hive | Local Database |
| Dio | HTTP Client |
| Groq API | AI Analysis |
| Auto Route | Navigation |

---

## 👨‍💻 การพัฒนา

### รัน Unit Tests
```bash
flutter test
```

### Build Web
```bash
flutter build web --release
```

---

## 📞 ติดต่อและสนับสนุน

- **พัฒนาโดย:** [ชื่อผู้พัฒนา]
- **อีเมล:** [email@example.com]
- **GitHub:** [github.com/username]

---

## 📝 License

MIT License - ดูรายละเอียดใน [LICENSE](LICENSE)

---

<p align="center">🌸 ขอบคุณที่ใช้ Perfume Collection! 🌸</p>
