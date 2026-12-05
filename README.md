# GTA V Mobile — Samsung Galaxy S23 Ultra Optimized Edition (`v1.61.1`)

نوسخەی پەرەپێدراو و تایبەتکراوی **GTA V Android Port (`com.thegwchr.fuzzy` v1.61.1)** بۆ یاریکردنی مۆبایل و بەتایبەتی بۆ **Samsung Galaxy S23 Ultra** (`Snapdragon 8 Gen 2 for Galaxy SM8550-AC`، گرافیکی `Adreno 740`، ڕامی `8GB / 12GB LPDDR5X`، بیرگەی خێرای `UFS 4.0` و شاشەی `120Hz LTPO Dynamic AMOLED 2X`).

---

## کورتەی گۆڕانکاری و باشترکردنەکان (بە کوردی)

1. **ماتۆڕی ڕاستەوخۆی ARM64 (`libs23ultra_opt.so`) بۆ Snapdragon 8 Gen 2 & Adreno 740**
   - ناسینەوەی خۆکارانەی مۆدێلی **Galaxy S23 Ultra** (`SM-S918B / U / U1 / W / N / 0`، بۆردی `kalama`، چیپسێتی `SM8550-AC` و `Adreno 740`).
   - **Adreno 740 KGSL GPU Boost**: کردنەوەی `/dev/kgsl-3d0` لە کاتی یاریکردندا بۆ ڕێگریکردن لە دابەزینی خێرایی GPU لە کاتی شۆفێری خێرا لە ناو شار و سێبەرە قورسەکاندا، و داخستنی خۆکارانە لە کاتی چوونە باکگراوند بۆ پاراستنی پاتری و گەرمی.
   - **Smart 8-Core Thread Pinning**: دابەشکردنی زیرەکانەی سرێدەکانی یاری (`Render / RAGE Main / Vulkan Worker`) لەسەر ناوکە بەهێزەکانی **Cortex-X3 (`3.36GHz`) + Cortex-A715/A710**، و ناردنی سرێدە لاوەکییەکان (`Audio / Telemetry / File Watcher`) بۆ ناوکە کەم‌وزەکانی **Cortex-A510**.

2. **گواستنەوەی Shader Cache بۆ بیرگەی ناوەکی خێرای UFS 4.0 (`No-FUSE Stutter Fix`)**
   - لە نوسخە بنەڕەتییەکەدا، هەموو فایلەکانی Vulkan Pipeline Cache دەخرانە سەر `/sdcard/Android/data/...` کە لە ئەندرۆید ١١ تا ١٦ بە ناو چینی خاوی FUSE تێدەپەڕێت و دەبێتە هۆی وەستانی کتوپڕ (Frame-time spikes).
   - ئێستا فۆڵدەری `shader-cache` ڕاستەوخۆ دەبەسترێتەوە بە بیرگەی ناوەکی خێرای **UFS 4.0** (`no_backup/ufs4_shader_cache`) لەگەڵ گواستنەوەی خۆکارانەی کاشە کۆنەکان، و ژماردن و پاککردنەوەی لە ناو دوگمەی **Clear Cache**ی لانچەرەکەدا.

3. **ڕێکخستنی زیرەکی شاشەی 120Hz LTPO و زیادکردنی مۆدی `40 FPS (120Hz Cinema)`**
   - بەستنەوەی ڕاستەوخۆ بە `ANativeWindow_setFrameRate` و `Display.Mode` بۆ ئەوەی شاشەی S23 Ultra لەسەر دووقاتێکی دروستی فریمەکان جێگیر بێت (`30Hz / 60Hz / 80Hz / 120Hz`).
   - زیادکردنی هەڵبژاردەی نوێی **`40 FPS` (هاوسەنگی سینەمایی لەسەر `120Hz` — هەر فریمێک ڕێک `3` جار نیشان دەدرێت)** کە زۆر نەرمترە لە `30 FPS` و وزە و گەرمییەکی زۆر کەمتر لە `60 FPS` سەرف دەکات.

4. **سیستەمی گەرمی و خێرایی ئەندرۆید (Android ADPF `PerformanceHintManager` + Game Mode)**
   - چالاککردنی دانیشتنی `PerformanceHintManager` بۆ ناردنی کاتی ڕاستەقینەی فریمەکان و سرێدە سەرەکییەکان بۆ کرنێڵی One UI / Game Booster.
   - زیادکردنی فایلی فەرمی `res/xml/game_mode_config.xml` بۆ ناساندنی یارییەکە بە **Samsung Game Booster** لەسەر Android 13 / 14 / 15 / 16.

5. **چارەسەرکردنی کێشە و هەڵە بنەڕەتییەکانی نوسخە ئەسڵییەکە**
   - **لابردنی سنوورداری Textures لەسەر Galaxy S23 Ultra ی 8GB RAM**: نوسخە ئەسڵییەکە هەر ئامێرێکی لە خوار `7.5 GiB` ڕامی بەردەست بووایە وەک `lowRam` هەژماری دەکرد (لە کاتێکدا مۆدێلی `8GB`ی S23 Ultra نزیکەی `7.1–7.3 GiB` ڕامی بەکارهێنراو نیشان دەدات بەهۆی بەشی کامێرا و مۆدێم). سنوورەکە ڕاست کرایەوە بۆ `5.4 GiB` تاکو **Normal / High Textures** بە تەواوی بکرێنەوە.
   - **کردنەوەی `Shadow Pass Merge` (`-vkDiagAllowShadowMerge`) بۆ Adreno 740**: لە بنەڕەتدا تەنها لەسەر نوسخەی دیبەگ کارا بوو؛ ئێستا لەسەر نوسخەی ئاسایی یارییەکەش کار دەکات بۆ کەمکردنەوەی باری سێبەر لەسەر Vulkan.
   - **خێراترکردنی کردنەوەی یاری (`Smart OpenIV Loader`)**: ئەگەر فۆڵدەری `mods/` یان سکریپتی `.asi` بوونی نەبێت، کتێبخانەی `libopeniv.so` لە کاتی کردنەوەی یاری باز دەدرێت بۆ کەمکردنەوەی کاتی لۆدبوون و بەکارهێنانی ڕام.
   - **لابردنی داواکاری زۆرەملێی Overlay Permission لە یەکەم کردنەوەدا**: چیتر لە کاتی کردنەوەی لانچەر بە زۆر ناتباتە ناو ڕێکخستنەکانی مۆبایل؛ مێنیوی چیت (**Bhai Mod Menu**) کراوە بە هەڵبژاردەیی (`OFF` بە بنەڕەت).
   - **تۆمارکردن و کردنەوەی `OpenIV & Mod Manager` لە ناو لانچەر**: چالاکی `com.openiv.gtavloader.MainActivity` کە لە ناو کۆددا شارابووەوە و لە مانیفێستدا تۆمار نەکرابوو، ئێستا چالاک کراوە و لە ناو بەشی ڕێکخستنەکان دەکرێتەوە.
   - **گۆڕینی پەیامی هەڵەی ڕووسی و داخستنی تەواوەتی پڕۆسە (`System.exit`)**: لابردنی تۆستە بێزارکەرەکان، وەرگێڕانی پەیامی هاوردەکردنی سەیڤ بۆ ئینگلیزی خاوێن، و پاراستنی یاری لە باکگراوند کاتێک دەچیتە سەر بەرنامەیەکی تر، لەگەڵ گەڕانەوەی خاوێن بۆ لانچەر لە کاتی Exit.
   - **گونجاندنی تەواوی `16KB Page Size` و لابردنی `android:debuggable="true"`**: لادانی دۆخی دیبەگ بۆ زیادبوونی خێرایی ART JIT/AOT، ڕێکخستنی هەر ٩ کتێبخانەی `.so` لەسەر سنووری `16KB`، و واژۆکردنی فەرمی بە **APK Signature Scheme v1 + v2 + v3**.

---

## بەشی نوێی ناو ڕێکخستنەکان: `SAMSUNG GALAXY S23 ULTRA`

لە ناو لانچەری یارییەکەدا لە بەشی **SETTINGS**، پانێڵێکی نوێی تەواو زیاد کراوە بەم تایبەتمەندییانە:

| هەڵبژاردە | نرخەکان | کاریگەری |
|---|---|---|
| **QUICK HARDWARE PROFILE** | `S23U 60FPS` / `S23U 40FPS` / `S23U 120HZ` / `S23U MAX` / `BATTERY` | پڕۆفایلی ئامادەکراوی یەک-کلیک بۆ S23 Ultra (ڕوونی شاشە، سێبەر، FXAA، کاش، LTPO و CPU/GPU) |
| **ADRENO 740 GPU BOOST** | `OFF` / `TURBO` | کردنەوەی هێزی زیاتری گرافیکی Adreno 740 لە کاتی یاریکردندا |
| **UFS 4.0 SHADER CACHE** | `ON` / `OFF` | خەزنکردنی شەیدەرەکانی Vulkan لە ناو بیرگەی ناوەکی خێرای UFS 4.0 |
| **8-CORE SMART AFFINITY** | `ON` / `OFF` | جیاکردنەوەی سرێدەکانی یاری لە نێوان ناوکە گەورەکانی Cortex-X3/A715 و ناوکە بچووکەکان |
| **120HZ LTPO FRAME SYNC** | `ON` / `OFF` | هاوکاتکردنی ڕێژەی نوێبوونەوەی شاشەی Dynamic AMOLED 2X لەگەڵ FPSی دیاریکراو |
| **BACKGROUND KEEP-ALIVE** | `KEEP ALIVE` / `1 MIN` / `5 MIN` | ڕێگریکردن لە کوژانەوەی یاری کاتێک وەڵامی نامەیەک دەدەیتەوە یان ئەپ دەگۆڕیت |
| **SMART OPENIV LOADER** | `AUTO` / `FORCE ON` / `FORCE OFF` | تەنها لە کاتی بوونی مۆددا `libopeniv.so` بار دەکات |
| **BHAI TRAINER OVERLAY** | `OFF` / `ON` | کردنەوە یان داخستنی مێنیوی چیت بە ویستی خۆت |
| **OPENIV & MODS MANAGER** | دوگمەی ڕاستەوخۆ | کردنەوەی بەڕێوەبەری مۆد و فایلەکانی RPF و سکریپتەکان |

---

## پێکهاتەی پڕۆژە (Repository Structure)

```text
Clone-game-/
├── README.md
├── .gitignore
├── releases/
│   └── GTAV_Mobile_S23Ultra_Optimized_v1.61.1.apk   # فایلی کۆتایی ئامادەکراو و واژۆکراو (v1/v2/v3, 16KB-aligned)
├── scripts/
│   ├── build_native.py          # کۆمپایلکردنی libs23ultra_opt.so بە ARM64-v8a و 16KB page alignment
│   ├── apply_optimizations.py   # دانانی هەموو پاچەکانی Smali، Manifest، XML و Native بە شێوەی خۆکار
│   └── build_apk.py             # دروستکردنەوەی تەواوەتی APK، ڕێکخستنی 16KB zipalign و واژۆکردن و پشکنین
└── src/
    ├── native/
    │   ├── s23ultra_opt.c       # کۆدی C/JNI تایبەت بە Snapdragon 8 Gen 2 / Adreno 740 / UFS 4.0 / LTPO
    │   └── bionic_include/      # هێدەرەکانی Android Bionic ARM64 LP64 ABI
    ├── res/xml/
    │   └── game_mode_config.xml # ڕێکخستنی فەرمی Android Game Mode (Performance & Battery)
    └── smali/com/thegwchr/fuzzy/
        ├── S23UltraOptimizer.smali
        ├── S23UltraOptimizer$AdpfTask.smali
        └── S23UltraOptimizer$ModToolsClick.smali
```

---

## چۆنیەتی دامەزراندن لەسەر Galaxy S23 Ultra

1. فایلی **`releases/GTAV_Mobile_S23Ultra_Optimized_v1.61.1.apk`** دابمەزرێنە لەسەر مۆبایلەکەت (ئەگەر نوسخەی پێشووت لەسەرە، پێشتر فایلەکانی داتای یارییەکەت بپارێزە و نوسخە کۆنەکە بسڕەوە چونکە بە کلیلی نوێی فەرمی واژۆ کراوەتەوە).
2. لانچەرەکە بکەرەوە و لە بەشی **GAME LOCATION** شوێنی فایلەکانی داتای GTA V دیاری بکە (ئیمەیجەکانی `.rpf` و داتای سەرەکی).
3. لە خوارەوەی **SETTINGS** لە بەشی **`SAMSUNG GALAXY S23 ULTRA`**:
   - بۆ باشترین هاوسەنگی خێرایی و ساردی مۆبایل: **`S23U 60FPS`** یان **`S23U 40FPS`** هەڵبژێرە.
   - بۆ بەرزترین کوالێتی گرافیک لەسەر S23 Ultra (بەتایبەت مۆدێلی `12GB RAM`): **`S23U MAX`** هەڵبژێرە.
   - بۆ یاریکردنی درێژخایەن بە کەمترین سەرفکردنی شەحن: **`BATTERY`** هەڵبژێرە.

---

## دووبارە دروستکردنەوە لە سۆرسەوە (Reproducible Build)

```bash
python3 scripts/build_apk.py
```

ئەم فرمانە خۆکارانە:
1. کتێبخانەی `libs23ultra_opt.so` بە فەرمانی `zig cc -target aarch64-linux-android -O3 -Wl,-z,max-page-size=16384` دروست دەکاتەوە.
2. هەموو پاچەکانی `LauncherActivity`، `GTAVNativeActivity`، `NSAutoPause`، `NSApplication`، `ExitClick` و `AndroidManifest.xml` جێبەجێ دەکات.
3. پاکێجەکە بە `apktool 2.9.3` کۆمپایل دەکات، هەر ٩ کتێبخانەی `.so` لەسەر سنووری `16384` بایت ڕێک دەخات، و بە `apksigner` (Scheme v1 + v2 + v3) واژۆ و پشتڕاستی دەکاتەوە.
