#!/usr/bin/env python3
"""
Applies all Samsung Galaxy S23 Ultra v2 optimizations (Native Vulkan AMD FSR 1.0
EASU+RCAS, 2x Motion-Compensated Frame Generation, Adreno 740 KGSL GPU Turbo,
UFS 4.0 Shader Cache, and zero-overhead CPU scheduling) cleanly and idempotently
to a decoded apktool 2.9.3 tree (/tmp/apk293).
"""
import os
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
    # Always start from a fresh decode of /tmp/orig.apk so runs are 100% reproducible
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

    # 2. Install Android 13-16 Game Mode configuration XML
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

    native_act_path = os.path.join(APK_DIR, "smali", "com", "thegwchr", "fuzzy", "GTAVNativeActivity.smali")
    if not os.path.exists("/tmp/orig.apk") and os.path.exists(native_act_path):
        with open(native_act_path, "r", encoding="utf-8") as nf:
            na_txt = nf.read()
        if "S23UltraOptimizer;->onGameCreateBeforeSuper" in na_txt:
            if "prepareNativeGameLibraries()V" not in na_txt:
                replace_once(
                    native_act_path,
                    "    :goto_5\n    invoke-super {p0, p1}, Landroid/app/NativeActivity;->onCreate(Landroid/os/Bundle;)V",
                    "    :goto_5\n    invoke-static {}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->prepareNativeGameLibraries()V\n\n    invoke-super {p0, p1}, Landroid/app/NativeActivity;->onCreate(Landroid/os/Bundle;)V",
                    "GTAVNativeActivity.onCreate: prepareNativeGameLibraries before super.onCreate",
                )
            print("  [OK] Incremental update applied cleanly onto pre-patched tree", APK_DIR)
            return

    # 4. Patch apktool.yml: keep libs23ultra_opt.so uncompressed for direct 16KB mmap (extractNativeLibs=false)
    replace_once(
        os.path.join(APK_DIR, "apktool.yml"),
        "- lib/arm64-v8a/libshv.so",
        "- lib/arm64-v8a/libs23ultra_opt.so\n- lib/arm64-v8a/libshv.so",
        "apktool.yml: doNotCompress libs23ultra_opt.so",
    )

    # 5. Patch AndroidManifest.xml:
    #    - debuggable="false" (release ART JIT/AOT + zero Vulkan debug overhead)
    #    - gameModeConfig="@xml/game_mode_config" (Samsung Game Booster / Android Game Mode)
    #    - Register com.openiv.gtavloader.MainActivity (Mod Tools & 100% Save Installer)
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
        '        <activity android:exported="false" android:name="com.thegwchr.fuzzy.UpdateActivity" android:screenOrientation="sensorLandscape"/>\n'
        '        <activity android:configChanges="density|keyboardHidden|navigation|orientation|screenLayout|screenSize|smallestScreenSize|uiMode" android:exported="false" android:name="com.openiv.gtavloader.MainActivity" android:screenOrientation="sensorLandscape"/>',
        "AndroidManifest.xml: register game_mode_config + com.openiv.gtavloader.MainActivity",
    )

    # 6. Patch LauncherActivity.smali
    launcher_smali = os.path.join(APK_DIR, "smali", "com", "thegwchr", "fuzzy", "LauncherActivity.smali")

    # 6a. Remove forced MANAGE_OVERLAY_PERMISSION redirect on app launch + initialize S23UltraOptimizer v2
    replace_once(
        launcher_smali,
        """    invoke-super {p0, p1}, Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V

    invoke-static {p0}, Landroid/provider/Settings;->canDrawOverlays(Landroid/content/Context;)Z

    move-result v0

    if-nez v0, :cond_0

    new-instance v0, Landroid/content/Intent;

    const-string v1, "android.settings.action.MANAGE_OVERLAY_PERMISSION"

    invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    invoke-virtual {p0, v0}, Landroid/app/Activity;->startActivity(Landroid/content/Intent;)V

    :cond_0
    invoke-static {p0}, Lcom/thegwchr/fuzzy/UiSounds;->init(Landroid/content/Context;)V""",
        """    invoke-super {p0, p1}, Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V

    invoke-static {p0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->initLauncher(Lcom/thegwchr/fuzzy/LauncherActivity;)V

    invoke-static {p0}, Lcom/thegwchr/fuzzy/UiSounds;->init(Landroid/content/Context;)V""",
        "LauncherActivity.onCreate: remove overlay permission hijack + initLauncher v2",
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

    iget-object v0, p0, Lcom/thegwchr/fuzzy/LauncherActivity;->settingsPanel:Landroid/widget/LinearLayout;

    if-eqz v0, :cond_0

    invoke-virtual {v0}, Landroid/view/View;->getParent()Landroid/view/ViewParent;

    move-result-object v0

    instance-of v1, v0, Landroid/view/ViewGroup;

    if-eqz v1, :cond_0

    check-cast v0, Landroid/view/ViewGroup;

    iget-object v1, p0, Lcom/thegwchr/fuzzy/LauncherActivity;->settingsPanel:Landroid/widget/LinearLayout;

    invoke-virtual {v0, v1}, Landroid/view/ViewGroup;->indexOfChild(Landroid/view/View;)I

    move-result v1

    iget-object v2, p0, Lcom/thegwchr/fuzzy/LauncherActivity;->settingsPanel:Landroid/widget/LinearLayout;

    invoke-virtual {v0, v2}, Landroid/view/ViewGroup;->removeView(Landroid/view/View;)V

    iget-object v2, p0, Lcom/thegwchr/fuzzy/LauncherActivity;->settingRows:Ljava/util/List;

    invoke-interface {v2}, Ljava/util/List;->clear()V

    iget-object v2, p0, Lcom/thegwchr/fuzzy/LauncherActivity;->settingKeys:Ljava/util/Map;

    invoke-interface {v2}, Ljava/util/Map;->clear()V

    invoke-direct {p0}, Lcom/thegwchr/fuzzy/LauncherActivity;->buildSettingsPanel()Landroid/widget/LinearLayout;

    move-result-object v2

    iput-object v2, p0, Lcom/thegwchr/fuzzy/LauncherActivity;->settingsPanel:Landroid/widget/LinearLayout;

    invoke-virtual {v0, v2, v1}, Landroid/view/ViewGroup;->addView(Landroid/view/View;I)V

    :cond_0
    return-void
.end method

.method private buildStoryPanel()Landroid/widget/LinearLayout;""",
        "LauncherActivity: populateSettings + bridge helpers",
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
    #    - Direct UFS 4.0 shader cache + libfzvulkan.so FSR 1.0 & FrameGen hooks before super.onCreate
    #    - Zero-overhead conditional OpenIV loading (skip libopeniv.so when game/mods is empty)
    #    - Optional Trainer loading (no forced overlay permission screen; load libshv + BhaiMenuService only when enabled)
    #    - Real Adreno 740 KGSL GPU Turbo in onResume / onPause / onDestroy (zero background /proc polling!)
    native_smali = os.path.join(APK_DIR, "smali", "com", "thegwchr", "fuzzy", "GTAVNativeActivity.smali")

    replace_once(
        native_smali,
        """\.method private applyRefreshRate(F)V
    .locals 8"""[1:],
        """.method private applyRefreshRate(F)V
    .locals 8

    invoke-static {p1}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->adjustTargetRefreshRate(F)F

    move-result p1""",
        "GTAVNativeActivity.applyRefreshRate: 2x Hz cadence when Frame Generation is active",
    )

    replace_once(
        native_smali,
        """    invoke-direct {p0}, Lcom/thegwchr/fuzzy/GTAVNativeActivity;->configureHdrWindow()V

    :try_start_0
    const-string v0, "openiv"

    invoke-static {v0}, Ljava/lang/System;->loadLibrary(Ljava/lang/String;)V
    :try_end_0
    .catch Ljava/lang/LinkageError; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_5

    :catch_0
    move-exception v0

    invoke-virtual {v0}, Ljava/lang/Throwable;->printStackTrace()V

    :goto_5
    invoke-super {p0, p1}, Landroid/app/NativeActivity;->onCreate(Landroid/os/Bundle;)V""",
        """    invoke-direct {p0}, Lcom/thegwchr/fuzzy/GTAVNativeActivity;->configureHdrWindow()V

    invoke-static {p0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->onGameCreateBeforeSuper(Landroid/app/Activity;)Z

    move-result v0

    if-eqz v0, :goto_5

    :try_start_0
    const-string v0, "openiv"

    invoke-static {v0}, Ljava/lang/System;->loadLibrary(Ljava/lang/String;)V
    :try_end_0
    .catch Ljava/lang/LinkageError; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_5

    :catch_0
    move-exception v0

    invoke-virtual {v0}, Ljava/lang/Throwable;->printStackTrace()V

    :goto_5
    invoke-static {}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->prepareNativeGameLibraries()V

    invoke-super {p0, p1}, Landroid/app/NativeActivity;->onCreate(Landroid/os/Bundle;)V""",
        "GTAVNativeActivity.onCreate: UFS 4.0 shader cache + load libgtav first + Vulkan FSR 1.0 / FrameGen hook + smart OpenIV bypass",
    )

    replace_once(
        native_smali,
        """    invoke-direct {p0}, Lcom/thegwchr/fuzzy/GTAVNativeActivity;->registerBackAsEscape()V

    invoke-static {p0}, Landroid/provider/Settings;->canDrawOverlays(Landroid/content/Context;)Z

    move-result v0

    if-nez v0, :cond_9

    new-instance v0, Landroid/content/Intent;

    const-string v1, "android.settings.action.MANAGE_OVERLAY_PERMISSION"

    invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    invoke-virtual {p0, v0}, Landroid/app/Activity;->startActivity(Landroid/content/Intent;)V

    goto :goto_7

    :cond_9
    :try_start_1
    const-string v0, "shv"

    invoke-static {v0}, Ljava/lang/System;->loadLibrary(Ljava/lang/String;)V
    :try_end_1
    .catch Ljava/lang/LinkageError; {:try_start_1 .. :try_end_1} :catch_1

    goto :goto_6

    :catch_1
    move-exception v0

    :goto_6
    new-instance v0, Landroid/content/Intent;

    const-class v1, Lcom/openiv/gtavloader/BhaiMenuService;

    invoke-direct {v0, p0, v1}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    invoke-virtual {p0, v0}, Landroid/content/Context;->startForegroundService(Landroid/content/Intent;)Landroid/content/ComponentName;

    :goto_7
    return-void""",
        """    invoke-direct {p0}, Lcom/thegwchr/fuzzy/GTAVNativeActivity;->registerBackAsEscape()V

    invoke-static {p0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->onGameCreateAfterSuper(Landroid/app/Activity;)V

    return-void""",
        "GTAVNativeActivity.onCreate: optional Trainer overlay",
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
        """    invoke-static {v0}, Lcom/openiv/gtavloader/BhaiMenuService;->setGameVisible(Z)V

    invoke-static {}, Lcom/thegwchr/fuzzy/NSAutoPause;->start()V""",
        """    invoke-static {v0}, Lcom/openiv/gtavloader/BhaiMenuService;->setGameVisible(Z)V

    invoke-static {}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->onGamePause()V

    invoke-static {}, Lcom/thegwchr/fuzzy/NSAutoPause;->start()V""",
        "GTAVNativeActivity.onPause: release Adreno 740 GPU boost in background",
    )

    replace_once(
        native_smali,
        """    invoke-static {}, Lcom/thegwchr/fuzzy/NSAutoPause;->cancel()V

    const/4 v0, 0x1

    invoke-static {v0}, Lcom/openiv/gtavloader/BhaiMenuService;->setGameVisible(Z)V""",
        """    invoke-static {}, Lcom/thegwchr/fuzzy/NSAutoPause;->cancel()V

    invoke-static {}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->onGameResume()V

    const/4 v0, 0x1

    invoke-static {v0}, Lcom/openiv/gtavloader/BhaiMenuService;->setGameVisible(Z)V""",
        "GTAVNativeActivity.onResume: engage Adreno 740 KGSL GPU turbo",
    )

    # 10. Patch NSAutoPause.smali: respect Background Multitask Keep-Alive setting instead of killing after 50s
    replace_once(
        os.path.join(APK_DIR, "smali", "com", "thegwchr", "fuzzy", "NSAutoPause.smali"),
        """    invoke-static {}, Lcom/thegwchr/fuzzy/NSAutoPause;->cancel()V

    sget-object v0, Lcom/thegwchr/fuzzy/NSAutoPause;->handler:Landroid/os/Handler;

    sget-object v1, Lcom/thegwchr/fuzzy/NSAutoPause;->task:Lcom/thegwchr/fuzzy/NSAutoPause;

    const-wide/32 v2, 0xc350

    invoke-virtual {v0, v1, v2, v3}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    return-void""",
        """    invoke-static {}, Lcom/thegwchr/fuzzy/NSAutoPause;->cancel()V

    invoke-static {}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->getBgTimeoutMs()I

    move-result v0

    if-lez v0, :cond_keep_alive

    int-to-long v2, v0

    sget-object v0, Lcom/thegwchr/fuzzy/NSAutoPause;->handler:Landroid/os/Handler;

    sget-object v1, Lcom/thegwchr/fuzzy/NSAutoPause;->task:Lcom/thegwchr/fuzzy/NSAutoPause;

    invoke-virtual {v0, v1, v2, v3}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    :cond_keep_alive
    return-void""",
        "NSAutoPause.start: honor Background Multitask Keep-Alive setting",
    )

    # 11. Patch NSApplication.smali: clean English save import toast + quiet pre-permission warning
    replace_once(
        os.path.join(APK_DIR, "smali", "com", "thegwchr", "fuzzy", "NSApplication.smali"),
        """    :cond_1
    const-string v5, "Save game berhasil diimpor"

    const/4 v6, 0x1

    invoke-static {p0, v5, v6}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object v5

    invoke-virtual {v5}, Landroid/widget/Toast;->show()V""",
        """    :cond_1
    const-string v5, "GTA V 100% Save Data Ready"

    const/4 v6, 0x0

    invoke-static {p0, v5, v6}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object v5

    invoke-virtual {v5}, Landroid/widget/Toast;->show()V""",
        "NSApplication: clean English save import toast",
    )
    replace_once(
        os.path.join(APK_DIR, "smali", "com", "thegwchr/fuzzy".replace("/", os.sep), "NSApplication.smali"),
        """    :catch_0
    move-exception v0

    const-string v1, "NS_SaveImport"

    const-string v2, "Import failed"

    invoke-static {v1, v2, v0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    const-string v1, "Import save gagal; periksa userdata"

    const/4 v2, 0x1

    invoke-static {p0, v1, v2}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object v1

    invoke-virtual {v1}, Landroid/widget/Toast;->show()V

    return-void""",
        """    :catch_0
    move-exception v0

    const-string v1, "NS_SaveImport"

    const-string v2, "Deferred until storage permission granted"

    invoke-static {v1, v2, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    return-void""",
        "NSApplication: remove noisy first-boot error toast",
    )

    # 12. Patch com.openiv.gtavloader.ExitClick.smali: return cleanly to Launcher instead of killing process
    replace_once(
        os.path.join(APK_DIR, "smali_classes2", "com", "openiv", "gtavloader", "ExitClick.smali"),
        """    invoke-virtual {v0}, Landroid/app/Activity;->finishAndRemoveTask()V
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_1

    :catch_1
    :cond_0
    invoke-static {}, Landroid/os/Process;->myPid()I

    move-result v1

    invoke-static {v1}, Landroid/os/Process;->killProcess(I)V

    const/4 v1, 0x0

    invoke-static {v1}, Ljava/lang/System;->exit(I)V

    return-void""",
        """    invoke-virtual {v0}, Landroid/app/Activity;->finish()V
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_1

    :catch_1
    :cond_0
    return-void""",
        "ExitClick.onClick: return cleanly to Launcher without killing process",
    )

    with open(os.path.join(APK_DIR, ".s23u_patched"), "w", encoding="utf-8") as f:
        f.write("patched-v2\n")
    print("All v2 optimizations (Vulkan FSR 1.0 + 2x Motion FrameGen + Adreno 740 Turbo) applied cleanly to", APK_DIR)


if __name__ == "__main__":
    main()
