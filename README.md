# پلانی ورد: ترجمەی یارییەکان بۆ کوردیی سۆرانی
## (Google Translate + ئەپی یاریدەدەر بۆ ئەندرۆید بە RTL)

> ئەم پلانە یارمەتیت دەدات یارییەک (یان چەند یارییەک) بگۆڕیتە سەر کوردیی سۆرانی،
> بە بەکارهێنانی **Google Translate** وەک ئامرازی سەرەکی، و دروستکردنی/بەکارهێنانی
> **ئەپێکی یاریدەدەر بۆ ئەندرۆید** کە پشتگیری **RTL** (ڕاست → چەپ) بکات،
> بۆ ئەوەی دەقی سەر شاشەی یارییەکان ڕاستەوخۆ ببینیتەوە بە سۆرانی.

---

## ٠. پوختە (Summary)

| هەنگاو | چی دەکەیت | ئامراز |
|------|----------|--------|
| ١ | دەقی ناو یارییەکە دەر دەهێنی (extract) | GameStringer / game-russificator |
| ٢ | دەقەکە بە Google Translate دەگۆڕیتە سۆرانی | `tools/translate_to_kurdish.py` |
| ٣ | دەقەکە دەگەڕێنیتەوە ناو یارییەکە (re-inject) | هەمان ئامرازەکە |
| ٤ | بۆ سەرشاشەی ڕاستەوخۆ، ئەپی ئەندرۆیدی RTL بەکاردەهێنی | overlay-translator / playtranslate |
| ٥ | پاشکۆ-دەستکاریکردن (post-edit) بۆ ڕێککەوتنی سۆرانی | گلۆساری `tools/glossary_ckb.json` |

---

## ١. سەرچاوەکان لە GitHub (بابەتی `game-translation`)

ئەمە لیستی بڵاوکراوەکانە کە لە https://github.com/topics/game-translation دۆزراونەتەوە:

### ئەپی ئەندرۆید (RTL / سەرشاشەی ڕاستەوخۆ) — ئەوانەی پێویستت پێیانە
- **[playtranslate](https://github.com/dominostars/playtranslate)** — ئەپی ئەندرۆیدی ترجمەی ڕاستەوخۆ بۆ یاری/نۆڤێل/مانگا (١.٥k ★). زمانی فێربوونیشی تێدایە.
- **[overlay-translator](https://github.com/ciddwd/overlay-translator)** — ئەپی کۆتلینی بێ-root بۆ ئەندرۆید؛ OCRـی سەر شاشە، چەندین خزمەتگوزاری ترجمە، نیشاندانی ترجمە لەسەر شاشە (١.٤k ★). **ئەمە باشترین بنەڕەتە بۆ ئەپی تایبەتی تۆ.**
- **[clickntranslate](https://github.com/jabrailkhalil/clickntranslate)** — ئەپی کۆتلین/پایتۆن، کراوە بۆ ویندۆز/ماک/لینوکس/ئەندرۆید (٦٨ ★).

### ترجمەی فایلەکان (offline / file-based) — بۆ ترجمەی دیالۆگ و سکریپت
- **[GameStringer](https://github.com/rouges78/GameStringer)** — ئەپی ڕاست (Rust) کە ئینجینی یاری دەدۆزێتەوە، دەق دەهێنێتە دەر، دەگۆڕێت و دەگەڕێنێتەوە ناو یارییەکە. ٢٠+ ئینجین.
- **[game-russificator](https://github.com/sgfsd/game-russificator)** — لۆکاڵایزەری "بەرازەرێک" بۆ Unity / Ren'Py / RPG Maker (پایتۆن).
- **[universal-translator](https://github.com/Match0121/universal-translator)** — فایل/یاری/وێنە ڕاکێشە ناوەوە → دیاریکردن → دەرھێنان → ترجمە → جێگرەوە (JavaScript).
- **[AiNiee](https://github.com/NEKOparapa/AiNiee)** و **[LinguaGacha](https://github.com/neavo/LinguaGacha)** — ترجمەی AI بۆ هەموو فۆرماتەکان (ئەگەر دواتر بەرەو LLM بچیت).

### ترجمەی سەرشاشەیەکی (Windows) — ئەگەر کۆمپیوتت بەکار دەهێنی
- **[Translumo](https://github.com/ramjke/Translumo)** (٦k ★)، **[MORT](https://github.com/kmonkeyhead/MORT)** (١.٩k ★)، **[RSTGameTranslation](https://github.com/thanhkeke97/RSTGameTranslation)** (٧٩٩ ★).

---

## ٢. تێبینی گرنگ: پشتگیری سۆرانی لە Google Translate ⚠️

> **ئەم پڕۆژەیە بە شێوازی "بێ API" کاردەکات:** سکریپتەکە خزمەتگوزاری ئازادی
> Google Translate بەکاردەهێنێت (`client=gtx`) — بەبێ تۆمارکردن، بەبێ کلیل،
> تەنیا ئینتەرنێت. ئەگەر دەتەوێت بە Cloud APIـی فەرمی (کلیلدار) بکەیت، لە خاڵی
> خوارەوە ببینە.

ئەمە گرنگترین خاڵە:
- **Google Translate** (ئەو وێبگەیەی بەکارهێنەرەکان) زمانی **"Kurdish"**ـی تێدایە کە لە بنەڕەتدا
  بۆ **کورمانجی**ـیە. بۆ **سۆرانی (ckb)** پشتگیرییەکە سنووردارە و لەوانەیە تێکەڵ بێت.
- ئەگەر بە **Google Cloud Translation API** کار دەکەیت، زمانی مەبەست `ckb` (Central Kurdish)
  پشتگیری دەکات — بەڵام پێش ئەوە لە دۆکیومێنتی فەرمی دڵنیابەرەوە:
  https://cloud.google.com/translate/docs/languages
- **چارەسەر**: (أ) ئەگەر `ckb` نەبوو، بە `ku` ترجمە بکە و دواتر بە دەست دەستکاریکاری بکە؛
  (ب) گلۆساری `tools/glossary_ckb.json` بەکاربهێنە بۆ وشە تایبەتییەکانی یاری؛
  (ج) ئەگەر نرخەکە بێجێگرەوە ما، بە AI (مەسەلەن Gemini/DeepL) تاقیبکەرەوە.

---

## ٣. دواڕێژی گشتی (Workflow)

```
[فایلی یاری] ──(دەرھێنان)──> [پێڕستی دەق] ──(Google Translate)──> [دەقی سۆرانی]
                                                              │
                                          (گلۆساری + دەستکاریکاری)
                                                              │
                                                              ▼
[فایلی یاریِ ترجمەکراو] <──(جێگرەوە)──── [پێڕستی دەقی سۆرانی]

بۆ سەرشاشەی ڕاستەوخۆ:
[شاشەی یاری] ──(OCR)──> [دەق] ──(Google Translate)──> [سۆرانی] ──(Overlay/RTL)──> [بینین]
```

---

## ٤. ترجمەی فایلەکان (offline / file-based)

### ٤.١ فۆرماتە باوەکان
- **gettext**: `.po` / `.pot`
- **Ren'Py**: `.rpy`
- **RPG Maker / Unity**: `.json`, `.csv`, `.txt`
- **گشتی**: `.json`, `.xml`, `.yaml`

### ٤.٢ بەکارهێنانی سکریپتی ئێمە
فایلی `tools/translate_to_kurdish.py` ئامادەیە. **هیچ پێویستییەکی نییە**
(تەنیا پایتۆنی ٣ + ئینتەرنێت، **بێ API key**). فایلی نموونەیش هەیە:
`examples/sample_game.json`.

ترجمەی فایلێکی JSON:
```bash
python tools/translate_to_kurdish.py examples/sample_game.json output_ckb.json
```

ترجمەی فایلێکی `.po` لەگەڵ گلۆسار:
```bash
python tools/translate_to_kurdish.py game.po game_ckb.po --glossary tools/glossary_ckb.json
```

> تێبینی: سکریپتەکە بنەڕەتییە (MVP). بۆ یارییە پیچەکترەکان،
> **GameStringer** یان **game-russificator** بەکاربهێنە ئینجینەکە دیاری بکەن،
> ئینجا تەنها ستوونی ترجمە بە Google Translate پڕ بکەرەوە.

---

## ٥. ئەپی یاریدەدەر بۆ ئەندرۆید (RTL / سەرشاشەی ڕاستەوخۆ)

دوو ڕێگا هەیە:

### ڕێگای (أ) — فۆرک کردنی ئەپێکی ئامادە (خێرا)
1. **overlay-translator** فۆرک بکە:
   ```bash
   git fork https://github.com/ciddwd/overlay-translator
   ```
2. لە `android/app/src/main/res/values/strings.xml` زمانەکە بگۆڕە بۆ سۆرانی
   (نموونە لە `android/strings.xml`ـی ئێمە هەیە).
3. لە `AndroidManifest.xml` ئەمە زیاد بکە:
   ```xml
   <application android:supportsRtl="true" ...>
   ```
4. لە layoutـەکان RTL دابین بکە (بینە `android/RTL-guide.md`).
5. **فۆنتی کوردی:** فۆنتەکانی `reem_kufi.ttf` (سەردێڕ) و `noto_sans_arabic.ttf`
   (دەقی لەشەقین) ئێستا لە `android/app/src/main/res/font/` ئامادەن — بۆ سۆرانی
   گونجاون. ورگەیەکی تەواو لە `android/RTL-guide.md` و `android/res/...`ـدا هەیە.

### ڕێگای (ب) — ئەپێکی تایبەت بە خۆت (باشتر بۆ فێربوون)
بە کۆتلین/جاڤا ئەپێک دروست بکە کە:
- مۆڵەتی `SYSTEM_ALERT_WINDOW` (overlay) وەرگرێت،
- بە `MediaProjection` شاشە بگرێتەوە،
- بە ML Kit OCR دەق دەر بەرێت،
- بە Google Translate API بیگۆڕێتە سۆرانی،
- بە `TextView`ـی RTL نیشانی بدات.

وردەکاری لە `android/RTL-guide.md` نووسراوە.

---

## ٦. پلانی گامبەگام (Checklist)

- [ ] ١. `pip install googletrans==4.0.0rc1` دامەزرێنە.
- [ ] ٢. فایلی نموونە تاقی بکەرەوە: `python tools/translate_to_kurdish.py examples/sample_game.json out.json`
- [ ] ٣. ئینجینی یارییەکەت دیاری بکە (Unity؟ Ren'Py؟ RPG Maker؟) و ئامرازی دەرھێنان هەڵبژێرە.
- [ ] ٤. گلۆساری `tools/glossary_ckb.json` بە وشە تایبەتییەکانی یارییەکەت پڕ بکەرەوە.
- [ ] ٥. ترجمە بکە، پاشان بە دەست دەستکاریکاری بکە (بەتایبەت بۆ سۆرانی).
- [ ] ٦. دەقەکە بگەڕێنەوە ناو یارییەکە (re-inject).
- [ ] ٧. بۆ سەرشاشە: `overlay-translator` فۆرک بکە و RTLـی تێدا چالاک بکە.
- [ ] ٨. تاقیکردنەوە لەسەر ئامێرێکی ڕاستەقیقەتی ئەندرۆید.

---

## ٧. تاقیکردنەوە و بڵاوکردنەوە
- پێش بڵاوکردنەوە، نموونەیەکی دەق بپشکنە کە ڕێککەوتووەتە سەر سۆرانی و فۆنتی عەرەبی/کوردی
  (وەک **Noto Sans Arabic** یان **Reem Kufi**) بەدروستی پیشان دەدرێت.
- ئەگەر بەردەوام هەڵەی RTLـت هەبوو، `android:textDirection="rtl"` و
  `android:layoutDirection="rtl"` لە هەموو `TextView`ـەکان زیاد بکە.

---

## ٨. هەنگاوی دواتر (Extras)
- بەکارهێنانی **AI** (Gemini/DeepL) بۆ ترجمەی باشتر لە Google Translate.
- دروستکردنی **گلۆساری گەورە** بۆ زاراوەکانی یاری (RPG / FPS / ...).
- ئۆتۆماتیکیکردنی ترجمە بە GitHub Actions بۆ هەر نوێکردنەوەیەکی فایل.

---

## ٩. دروستکردنی APK (ئەپی ئەندرۆید)

پڕۆژەی تەواوی ئەپی ئەندرۆید (Kotlin) بۆ ترجمەی سەر شاشە بۆ کوردیی سۆرانی لە ژێر `app/`ـدا
ئامادەیە — فۆنتی کوردی و RTLـی تێدایە، و ترجمەکەی **بێ API**ـە.
رێنماییی وردی دروستکردنی APKـەکە (بە Android Studio یان بە GitHub Actions) لە
`docs/android-build-guide.md`ـدا هەیە. کورتە:

```bash
git add -A && git commit -m "پڕۆژەی ئەپی ترجمەی کوردی" && git push origin arena/ba264c43-clone-game
```

دوای پوش، لە تابی **Actions**ـی GitHub APKـەکە وەک artifact دروست دەبێتەوە
(`kurdi-translate-apk` ← `app-debug.apk`).

---
*ئەمە رێنمایییەکی دەستییە (MVP) — دەتوانیت بەپێی یارییەکەت فراوانی بکەیت.*
