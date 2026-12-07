# GTA V Mobile — Samsung Galaxy S23 Ultra Optimized Edition (`v1.73.0` • FSR 1.0 + 2x FrameGen + Mods Studio + Online)

نوسخەی نوێکراوەی (**v1.73.0 — versionCode 45**) و پەرەپێدراوی **GTA V Android Port (`com.thegwchr.fuzzy` v1.73.0)** بە تایبەتمەندییەکانی **Vulkan AMD FSR 1.0 (EASU + RCAS)**، **Vulkan 2x Motion-Compensated Frame Generation**، **Mods Studio & Menyoo & Fuel** و **GWSC GTA Online** بۆ **Samsung Galaxy S23 Ultra** (`Snapdragon 8 Gen 2 for Galaxy SM8550-AC`، گرافیکی `Adreno 740`، ڕامی `8GB / 12GB LPDDR5X`، بیرگەی `UFS 4.0` و شاشەی `120Hz LTPO Dynamic AMOLED 2X`).

---

## چی لە نوسخەی نوێی `v1.73.0` زیادکراوە و چاککراوە؟
- **نوێکردنەوە بۆ بێڵدی نوێی `v1.73.0` (`versionCode: 45`)**: لەگەڵ پاکێجی نوێی `pipeline-seed.list` (٢ مێگابایت شەیدەری ئامادەکراو بۆ کەمکردنەوەی لەگی سەرەتا)، سیستەمی `GWSC GTA Online`، و مێنیوی نوێی `Mods Studio` (`Addon Packs`، `Car Replacer`، `Fuel System`، `RPF7 Studio`، `3D Model Preview`، `ASTC GPU Texture Optimizer` و `Menyoo`).
- **چارەسەرکردنی کێشەی پەستاندنی APK و 16KB Alignment لە نوسخەی `v1.73.0`**: لە فایلی بنەڕەتی `New Folder.zip`دا `resources.arsc` و هەموو فایلە `.so`ەکان بە هەڵە پەستێنرابوون (`DEFLATED`) لەگەڵ `targetSdkVersion=36` و `extractNativeLibs=false` کە لەسەر ئەندرۆید ١٤/١٥/١٦ دەبێتە هۆی دانەمەزراندن یان کراش، هەروەها ٥ کڵاسی دووبارەبووەوە لە نێوان `classes.dex` و `classes2.dex`دا هەبوون. هەموویان بە تەواوی چاککران (`STORED` + `16KB-aligned` بۆ هەر ٩ فایلی `.so` و تاقیکردنەوەی ٥١١ کڵاس / ٢٢٢٧ مێثۆد بە سفر هەڵە).
- **چالاککردنی دوگمەی ڕاستەوخۆی `MODS & MENYOO` و پاراستنی `GWSC Online`**: لە نوسخەی بنەڕەتیدا مێنیوی مۆدەکان لە پشت پەنجەرەی هەڵەی `Unofficial Build` شاردرابووەوە؛ ئێستا دوگمەی فەرمی **`MODS & MENYOO`** ڕاستەوخۆ خراوەتە سەر شاشەی سەرەکی و ناو `Settings`، و تۆکنی فەرمی `v1_<sha256>` پارێزراوە تاکو هەم چیرۆک (`Story Mode`) و هەم ئۆنڵاین (`GTA Online`) بێ کێشە کاربکەن.
- **پارێزگاری تەواو لە ئەلۆکەیتەری RAGE C++ (`_Znwm` / `_ZdlPv`) + `libfuel.so` + `libmenyoo.so`**: بارکردنی پێشوەختەی `libgtav.so` پێش `libfzvulkan.so` و `libfuel.so`، تاکو هەم مۆدی بەنزین و Menyoo بێ کێشە کاربکەن و هەم کرێشی `scudo / jemalloc free()` لە کاتی لۆدینگی یاری ڕوونەدات.
---

## چی لە نوسخەی v2 زیادکراوە؟

### ١. چارەسەرکردنی تەواوەتی هۆکارەکانی خاوبوونەوە (Slowdown Root-Cause Fixes)
لە پشکنینی قووڵی کۆدی `libgtav.so` و `libfzvulkan.so` دەرکەوت بۆچی نوسخەی یەکەم لە هەندێک شوێندا خاوتر بوو لە نوسخە ئەسڵییەکە، و هەموویان بنەبڕ کران:
- **لابردنی قەدەغەبوونی ناوکی سەرەکی Cortex-X3 (`3.36 GHz`)**: لە نوسخەی یەکەمدا `RenderThread` تەنها لەسەر CPU 4–6 بەسترابووەوە و بێبەش ببوو لە ناوکی هەرە بەهێزی **CPU 7 (`Cortex-X3`)**، هەروەها هەر ٤ چرکە جارێک `/proc/self/task` دەپشکنرا. ئەمە بە تەواوی لابرا تاکو هەردوو سیستەمی ڕەسەنی یارییەکە (`threadPinning2`) و کرنێڵی One UI سوودی ١٠٠٪ لە `3.36 GHz` وەربگرن.
- **ڕاستکردنەوەی جەمسەری `Adreno 740 KGSL Turbo`**: لە درایڤەری کوالکۆم (`KGSL_PROP_PWRCTRL`) نرخی `1` واتە دۆخی ئاسایی پاشەکەوتی وزە و نرخی `0` واتە دۆخی ڕاستەقینەی Turbo! ئێستا ڕاستەوخۆ فەنکشنی ڕەسەنی `adrenotools_set_turbo(true)` لە ناو `libfzvulkan.so` بانگ دەکرێت.
- **ڕێگریکردن لە قورسبوونی بێ‌هۆکاری پیکسڵ و ڕام**: چیتر بە شێوەی بنەڕەت ڕوونی شاشە ناکرێتە `75%` بەبێ FSR یان `Very High Textures` کە دەبووە هۆی پڕبوونی VRAM و zRAM لە کاتی لێخوڕینی خێرادا؛ لە جیاتی ئەوە ڕێندەری ناوەکی کەم کراوەتەوە و بە **AMD FSR 1.0** بەرز دەکرێتەوە بۆ وێنەیەکی تیژ و خێرایی زۆر بەرز.
- **لابردنی دژایەتی شاشەی LTPO (`FIXED_SOURCE`)**: لابردنی بانگکردنی دژبەیەکی `ANativeWindow_setFrameRate` تاکو لەگەڵ `Display.Mode`ی ڕەسەنی یارییەکە نەکەوێتە ململانێ.

### ٢. تەکنەلۆژیای ڕاستەقینەی **Vulkan AMD FSR 1.0 (12-Tap EASU + 5-Tap RCAS)**
لە ناو چینی Vulkan (`libs23ultra_opt.so` لەسەر تەختەی دیسپاچی `libfzvulkan.so`):
- یارییەکە لە ناوەوە بە ڕوونییەکی سووکتر ڕێندەر دەکرێت (`virtual VkSwapchainKHR` وێنەکان) و لە کاتی `vkQueuePresentKHR` بە شەیدەری SPIR-Vی **12-tap Edge-Adaptive Spatial Upsampling (EASU)** و **5-tap Robust Contrast-Adaptive Sharpening (RCAS)** بەرز دەکرێتەوە بۆ ڕوونی تەواوی شاشە:
  - **`ULTRA Q` (`1.3x`)** — بەرزترین وردەکاری وێنە
  - **`QUALITY` (`1.5x`)** — هاوسەنگی زێڕین (بنەڕەت: خێرایی زۆر بەرز + وێنەی زۆر ڕوون)
  - **`BALANCED` (`1.7x`)** — فریمێکی زیاتر لە ناو قەرەباڵغی شار
  - **`PERF 2X` (`2.0x`)** — کەمکردنەوەی باری GPU بە ڕێژەی ٤ هێندە بۆ بەرزترین FPS
  - **`OFF`** — ڕێندەری ڕاستەوخۆ بەبێ FSR

### ٣. تەکنەلۆژیای **Vulkan 2x Motion-Compensated Frame Generation**
- لە نێوان دوو فریمی ڕاستەقینەی یارییەکەدا (`Prev` و `Curr`)، شەیدەری GPU بە شێوازی **Optical-Flow Block Matching** ئاڕاستەی جووڵە دەدۆزێتەوە و فریمێکی ناوەندی نوێ دروست دەکات لەگەڵ پاراستنی HUD/نەخشە و بڕینی گۆڕانی کتوپڕی دیمەن (Scene-Cut Rejection):
  - `30 FPS -> 60 FPS` (زۆر سارد و کەم‌مەسرەف)
  - `45 FPS -> 90 FPS` (لەگەڵ گرافیکی High)
  - `60 FPS -> 120 FPS` (لەسەر شاشەی `120Hz`ی S23 Ultra)

---

## هەڵبژاردە نوێیەکانی ناو **SETTINGS**

### بەشی سەرەوەی `DISPLAY -> AMD FSR 1.0 & FRAME GENERATION`:
| هەڵبژاردە | نرخەکان | کاریگەری |
|---|---|---|
| **AMD FSR 1.0 UPSCALING** | `QUALITY` / `ULTRA Q` / `BALANCED` / `PERF 2X` / `OFF` | بەرزکردنەوەی کوالێتی وێنە و زیادکردنی FPS لە ڕێگەی شەیدەری Vulkan EASU |
| **FSR SHARPNESS (RCAS)** | `SHARP` / `ULTRA` / `MEDIUM` / `SOFT` | ڕێژەی تیژکردنەوەی زیرەکانەی لێوارەکان (AMD RCAS) |
| **FRAME GENERATION** | `OFF` / `ON (2X SMOOTH)` | دووهێندەکردنی نەرمیی جووڵە و ڕێژەی نوێبوونەوەی شاشە (`2x FPS`) |

### بەشی `GALAXY S23 ULTRA & ENGINE BOOST`:
| هەڵبژاردە | نرخەکان | کاریگەری |
|---|---|---|
| **OPTIMIZATION PROFILE** | `FSR 60 FAST` / `FSR+FG 120FPS` / `60 BALANCED` / `45->90 ULTRA` / `COOL 30->60` / `MANUAL` | پڕۆفایلی یەک-کلیک بۆ جۆری یاریکردنت |
| **ADRENO 740 GPU BOOST** | `ON (ADRENO 740)` / `OFF` | چالاککردنی Turboی ڕاستەقینەی Adreno 740 لە ڕێگەی `adrenotools_set_turbo` |
| **VULKAN SHADER CACHE** | `DIRECT UFS 4.0` / `EXTERNAL` | خەزنکردنی شەیدەرەکان لەسەر بیرگەی ناوەکی خێرای UFS 4.0 (بێ FUSE) |
| **AMOLED HDR DISPLAY** | `OFF` / `ON (HDR10+)` | چالاککردنی ڕەنگ و ڕووناکی HDR10+ |
| **BACKGROUND MULTITASK** | `KEEP ALIVE` / `5 MIN` / `1 MIN` | پاراستنی یاری لە ڕام کاتێک ئەپ دەگۆڕیت |
| **OPENIV MODS LOADER** | `AUTO (FAST)` / `FORCE ON` / `OFF` | بازدانی خۆکارانەی OpenIV کاتێک فۆڵدەری `mods` بەتاڵە |
| **IN-GAME TRAINER OVERLAY** | `OFF` / `ON` | مێنیوی چیت بە شێوەی هەڵبژاردەیی |

---

## پێکهاتەی پڕۆژە (Repository Structure)

```text
Clone-game-/
├── README.md
├── releases/
│   └── GTAV_Mobile_S23Ultra_Optimized_v1.73.0.apk   # فایلی کۆتایی ئامادەکراو و واژۆکراو (v2/v3, 16KB-aligned)
├── scripts/
│   ├── build_native.py          # کۆمپایلکردنی libs23ultra_opt.so بە ARM64-v8a و 16KB page alignment
│   ├── apply_optimizations.py   # دانانی پاچەکانی Smali، Manifest، XML و Native بە شێوەی دووبارەبووەوە
│   └── build_apk.py             # دروستکردنەوەی APK، ڕێکخستنی 16KB zipalign و واژۆکردن و پشکنین
└── src/
    ├── shaders/
    │   ├── fullscreen.vert      # GLSL #version 450 fullscreen triangle vertex shader
    │   ├── fsr1_easu_rcas.frag  # AMD FSR 1.0 (12-tap EASU + 5-tap RCAS) Vulkan fragment shader
    │   └── fg_motion_fsr.frag   # 2x Optical-Flow Motion Frame Generation + FSR upscaling shader
    ├── native/
    │   ├── s23ultra_opt.c       # چینی Vulkan intercept (libfzvulkan .bss) + FSR 1.0 + FrameGen + Adreno Turbo
    │   ├── fsr_fg_shaders.h     # SPIR-V بایتکۆدی پشتڕاستکراو (spirv-val Vulkan 1.0)
    │   ├── vulkan_cdef.h        # هێدەری فەرمی Khronos Vulkan 1.3 LP64 ABI
    │   └── bionic_include/      # هێدەرەکانی Android Bionic ARM64
    ├── res/xml/
    │   └── game_mode_config.xml # ڕێکخستنی فەرمی Android Game Mode
    └── smali/com/thegwchr/fuzzy/
        ├── S23UltraOptimizer.smali
        └── S23UltraOptimizer$ModToolsClick.smali
```

---

## دووبارە دروستکردنەوە لە سۆرسەوە (Reproducible Build)

```bash
python3 scripts/build_apk.py
```
