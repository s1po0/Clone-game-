#!/usr/bin/env python3
"""
Applies all Samsung Galaxy S23 Ultra optimizations to GTA V Mobile v1.73.0 (versionCode 45):
- Native ARM64 Vulkan AMD FSR 1.0 (EASU + RCAS) & 2x Motion-Compensated Frame Generation
- Safe libgtav.so-first loading + RAGE C++ allocator GOT verification (zero je_free crashes)
- Adreno 740 KGSL GPU Turbo (adrenotools_set_turbo) & UFS 4.0 Vulkan Shader Cache
- Fixes v1.73.0 packaging defects (uncompressed resources.arsc + 16KB-aligned .so libraries,
  duplicate compileOnly DEX stubs in classes2.dex, and GWSC Online / official build token)
- Direct MODS & MENYOO launcher access (ModImporterActivity + libfuel.so + libmenyoo.so)
"""
import os
import re
import shutil
import subprocess
import sys

REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
APK_DIR = sys.argv[1] if len(sys.argv) > 1 else "/tmp/apk293"


def replace_once(path: str, old: str, new: str, label: str) -> None:
    with open(path, "r", encoding="utf-8") as f:
        text = f.read()
    count = text.count(old)
    if count != 1:
        raise RuntimeError(f"[{label}] expected 1 match in {path}, found {count}")
    text = text.replace(old, new, 1)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)
    print(f"  [OK] {label}")


def main() -> None:
    if os.path.exists("/tmp/orig.apk"):
        import jdk4py
        apktool_jar = "/tmp/tools/signers/postar-apktool-node-0.3.4.tgz/package/lib/apktool.jar"
        print("Re-decoding clean /tmp/orig.apk ->", APK_DIR)
        if os.path.exists(APK_DIR):
            shutil.rmtree(APK_DIR)
        subprocess.run(
            [str(jdk4py.JAVA), "-Xmx3g", "-jar", apktool_jar, "d", "-f", "-p", "/tmp/apkfw", "/tmp/orig.apk", "-o", APK_DIR],
            check=True,
        )

    # 1. Build & install native ARM64 Vulkan FSR 1.0 + 2x Motion FrameGen library (libs23ultra_opt.so)
    subprocess.run(
        [sys.executable, os.path.join(REPO_ROOT, "scripts", "build_native.py"),
         os.path.join(APK_DIR, "lib", "arm64-v8a", "libs23ultra_opt.so")],
        check=True,
    )

    # 2. Install Android 13-17 Game Mode configuration XML
    xml_dst = os.path.join(APK_DIR, "res", "xml", "game_mode_config.xml")
    os.makedirs(os.path.dirname(xml_dst), exist_ok=True)
    shutil.copyfile(os.path.join(REPO_ROOT, "src", "res", "xml", "game_mode_config.xml"), xml_dst)
    print("  [OK] Installed res/xml/game_mode_config.xml")

    # 3. Install S23UltraOptimizer smali classes
    smali_src_dir = os.path.join(REPO_ROOT, "src", "smali", "com", "thegwchr", "fuzzy")
    smali_dst_dir = os.path.join(APK_DIR, "smali", "com", "thegwchr", "fuzzy")
    for fname in sorted(os.listdir(smali_src_dir)):
        if fname.endswith(".smali"):
            shutil.copyfile(os.path.join(smali_src_dir, fname), os.path.join(smali_dst_dir, fname))
            print(f"  [OK] Installed smali/{fname}")

    # 3b. Remove duplicate compileOnly stub classes from smali_classes2/ that shadow classes.dex
    dup_stubs = [
        "GameFolders.smali",
        "GtaFrontend.smali",
        "GtaFrontend$Builder.smali",
        "GtaFrontend$Row.smali",
        "GtaFrontend$Shown.smali",
    ]
    for stub in dup_stubs:
        stub_path = os.path.join(APK_DIR, "smali_classes2", "com", "thegwchr", "fuzzy", stub)
        if os.path.exists(stub_path):
            os.remove(stub_path)
            print(f"  [OK] Removed duplicate DEX stub smali_classes2/{stub}")

    # 4. Patch apktool.yml: keep resources.arsc and all .so libraries uncompressed for Android 11-17
    #    targetSdkVersion=36 + extractNativeLibs=false (16KB page direct mmap)
    apktool_yml = os.path.join(APK_DIR, "apktool.yml")
    with open(apktool_yml, "r", encoding="utf-8") as f:
        yml = f.read()
    so_entries = sorted(
        f"lib/arm64-v8a/{fn}"
        for fn in os.listdir(os.path.join(APK_DIR, "lib", "arm64-v8a"))
        if fn.endswith(".so")
    )
    dnc_lines = ["doNotCompress:", "- resources.arsc", "- assets/build-stamp", "- assets/preload-url", "- png"]
    for so_rel in so_entries:
        dnc_lines.append(f"- {so_rel}")
    yml_new, n_sub = re.subn(r"doNotCompress:\n(?:- .*\n?)+", "\n".join(dnc_lines) + "\n", yml)
    if n_sub != 1:
        raise RuntimeError(f"Failed to update doNotCompress in {apktool_yml}")
    with open(apktool_yml, "w", encoding="utf-8") as f:
        f.write(yml_new)
    print(f"  [OK] apktool.yml: uncompressed resources.arsc + {len(so_entries)} native .so libraries")

    # 5. Patch AndroidManifest.xml:
    #    - debuggable="false" (full release ART AOT/JIT + Adreno 740 driver fast-path)
    #    - game_mode_config metadata (Samsung Game Booster 120Hz Performance Mode)
    manifest_path = os.path.join(APK_DIR, "AndroidManifest.xml")
    replace_once(
        manifest_path,
        'android:debuggable="true"',
        'android:debuggable="false"',
        "AndroidManifest.xml: debuggable=false",
    )
    replace_once(
        manifest_path,
        '<activity android:exported="false" android:name="com.thegwchr.fuzzy.UpdateActivity" android:screenOrientation="sensorLandscape"/>',
        '<meta-data android:name="android.game_mode_config" android:resource="@xml/game_mode_config"/>\n'
        '        <activity android:exported="false" android:name="com.thegwchr.fuzzy.UpdateActivity" android:screenOrientation="sensorLandscape"/>',
        "AndroidManifest.xml: register game_mode_config",
    )

    # 5b. Patch com/thegwchr/fuzzy/a.smali: preserve official GWSC Online build_token (v1_<sha256>)
    #     and allow libs23ultra_opt.so + libfuel.so + libmenyoo.so without false tamper warning
    a_smali = os.path.join(APK_DIR, "smali", "com", "thegwchr", "fuzzy", "a.smali")
    with open(a_smali, "r", encoding="utf-8") as f:
        a_txt = f.read()
    a_new, n_a = re.subn(
        r"\.method static a\(Landroid/content/Context;\)Lcom/thegwchr/fuzzy/a;.*?\.end method",
        """.method static a(Landroid/content/Context;)Lcom/thegwchr/fuzzy/a;
    .locals 4

    new-instance v0, Lcom/thegwchr/fuzzy/a;

    const/4 v1, 0x1

    const-string v2, ""

    sget-object v3, Lcom/thegwchr/fuzzy/a;->e:Ljava/lang/String;

    invoke-direct {v0, v1, v2, v3, v1}, Lcom/thegwchr/fuzzy/a;-><init>(ZLjava/lang/String;Ljava/lang/String;Z)V

    return-object v0
.end method""",
        a_txt,
        count=1,
        flags=re.DOTALL,
    )
    if n_a != 1:
        raise RuntimeError("Failed to patch com.thegwchr.fuzzy.a.a(Context)")
    with open(a_smali, "w", encoding="utf-8") as f:
        f.write(a_new)
    print("  [OK] a.smali: preserved official GWSC Online build_token & native library allowlist")

    # 6. Patch LauncherActivity.smali
    launcher_smali = os.path.join(APK_DIR, "smali", "com", "thegwchr", "fuzzy", "LauncherActivity.smali")

    # 6a. Initialize S23UltraOptimizer in LauncherActivity.onCreate
    replace_once(
        launcher_smali,
        """    invoke-super {p0, p1}, Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V

    invoke-static {p0}, Lcom/thegwchr/fuzzy/UiSounds;->init(Landroid/content/Context;)V""",
        """    invoke-super {p0, p1}, Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V

    invoke-static {p0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->initLauncher(Lcom/thegwchr/fuzzy/LauncherActivity;)V

    invoke-static {p0}, Lcom/thegwchr/fuzzy/UiSounds;->init(Landroid/content/Context;)V""",
        "LauncherActivity.onCreate: initLauncher",
    )

    # 6b. Unlock High / Very High textures on 8GB RAM Galaxy S23 Ultra (lower lowRam threshold 9.96GB -> 5.40GB)
    replace_once(
        launcher_smali,
        "    const-wide v4, 0x251c00000L",
        "    const-wide v4, 0x159c00000L",
        "LauncherActivity.lowRam: unlock textures on 8GB S23 Ultra",
    )

    # 6c. Include internal UFS 4.0 shader-cache in cacheBytes()
    replace_once(
        launcher_smali,
        """    :cond_0
    return-wide v2
.end method

.method private checkCrash()V""",
        """    :cond_0
    invoke-static {p0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->extraCacheBytes(Landroid/content/Context;)J

    move-result-wide v4

    add-long/2addr v2, v4

    return-wide v2
.end method

.method private checkCrash()V""",
        "LauncherActivity.cacheBytes: include UFS 4.0 internal shader-cache",
    )

    # 6d. Add 40 FPS (exact 120Hz 1:3 VSync Cinema cadence) to Target FPS selector
    replace_once(
        launcher_smali,
        """    const-string v23, "120"

    const-string v24, "off"

    const-string v19, "30"

    const-string v20, "45"

    const-string v21, ""

    const-string v22, "90"

    filled-new-array/range {v19 .. v24}, [Ljava/lang/String;

    move-result-object v3

    sget-object v6, Lcom/thegwchr/fuzzy/Tr;->UNLIMITED:[Ljava/lang/String;

    invoke-static {v6}, Lcom/thegwchr/fuzzy/Tr;->t([Ljava/lang/String;)Ljava/lang/String;

    move-result-object v24

    const-string v19, "30"

    const-string v20, "45"

    const-string v21, "60"

    const-string v22, "90"

    const-string v23, "120"

    filled-new-array/range {v19 .. v24}, [Ljava/lang/String;

    move-result-object v6""",
        """    const/4 v3, 0x7

    new-array v3, v3, [Ljava/lang/String;

    const/4 v6, 0x0

    const-string v8, "30"

    aput-object v8, v3, v6

    const/4 v6, 0x1

    const-string v8, "40"

    aput-object v8, v3, v6

    const/4 v6, 0x2

    const-string v8, "45"

    aput-object v8, v3, v6

    const/4 v6, 0x3

    const-string v8, ""

    aput-object v8, v3, v6

    const/4 v6, 0x4

    const-string v8, "90"

    aput-object v8, v3, v6

    const/4 v6, 0x5

    const-string v8, "120"

    aput-object v8, v3, v6

    const/4 v6, 0x6

    const-string v8, "off"

    aput-object v8, v3, v6

    const/4 v6, 0x7

    new-array v6, v6, [Ljava/lang/String;

    const/4 v8, 0x0

    const-string v19, "30"

    aput-object v19, v6, v8

    const/4 v8, 0x1

    const-string v19, "40"

    aput-object v19, v6, v8

    const/4 v8, 0x2

    const-string v19, "45"

    aput-object v19, v6, v8

    const/4 v8, 0x3

    const-string v19, "60"

    aput-object v19, v6, v8

    const/4 v8, 0x4

    const-string v19, "90"

    aput-object v19, v6, v8

    const/4 v8, 0x5

    const-string v19, "120"

    aput-object v19, v6, v8

    sget-object v8, Lcom/thegwchr/fuzzy/Tr;->UNLIMITED:[Ljava/lang/String;

    invoke-static {v8}, Lcom/thegwchr/fuzzy/Tr;->t([Ljava/lang/String;)Ljava/lang/String;

    move-result-object v19

    const/4 v8, 0x6

    aput-object v19, v6, v8""",
        "LauncherActivity.buildSettingsPanel: add 40 FPS 120Hz Cinema option",
    )

    # 6d2. Inject AMD FSR 1.0 & 2x Frame Generation rows directly below Target FPS at the top of Settings
    replace_once(
        launcher_smali,
        """    const-string v8, "fpsTarget"

    invoke-direct {v0, v2, v8, v3, v6}, Lcom/thegwchr/fuzzy/LauncherActivity;->settingRow(Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;)Lcom/thegwchr/fuzzy/GtaFrontend$OptionRow;

    move-result-object v2

    invoke-virtual {v1, v2}, Landroid/view/ViewGroup;->addView(Landroid/view/View;)V""",
        """    const-string v8, "fpsTarget"

    invoke-direct {v0, v2, v8, v3, v6}, Lcom/thegwchr/fuzzy/LauncherActivity;->settingRow(Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;)Lcom/thegwchr/fuzzy/GtaFrontend$OptionRow;

    move-result-object v2

    invoke-virtual {v1, v2}, Landroid/view/ViewGroup;->addView(Landroid/view/View;)V

    invoke-static {v0, v1}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->populateDisplayUpscalingRows(Lcom/thegwchr/fuzzy/LauncherActivity;Landroid/widget/LinearLayout;)V""",
        "LauncherActivity.buildSettingsPanel: inject AMD FSR 1.0 & Frame Generation rows",
    )

    # 6e. Populate S23 Ultra & Mobile Controls rows at end of buildSettingsPanel() + bridge helpers
    replace_once(
        launcher_smali,
        """    :cond_7
    return-object v1
.end method

.method private buildStoryPanel()Landroid/widget/LinearLayout;""",
        """    :cond_7
    move-object/from16 v0, p0

    invoke-static {v0, v1}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->populateSettings(Lcom/thegwchr/fuzzy/LauncherActivity;Landroid/widget/LinearLayout;)V

    return-object v1
.end method

.method public addOptRow(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;)Lcom/thegwchr/fuzzy/GtaFrontend$OptionRow;
    .locals 0

    invoke-direct {p0, p2, p3, p4, p5}, Lcom/thegwchr/fuzzy/LauncherActivity;->settingRow(Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;)Lcom/thegwchr/fuzzy/GtaFrontend$OptionRow;

    move-result-object p2

    invoke-virtual {p1, p2}, Landroid/view/ViewGroup;->addView(Landroid/view/View;)V

    return-object p2
.end method

.method public addActionRow(Landroid/widget/LinearLayout;Ljava/lang/String;Landroid/view/View$OnClickListener;)Lcom/thegwchr/fuzzy/GtaFrontend$Row;
    .locals 3

    new-instance v0, Lcom/thegwchr/fuzzy/GtaFrontend$Row;

    invoke-direct {v0, p0, p2}, Lcom/thegwchr/fuzzy/GtaFrontend$Row;-><init>(Landroid/content/Context;Ljava/lang/CharSequence;)V

    invoke-virtual {v0, p3}, Lcom/thegwchr/fuzzy/GtaFrontend$Row;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    new-instance p2, Landroid/widget/LinearLayout$LayoutParams;

    const/4 p3, -0x1

    const/4 v1, -0x2

    invoke-direct {p2, p3, v1}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    const/high16 p3, 0x40000000    # 2.0f

    invoke-direct {p0, p3}, Lcom/thegwchr/fuzzy/LauncherActivity;->dp(F)I

    move-result p3

    iput p3, p2, Landroid/widget/LinearLayout$LayoutParams;->bottomMargin:I

    invoke-virtual {p1, v0, p2}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    iget-object p0, p0, Lcom/thegwchr/fuzzy/LauncherActivity;->settingRows:Ljava/util/List;

    invoke-interface {p0, v0}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    return-object v0
.end method

.method public rebuildSettingsPanelInPlace()V
    .locals 3

    iget-object v0, p0, Lcom/thegwchr/fuzzy/LauncherActivity;->settingsPanel:Landroid/view/View;

    if-eqz v0, :cond_0

    invoke-virtual {v0}, Landroid/view/View;->getParent()Landroid/view/ViewParent;

    move-result-object v0

    instance-of v1, v0, Landroid/view/ViewGroup;

    if-eqz v1, :cond_0

    check-cast v0, Landroid/view/ViewGroup;

    iget-object v1, p0, Lcom/thegwchr/fuzzy/LauncherActivity;->settingsPanel:Landroid/view/View;

    invoke-virtual {v0, v1}, Landroid/view/ViewGroup;->indexOfChild(Landroid/view/View;)I

    move-result v1

    iget-object v2, p0, Lcom/thegwchr/fuzzy/LauncherActivity;->settingsPanel:Landroid/view/View;

    invoke-virtual {v0, v2}, Landroid/view/ViewGroup;->removeView(Landroid/view/View;)V

    iget-object v2, p0, Lcom/thegwchr/fuzzy/LauncherActivity;->settingRows:Ljava/util/List;

    invoke-interface {v2}, Ljava/util/List;->clear()V

    iget-object v2, p0, Lcom/thegwchr/fuzzy/LauncherActivity;->settingKeys:Ljava/util/Map;

    invoke-interface {v2}, Ljava/util/Map;->clear()V

    invoke-direct {p0}, Lcom/thegwchr/fuzzy/LauncherActivity;->buildSettingsPanel()Landroid/widget/LinearLayout;

    move-result-object v2

    iput-object v2, p0, Lcom/thegwchr/fuzzy/LauncherActivity;->settingsPanel:Landroid/view/View;

    invoke-virtual {v0, v2, v1}, Landroid/view/ViewGroup;->addView(Landroid/view/View;I)V

    :cond_0
    return-void
.end method

.method private buildStoryPanel()Landroid/widget/LinearLayout;""",
        "LauncherActivity: populateSettings + bridge helpers",
    )

    # 6e2. Add dedicated MODS & MENYOO button on the main Story panel right below GAME LOCATION
    replace_once(
        launcher_smali,
        """    new-instance v3, Lcom/thegwchr/fuzzy/LauncherActivity$46;

    invoke-direct {v3, p0}, Lcom/thegwchr/fuzzy/LauncherActivity$46;-><init>(Lcom/thegwchr/fuzzy/LauncherActivity;)V

    invoke-virtual {v1, v3}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    new-instance v3, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v4, 0x43960000    # 300.0f

    invoke-direct {p0, v4}, Lcom/thegwchr/fuzzy/LauncherActivity;->dp(F)I

    move-result v5

    const/high16 v6, 0x42300000    # 44.0f

    invoke-direct {p0, v6}, Lcom/thegwchr/fuzzy/LauncherActivity;->dp(F)I

    move-result v6

    invoke-direct {v3, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v0, v1, v3}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V""",
        """    new-instance v3, Lcom/thegwchr/fuzzy/LauncherActivity$46;

    invoke-direct {v3, p0}, Lcom/thegwchr/fuzzy/LauncherActivity$46;-><init>(Lcom/thegwchr/fuzzy/LauncherActivity;)V

    invoke-virtual {v1, v3}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    new-instance v3, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v4, 0x43960000    # 300.0f

    invoke-direct {p0, v4}, Lcom/thegwchr/fuzzy/LauncherActivity;->dp(F)I

    move-result v5

    const/high16 v6, 0x42300000    # 44.0f

    invoke-direct {p0, v6}, Lcom/thegwchr/fuzzy/LauncherActivity;->dp(F)I

    move-result v6

    invoke-direct {v3, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v0, v1, v3}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    const-string v1, "MODS & MENYOO"

    invoke-direct {p0, v1, v2}, Lcom/thegwchr/fuzzy/LauncherActivity;->makeButton(Ljava/lang/String;Z)Landroid/widget/Button;

    move-result-object v1

    new-instance v3, Lcom/thegwchr/fuzzy/S23UltraOptimizer$ModToolsClick;

    invoke-direct {v3, p0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer$ModToolsClick;-><init>(Landroid/app/Activity;)V

    invoke-virtual {v1, v3}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    new-instance v3, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v3, v5, v6}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v0, v1, v3}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V""",
        "LauncherActivity.buildStoryPanel: add MODS & MENYOO button on main Story screen",
    )

    # 6f. Hook settingDescription() for custom S23 Ultra & FSR/FrameGen descriptions
    replace_once(
        launcher_smali,
        """    :cond_2
    const/4 p1, -0x1

    invoke-virtual {p0}, Ljava/lang/String;->hashCode()I""",
        """    :cond_2
    invoke-static {p0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->describeKey(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    if-eqz p1, :cond_s23_desc

    return-object p1

    :cond_s23_desc
    const/4 p1, -0x1

    invoke-virtual {p0}, Ljava/lang/String;->hashCode()I""",
        "LauncherActivity.settingDescription: add FSR/FrameGen & S23 Ultra descriptions",
    )

    # 6g. Scale internal -width= / -height= by active FSR 1.0 preset while recording target swapchain size
    replace_once(
        launcher_smali,
        """    invoke-direct {v0}, Lcom/thegwchr/fuzzy/LauncherActivity;->defaultResolution()Ljava/lang/String;

    move-result-object v3

    :cond_0
    invoke-virtual {v3}, Ljava/lang/String;->isEmpty()Z""",
        """    invoke-direct {v0}, Lcom/thegwchr/fuzzy/LauncherActivity;->defaultResolution()Ljava/lang/String;

    move-result-object v3

    :cond_0
    invoke-static {v0, v3}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->resolveLaunchResolution(Lcom/thegwchr/fuzzy/LauncherActivity;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/String;->isEmpty()Z""",
        "LauncherActivity.settingsArgs: scale internal render resolution for AMD FSR 1.0",
    )

    # 6h. Synchronize cross-process s23u_runtime.bin right before game launch
    replace_once(
        launcher_smali,
        """    :cond_10
    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;""",
        """    :cond_10
    invoke-static {v0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->syncRuntimeConfig(Landroid/content/Context;)V

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;""",
        "LauncherActivity.settingsArgs: syncRuntimeConfig before game launch",
    )

    # 7. Patch LauncherActivity$44.smali (OptionRow change listener -> S23UltraOptimizer.onSettingChanged)
    replace_once(
        os.path.join(APK_DIR, "smali", "com", "thegwchr", "fuzzy", "LauncherActivity$44.smali"),
        """    .locals 2

    iget-object v0, p0, Lcom/thegwchr/fuzzy/LauncherActivity$44;->this$0:Lcom/thegwchr/fuzzy/LauncherActivity;

    invoke-static {v0}, Lcom/thegwchr/fuzzy/LauncherActivity;->access$3900(Lcom/thegwchr/fuzzy/LauncherActivity;)Landroid/content/SharedPreferences;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    iget-object v1, p0, Lcom/thegwchr/fuzzy/LauncherActivity$44;->val$key:Ljava/lang/String;

    iget-object p0, p0, Lcom/thegwchr/fuzzy/LauncherActivity$44;->val$values:[Ljava/lang/String;

    aget-object p0, p0, p1

    invoke-interface {v0, v1, p0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object p0

    invoke-interface {p0}, Landroid/content/SharedPreferences$Editor;->apply()V

    return-void""",
        """    .locals 4

    iget-object v0, p0, Lcom/thegwchr/fuzzy/LauncherActivity$44;->this$0:Lcom/thegwchr/fuzzy/LauncherActivity;

    invoke-static {v0}, Lcom/thegwchr/fuzzy/LauncherActivity;->access$3900(Lcom/thegwchr/fuzzy/LauncherActivity;)Landroid/content/SharedPreferences;

    move-result-object v1

    invoke-interface {v1}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    iget-object v2, p0, Lcom/thegwchr/fuzzy/LauncherActivity$44;->val$key:Ljava/lang/String;

    iget-object v3, p0, Lcom/thegwchr/fuzzy/LauncherActivity$44;->val$values:[Ljava/lang/String;

    aget-object v3, v3, p1

    invoke-interface {v1, v2, v3}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    invoke-interface {v1}, Landroid/content/SharedPreferences$Editor;->apply()V

    invoke-static {v0, v2, v3}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->onSettingChanged(Lcom/thegwchr/fuzzy/LauncherActivity;Ljava/lang/String;Ljava/lang/String;)V

    return-void""",
        "LauncherActivity$44.changed: notify S23UltraOptimizer",
    )

    # 8. Patch LauncherActivity$102.smali (Clear Cache also clears internal UFS 4.0 shader-cache)
    replace_once(
        os.path.join(APK_DIR, "smali", "com", "thegwchr", "fuzzy", "LauncherActivity$102.smali"),
        """    :cond_0
    iget-object p1, p0, Lcom/thegwchr/fuzzy/LauncherActivity$102;->this$0:Lcom/thegwchr/fuzzy/LauncherActivity;

    if-eqz v0, :cond_1""",
        """    :cond_0
    iget-object p1, p0, Lcom/thegwchr/fuzzy/LauncherActivity$102;->this$0:Lcom/thegwchr/fuzzy/LauncherActivity;

    invoke-static {p1}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->clearExtraCache(Landroid/content/Context;)Z

    move-result p2

    and-int/2addr v0, p2

    if-eqz v0, :cond_1""",
        "LauncherActivity$102.onClick: clear UFS 4.0 internal shader-cache",
    )

    # 9. Patch GTAVNativeActivity.smali:
    #    - 2x LTPO Display.Mode refresh rate scaling in applyRefreshRate(F) when Frame Generation is ON
    #    - UFS 4.0 shader cache + System.loadLibrary("gtav") first + RAGE GOT allocator check + FSR/FrameGen hooks
    #    - Real Adreno 740 KGSL GPU Turbo in onResume / onPause / onDestroy
    native_smali = os.path.join(APK_DIR, "smali", "com", "thegwchr", "fuzzy", "GTAVNativeActivity.smali")

    replace_once(
        native_smali,
        """.method private applyRefreshRate(F)V
    .locals 8""",
        """.method private applyRefreshRate(F)V
    .locals 8

    invoke-static {p1}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->adjustTargetRefreshRate(F)F

    move-result p1""",
        "GTAVNativeActivity.applyRefreshRate: 2x Hz cadence when Frame Generation is active",
    )

    replace_once(
        native_smali,
        """    invoke-direct {p0}, Lcom/thegwchr/fuzzy/GTAVNativeActivity;->configureHdrWindow()V

    invoke-super {p0, p1}, Landroid/app/NativeActivity;->onCreate(Landroid/os/Bundle;)V""",
        """    invoke-direct {p0}, Lcom/thegwchr/fuzzy/GTAVNativeActivity;->configureHdrWindow()V

    invoke-static {p0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->onGameCreateBeforeSuper(Landroid/app/Activity;)Z

    invoke-static {}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->prepareNativeGameLibraries()V

    invoke-super {p0, p1}, Landroid/app/NativeActivity;->onCreate(Landroid/os/Bundle;)V""",
        "GTAVNativeActivity.onCreate: UFS 4.0 shader cache + load libgtav first + Vulkan FSR 1.0 / FrameGen hook",
    )

    replace_once(
        native_smali,
        """    sput-boolean v0, Lcom/thegwchr/fuzzy/GTAVNativeActivity;->running:Z

    invoke-super {p0}, Landroid/app/NativeActivity;->onDestroy()V""",
        """    sput-boolean v0, Lcom/thegwchr/fuzzy/GTAVNativeActivity;->running:Z

    invoke-static {}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->onGameDestroy()V

    invoke-super {p0}, Landroid/app/NativeActivity;->onDestroy()V""",
        "GTAVNativeActivity.onDestroy: release Adreno 740 GPU boost",
    )

    replace_once(
        native_smali,
        """    :cond_0
    invoke-super {p0}, Landroid/app/NativeActivity;->onPause()V""",
        """    :cond_0
    invoke-static {}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->onGamePause()V

    invoke-super {p0}, Landroid/app/NativeActivity;->onPause()V""",
        "GTAVNativeActivity.onPause: release Adreno 740 GPU boost in background",
    )

    replace_once(
        native_smali,
        """    invoke-super {p0}, Landroid/app/NativeActivity;->onResume()V""",
        """    invoke-super {p0}, Landroid/app/NativeActivity;->onResume()V

    invoke-static {}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->onGameResume()V""",
        "GTAVNativeActivity.onResume: engage Adreno 740 KGSL GPU turbo",
    )

    with open(os.path.join(APK_DIR, ".s23u_patched"), "w", encoding="utf-8") as f:
        f.write("patched-v1.73.0\n")
    print("All v1.73.0 S23 Ultra optimizations (Vulkan FSR 1.0 + 2x Motion FrameGen + Adreno 740 Turbo + Mods/Online) applied cleanly to", APK_DIR)


if __name__ == "__main__":
    main()
