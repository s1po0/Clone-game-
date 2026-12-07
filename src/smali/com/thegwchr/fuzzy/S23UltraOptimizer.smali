.class public final Lcom/thegwchr/fuzzy/S23UltraOptimizer;
.super Ljava/lang/Object;
.source "S23UltraOptimizer.java"


# static fields
.field private static volatile sBgTimeoutMs:I

.field private static volatile sFrameGenMode:I

.field private static volatile sFsrMode:I

.field private static volatile sFsrSharpness:F

.field private static volatile sGpuBoost:Z

.field private static volatile sIsS23Ultra:Z

.field private static volatile sNativeLoaded:Z

.field private static volatile sOpenIvMode:I

.field private static volatile sTargetOutH:I

.field private static volatile sTargetOutW:I

.field private static volatile sTrainer:Z

.field private static volatile sUfsCache:Z


# direct methods
.method static constructor <clinit>()V
    .locals 2

    const/4 v0, 0x1

    sput-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sUfsCache:Z

    const/4 v1, 0x2

    sput v1, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sFsrMode:I

    const/high16 v1, 0x3f400000    # 0.75f

    sput v1, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sFsrSharpness:F

    const/4 v1, 0x0

    sput v1, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sFrameGenMode:I

    sput v1, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sBgTimeoutMs:I

    :try_start_0
    const-string v1, "s23ultra_opt"

    invoke-static {v1}, Ljava/lang/System;->loadLibrary(Ljava/lang/String;)V

    sput-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sNativeLoaded:Z
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_0

    :catchall_0
    const/4 v0, 0x0

    sput-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sNativeLoaded:Z

    :goto_0
    return-void
.end method

.method private constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method private static native nativeConfigureFsrAndFrameGen(IFIII)V
.end method

.method private static native nativeEarlyInit(Ljava/lang/String;Ljava/lang/String;)Z
.end method

.method private static native nativeInstallVulkanHooks()V
.end method

.method private static native nativeSetAdrenoTurbo(Z)V
.end method

.method public static getHardwareSummary()Ljava/lang/String;
    .locals 2

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    sget-object v1, Landroid/os/Build;->MODEL:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, " \u2022 Vulkan FSR 1.0 (EASU+RCAS) + 2x Motion FrameGen"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method public static parseFsrMode(Ljava/lang/String;)I
    .locals 2

    const/4 v0, 0x2

    if-nez p0, :cond_0

    return v0

    :cond_0
    const-string v1, "off"

    invoke-virtual {v1, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    const/4 p0, 0x0

    return p0

    :cond_1
    const-string v1, "ultra_q"

    invoke-virtual {v1, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_2

    const/4 p0, 0x1

    return p0

    :cond_2
    const-string v1, "balanced"

    invoke-virtual {v1, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_3

    const/4 p0, 0x3

    return p0

    :cond_3
    const-string v1, "perf"

    invoke-virtual {v1, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_4

    const/4 p0, 0x4

    return p0

    :cond_4
    return v0
.end method

.method public static parseRcasSharpness(Ljava/lang/String;)F
    .locals 2

    const/high16 v0, 0x3f400000    # 0.75f

    if-nez p0, :cond_0

    return v0

    :cond_0
    const-string v1, "low"

    invoke-virtual {v1, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    const v0, 0x3e99999a    # 0.30f

    return v0

    :cond_1
    const-string v1, "med"

    invoke-virtual {v1, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_2

    const v0, 0x3f0ccccd    # 0.55f

    return v0

    :cond_2
    const-string v1, "ultra"

    invoke-virtual {v1, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_3

    const v0, 0x3f6b851f    # 0.92f

    return v0

    :cond_3
    return v0
.end method

.method public static computeScaledRes(Landroid/app/Activity;II)Ljava/lang/String;
    .locals 3

    new-instance v0, Landroid/graphics/Point;

    invoke-direct {v0}, Landroid/graphics/Point;-><init>()V

    invoke-virtual {p0}, Landroid/app/Activity;->getWindowManager()Landroid/view/WindowManager;

    move-result-object p0

    invoke-interface {p0}, Landroid/view/WindowManager;->getDefaultDisplay()Landroid/view/Display;

    move-result-object p0

    invoke-virtual {p0, v0}, Landroid/view/Display;->getRealSize(Landroid/graphics/Point;)V

    iget p0, v0, Landroid/graphics/Point;->x:I

    iget v1, v0, Landroid/graphics/Point;->y:I

    invoke-static {p0, v1}, Ljava/lang/Math;->max(II)I

    move-result p0

    iget v1, v0, Landroid/graphics/Point;->x:I

    iget v0, v0, Landroid/graphics/Point;->y:I

    invoke-static {v1, v0}, Ljava/lang/Math;->min(II)I

    move-result v0

    # Cap preset base to FHD+ (2340x1080) even if OneUI WQHD+ (3088x1440) is active
    const/16 v1, 0x924

    if-le p0, v1, :cond_0

    mul-int/2addr v0, v1

    div-int/2addr v0, p0

    move p0, v1

    :cond_0
    and-int/lit8 p0, p0, -0x2

    and-int/lit8 v0, v0, -0x2

    if-lez p0, :cond_1

    if-lez v0, :cond_1

    mul-int/2addr p0, p1

    div-int/2addr p0, p2

    and-int/lit8 p0, p0, -0x2

    mul-int/2addr v0, p1

    div-int/2addr v0, p2

    and-int/lit8 v0, v0, -0x2

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string p0, "x"

    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0

    :cond_1
    const-string p0, ""

    return-object p0
.end method

.method public static resolveLaunchResolution(Lcom/thegwchr/fuzzy/LauncherActivity;Ljava/lang/String;)Ljava/lang/String;
    .locals 7

    if-eqz p1, :cond_7

    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_0

    goto/16 :goto_3

    :cond_0
    :try_start_0
    const-string v0, "x"

    invoke-virtual {p1, v0}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v0

    array-length v1, v0

    const/4 v2, 0x2

    if-ge v1, v2, :cond_1

    return-object p1

    :cond_1
    const/4 v1, 0x0

    aget-object v3, v0, v1

    invoke-static {v3}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v3

    const/4 v4, 0x1

    aget-object v0, v0, v4

    invoke-static {v0}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v0

    and-int/lit8 v3, v3, -0x2

    and-int/lit8 v0, v0, -0x2

    sput v3, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sTargetOutW:I

    sput v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sTargetOutH:I

    const-string v5, "launcher"

    invoke-virtual {p0, v5, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object p0

    const-string v1, "s23_fsr_mode"

    const-string v5, "quality"

    invoke-interface {p0, v1, v5}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->parseFsrMode(Ljava/lang/String;)I

    move-result p0

    if-gtz p0, :cond_2

    return-object p1

    :cond_2
    # Scale internal render resolution down according to FSR 1.0 preset
    const/16 v1, 0xa

    if-ne p0, v4, :cond_3

    # Ultra Quality: 1.30x (10 / 13)
    const/16 v5, 0xd

    goto :goto_0

    :cond_3
    if-ne p0, v2, :cond_4

    # Quality: 1.50x (2 / 3)
    const/4 v1, 0x2

    const/4 v5, 0x3

    goto :goto_0

    :cond_4
    const/4 v6, 0x3

    if-ne p0, v6, :cond_5

    # Balanced: 1.70x (10 / 17)
    const/16 v5, 0x11

    goto :goto_0

    :cond_5
    # Performance: 2.00x (1 / 2)
    const/4 v1, 0x1

    const/4 v5, 0x2

    :goto_0
    mul-int v6, v3, v1

    div-int/2addr v6, v5

    and-int/lit8 v6, v6, -0x2

    mul-int/2addr v0, v1

    div-int/2addr v0, v5

    and-int/lit8 v0, v0, -0x2

    const/16 p0, 0x280

    if-ge v6, p0, :cond_6

    move v6, p0

    const/16 v0, 0x168

    :cond_6
    new-instance p0, Ljava/lang/StringBuilder;

    invoke-direct {p0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p0, v6}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v1, "x"

    invoke-virtual {p0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p0, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-object p0

    :catchall_0
    :cond_7
    :goto_3
    return-object p1
.end method

.method public static adjustTargetRefreshRate(F)F
    .locals 2

    sget v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sFrameGenMode:I

    if-lez v0, :cond_0

    const/4 v0, 0x0

    cmpl-float v0, p0, v0

    if-lez v0, :cond_0

    const/high16 v0, 0x42820000    # 65.0f

    cmpg-float v0, p0, v0

    if-gtz v0, :cond_0

    const/high16 v0, 0x40000000    # 2.0f

    mul-float/2addr p0, v0

    :cond_0
    return p0
.end method

.method public static syncHdrFile(Landroid/content/Context;Z)V
    .locals 2

    :try_start_0
    invoke-static {p0}, Lcom/thegwchr/fuzzy/GameFolders;->user(Landroid/content/Context;)Ljava/io/File;

    move-result-object p0

    invoke-virtual {p0}, Ljava/io/File;->mkdirs()Z

    new-instance v0, Ljava/io/File;

    const-string v1, "hdr_enable"

    invoke-direct {v0, p0, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    if-eqz p1, :cond_0

    invoke-virtual {v0}, Ljava/io/File;->exists()Z

    move-result p0

    if-nez p0, :cond_1

    invoke-virtual {v0}, Ljava/io/File;->createNewFile()Z

    goto :goto_0

    :cond_0
    invoke-virtual {v0}, Ljava/io/File;->exists()Z

    move-result p0

    if-eqz p0, :cond_1

    invoke-virtual {v0}, Ljava/io/File;->delete()Z
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_1
    :goto_0
    return-void
.end method

.method public static syncRuntimeConfig(Landroid/content/Context;)V
    .locals 7

    const-string v0, "launcher"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v2, "s23_fsr_mode"

    const-string v3, "quality"

    invoke-interface {v0, v2, v3}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-static {v2}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->parseFsrMode(Ljava/lang/String;)I

    move-result v2

    sput v2, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sFsrMode:I

    const-string v2, "s23_fsr_sharp"

    const-string v3, "high"

    invoke-interface {v0, v2, v3}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-static {v2}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->parseRcasSharpness(Ljava/lang/String;)F

    move-result v2

    sput v2, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sFsrSharpness:F

    const-string v2, "s23_frame_gen"

    const-string v3, "off"

    invoke-interface {v0, v2, v3}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    const-string v4, "2x"

    invoke-virtual {v4, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    sput v2, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sFrameGenMode:I

    const-string v2, "s23_gpu_boost"

    const-string v4, "1"

    invoke-interface {v0, v2, v4}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v4, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    sput-boolean v2, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sGpuBoost:Z

    const-string v2, "s23_ufs_cache"

    invoke-interface {v0, v2, v4}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v4, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    sput-boolean v2, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sUfsCache:Z

    const-string v2, "s23_openiv"

    const-string v5, "auto"

    invoke-interface {v0, v2, v5}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    const-string v5, "on"

    invoke-virtual {v5, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    const/4 v6, 0x2

    if-eqz v5, :cond_0

    const/4 v2, 0x1

    goto :goto_0

    :cond_0
    invoke-virtual {v3, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_1

    move v2, v6

    goto :goto_0

    :cond_1
    move v2, v1

    :goto_0
    sput v2, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sOpenIvMode:I

    const-string v3, "s23_trainer"

    const-string v5, ""

    invoke-interface {v0, v3, v5}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v4, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    sput-boolean v3, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sTrainer:Z

    const-string v3, "s23_bg_keep"

    const-string v4, "keep"

    invoke-interface {v0, v3, v4}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    const-string v3, "1m"

    invoke-virtual {v3, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_2

    const v1, 0xea60

    goto :goto_1

    :cond_2
    const-string v3, "5m"

    invoke-virtual {v3, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_3

    const v1, 0x493e0

    :cond_3
    :goto_1
    sput v1, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sBgTimeoutMs:I

    invoke-static {p0, v2}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->syncOpenIvMarker(Landroid/content/Context;I)V

    invoke-static {p0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->writeRuntimeBin(Landroid/content/Context;)V

    return-void
.end method

.method private static syncOpenIvMarker(Landroid/content/Context;I)V
    .locals 2

    :try_start_0
    invoke-static {p0}, Lcom/thegwchr/fuzzy/GameFolders;->game(Landroid/content/Context;)Ljava/io/File;

    move-result-object p0

    new-instance v0, Ljava/io/File;

    const-string v1, "openiv.disabled"

    invoke-direct {v0, p0, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    const/4 v1, 0x2

    if-ne p1, v1, :cond_0

    invoke-virtual {p0}, Ljava/io/File;->mkdirs()Z

    invoke-virtual {v0}, Ljava/io/File;->createNewFile()Z

    goto :goto_0

    :cond_0
    invoke-virtual {v0}, Ljava/io/File;->exists()Z

    move-result p0

    if-eqz p0, :cond_1

    invoke-virtual {v0}, Ljava/io/File;->delete()Z
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_1
    :goto_0
    return-void
.end method

.method private static writeRuntimeBin(Landroid/content/Context;)V
    .locals 3

    :try_start_0
    new-instance v0, Ljava/io/File;

    invoke-virtual {p0}, Landroid/content/Context;->getNoBackupFilesDir()Ljava/io/File;

    move-result-object p0

    const-string v1, "s23u_runtime.bin"

    invoke-direct {v0, p0, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    new-instance p0, Ljava/io/DataOutputStream;

    new-instance v1, Ljava/io/FileOutputStream;

    invoke-direct {v1, v0}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V

    invoke-direct {p0, v1}, Ljava/io/DataOutputStream;-><init>(Ljava/io/OutputStream;)V

    const v0, 0x53323332

    invoke-virtual {p0, v0}, Ljava/io/DataOutputStream;->writeInt(I)V

    sget v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sFsrMode:I

    invoke-virtual {p0, v0}, Ljava/io/DataOutputStream;->writeInt(I)V

    sget v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sFsrSharpness:F

    invoke-virtual {p0, v0}, Ljava/io/DataOutputStream;->writeFloat(F)V

    sget v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sFrameGenMode:I

    invoke-virtual {p0, v0}, Ljava/io/DataOutputStream;->writeInt(I)V

    sget v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sTargetOutW:I

    invoke-virtual {p0, v0}, Ljava/io/DataOutputStream;->writeInt(I)V

    sget v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sTargetOutH:I

    invoke-virtual {p0, v0}, Ljava/io/DataOutputStream;->writeInt(I)V

    sget-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sGpuBoost:Z

    invoke-virtual {p0, v0}, Ljava/io/DataOutputStream;->writeBoolean(Z)V

    sget-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sUfsCache:Z

    invoke-virtual {p0, v0}, Ljava/io/DataOutputStream;->writeBoolean(Z)V

    sget v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sOpenIvMode:I

    invoke-virtual {p0, v0}, Ljava/io/DataOutputStream;->writeInt(I)V

    sget-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sTrainer:Z

    invoke-virtual {p0, v0}, Ljava/io/DataOutputStream;->writeBoolean(Z)V

    sget v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sBgTimeoutMs:I

    invoke-virtual {p0, v0}, Ljava/io/DataOutputStream;->writeInt(I)V

    invoke-virtual {p0}, Ljava/io/DataOutputStream;->close()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    return-void
.end method

.method public static loadRuntimeConfig(Landroid/content/Context;)V
    .locals 3

    :try_start_0
    new-instance v0, Ljava/io/File;

    invoke-virtual {p0}, Landroid/content/Context;->getNoBackupFilesDir()Ljava/io/File;

    move-result-object v1

    const-string v2, "s23u_runtime.bin"

    invoke-direct {v0, v1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/io/File;->isFile()Z

    move-result v1

    if-eqz v1, :cond_0

    new-instance v1, Ljava/io/DataInputStream;

    new-instance v2, Ljava/io/FileInputStream;

    invoke-direct {v2, v0}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    invoke-direct {v1, v2}, Ljava/io/DataInputStream;-><init>(Ljava/io/InputStream;)V

    invoke-virtual {v1}, Ljava/io/DataInputStream;->readInt()I

    move-result v0

    const v2, 0x53323332

    if-ne v0, v2, :cond_0

    invoke-virtual {v1}, Ljava/io/DataInputStream;->readInt()I

    move-result v0

    sput v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sFsrMode:I

    invoke-virtual {v1}, Ljava/io/DataInputStream;->readFloat()F

    move-result v0

    sput v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sFsrSharpness:F

    invoke-virtual {v1}, Ljava/io/DataInputStream;->readInt()I

    move-result v0

    sput v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sFrameGenMode:I

    invoke-virtual {v1}, Ljava/io/DataInputStream;->readInt()I

    move-result v0

    sput v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sTargetOutW:I

    invoke-virtual {v1}, Ljava/io/DataInputStream;->readInt()I

    move-result v0

    sput v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sTargetOutH:I

    invoke-virtual {v1}, Ljava/io/DataInputStream;->readBoolean()Z

    move-result v0

    sput-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sGpuBoost:Z

    invoke-virtual {v1}, Ljava/io/DataInputStream;->readBoolean()Z

    move-result v0

    sput-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sUfsCache:Z

    invoke-virtual {v1}, Ljava/io/DataInputStream;->readInt()I

    move-result v0

    sput v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sOpenIvMode:I

    invoke-virtual {v1}, Ljava/io/DataInputStream;->readBoolean()Z

    move-result v0

    sput-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sTrainer:Z

    invoke-virtual {v1}, Ljava/io/DataInputStream;->readInt()I

    move-result v0

    sput v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sBgTimeoutMs:I

    invoke-virtual {v1}, Ljava/io/DataInputStream;->close()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-void

    :catchall_0
    :cond_0
    invoke-static {p0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->syncRuntimeConfig(Landroid/content/Context;)V

    return-void
.end method

.method public static applyProfile(Lcom/thegwchr/fuzzy/LauncherActivity;Ljava/lang/String;)V
    .locals 9

    const-string v0, "launcher"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v1, "s23_profile"

    invoke-interface {v0, v1, p1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string v1, "s23_ufs_cache"

    const-string v2, "1"

    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string v1, "threadPinning2"

    const-string v3, "on"

    invoke-interface {v0, v1, v3}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string v1, "s23_fsr_sharp"

    const-string v3, "high"

    invoke-interface {v0, v1, v3}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string v1, "s23_fsr_60"

    invoke-virtual {v1, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    const-string v3, "s23_gpu_boost"

    const-string v4, "textureQuality"

    const-string v5, "quality"

    const-string v6, "s23_frame_gen"

    const-string v7, "s23_fsr_mode"

    const-string v8, ""

    if-eqz v1, :cond_0

    const/4 p1, 0x3

    const/4 v1, 0x4

    invoke-static {p0, p1, v1}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->computeScaledRes(Landroid/app/Activity;II)Ljava/lang/String;

    move-result-object p0

    const-string p1, "resolution"

    invoke-interface {v0, p1, p0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-interface {v0, v7, v5}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "off"

    invoke-interface {v0, v6, p0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "fpsTarget"

    invoke-interface {v0, p0, v8}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "vsync"

    invoke-interface {v0, p0, v8}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "low"

    invoke-interface {v0, v5, p0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "0"

    invoke-interface {v0, v4, p0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-interface {v0, v3, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    goto/16 :goto_0

    :cond_0
    const-string v1, "s23_fg_120"

    invoke-virtual {v1, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    const/4 p1, 0x3

    const/4 v1, 0x4

    invoke-static {p0, p1, v1}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->computeScaledRes(Landroid/app/Activity;II)Ljava/lang/String;

    move-result-object p0

    const-string p1, "resolution"

    invoke-interface {v0, p1, p0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "balanced"

    invoke-interface {v0, v7, p0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "2x"

    invoke-interface {v0, v6, p0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "fpsTarget"

    invoke-interface {v0, p0, v8}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "vsync"

    invoke-interface {v0, p0, v8}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "low"

    invoke-interface {v0, v5, p0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "0"

    invoke-interface {v0, v4, p0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-interface {v0, v3, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    goto/16 :goto_0

    :cond_1
    const-string v1, "s23_fsr_bal"

    invoke-virtual {v1, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_2

    const/4 p1, 0x3

    const/4 v1, 0x4

    invoke-static {p0, p1, v1}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->computeScaledRes(Landroid/app/Activity;II)Ljava/lang/String;

    move-result-object p0

    const-string p1, "resolution"

    invoke-interface {v0, p1, p0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-interface {v0, v7, v5}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "off"

    invoke-interface {v0, v6, p0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "fpsTarget"

    invoke-interface {v0, p0, v8}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "vsync"

    invoke-interface {v0, p0, v8}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-interface {v0, v5, v8}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-interface {v0, v4, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-interface {v0, v3, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    goto :goto_0

    :cond_2
    const-string v1, "s23_fg_ultra"

    invoke-virtual {v1, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_3

    const/4 p1, 0x5

    const/4 v1, 0x6

    invoke-static {p0, p1, v1}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->computeScaledRes(Landroid/app/Activity;II)Ljava/lang/String;

    move-result-object p0

    const-string p1, "resolution"

    invoke-interface {v0, p1, p0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-interface {v0, v7, v5}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "2x"

    invoke-interface {v0, v6, p0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "fpsTarget"

    const-string p1, "45"

    invoke-interface {v0, p0, p1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "vsync"

    invoke-interface {v0, p0, v8}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "high"

    invoke-interface {v0, v5, p0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-interface {v0, v4, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-interface {v0, v3, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    goto :goto_0

    :cond_3
    const-string v1, "s23_cool"

    invoke-virtual {v1, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_4

    const/4 p1, 0x3

    const/4 v1, 0x4

    invoke-static {p0, p1, v1}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->computeScaledRes(Landroid/app/Activity;II)Ljava/lang/String;

    move-result-object p0

    const-string p1, "resolution"

    invoke-interface {v0, p1, p0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "perf"

    invoke-interface {v0, v7, p0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "2x"

    invoke-interface {v0, v6, p0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "fpsTarget"

    const-string p1, "30"

    invoke-interface {v0, p0, p1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "vsync"

    invoke-interface {v0, p0, v8}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "low"

    invoke-interface {v0, v5, p0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "0"

    invoke-interface {v0, v4, p0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-interface {v0, v3, v8}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    :cond_4
    :goto_0
    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    return-void
.end method

.method public static initLauncher(Lcom/thegwchr/fuzzy/LauncherActivity;)V
    .locals 8

    const-string v0, "launcher"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v2, "touch_layouts_v1"

    invoke-virtual {p0, v2, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v2

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v3

    const-string v4, "gyro_aim"

    invoke-interface {v2, v4, v1}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v4

    const-string v5, "1"

    const-string v6, ""

    if-eqz v4, :cond_0

    move-object v4, v5

    goto :goto_0

    :cond_0
    move-object v4, v6

    :goto_0
    const-string v7, "s23_gyro"

    invoke-interface {v3, v7, v4}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string v4, "steering_buttons"

    invoke-interface {v2, v4, v1}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v4

    if-eqz v4, :cond_1

    move-object v4, v5

    goto :goto_1

    :cond_1
    move-object v4, v6

    :goto_1
    const-string v7, "s23_steer"

    invoke-interface {v3, v7, v4}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string v4, "show_more"

    invoke-interface {v2, v4, v1}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v2

    if-eqz v2, :cond_2

    move-object v2, v5

    goto :goto_2

    :cond_2
    move-object v2, v6

    :goto_2
    const-string v4, "s23_more_hud"

    invoke-interface {v3, v4, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    new-instance v2, Ljava/io/File;

    invoke-static {p0}, Lcom/thegwchr/fuzzy/GameFolders;->user(Landroid/content/Context;)Ljava/io/File;

    move-result-object v4

    const-string v7, "hdr_enable"

    invoke-direct {v2, v4, v7}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v2}, Ljava/io/File;->isFile()Z

    move-result v2

    if-eqz v2, :cond_3

    move-object v2, v5

    goto :goto_3

    :cond_3
    move-object v2, v6

    :goto_3
    const-string v4, "s23_hdr"

    invoke-interface {v3, v4, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    # Automatic v2 migration: fixes slow v1 75% unscaled + High Texture settings -> fast FSR 1.0 Quality!
    const-string v2, "s23_auto_tuned_v2"

    invoke-interface {v0, v2, v1}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v0

    if-nez v0, :cond_4

    const/4 v0, 0x1

    invoke-interface {v3, v2, v0}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    const-string v0, "s23_ufs_cache"

    invoke-interface {v3, v0, v5}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string v0, "s23_bg_keep"

    const-string v1, "keep"

    invoke-interface {v3, v0, v1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string v0, "s23_openiv"

    const-string v1, "auto"

    invoke-interface {v3, v0, v1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string v0, "s23_gyro_sens"

    const-string v1, "2.0"

    invoke-interface {v3, v0, v1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-interface {v3}, Landroid/content/SharedPreferences$Editor;->apply()V

    const-string v0, "s23_fsr_60"

    invoke-static {p0, v0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->applyProfile(Lcom/thegwchr/fuzzy/LauncherActivity;Ljava/lang/String;)V

    invoke-static {p0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->syncRuntimeConfig(Landroid/content/Context;)V

    return-void

    :cond_4
    invoke-interface {v3}, Landroid/content/SharedPreferences$Editor;->apply()V

    invoke-static {p0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->syncRuntimeConfig(Landroid/content/Context;)V

    return-void
.end method

.method public static onSettingChanged(Lcom/thegwchr/fuzzy/LauncherActivity;Ljava/lang/String;Ljava/lang/String;)V
    .locals 5

    const-string v0, "s23_profile"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    const/4 v1, 0x0

    if-eqz v0, :cond_1

    const-string v0, "custom_user"

    invoke-virtual {v0, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_0

    invoke-static {p0, p2}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->applyProfile(Lcom/thegwchr/fuzzy/LauncherActivity;Ljava/lang/String;)V

    invoke-static {p0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->syncRuntimeConfig(Landroid/content/Context;)V

    invoke-virtual {p0}, Lcom/thegwchr/fuzzy/LauncherActivity;->rebuildSettingsPanelInPlace()V

    const-string v0, "FSR / FrameGen Profile Applied"

    invoke-static {p0, v0, v1}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object v0

    invoke-virtual {v0}, Landroid/widget/Toast;->show()V

    :cond_0
    return-void

    :cond_1
    const-string v0, "s23_hdr"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    const-string v2, "1"

    if-eqz v0, :cond_2

    invoke-virtual {v2, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    invoke-static {p0, v0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->syncHdrFile(Landroid/content/Context;Z)V

    goto/16 :goto_1

    :cond_2
    const-string v0, "s23_gyro"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    const-string v3, "touch_layouts_v1"

    if-eqz v0, :cond_3

    invoke-virtual {p0, v3, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v3, "gyro_aim"

    invoke-virtual {v2, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    invoke-interface {v0, v3, v2}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    goto/16 :goto_1

    :cond_3
    const-string v0, "s23_gyro_sens"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_4

    :try_start_0
    invoke-static {p2}, Ljava/lang/Float;->parseFloat(Ljava/lang/String;)F

    move-result v4
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_0

    :catchall_0
    const/high16 v4, 0x40000000    # 2.0f

    :goto_0
    invoke-virtual {p0, v3, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v2, "gyro_sensitivity"

    invoke-interface {v0, v2, v4}, Landroid/content/SharedPreferences$Editor;->putFloat(Ljava/lang/String;F)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    goto :goto_1

    :cond_4
    const-string v0, "s23_steer"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_5

    invoke-virtual {p0, v3, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v3, "steering_buttons"

    invoke-virtual {v2, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    invoke-interface {v0, v3, v2}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    goto :goto_1

    :cond_5
    const-string v0, "s23_more_hud"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_6

    invoke-virtual {p0, v3, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v3, "show_more"

    invoke-virtual {v2, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    invoke-interface {v0, v3, v2}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    goto :goto_1

    :cond_6
    const-string v0, "s23_trainer"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_7

    invoke-virtual {v2, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_7

    invoke-static {p0}, Landroid/provider/Settings;->canDrawOverlays(Landroid/content/Context;)Z

    move-result v0

    if-nez v0, :cond_7

    :try_start_1
    new-instance v0, Landroid/content/Intent;

    const-string v2, "android.settings.action.MANAGE_OVERLAY_PERMISSION"

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "package:"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p0}, Landroid/content/Context;->getPackageName()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v3}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object v3

    invoke-direct {v0, v2, v3}, Landroid/content/Intent;-><init>(Ljava/lang/String;Landroid/net/Uri;)V

    invoke-virtual {p0, v0}, Landroid/app/Activity;->startActivity(Landroid/content/Intent;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    :catchall_1
    :cond_7
    :goto_1
    const-string v0, "resolution"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_8

    const-string v0, "fpsTarget"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_8

    const-string v0, "quality"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_8

    const-string v0, "textureQuality"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_8

    const-string v0, "s23_fsr_mode"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_8

    const-string v0, "s23_frame_gen"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_9

    :cond_8
    const-string v0, "launcher"

    invoke-virtual {p0, v0, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v1, "s23_profile"

    const-string v2, "custom_user"

    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    :cond_9
    invoke-static {p0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->syncRuntimeConfig(Landroid/content/Context;)V

    return-void
.end method

.method public static openModTools(Landroid/app/Activity;)V
    .locals 2

    :try_start_0
    new-instance v0, Landroid/content/Intent;

    const-class v1, Lcom/openiv/gtavloader/MainActivity;

    invoke-direct {v0, p0, v1}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    invoke-virtual {p0, v0}, Landroid/app/Activity;->startActivity(Landroid/content/Intent;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    return-void
.end method

.method public static populateDisplayUpscalingRows(Lcom/thegwchr/fuzzy/LauncherActivity;Landroid/widget/LinearLayout;)V
    .locals 9

    const-string v0, "AMD FSR 1.0 & FRAME GENERATION"

    invoke-static {p0, v0}, Lcom/thegwchr/fuzzy/GtaFrontend;->sectionHeader(Landroid/content/Context;Ljava/lang/CharSequence;)Landroid/widget/TextView;

    move-result-object v0

    invoke-virtual {p1, v0}, Landroid/view/ViewGroup;->addView(Landroid/view/View;)V

    const-string v4, "quality"

    const-string v5, "ultra_q"

    const-string v6, "balanced"

    const-string v7, "perf"

    const-string v8, "off"

    filled-new-array {v4, v5, v6, v7, v8}, [Ljava/lang/String;

    move-result-object v6

    const-string v0, "QUALITY"

    const-string v1, "ULTRA Q"

    const-string v2, "BALANCED"

    const-string v3, "PERF 2X"

    const-string v4, "OFF"

    filled-new-array {v0, v1, v2, v3, v4}, [Ljava/lang/String;

    move-result-object v7

    const-string v4, "AMD FSR 1.0 UPSCALING"

    const-string v5, "s23_fsr_mode"

    move-object v2, p0

    move-object v3, p1

    invoke-virtual/range {v2 .. v7}, Lcom/thegwchr/fuzzy/LauncherActivity;->addOptRow(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;)Lcom/thegwchr/fuzzy/GtaFrontend$OptionRow;

    const-string v0, "high"

    const-string v1, "ultra"

    const-string v2, "med"

    const-string v3, "low"

    filled-new-array {v0, v1, v2, v3}, [Ljava/lang/String;

    move-result-object v6

    const-string v0, "SHARP"

    const-string v1, "ULTRA"

    const-string v2, "MEDIUM"

    const-string v3, "SOFT"

    filled-new-array {v0, v1, v2, v3}, [Ljava/lang/String;

    move-result-object v7

    const-string v4, "FSR SHARPNESS (RCAS)"

    const-string v5, "s23_fsr_sharp"

    move-object v2, p0

    move-object v3, p1

    invoke-virtual/range {v2 .. v7}, Lcom/thegwchr/fuzzy/LauncherActivity;->addOptRow(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;)Lcom/thegwchr/fuzzy/GtaFrontend$OptionRow;

    const-string v0, "off"

    const-string v1, "2x"

    filled-new-array {v0, v1}, [Ljava/lang/String;

    move-result-object v6

    const-string v0, "OFF"

    const-string v1, "ON (2X SMOOTH)"

    filled-new-array {v0, v1}, [Ljava/lang/String;

    move-result-object v7

    const-string v4, "FRAME GENERATION"

    const-string v5, "s23_frame_gen"

    move-object v2, p0

    move-object v3, p1

    invoke-virtual/range {v2 .. v7}, Lcom/thegwchr/fuzzy/LauncherActivity;->addOptRow(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;)Lcom/thegwchr/fuzzy/GtaFrontend$OptionRow;

    return-void
.end method

.method public static populateSettings(Lcom/thegwchr/fuzzy/LauncherActivity;Landroid/widget/LinearLayout;)V
    .locals 10

    const-string v0, "GALAXY S23 ULTRA & ENGINE BOOST"

    invoke-static {p0, v0}, Lcom/thegwchr/fuzzy/GtaFrontend;->sectionHeader(Landroid/content/Context;Ljava/lang/CharSequence;)Landroid/widget/TextView;

    move-result-object v0

    invoke-virtual {p1, v0}, Landroid/view/ViewGroup;->addView(Landroid/view/View;)V

    invoke-static {}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->getHardwareSummary()Ljava/lang/String;

    move-result-object v0

    invoke-static {p0, v0}, Lcom/thegwchr/fuzzy/GtaFrontend;->description(Landroid/content/Context;Ljava/lang/CharSequence;)Landroid/widget/TextView;

    move-result-object v0

    new-instance v1, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v2, -0x1

    const/4 v3, -0x2

    invoke-direct {v1, v2, v3}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    const/16 v2, 0xc

    iput v2, v1, Landroid/widget/LinearLayout$LayoutParams;->bottomMargin:I

    invoke-virtual {p1, v0, v1}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    const-string v4, "custom_user"

    const-string v5, "s23_fsr_60"

    const-string v6, "s23_fg_120"

    const-string v7, "s23_fsr_bal"

    const-string v8, "s23_fg_ultra"

    const-string v9, "s23_cool"

    filled-new-array/range {v4 .. v9}, [Ljava/lang/String;

    move-result-object v6

    const-string v0, "MANUAL"

    const-string v1, "FSR 60 FAST"

    const-string v2, "FSR+FG 120FPS"

    const-string v3, "60 BALANCED"

    const-string v4, "45->90 ULTRA"

    const-string v5, "COOL 30->60"

    filled-new-array/range {v0 .. v5}, [Ljava/lang/String;

    move-result-object v7

    const-string v4, "OPTIMIZATION PROFILE"

    const-string v5, "s23_profile"

    move-object v2, p0

    move-object v3, p1

    invoke-virtual/range {v2 .. v7}, Lcom/thegwchr/fuzzy/LauncherActivity;->addOptRow(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;)Lcom/thegwchr/fuzzy/GtaFrontend$OptionRow;

    const-string v0, "1"

    const-string v1, ""

    filled-new-array {v0, v1}, [Ljava/lang/String;

    move-result-object v6

    const-string v2, "ON (ADRENO 740)"

    const-string v3, "OFF"

    filled-new-array {v2, v3}, [Ljava/lang/String;

    move-result-object v7

    const-string v4, "ADRENO 740 GPU BOOST"

    const-string v5, "s23_gpu_boost"

    move-object v2, p0

    move-object v3, p1

    invoke-virtual/range {v2 .. v7}, Lcom/thegwchr/fuzzy/LauncherActivity;->addOptRow(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;)Lcom/thegwchr/fuzzy/GtaFrontend$OptionRow;

    filled-new-array {v0, v1}, [Ljava/lang/String;

    move-result-object v6

    const-string v2, "DIRECT UFS 4.0"

    const-string v3, "EXTERNAL"

    filled-new-array {v2, v3}, [Ljava/lang/String;

    move-result-object v7

    const-string v4, "VULKAN SHADER CACHE"

    const-string v5, "s23_ufs_cache"

    move-object v2, p0

    move-object v3, p1

    invoke-virtual/range {v2 .. v7}, Lcom/thegwchr/fuzzy/LauncherActivity;->addOptRow(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;)Lcom/thegwchr/fuzzy/GtaFrontend$OptionRow;

    filled-new-array {v1, v0}, [Ljava/lang/String;

    move-result-object v6

    const-string v2, "OFF"

    const-string v3, "ON (HDR10+)"

    filled-new-array {v2, v3}, [Ljava/lang/String;

    move-result-object v7

    const-string v4, "AMOLED HDR DISPLAY"

    const-string v5, "s23_hdr"

    move-object v2, p0

    move-object v3, p1

    invoke-virtual/range {v2 .. v7}, Lcom/thegwchr/fuzzy/LauncherActivity;->addOptRow(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;)Lcom/thegwchr/fuzzy/GtaFrontend$OptionRow;

    const-string v2, "keep"

    const-string v3, "5m"

    const-string v4, "1m"

    filled-new-array {v2, v3, v4}, [Ljava/lang/String;

    move-result-object v6

    const-string v2, "KEEP ALIVE"

    const-string v3, "5 MIN"

    const-string v4, "1 MIN"

    filled-new-array {v2, v3, v4}, [Ljava/lang/String;

    move-result-object v7

    const-string v4, "BACKGROUND MULTITASK"

    const-string v5, "s23_bg_keep"

    move-object v2, p0

    move-object v3, p1

    invoke-virtual/range {v2 .. v7}, Lcom/thegwchr/fuzzy/LauncherActivity;->addOptRow(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;)Lcom/thegwchr/fuzzy/GtaFrontend$OptionRow;

    const-string v2, "MOBILE CONTROLS & MOD TOOLS"

    invoke-static {p0, v2}, Lcom/thegwchr/fuzzy/GtaFrontend;->sectionHeader(Landroid/content/Context;Ljava/lang/CharSequence;)Landroid/widget/TextView;

    move-result-object v2

    invoke-virtual {p1, v2}, Landroid/view/ViewGroup;->addView(Landroid/view/View;)V

    filled-new-array {v1, v0}, [Ljava/lang/String;

    move-result-object v6

    const-string v2, "OFF"

    const-string v3, "ON (200HZ)"

    filled-new-array {v2, v3}, [Ljava/lang/String;

    move-result-object v7

    const-string v4, "GYRO AIMING"

    const-string v5, "s23_gyro"

    move-object v2, p0

    move-object v3, p1

    invoke-virtual/range {v2 .. v7}, Lcom/thegwchr/fuzzy/LauncherActivity;->addOptRow(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;)Lcom/thegwchr/fuzzy/GtaFrontend$OptionRow;

    const-string v2, "1.0"

    const-string v3, "2.0"

    const-string v4, "3.5"

    const-string v5, "5.0"

    filled-new-array {v2, v3, v4, v5}, [Ljava/lang/String;

    move-result-object v6

    const-string v2, "100%"

    const-string v3, "200%"

    const-string v4, "350%"

    const-string v5, "500%"

    filled-new-array {v2, v3, v4, v5}, [Ljava/lang/String;

    move-result-object v7

    const-string v4, "GYRO SENSITIVITY"

    const-string v5, "s23_gyro_sens"

    move-object v2, p0

    move-object v3, p1

    invoke-virtual/range {v2 .. v7}, Lcom/thegwchr/fuzzy/LauncherActivity;->addOptRow(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;)Lcom/thegwchr/fuzzy/GtaFrontend$OptionRow;

    filled-new-array {v1, v0}, [Ljava/lang/String;

    move-result-object v6

    const-string v2, "ANALOG"

    const-string v3, "BUTTONS"

    filled-new-array {v2, v3}, [Ljava/lang/String;

    move-result-object v7

    const-string v4, "VEHICLE TOUCH STEERING"

    const-string v5, "s23_steer"

    move-object v2, p0

    move-object v3, p1

    invoke-virtual/range {v2 .. v7}, Lcom/thegwchr/fuzzy/LauncherActivity;->addOptRow(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;)Lcom/thegwchr/fuzzy/GtaFrontend$OptionRow;

    filled-new-array {v1, v0}, [Ljava/lang/String;

    move-result-object v6

    const-string v2, "COMPACT"

    const-string v3, "EXTENDED"

    filled-new-array {v2, v3}, [Ljava/lang/String;

    move-result-object v7

    const-string v4, "TOUCH HUD LAYOUT"

    const-string v5, "s23_more_hud"

    move-object v2, p0

    move-object v3, p1

    invoke-virtual/range {v2 .. v7}, Lcom/thegwchr/fuzzy/LauncherActivity;->addOptRow(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;)Lcom/thegwchr/fuzzy/GtaFrontend$OptionRow;

    const-string v2, "auto"

    const-string v3, "on"

    const-string v4, "off"

    filled-new-array {v2, v3, v4}, [Ljava/lang/String;

    move-result-object v6

    const-string v2, "AUTO (FAST)"

    const-string v3, "FORCE ON"

    const-string v4, "OFF"

    filled-new-array {v2, v3, v4}, [Ljava/lang/String;

    move-result-object v7

    const-string v4, "OPENIV MODS LOADER"

    const-string v5, "s23_openiv"

    move-object v2, p0

    move-object v3, p1

    invoke-virtual/range {v2 .. v7}, Lcom/thegwchr/fuzzy/LauncherActivity;->addOptRow(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;)Lcom/thegwchr/fuzzy/GtaFrontend$OptionRow;

    filled-new-array {v1, v0}, [Ljava/lang/String;

    move-result-object v6

    const-string v0, "OFF"

    const-string v1, "ON"

    filled-new-array {v0, v1}, [Ljava/lang/String;

    move-result-object v7

    const-string v4, "IN-GAME TRAINER OVERLAY"

    const-string v5, "s23_trainer"

    move-object v2, p0

    move-object v3, p1

    invoke-virtual/range {v2 .. v7}, Lcom/thegwchr/fuzzy/LauncherActivity;->addOptRow(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;)Lcom/thegwchr/fuzzy/GtaFrontend$OptionRow;

    new-instance v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer$ModToolsClick;

    invoke-direct {v0, p0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer$ModToolsClick;-><init>(Landroid/app/Activity;)V

    const-string v1, "MOD MANAGER & 100% SAVE INSTALLER"

    invoke-virtual {p0, p1, v1, v0}, Lcom/thegwchr/fuzzy/LauncherActivity;->addActionRow(Landroid/widget/LinearLayout;Ljava/lang/String;Landroid/view/View$OnClickListener;)Lcom/thegwchr/fuzzy/GtaFrontend$Row;

    return-void
.end method

.method public static describeKey(Ljava/lang/String;)Ljava/lang/String;
    .locals 1

    if-nez p0, :cond_0

    const/4 p0, 0x0

    return-object p0

    :cond_0
    const-string v0, "s23_fsr_mode"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_1

    const-string p0, "Vulkan AMD FidelityFX Super Resolution 1.0 (12-tap EASU + RCAS). Renders GTA V internally at lower resolution and GPU-upscales to sharp HD for massive FPS gains."

    return-object p0

    :cond_1
    const-string v0, "s23_fsr_sharp"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_2

    const-string p0, "AMD RCAS (Robust Contrast-Adaptive Sharpening) strength applied during FSR upscaling without edge haloing."

    return-object p0

    :cond_2
    const-string v0, "s23_frame_gen"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_3

    const-string p0, "Vulkan 2x Motion-Compensated Frame Generation. Synthesizes an optical-flow midpoint frame on the GPU with HUD protection (30->60, 45->90, 60->120 FPS)."

    return-object p0

    :cond_3
    const-string v0, "s23_profile"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_4

    const-string p0, "One-tap presets tuned for Galaxy S23 Ultra (Adreno 740 + Cortex-X3 + Vulkan FSR 1.0 + 2x Motion FrameGen)."

    return-object p0

    :cond_4
    const-string v0, "s23_gpu_boost"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_5

    const-string p0, "Engages Adreno 740 KGSL GPU turbo mode (disables mid-frame GPU nap) while in-game and releases automatically on pause."

    return-object p0

    :cond_5
    const-string v0, "s23_ufs_cache"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_6

    const-string p0, "Stores Vulkan pipeline cache on internal UFS 4.0 storage instead of FUSE, cutting shader compile stutter while driving."

    return-object p0

    :cond_6
    const-string v0, "s23_hdr"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_7

    const-string p0, "Enables native RAGE HDR10+ output on supported AMOLED displays."

    return-object p0

    :cond_7
    const-string v0, "s23_openiv"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_8

    const-string p0, "AUTO skips loading OpenIV file hooks when game/mods is empty, eliminating FUSE overhead during high-speed streaming."

    return-object p0

    :cond_8
    const-string v0, "s23_trainer"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_9

    const-string p0, "Enables the floating in-game Trainer Menu (Vehicles, Weapons, Teleport, Skins)."

    return-object p0

    :cond_9
    const-string v0, "s23_bg_keep"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_a

    const-string p0, "Controls how long GTA V stays alive in RAM when switching apps on S23 Ultra."

    return-object p0

    :cond_a
    const/4 p0, 0x0

    return-object p0
.end method

.method public static extraCacheBytes(Landroid/content/Context;)J
    .locals 2

    new-instance v0, Ljava/io/File;

    invoke-virtual {p0}, Landroid/content/Context;->getNoBackupFilesDir()Ljava/io/File;

    move-result-object p0

    const-string v1, "shader-cache"

    invoke-direct {v0, p0, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-static {v0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->dirBytes(Ljava/io/File;)J

    move-result-wide v0

    return-wide v0
.end method

.method private static dirBytes(Ljava/io/File;)J
    .locals 6

    const-wide/16 v0, 0x0

    if-eqz p0, :cond_3

    invoke-virtual {p0}, Ljava/io/File;->exists()Z

    move-result v2

    if-nez v2, :cond_0

    goto :goto_1

    :cond_0
    invoke-virtual {p0}, Ljava/io/File;->isFile()Z

    move-result v2

    if-eqz v2, :cond_1

    invoke-virtual {p0}, Ljava/io/File;->length()J

    move-result-wide v0

    return-wide v0

    :cond_1
    invoke-virtual {p0}, Ljava/io/File;->listFiles()[Ljava/io/File;

    move-result-object p0

    if-eqz p0, :cond_3

    array-length v2, p0

    const/4 v3, 0x0

    :goto_0
    if-ge v3, v2, :cond_2

    aget-object v4, p0, v3

    invoke-static {v4}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->dirBytes(Ljava/io/File;)J

    move-result-wide v4

    add-long/2addr v0, v4

    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    :cond_2
    return-wide v0

    :cond_3
    :goto_1
    return-wide v0
.end method

.method public static clearExtraCache(Landroid/content/Context;)Z
    .locals 2

    new-instance v0, Ljava/io/File;

    invoke-virtual {p0}, Landroid/content/Context;->getNoBackupFilesDir()Ljava/io/File;

    move-result-object p0

    const-string v1, "shader-cache"

    invoke-direct {v0, p0, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-static {v0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->deleteRec(Ljava/io/File;)Z

    move-result p0

    return p0
.end method

.method private static deleteRec(Ljava/io/File;)Z
    .locals 5

    const/4 v0, 0x1

    if-eqz p0, :cond_2

    invoke-virtual {p0}, Ljava/io/File;->exists()Z

    move-result v1

    if-nez v1, :cond_0

    goto :goto_1

    :cond_0
    invoke-virtual {p0}, Ljava/io/File;->listFiles()[Ljava/io/File;

    move-result-object v1

    if-eqz v1, :cond_1

    array-length v2, v1

    const/4 v3, 0x0

    :goto_0
    if-ge v3, v2, :cond_1

    aget-object v4, v1, v3

    invoke-static {v4}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->deleteRec(Ljava/io/File;)Z

    move-result v4

    and-int/2addr v0, v4

    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    :cond_1
    invoke-virtual {p0}, Ljava/io/File;->delete()Z

    move-result p0

    and-int/2addr p0, v0

    return p0

    :cond_2
    :goto_1
    return v0
.end method

.method public static onGameCreateBeforeSuper(Landroid/app/Activity;)Z
    .locals 5

    invoke-static {p0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->loadRuntimeConfig(Landroid/content/Context;)V

    sget-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sNativeLoaded:Z

    if-eqz v0, :cond_1

    :try_start_0
    sget-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sUfsCache:Z

    const/4 v1, 0x0

    if-eqz v0, :cond_0

    invoke-virtual {p0}, Landroid/content/Context;->getNoBackupFilesDir()Ljava/io/File;

    move-result-object v0

    invoke-virtual {v0}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {p0}, Landroid/content/Context;->getCacheDir()Ljava/io/File;

    move-result-object v0

    invoke-virtual {v0}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;

    move-result-object v0

    goto :goto_0

    :cond_0
    move-object v0, v1

    :goto_0
    invoke-static {v1, v0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->nativeEarlyInit(Ljava/lang/String;Ljava/lang/String;)Z

    move-result v0

    sput-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sIsS23Ultra:Z

    sget v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sFsrMode:I

    sget v1, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sFsrSharpness:F

    sget v2, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sFrameGenMode:I

    sget v3, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sTargetOutW:I

    sget v4, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sTargetOutH:I

    invoke-static {v0, v1, v2, v3, v4}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->nativeConfigureFsrAndFrameGen(IFIII)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_1
    sget v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sOpenIvMode:I

    const/4 v1, 0x1

    if-ne v0, v1, :cond_2

    return v1

    :cond_2
    const/4 v2, 0x2

    const/4 v3, 0x0

    if-ne v0, v2, :cond_3

    return v3

    :cond_3
    :try_start_1
    new-instance v0, Ljava/io/File;

    invoke-static {p0}, Lcom/thegwchr/fuzzy/GameFolders;->game(Landroid/content/Context;)Ljava/io/File;

    move-result-object p0

    const-string v2, "mods"

    invoke-direct {v0, p0, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/io/File;->isDirectory()Z

    move-result p0

    if-eqz p0, :cond_4

    invoke-virtual {v0}, Ljava/io/File;->list()[Ljava/lang/String;

    move-result-object p0

    if-eqz p0, :cond_4

    array-length p0, p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    if-lez p0, :cond_4

    return v1

    :catchall_1
    :cond_4
    return v3
.end method

.method public static prepareNativeGameLibraries()V
    .locals 1

    :try_start_0
    const-string v0, "gtav"

    invoke-static {v0}, Ljava/lang/System;->loadLibrary(Ljava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    sget-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sNativeLoaded:Z

    if-eqz v0, :cond_0

    :try_start_1
    invoke-static {}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->nativeInstallVulkanHooks()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    :catchall_1
    :cond_0
    return-void
.end method

.method public static onGameCreateAfterSuper(Landroid/app/Activity;)V
    .locals 4

    sget-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sNativeLoaded:Z

    if-eqz v0, :cond_hooks_done

    :try_start_hooks
    invoke-static {}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->nativeInstallVulkanHooks()V
    :try_end_hooks
    .catchall {:try_start_hooks .. :try_end_hooks} :catchall_hooks

    :catchall_hooks
    :cond_hooks_done
    sget-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sTrainer:Z

    if-nez v0, :cond_0

    return-void

    :cond_0
    invoke-static {p0}, Landroid/provider/Settings;->canDrawOverlays(Landroid/content/Context;)Z

    move-result v0

    if-eqz v0, :cond_1

    :try_start_0
    const-string v0, "shv"

    invoke-static {v0}, Ljava/lang/System;->loadLibrary(Ljava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :try_start_1
    new-instance v0, Landroid/content/Intent;

    const-class v1, Lcom/openiv/gtavloader/BhaiMenuService;

    invoke-direct {v0, p0, v1}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    invoke-virtual {p0, v0}, Landroid/content/Context;->startForegroundService(Landroid/content/Intent;)Landroid/content/ComponentName;
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    :catchall_1
    return-void

    :cond_1
    :try_start_2
    new-instance v0, Landroid/content/Intent;

    const-string v1, "android.settings.action.MANAGE_OVERLAY_PERMISSION"

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "package:"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p0}, Landroid/content/Context;->getPackageName()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v2}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object v2

    invoke-direct {v0, v1, v2}, Landroid/content/Intent;-><init>(Ljava/lang/String;Landroid/net/Uri;)V

    invoke-virtual {p0, v0}, Landroid/app/Activity;->startActivity(Landroid/content/Intent;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    :catchall_2
    return-void
.end method

.method public static onGameResume()V
    .locals 1

    sget-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sNativeLoaded:Z

    if-eqz v0, :cond_0

    sget-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sGpuBoost:Z

    if-eqz v0, :cond_0

    :try_start_0
    const/4 v0, 0x1

    invoke-static {v0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->nativeSetAdrenoTurbo(Z)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_0
    return-void
.end method

.method public static onGamePause()V
    .locals 1

    sget-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sNativeLoaded:Z

    if-eqz v0, :cond_0

    sget-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sGpuBoost:Z

    if-eqz v0, :cond_0

    :try_start_0
    const/4 v0, 0x0

    invoke-static {v0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->nativeSetAdrenoTurbo(Z)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_0
    return-void
.end method

.method public static onGameDestroy()V
    .locals 0

    invoke-static {}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->onGamePause()V

    return-void
.end method

.method public static getBgTimeoutMs()I
    .locals 1

    sget v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sBgTimeoutMs:I

    return v0
.end method
