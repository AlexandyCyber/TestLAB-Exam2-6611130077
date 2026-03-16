===============================================
     PERFUME COLLECTION - คู่มือการใช้งาน
===============================================

1. เกี่ยวกับแอป
----------------
Perfume Collection คือแอปพลิเคชันสำหรับจัดการคอลเลกชันน้ำหอมส่วนตัว
พัฒนาด้วย Flutter + Clean Architecture + BLoC Pattern

ฟีเจอร์หลัก:
• บันทึกและจัดการน้ำหอมในคอลเลกชัน
• AI วิเคราะห์รูปภาพน้ำหอมอัตโนมัติ (แบรนด์, โทนกลิ่น)
• AI สร้างคำอธิบายน้ำหอม
• นำเข้าข้อมูลจาก JSON/CSV
• รองรับ Windows และ Web


2. การติดตั้งและรันแอป
------------------------

2.1 ความต้องการระบบ:
    - Flutter SDK 3.10.0 ขึ้นไป
    - Dart SDK 3.10.0 ขึ้นไป
    - Visual Studio 2022 (สำหรับ Windows Desktop)

2.2 ติดตั้ง dependencies:
    flutter pub get

2.3 รันแอบบน Windows:
    flutter run -d windows

2.4 รันแอปบน Web:
    flutter run -d chrome
    หรือ
    flutter run -d edge


3. การใช้งานแอป
----------------

3.1 หน้าหลัก (รายการน้ำหอม)
    - แสดงรายการน้ำหอมทั้งหมด
    - แตะที่รายการเพื่อดูรายละเอียด
    - กดไอคอนถังขยะเพื่อลบ
    - กดปุ่ม + เพื่อเพิ่มน้ำหอมใหม่

3.2 เพิ่มน้ำหอมใหม่
    1. กดปุ่ม + ที่มุมขวาล่าง
    2. กรอกข้อมูล:
       • ชื่อน้ำหอม (จำเป็น)
       • แบรนด์ (จำเป็น)
       • ขนาด (ml) (จำเป็น)
       • โทนกลิ่น (เช่น ดอกไม้, ผลไม้, วนิลา)
       • รายละเอียด
    3. เลือกรูปภาพ (ถ้ามี)
    4. กด "บันทึก"

3.3 ใช้ AI วิเคราะห์รูปภาพ (สำหรับ Windows)
    1. ที่หน้าเพิ่มน้ำหอม กด "วิเคราะห์รูปด้วย AI"
    2. เลือกรูปภาพน้ำหอมจากเครื่อง
    3. AI จะวิเคราะห์และกรอกข้อมูลอัตโนมัติ:
       • ชื่อน้ำหอม
       • แบรนด์
       • โทนกลิ่น
       • รายละเอียด
    4. ตรวจสอบและแก้ไขข้อมูลตามต้องการ
    5. กด "บันทึก"

    หมายเหตุ: บน Web จะให้ใส่ URL รูปภาพแทน

3.4 ใช้ AI สร้างคำอธิบาย
    1. กรอกชื่อน้ำหอมและแบรนด์
    2. กด "สร้างคำอธิบายด้วย AI"
    3. AI จะสร้างคำอธิบายอัตโนมัติ
    4. แก้ไขหรือใช้งานได้ทันที

3.5 นำเข้าข้อมูล
    1. ที่หน้าหลัก กดปุ่ม "นำเข้า" (มุมขวาบน)
    2. เลือกไฟล์ JSON หรือ CSV
    3. ระบบจะนำเข้าข้อมูลทั้งหมด


4. รูปแบบไฟล์นำเข้า
--------------------

4.1 JSON Format:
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

4.2 CSV Format:
id,name,brand,volumeMl,scentNotes,description,imagePath
1,Miss Dior,Dior,100,"ดอกพีโอนี่ กุหลาบ","น้ำหอมกลิ่นหอมสดชื่น",


5. โครงสร้างโปรเจกต์
---------------------

lib/
├── core/                     # Core components
│   ├── di/                   # Dependency Injection
│   ├── errors/               # Error handling
│   ├── network/              # Dio client
│   └── routes/               # Auto Route
├── features/
│   └── hardware_stash/       # Perfume feature
│       ├── data/
│       │   ├── datasources/  # Local & Remote
│       │   ├── models/       # Data models
│       │   └── repositories/ # Repository impl
│       ├── domain/
│       │   ├── entities/       # Perfume entity
│       │   ├── repositories/ # Repository interfaces
│       │   └── usecases/       # Use cases
│       └── presentation/
│           ├── bloc/         # BLoC state management
│           ├── pages/        # UI pages
│           └── widgets/        # UI components
└── main.dart                 # Entry point


6. การ Build ไฟล์ EXE (Windows)
--------------------------------

6.1 Build โหมด Release:
    flutter build windows --release

6.2 ไฟล์ EXE จะอยู่ที่:
    build/windows/x64/runner/Release/flutter_test1.exe

6.3 แจกจ่าย: คัดลอกโฟลเดอร์ Release ทั้งหมด


7. ข้อควรระวัง
----------------

• บน Web ไม่สามารถเลือกไฟล์รูปภาพได้ ให้ใช้ URL แทน
• AI วิเคราะห์รูปใช้ Groq API (ต้องเชื่อมต่อ Internet)
• ข้อมูลจัดเก็บใน Hive (Windows) หรือ LocalStorage (Web)


8. การแก้ปัญหาเบื้องต้น
------------------------

8.1 แอปไม่รัน (SDK version error):
    - ตรวจสอบ Flutter SDK >= 3.10.0
    - หรือแก้ pubspec.yaml: sdk: ^3.10.0

8.2 Build Windows ไม่ได้:
    - ติดตั้ง Visual Studio 2022 + "Desktop development with C++"
    - ลบ build/ แล้วรันใหม่

8.3 Dependencies มีปัญหา:
    flutter clean
    flutter pub get


9. ติดต่อและสนับสนุน
----------------------
พัฒนาโดย: [ชื่อผู้พัฒนา]
อีเมล: [email@example.com]
GitHub: [github.com/username]

===============================================
          ขอบคุณที่ใช้ Perfume Collection!
===============================================
