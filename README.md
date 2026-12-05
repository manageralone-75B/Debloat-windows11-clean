# Windows 11 Clean & Lightweight Debloat

> **English Summary:** A clean, open-source set of scripts (`autounattend.xml`, `Run-Debloat.bat`, `debloat-win11.ps1`) to install or debloat **Windows 11** on low-spec PCs—removing bloatware (Copilot, OneDrive, Edge, Xbox, Bing, etc.), disabling telemetry/animations/hibernation, and cleaning temp & leftover files safely with real-time `%` progress.

ชุดไฟล์และสคริปต์สำหรับทำ **Windows 11 แบบ Clean** ไม่มีแอพขยะ (Bloatware) ลดการทำงานเบื้องหลัง และเร่งความเร็วสำหรับเครื่องสเปคไม่แรง โดยอิงจาก **Windows 11 ISO แท้** และคำสั่งมาตรฐานของ Windows (ไม่ใช้ Windows Mod จากแหล่งที่ไม่น่าเชื่อถือ)

---

## ไฟล์ภายในโปรเจกต์

| ไฟล์ | หน้าที่ |
| :--- | :--- |
| `autounattend.xml` | ไฟล์ตั้งค่าอัตโนมัติสำหรับ **ลง Windows 11 ใหม่** (วางไว้หน้าแรกของ Flash Drive) |
| `Run-Debloat.bat` | ตัวเปิดรันแบบ **ดับเบิลคลิก** (ขอสิทธิ์ Administrator ให้อัตโนมัติ) |
| `debloat-win11.ps1` | สคริปต์ PowerShell หลักสำหรับล้างแอพขยะ, ปิดฟีเจอร์กินเครื่อง, ลบไฟล์ Temp และแสดง `%` พร้อมเวลาการทำงาน |

---

## ฟีเจอร์หลัก

### 1. ลบแอพขยะและตัวกินเครื่อง
- ถอนการติดตั้งแอพขยะ (ทั้ง Installed Apps และ Provisioned Apps สำหรับ User ใหม่) เช่น:
  `Copilot`, `OneDrive`, `Teams`, `Clipchamp`, `Bing News/Weather/Search`, `Xbox`, `Solitaire`, `Outlook (new)`, `Phone Link`, `Power Automate`, `DevHome`, `Feedback Hub`, `Get Help` ฯลฯ
- ลบเศษแคชของแอพขยะที่ตกค้างอยู่ใน `%LOCALAPPDATA%\Packages`
- ปิด **Microsoft Edge** ไม่ให้รันเบื้องหลัง, ปิด Service อัปเดต (`edgeupdate`, `edgeupdatem`) และรันตัวถอนการติดตั้ง *(ไม่ลบ WebView2 เพื่อไม่ให้แอพอื่นในระบบมีปัญหา)*
- **เก็บแอพจำเป็นไว้ครบ:** `Microsoft Store`, `Notepad`, `Paint`, `Calculator`, `Snipping Tool`, `Windows Terminal`

### 2. ปิดโฆษณาและความเป็นส่วนตัว
- ปิด Telemetry, Consumer/Sponsored Apps, Widgets และ Bing Search ใน Start Menu

### 3. Speed Boost (เหมาะกับเครื่องไม่แรง)
- ปิดแอนิเมชันหน้าต่าง (`MinAnimate`, `TaskbarAnimations`, `EnableAeroPeek`) และเอฟเฟกต์โปร่งใส (`EnableTransparency`) โดยยังคงความคมชัดของตัวหนังสือ (`FontSmoothing`) และรูปตัวอย่างไฟล์
- ลดดีเลย์เมนู (`MenuShowDelay = 50`) และ `StartupDelayInMSec = 0`
- ปิด **Game DVR** (อัดหน้าจอเบื้องหลัง) และปิด **Background Apps**
- เปิดโหมดพลังงาน **High Performance** (หากเครื่องรองรับ)
- ปิด **Hibernation** (`powercfg /hibernate off`) เพื่อคืนพื้นที่ดิสก์จากไฟล์ `hiberfil.sys`

### 4. ล้างไฟล์ Temp และไฟล์ตกค้าง
- ลบไฟล์ขยะใน `User Temp`, `Windows Temp`, `SoftwareDistribution\Download`, `CrashDumps`
- ล้าง `Delivery Optimization Cache`
- ล้างไฟล์แพตช์ Windows Update เก่าที่ถูกแทนที่แล้วด้วย `DISM /StartComponentCleanup`
- แสดง **Progress Bar (%)**, **เวลาที่ใช้**, รายการที่กำลังลบ และ **สรุปพื้นที่ว่างที่ได้คืน (MB)**

---

## วิธีใช้งาน

### แบบที่ 1: สำหรับเครื่องที่ลง Windows 11 อยู่แล้ว
1. ดาวน์โหลดไฟล์ `Run-Debloat.bat` และ `debloat-win11.ps1` มาไว้ใน **โฟลเดอร์เดียวกัน**
2. **ดับเบิลคลิก** ที่ไฟล์ `Run-Debloat.bat`
3. กด **Yes** เมื่อหน้าต่าง User Account Control (UAC) ถามสิทธิ์ Administrator
4. รอจนหน้าต่างแสดงข้อความ `[100%] เสร็จสมบูรณ์!`
5. **Restart เครื่อง 1 รอบ** เพื่อให้การตั้งค่าทั้งหมดมีผล

> **หมายเหตุ:** หาก Windows SmartScreen แจ้งเตือน *"Windows protected your PC"* ให้กด **More info** > **Run anyway**

---

### แบบที่ 2: สำหรับลง Windows 11 ใหม่ตั้งแต่ต้น (`autounattend.xml`)
1. สร้าง Flash Drive ตัวติดตั้งจาก **Windows 11 ISO แท้** ด้วยโปรแกรม **Rufus** *(ไม่ต้องติ๊กตัวเลือก Customize ของ Rufus เพื่อไม่ให้ไฟล์ทับกัน)*
2. นำไฟล์ `autounattend.xml` ไปวางไว้ที่ **หน้าแรกสุด (Root) ของ Flash Drive** (ระดับเดียวกับ `setup.exe`)
3. Boot จาก Flash Drive แล้วติดตั้งตามปกติ
   - ข้ามการเช็ค TPM 2.0, Secure Boot, RAM, CPU และ Storage
   - สร้าง Local Account ชื่อ `User` (ไม่มีรหัสผ่าน, สิทธิ์ Administrator) สามารถแก้ชื่อในแท็ก `<Name>User</Name>` ได้ก่อนติดตั้ง
   - การเลือก Edition (Home/Pro) และการแบ่ง Partition ยังคงให้ผู้ใช้เลือกเองเพื่อความปลอดภัยของข้อมูล
4. หลังเข้าหน้า Desktop แล้ว สามารถรัน `Run-Debloat.bat` ซ้ำได้หากต้องการ Speed Boost และล้างไฟล์ Temp/Edge เพิ่มเติม

---

## ข้อควรระวัง
- **OneDrive:** สคริปต์จะถอนการติดตั้งโปรแกรม OneDrive แต่ **ไม่ได้ลบโฟลเดอร์ไฟล์ส่วนตัว** (`%USERPROFILE%\OneDrive`) เพื่อป้องกันไฟล์งานสูญหาย
- **Recycle Bin:** สคริปต์ **ไม่ได้ล้างถังขยะ** ให้อัตโนมัติ
- **Hibernation:** การปิด Hibernation จะทำให้ใช้โหมด Hibernate ไม่ได้ (โหมด Sleep และ Shut down ยังใช้งานได้ตามปกติ)
- **การเปิดดูโค้ด:** แนะนำให้อ่านไฟล์ `debloat-win11.ps1` และ `Run-Debloat.bat` ก่อนรันทุกครั้ง

---

## License

This project is licensed under the [MIT License](LICENSE).
