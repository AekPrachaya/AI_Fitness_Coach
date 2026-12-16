# FormAI — AI Fitness Coach

แอปพลิเคชันมือถือ (Flutter) ที่ใช้กล้องของโทรศัพท์ตรวจจับท่าทางร่างกายแบบเรียลไทม์ด้วย Google ML Kit Pose Detection
เพื่อ **นับจำนวนครั้ง (rep)** และ **ตรวจท่าออกกำลังกาย** พร้อมแจ้งเตือนด้วยเสียงและข้อความระหว่างเล่น
แล้วบันทึกผลแต่ละเซสชันไว้ดูย้อนหลัง

รหัสโครงงาน: `68-2_28_pps-r2` (CS403 Special Projects 2, ภาคการศึกษาที่ 1/2569)

## ความสามารถหลัก

- นับครั้งและตรวจท่าของ Squat, Push-up, Deadlift และ Bicep Curl จากมุมข้อต่อ
- Squat มีโมเดลจำแนกท่า (Logistic Regression บน landmark) ตรวจหลังงอและส้นเท้ายก เพิ่มจากกฎมุมข้อต่อ
- วัดจังหวะ (tempo) ช่วงลงและช่วงขึ้นของแต่ละครั้ง
- แจ้งเตือนด้วยเสียงพูด (TTS) และเสียงสัญญาณเมื่อนับครั้ง
- สรุปผลหลังจบเซสชัน หน้า Progress แสดงประวัติและกราฟ หน้า Profile แก้ไขข้อมูลส่วนตัวได้
- โหมดข้อมูลตัวอย่าง (Demo mode) สำหรับสาธิตหน้า Home/Progress โดยไม่ต้องมีประวัติจริง
- ข้อมูลทั้งหมดเก็บในเครื่อง (Hive / SharedPreferences) ไม่มีเซิร์ฟเวอร์ ระบบล็อกอินเป็นแบบจำลองในเครื่อง

## โครงสร้างไดเรกทอรี

```
.
├── README.md
├── final_reports/                 # เล่มรายงานฉบับสมบูรณ์ (PDF) และบทคัดย่อ ไทย/อังกฤษ
├── demo/                          # ไฟล์ข้อความเก็บลิงก์วิดีโอสาธิต
├── pubspec.yaml                   # รายการ dependency ของ Flutter
├── lib/
│   ├── main.dart                  # จุดเริ่มต้นแอป (เปิด Hive, เริ่ม ProviderScope)
│   ├── app.dart                   # MaterialApp + theme + router
│   ├── core/
│   │   ├── services/              # ส่วนวิเคราะห์ท่าทาง (หัวใจของระบบ)
│   │   │   ├── pose_detection_service.dart   # เรียก ML Kit Pose Detection ทีละเฟรม
│   │   │   ├── exercise_analyzer.dart        # คลาสแม่ของตัววิเคราะห์แต่ละท่า
│   │   │   ├── analyzers/                    # Squat / Push-up / Deadlift / Bicep Curl
│   │   │   ├── form_model/                   # โมเดลจำแนกท่า Squat (น้ำหนักสร้างจาก tool/pose_eval)
│   │   │   ├── rep_counter.dart, rep_tempo.dart, movement_tracker.dart
│   │   │   ├── form_coach.dart, form_fault.dart, form_alerts.dart, form_speech.dart
│   │   │   └── landmark_smoother.dart, body_view.dart, rep_chime.dart
│   │   ├── providers/             # Riverpod providers (โปรไฟล์ผู้ใช้, ประวัติเซสชัน)
│   │   ├── router/                # เส้นทางหน้าจอ (go_router)
│   │   ├── theme/                 # สี ฟอนต์ ธีม
│   │   └── utils/                 # คำนวณมุม, ข้อมูลตัวอย่าง ฯลฯ
│   ├── features/
│   │   ├── onboarding/            # Splash, Welcome, กรอกข้อมูลส่วนตัว, ขอสิทธิ์กล้อง
│   │   ├── auth/                  # สมัคร/เข้าสู่ระบบ (จำลองในเครื่อง)
│   │   ├── home/                  # หน้าแรก
│   │   ├── workout/               # เลือกท่า, รายละเอียด, เซสชันกล้อง, สรุปผล
│   │   ├── progress/              # ประวัติและกราฟ
│   │   └── profile/               # โปรไฟล์และการตั้งค่า
│   └── shared/                    # models และ widgets ที่ใช้ร่วมกัน
├── assets/                        # ฟอนต์ รูป เสียง และข้อมูลท่า (exercises.json, workouts.json)
├── test/                          # Unit/Widget tests
├── tool/pose_eval/                # สคริปต์ Python สำหรับประเมิน threshold และเทรนโมเดลจากวิดีโอ (ไม่จำเป็นต่อการรันแอป)
├── android/  ios/                 # โปรเจกต์เนทีฟสำหรับ Android และ iOS
└── macos/ linux/ windows/ web/    # โปรเจกต์แพลตฟอร์มอื่นที่ Flutter สร้างให้ (ตรวจจับท่าไม่ทำงานบนแพลตฟอร์มเหล่านี้)
```

## ซอฟต์แวร์ที่ต้องติดตั้ง

| ซอฟต์แวร์ | เวอร์ชันที่ใช้พัฒนา | หมายเหตุ |
|---|---|---|
| Git | ล่าสุด | สำหรับ clone repository |
| Flutter SDK | 3.41.5 (stable) มาพร้อม Dart 3.11.3 | https://docs.flutter.dev/get-started/install |
| Android Studio + Android SDK | ล่าสุด | สำหรับ build ลงโทรศัพท์ Android |
| Xcode + CocoaPods | Xcode 16 ขึ้นไป | สำหรับ build ลง iPhone (ต้องใช้ macOS) |
| โทรศัพท์จริง Android หรือ iPhone | — | **ต้องใช้เครื่องจริง** ML Kit ไม่รองรับ iOS Simulator บน Apple Silicon และ emulator ไม่มีกล้องที่ใช้งานได้จริง |

ตรวจสอบว่าติดตั้งครบด้วยคำสั่ง

```bash
flutter doctor
```

## การติดตั้งและรันแอป

### 1. Clone และติดตั้ง dependency

```bash
git clone <URL ของ repository นี้>
cd <ชื่อโฟลเดอร์ที่ clone มา>
flutter pub get
```

### 2. รันบนโทรศัพท์ Android

1. เปิด **Developer options** และ **USB debugging** บนโทรศัพท์ แล้วต่อสาย USB
2. ตรวจว่าเครื่องเชื่อมต่อแล้วด้วย `flutter devices`
3. รันแอป (โหมด release จะเร็วกว่าโหมด debug มาก ซึ่งมีผลต่อความลื่นของการตรวจจับท่า)

```bash
flutter run --release
```

หรือสร้างไฟล์ติดตั้ง APK แล้วนำไปติดตั้งบนเครื่อง

```bash
flutter build apk --release
# ไฟล์อยู่ที่ build/app/outputs/flutter-apk/app-release.apk
```

### 3. รันบน iPhone (ต้องใช้ Mac)

1. ติดตั้ง pod ของ iOS

   ```bash
   cd ios && pod install && cd ..
   ```

2. เปิด `ios/Runner.xcworkspace` ด้วย Xcode → เลือก target **Runner** → แท็บ **Signing & Capabilities**
   → ติ๊ก *Automatically manage signing* และเลือก **Team** เป็น Apple ID ของตนเอง
   (ถ้า Bundle Identifier ซ้ำ ให้เปลี่ยนเป็นชื่อที่ไม่ซ้ำ เช่น `com.<ชื่อของคุณ>.formai`)
3. ต่อ iPhone ด้วยสาย เปิด **Developer Mode** (Settings → Privacy & Security → Developer Mode)
4. รันแอป

   ```bash
   flutter run --release
   ```

5. ครั้งแรกให้ไปที่ Settings → General → VPN & Device Management แล้วกด **Trust** ใบรับรองนักพัฒนาของตนเอง
   (ถ้าใช้ Apple ID แบบฟรี แอปจะใช้ได้ 7 วัน หลังจากนั้นต้องรันติดตั้งใหม่)

### 4. รันชุดทดสอบ (ไม่บังคับ)

```bash
flutter test
```

## วิธีใช้งาน

1. เปิดแอป → ผ่านหน้า Welcome แล้วกรอกข้อมูลส่วนตัว (เพศ อายุ น้ำหนัก ส่วนสูง) เป้าหมาย ระดับความฟิต และอุปกรณ์ที่มี
2. อนุญาตให้แอปใช้กล้อง แล้วสมัครสมาชิกหรือเข้าสู่ระบบ (ข้อมูลเก็บในเครื่องเท่านั้น)
3. หน้า **Workout** เลือกท่าออกกำลังกาย → ดูคำอธิบาย → กดเริ่ม
4. ตั้งโทรศัพท์ไว้กับที่ ห่างประมาณ 2–3 เมตร ให้เห็นทั้งตัวในกล้อง
   - Squat: แนะนำให้ตั้งกล้องด้านข้างหรือเฉียง ประมาณระดับสะโพก
   - ใส่เสื้อผ้าที่เห็นรูปร่างข้อต่อชัด และอยู่ในที่มีแสงเพียงพอ
5. ระหว่างเล่น แอปจะวาดโครงกระดูกบนภาพ นับครั้ง และแจ้งเตือนด้วยเสียงเมื่อท่าผิด
6. จบเซสชัน → หน้า **Summary** แสดงจำนวนครั้ง ท่าที่ถูก/ผิด จังหวะ และแคลอรีโดยประมาณ
7. ดูประวัติและพัฒนาการได้ที่หน้า **Progress** และแก้ไขข้อมูลหรือเปิด/ปิด Demo mode ได้ที่หน้า **Profile**

## เครื่องมือประเมินผล (ไม่จำเป็นต่อการใช้งานแอป)

โฟลเดอร์ `tool/pose_eval/` เป็นสคริปต์ Python 3.12 ที่ใช้วัดและปรับ threshold จากวิดีโอที่บันทึกไว้
และเทรน/ส่งออกโมเดลจำแนกท่า Squat ไปยัง `lib/core/services/form_model/` รายละเอียดอยู่ใน
[`tool/pose_eval/README.md`](tool/pose_eval/README.md)
วิดีโอและข้อมูลผู้เข้าร่วมทดลองไม่ได้รวมอยู่ใน repository นี้ เพื่อปกป้องข้อมูลส่วนบุคคล

## ข้อจำกัด

- การตรวจจับท่าทำงานเฉพาะบน Android และ iOS (เครื่องจริง) เท่านั้น
- ผลการตรวจขึ้นกับมุมกล้อง แสง และเสื้อผ้า เพราะใช้ภาพ 2 มิติจากกล้องตัวเดียว
- ไม่มีระบบเซิร์ฟเวอร์ ข้อมูลผู้ใช้และประวัติอยู่ในเครื่องเท่านั้น ลบแอปแล้วข้อมูลหายทั้งหมด
