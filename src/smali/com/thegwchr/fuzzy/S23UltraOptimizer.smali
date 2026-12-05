.class public final Lcom/thegwchr/fuzzy/S23UltraOptimizer;
.super Ljava/lang/Object;
.source "S23UltraOptimizer.java"


# static fields
.field private static volatile sAdpfSession:Landroid/os/PerformanceHintManager$Session;

.field private static volatile sBgTimeoutMs:I

.field private static volatile sFpsTarget:I

.field private static volatile sGpuBoost:Z

.field private static volatile sHwFlags:I

.field private static volatile sLtpoSync:Z

.field private static volatile sNativeLoaded:Z

.field private static volatile sOpenIvMode:I

.field private static volatile sSmartAffinity:Z

.field private static volatile sTrainer:Z

.field private static volatile sUfsCache:Z


# direct methods
.method static constructor <clinit>()V
    .locals 2

    const/4 v0, -0x1

    sput v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sHwFlags:I

    const/4 v0, 0x1

    sput-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sUfsCache:Z

    sput-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sSmartAffinity:Z

    sput-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sLtpoSync:Z

    const/16 v1, 0x3c

    sput v1, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sFpsTarget:I

    const/4 v1, 0x0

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

.method private static native nativeApplySurfaceFrameRate(Landroid/view/Surface;F)V
.end method

.method private static native nativeCollectCriticalTids()[I
.end method

.method private static native nativeDetectHardware()I
.end method

.method private static native nativeGetHardwareLabel()Ljava/lang/String;
.end method

.method private static native nativeOnGameState(ZZ)V
.end method

.method private static native nativePrepareUfsShaderCache(Ljava/lang/String;Ljava/lang/String;Z)Ljava/lang/String;
.end method

.method private static native nativeSetAdrenoTurbo(Z)Z
.end method

.method public static getHwFlags()I
    .locals 3

    sget v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sHwFlags:I

    if-ltz v0, :cond_0

    return v0

    :cond_0
    const/4 v0, 0x0

    sget-boolean v1, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sNativeLoaded:Z

    if-eqz v1, :cond_1

    :try_start_0
    invoke-static {}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->nativeDetectHardware()I

    move-result v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_0

    :catchall_0
    const/4 v0, 0x0

    :cond_1
    :goto_0
    sget-object v1, Landroid/os/Build;->MODEL:Ljava/lang/String;

    if-eqz v1, :cond_2

    const-string v2, "SM-S918"

    invoke-virtual {v1, v2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_2

    or-int/lit8 v0, v0, 0xf

    :cond_2
    invoke-static {}, Ljava/lang/Runtime;->getRuntime()Ljava/lang/Runtime;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/Runtime;->availableProcessors()I

    move-result v1

    const/16 v2, 0x8

    if-lt v1, v2, :cond_3

    or-int/lit8 v0, v0, 0x8

    :cond_3
    sput v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sHwFlags:I

    return v0
.end method

.method public static getHardwareSummary()Ljava/lang/String;
    .locals 2

    sget-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sNativeLoaded:Z

    if-eqz v0, :cond_0

    :try_start_0
    invoke-static {}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->nativeGetHardwareLabel()Ljava/lang/String;

    move-result-object v0

    if-eqz v0, :cond_0

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-nez v1, :cond_0

    return-object v0

    :catchall_0
    :cond_0
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    sget-object v1, Landroid/os/Build;->MODEL:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, " \u2022 ARM64 Vulkan"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    return-object v0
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

    and-int/lit8 p0, p0, -0x2

    iget v1, v0, Landroid/graphics/Point;->x:I

    iget v0, v0, Landroid/graphics/Point;->y:I

    invoke-static {v1, v0}, Ljava/lang/Math;->min(II)I

    move-result v0

    and-int/lit8 v0, v0, -0x2

    if-lez p0, :cond_0

    if-lez v0, :cond_0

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

    :cond_0
    const-string p0, ""

    return-object p0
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
    .locals 11

    const-string v0, "launcher"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v2, "s23_gpu_boost"

    const-string v3, ""

    invoke-interface {v0, v2, v3}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    const-string v4, "1"

    invoke-virtual {v4, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    const-string v5, "s23_ufs_cache"

    invoke-interface {v0, v5, v4}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v4, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    const-string v6, "s23_smart_cpu"

    invoke-interface {v0, v6, v4}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v4, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v6

    const-string v7, "s23_openiv"

    const-string v8, "auto"

    invoke-interface {v0, v7, v8}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    const-string v8, "on"

    invoke-virtual {v8, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v8

    const/4 v9, 0x2

    if-eqz v8, :cond_0

    const/4 v7, 0x1

    goto :goto_0

    :cond_0
    const-string v8, "off"

    invoke-virtual {v8, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7

    if-eqz v7, :cond_1

    move v7, v9

    goto :goto_0

    :cond_1
    move v7, v1

    :goto_0
    const-string v8, "s23_trainer"

    invoke-interface {v0, v8, v3}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    invoke-virtual {v4, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v8

    const-string v10, "s23_ltpo"

    invoke-interface {v0, v10, v4}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v10

    invoke-virtual {v4, v10}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    const-string v10, "fpsTarget"

    invoke-interface {v0, v10, v3}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    const-string v10, "off"

    invoke-virtual {v10, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v10

    if-eqz v10, :cond_2

    move v3, v1

    goto :goto_1

    :cond_2
    invoke-virtual {v3}, Ljava/lang/String;->isEmpty()Z

    move-result v10

    if-eqz v10, :cond_3

    const/16 v3, 0x3c

    goto :goto_1

    :cond_3
    :try_start_0
    invoke-static {v3}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v3
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_1

    :catchall_0
    const/16 v3, 0x3c

    :goto_1
    const-string v10, "s23_bg_keep"

    const-string v1, "keep"

    invoke-interface {v0, v10, v1}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    const-string v1, "1m"

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_4

    const v0, 0xea60

    goto :goto_2

    :cond_4
    const-string v1, "5m"

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_5

    const v0, 0x493e0

    goto :goto_2

    :cond_5
    const/4 v0, 0x0

    :goto_2
    sput-boolean v2, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sGpuBoost:Z

    sput-boolean v5, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sUfsCache:Z

    sput-boolean v6, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sSmartAffinity:Z

    sput v7, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sOpenIvMode:I

    sput-boolean v8, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sTrainer:Z

    sput-boolean v4, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sLtpoSync:Z

    sput v3, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sFpsTarget:I

    sput v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sBgTimeoutMs:I

    invoke-static {p0, v7}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->syncOpenIvMarker(Landroid/content/Context;I)V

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

    const v0, 0x53323355

    invoke-virtual {p0, v0}, Ljava/io/DataOutputStream;->writeInt(I)V

    sget-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sGpuBoost:Z

    invoke-virtual {p0, v0}, Ljava/io/DataOutputStream;->writeBoolean(Z)V

    sget-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sUfsCache:Z

    invoke-virtual {p0, v0}, Ljava/io/DataOutputStream;->writeBoolean(Z)V

    sget-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sSmartAffinity:Z

    invoke-virtual {p0, v0}, Ljava/io/DataOutputStream;->writeBoolean(Z)V

    sget v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sOpenIvMode:I

    invoke-virtual {p0, v0}, Ljava/io/DataOutputStream;->writeInt(I)V

    sget-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sTrainer:Z

    invoke-virtual {p0, v0}, Ljava/io/DataOutputStream;->writeBoolean(Z)V

    sget-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sLtpoSync:Z

    invoke-virtual {p0, v0}, Ljava/io/DataOutputStream;->writeBoolean(Z)V

    sget v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sFpsTarget:I

    invoke-virtual {p0, v0}, Ljava/io/DataOutputStream;->writeInt(I)V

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

    const v2, 0x53323355

    if-ne v0, v2, :cond_0

    invoke-virtual {v1}, Ljava/io/DataInputStream;->readBoolean()Z

    move-result v0

    sput-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sGpuBoost:Z

    invoke-virtual {v1}, Ljava/io/DataInputStream;->readBoolean()Z

    move-result v0

    sput-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sUfsCache:Z

    invoke-virtual {v1}, Ljava/io/DataInputStream;->readBoolean()Z

    move-result v0

    sput-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sSmartAffinity:Z

    invoke-virtual {v1}, Ljava/io/DataInputStream;->readInt()I

    move-result v0

    sput v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sOpenIvMode:I

    invoke-virtual {v1}, Ljava/io/DataInputStream;->readBoolean()Z

    move-result v0

    sput-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sTrainer:Z

    invoke-virtual {v1}, Ljava/io/DataInputStream;->readBoolean()Z

    move-result v0

    sput-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sLtpoSync:Z

    invoke-virtual {v1}, Ljava/io/DataInputStream;->readInt()I

    move-result v0

    sput v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sFpsTarget:I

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

    invoke-static {}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->getHwFlags()I

    move-result v1

    and-int/lit8 v1, v1, 0x10

    const-string v2, "1"

    if-eqz v1, :cond_0

    const-string v1, "2"

    goto :goto_0

    :cond_0
    move-object v1, v2

    :goto_0
    const-string v3, "s23_profile"

    invoke-interface {v0, v3, p1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string v3, "s23_ufs_cache"

    invoke-interface {v0, v3, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string v3, "s23_ltpo"

    invoke-interface {v0, v3, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string v3, "s23_smart_cpu"

    invoke-interface {v0, v3, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string v3, "threadPinning2"

    const-string v4, "on"

    invoke-interface {v0, v3, v4}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string v3, "s23_60_bal"

    invoke-virtual {v3, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    const-string v4, "vkDiagAllowShadowMerge"

    const-string v5, "s23_gpu_boost"

    const-string v6, "textureQuality"

    const-string v7, "quality"

    const-string v8, ""

    if-eqz v3, :cond_1

    const/4 p1, 0x3

    const/4 v3, 0x4

    invoke-static {p0, p1, v3}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->computeScaledRes(Landroid/app/Activity;II)Ljava/lang/String;

    move-result-object p0

    const-string p1, "resolution"

    invoke-interface {v0, p1, p0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "fpsTarget"

    invoke-interface {v0, p0, v8}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "vsync"

    invoke-interface {v0, p0, v8}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-interface {v0, v7, v8}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-interface {v0, v6, v1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-interface {v0, v5, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-interface {v0, v4, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    goto/16 :goto_1

    :cond_1
    const-string v3, "s23_90_perf"

    invoke-virtual {v3, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_2

    const/4 p1, 0x2

    const/4 v1, 0x3

    invoke-static {p0, p1, v1}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->computeScaledRes(Landroid/app/Activity;II)Ljava/lang/String;

    move-result-object p0

    const-string p1, "resolution"

    invoke-interface {v0, p1, p0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "fpsTarget"

    const-string p1, "90"

    invoke-interface {v0, p0, p1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "vsync"

    invoke-interface {v0, p0, v8}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-interface {v0, v7, v8}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-interface {v0, v6, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-interface {v0, v5, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-interface {v0, v4, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    goto/16 :goto_1

    :cond_2
    const-string v3, "s23_120_max"

    invoke-virtual {v3, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_3

    const/4 p1, 0x3

    const/4 v1, 0x5

    invoke-static {p0, p1, v1}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->computeScaledRes(Landroid/app/Activity;II)Ljava/lang/String;

    move-result-object p0

    const-string p1, "resolution"

    invoke-interface {v0, p1, p0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "fpsTarget"

    const-string p1, "120"

    invoke-interface {v0, p0, p1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "vsync"

    const-string p1, "off"

    invoke-interface {v0, p0, p1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "low"

    invoke-interface {v0, v7, p0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-interface {v0, v6, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-interface {v0, v5, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-interface {v0, v4, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    goto :goto_1

    :cond_3
    const-string v3, "s23_40_cine"

    invoke-virtual {v3, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_4

    const/4 p1, 0x5

    const/4 v3, 0x6

    invoke-static {p0, p1, v3}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->computeScaledRes(Landroid/app/Activity;II)Ljava/lang/String;

    move-result-object p0

    const-string p1, "resolution"

    invoke-interface {v0, p1, p0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "fpsTarget"

    const-string p1, "40"

    invoke-interface {v0, p0, p1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "vsync"

    invoke-interface {v0, p0, v8}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "ultra"

    invoke-interface {v0, v7, p0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-interface {v0, v6, v1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-interface {v0, v5, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-interface {v0, v4, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    goto :goto_1

    :cond_4
    const-string v1, "s23_cool"

    invoke-virtual {v1, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_5

    const/4 p1, 0x3

    const/4 v1, 0x5

    invoke-static {p0, p1, v1}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->computeScaledRes(Landroid/app/Activity;II)Ljava/lang/String;

    move-result-object p0

    const-string p1, "resolution"

    invoke-interface {v0, p1, p0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "fpsTarget"

    const-string p1, "45"

    invoke-interface {v0, p0, p1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "vsync"

    invoke-interface {v0, p0, v8}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "low"

    invoke-interface {v0, v7, p0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string p0, "0"

    invoke-interface {v0, v6, p0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-interface {v0, v5, v8}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-interface {v0, v4, v8}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    :cond_5
    :goto_1
    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    return-void
.end method

.method public static initLauncher(Lcom/thegwchr/fuzzy/LauncherActivity;)V
    .locals 9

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

    const-string v2, "s23_auto_tuned_v1"

    invoke-interface {v0, v2, v1}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v1

    if-nez v1, :cond_5

    const/4 v1, 0x1

    invoke-interface {v3, v2, v1}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    const-string v1, "s23_ufs_cache"

    invoke-interface {v3, v1, v5}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string v1, "s23_ltpo"

    invoke-interface {v3, v1, v5}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string v1, "s23_bg_keep"

    const-string v2, "keep"

    invoke-interface {v3, v1, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string v1, "s23_openiv"

    const-string v2, "auto"

    invoke-interface {v3, v1, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string v1, "s23_gyro_sens"

    const-string v2, "2.0"

    invoke-interface {v3, v1, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    invoke-static {}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->getHwFlags()I

    move-result v1

    and-int/lit8 v2, v1, 0x3

    if-eqz v2, :cond_4

    invoke-interface {v3}, Landroid/content/SharedPreferences$Editor;->apply()V

    const-string v0, "s23_60_bal"

    invoke-static {p0, v0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->applyProfile(Lcom/thegwchr/fuzzy/LauncherActivity;Ljava/lang/String;)V

    invoke-static {p0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->syncRuntimeConfig(Landroid/content/Context;)V

    return-void

    :cond_4
    and-int/lit8 v1, v1, 0x8

    if-eqz v1, :cond_5

    const-string v1, "threadPinning2"

    const-string v2, "on"

    invoke-interface {v3, v1, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string v1, "s23_smart_cpu"

    invoke-interface {v3, v1, v5}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const-string v1, "s23_profile"

    const-string v2, "custom_user"

    invoke-interface {v3, v1, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    :cond_5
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

    const-string p1, "custom_user"

    invoke-virtual {p1, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-nez p1, :cond_0

    invoke-static {p0, p2}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->applyProfile(Lcom/thegwchr/fuzzy/LauncherActivity;Ljava/lang/String;)V

    invoke-static {p0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->syncRuntimeConfig(Landroid/content/Context;)V

    invoke-virtual {p0}, Lcom/thegwchr/fuzzy/LauncherActivity;->rebuildSettingsPanelInPlace()V

    const-string p1, "S23 Ultra Optimization Profile Applied"

    invoke-static {p0, p1, v1}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object p0

    invoke-virtual {p0}, Landroid/widget/Toast;->show()V

    :cond_0
    return-void

    :cond_1
    const-string v0, "s23_hdr"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    const-string v2, "1"

    if-eqz v0, :cond_2

    invoke-virtual {v2, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    invoke-static {p0, p1}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->syncHdrFile(Landroid/content/Context;Z)V

    goto/16 :goto_1

    :cond_2
    const-string v0, "s23_gyro"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    const-string v3, "touch_layouts_v1"

    if-eqz v0, :cond_3

    invoke-virtual {p0, v3, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object p1

    invoke-interface {p1}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    const-string v0, "gyro_aim"

    invoke-virtual {v2, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p2

    invoke-interface {p1, v0, p2}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    invoke-interface {p1}, Landroid/content/SharedPreferences$Editor;->apply()V

    goto :goto_1

    :cond_3
    const-string v0, "s23_gyro_sens"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_4

    :try_start_0
    invoke-static {p2}, Ljava/lang/Float;->parseFloat(Ljava/lang/String;)F

    move-result p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_0

    :catchall_0
    const/high16 p1, 0x40000000    # 2.0f

    :goto_0
    invoke-virtual {p0, v3, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object p2

    invoke-interface {p2}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object p2

    const-string v0, "gyro_sensitivity"

    invoke-interface {p2, v0, p1}, Landroid/content/SharedPreferences$Editor;->putFloat(Ljava/lang/String;F)Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    invoke-interface {p1}, Landroid/content/SharedPreferences$Editor;->apply()V

    goto :goto_1

    :cond_4
    const-string v0, "s23_steer"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_5

    invoke-virtual {p0, v3, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object p1

    invoke-interface {p1}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    const-string v0, "steering_buttons"

    invoke-virtual {v2, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p2

    invoke-interface {p1, v0, p2}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    invoke-interface {p1}, Landroid/content/SharedPreferences$Editor;->apply()V

    goto :goto_1

    :cond_5
    const-string v0, "s23_more_hud"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_6

    invoke-virtual {p0, v3, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object p1

    invoke-interface {p1}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    const-string v0, "show_more"

    invoke-virtual {v2, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p2

    invoke-interface {p1, v0, p2}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    invoke-interface {p1}, Landroid/content/SharedPreferences$Editor;->apply()V

    goto :goto_1

    :cond_6
    const-string v0, "s23_trainer"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_7

    invoke-virtual {v2, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_7

    invoke-static {p0}, Landroid/provider/Settings;->canDrawOverlays(Landroid/content/Context;)Z

    move-result p1

    if-nez p1, :cond_7

    :try_start_1
    new-instance p1, Landroid/content/Intent;

    const-string p2, "android.settings.action.MANAGE_OVERLAY_PERMISSION"

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "package:"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p0}, Landroid/content/Context;->getPackageName()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object v0

    invoke-direct {p1, p2, v0}, Landroid/content/Intent;-><init>(Ljava/lang/String;Landroid/net/Uri;)V

    invoke-virtual {p0, p1}, Landroid/app/Activity;->startActivity(Landroid/content/Intent;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    :catchall_1
    :cond_7
    :goto_1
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

    const-string v5, "s23_60_bal"

    const-string v6, "s23_90_perf"

    const-string v7, "s23_120_max"

    const-string v8, "s23_40_cine"

    const-string v9, "s23_cool"

    filled-new-array/range {v4 .. v9}, [Ljava/lang/String;

    move-result-object v6

    const-string v0, "MANUAL"

    const-string v1, "S23U 60 FPS"

    const-string v2, "S23U 90 FPS"

    const-string v3, "S23U 120 FPS"

    const-string v4, "S23U 40 ULTRA"

    const-string v5, "BATTERY SAVER"

    filled-new-array/range {v0 .. v5}, [Ljava/lang/String;

    move-result-object v7

    const-string v4, "OPTIMIZATION PROFILE"

    const-string v5, "s23_profile"

    move-object v2, p0

    move-object v3, p1

    invoke-virtual/range {v2 .. v7}, Lcom/thegwchr/fuzzy/LauncherActivity;->addOptRow(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;)Lcom/thegwchr/fuzzy/GtaFrontend$OptionRow;

    const-string v0, ""

    const-string v1, "1"

    filled-new-array {v0, v1}, [Ljava/lang/String;

    move-result-object v6

    const-string v2, "OFF"

    const-string v3, "ON"

    filled-new-array {v2, v3}, [Ljava/lang/String;

    move-result-object v7

    const-string v4, "ADRENO 740 GPU BOOST"

    const-string v5, "s23_gpu_boost"

    move-object v2, p0

    move-object v3, p1

    invoke-virtual/range {v2 .. v7}, Lcom/thegwchr/fuzzy/LauncherActivity;->addOptRow(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;)Lcom/thegwchr/fuzzy/GtaFrontend$OptionRow;

    filled-new-array {v0, v1}, [Ljava/lang/String;

    move-result-object v6

    const-string v2, "OFF"

    const-string v3, "ON (X3+A715)"

    filled-new-array {v2, v3}, [Ljava/lang/String;

    move-result-object v7

    const-string v4, "SM8550 CLUSTER AFFINITY"

    const-string v5, "s23_smart_cpu"

    move-object v2, p0

    move-object v3, p1

    invoke-virtual/range {v2 .. v7}, Lcom/thegwchr/fuzzy/LauncherActivity;->addOptRow(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;)Lcom/thegwchr/fuzzy/GtaFrontend$OptionRow;

    filled-new-array {v0, v1}, [Ljava/lang/String;

    move-result-object v6

    const-string v2, "EXTERNAL"

    const-string v3, "DIRECT UFS 4.0"

    filled-new-array {v2, v3}, [Ljava/lang/String;

    move-result-object v7

    const-string v4, "VULKAN SHADER CACHE"

    const-string v5, "s23_ufs_cache"

    move-object v2, p0

    move-object v3, p1

    invoke-virtual/range {v2 .. v7}, Lcom/thegwchr/fuzzy/LauncherActivity;->addOptRow(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;)Lcom/thegwchr/fuzzy/GtaFrontend$OptionRow;

    filled-new-array {v0, v1}, [Ljava/lang/String;

    move-result-object v6

    const-string v2, "DEFAULT"

    const-string v3, "ON (LTPO)"

    filled-new-array {v2, v3}, [Ljava/lang/String;

    move-result-object v7

    const-string v4, "120HZ LTPO FRAME SYNC"

    const-string v5, "s23_ltpo"

    move-object v2, p0

    move-object v3, p1

    invoke-virtual/range {v2 .. v7}, Lcom/thegwchr/fuzzy/LauncherActivity;->addOptRow(Landroid/widget/LinearLayout;Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;[Ljava/lang/String;)Lcom/thegwchr/fuzzy/GtaFrontend$OptionRow;

    filled-new-array {v0, v1}, [Ljava/lang/String;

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

    filled-new-array {v0, v1}, [Ljava/lang/String;

    move-result-object v6

    const-string v2, "SPLIT"

    const-string v3, "MERGE (740)"

    filled-new-array {v2, v3}, [Ljava/lang/String;

    move-result-object v7

    const-string v4, "ADRENO SHADOW PASS"

    const-string v5, "vkDiagAllowShadowMerge"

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

    filled-new-array {v0, v1}, [Ljava/lang/String;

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

    filled-new-array {v0, v1}, [Ljava/lang/String;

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

    filled-new-array {v0, v1}, [Ljava/lang/String;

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

    filled-new-array {v0, v1}, [Ljava/lang/String;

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
    const-string v0, "s23_profile"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_1

    const-string p0, "One-tap presets tuned for Samsung Galaxy S23 Ultra (Snapdragon 8 Gen 2 for Galaxy + Adreno 740 + 120Hz LTPO)."

    return-object p0

    :cond_1
    const-string v0, "s23_gpu_boost"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_2

    const-string p0, "Keeps Adreno 740 KGSL GPU clocks from aggressively dropping between Vulkan render passes while in-game; releases automatically when paused."

    return-object p0

    :cond_2
    const-string v0, "s23_smart_cpu"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_3

    const-string p0, "Tunes RAGE threads for Snapdragon 8 Gen 2 (1+2+2+3): Engine on Cortex-X3 + A715 spillover, Render on A715/A710, background tasks on A510."

    return-object p0

    :cond_3
    const-string v0, "s23_ufs_cache"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_4

    const-string p0, "Stores compiled Vulkan pipeline cache on internal UFS 4.0 storage instead of Scoped Storage FUSE, cutting shader hitches while driving."

    return-object p0

    :cond_4
    const-string v0, "s23_ltpo"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_5

    const-string p0, "Synchronizes SurfaceFlinger frame-rate hints with S23 Ultra Dynamic AMOLED 2X LTPO (exact 1:3 VSync at 40 FPS, 1:2 at 60 FPS, native 90/120 Hz)."

    return-object p0

    :cond_5
    const-string v0, "s23_hdr"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_6

    const-string p0, "Enables native RAGE HDR10+ output on supported AMOLED displays (up to 1,750 nits peak luminance on Galaxy S23 Ultra)."

    return-object p0

    :cond_6
    const-string v0, "vkDiagAllowShadowMerge"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_7

    const-string p0, "Merges cascaded shadow subpasses in Adreno 740 1MB GMEM tile memory instead of splitting passes for legacy Adreno 6xx GPUs."

    return-object p0

    :cond_7
    const-string v0, "s23_openiv"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_8

    const-string p0, "AUTO skips loading OpenIV file hooks when game/mods is empty, eliminating thousands of FUSE syscalls during high-speed map streaming."

    return-object p0

    :cond_8
    const-string v0, "s23_trainer"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_9

    const-string p0, "Enables the floating in-game Trainer Menu (Vehicles, Weapons, Teleport, Skins). Kept OFF by default for clean Online/Story play."

    return-object p0

    :cond_9
    const-string v0, "s23_bg_keep"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_a

    const-string p0, "Controls how long GTA V stays alive in RAM when switching apps on S23 Ultra. KEEP ALIVE prevents losing unsaved mission progress."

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
    .locals 4

    invoke-static {p0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->loadRuntimeConfig(Landroid/content/Context;)V

    sget-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sNativeLoaded:Z

    if-eqz v0, :cond_0

    sget-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sUfsCache:Z

    if-eqz v0, :cond_0

    :try_start_0
    invoke-virtual {p0}, Landroid/content/Context;->getNoBackupFilesDir()Ljava/io/File;

    move-result-object v0

    invoke-virtual {v0}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;

    move-result-object v0

    invoke-static {p0}, Lcom/thegwchr/fuzzy/GameFolders;->user(Landroid/content/Context;)Ljava/io/File;

    move-result-object v1

    invoke-virtual {v1}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;

    move-result-object v1

    const/4 v2, 0x1

    invoke-static {v0, v1, v2}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->nativePrepareUfsShaderCache(Ljava/lang/String;Ljava/lang/String;Z)Ljava/lang/String;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_0
    sget v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sOpenIvMode:I

    const/4 v1, 0x1

    if-ne v0, v1, :cond_1

    return v1

    :cond_1
    const/4 v2, 0x2

    const/4 v3, 0x0

    if-ne v0, v2, :cond_2

    return v3

    :cond_2
    :try_start_1
    new-instance v0, Ljava/io/File;

    invoke-static {p0}, Lcom/thegwchr/fuzzy/GameFolders;->game(Landroid/content/Context;)Ljava/io/File;

    move-result-object p0

    const-string v2, "mods"

    invoke-direct {v0, p0, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/io/File;->isDirectory()Z

    move-result p0

    if-eqz p0, :cond_3

    invoke-virtual {v0}, Ljava/io/File;->list()[Ljava/lang/String;

    move-result-object p0

    if-eqz p0, :cond_3

    array-length p0, p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    if-lez p0, :cond_3

    return v1

    :catchall_1
    :cond_3
    return v3
.end method

.method public static onGameCreateAfterSuper(Landroid/app/Activity;)V
    .locals 4

    new-instance v0, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    invoke-direct {v0, v1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    new-instance v1, Lcom/thegwchr/fuzzy/S23UltraOptimizer$AdpfTask;

    invoke-direct {v1, p0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer$AdpfTask;-><init>(Landroid/app/Activity;)V

    const-wide/16 v2, 0xdac

    invoke-virtual {v0, v1, v2, v3}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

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

.method public static initAdpfSession(Landroid/content/Context;)V
    .locals 6

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x1f

    if-lt v0, v1, :cond_2

    sget-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sNativeLoaded:Z

    if-nez v0, :cond_0

    goto :goto_1

    :cond_0
    :try_start_0
    const-class v0, Landroid/os/PerformanceHintManager;

    invoke-virtual {p0, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/Class;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Landroid/os/PerformanceHintManager;

    if-eqz p0, :cond_2

    invoke-static {}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->nativeCollectCriticalTids()[I

    move-result-object v0

    if-eqz v0, :cond_2

    array-length v1, v0

    if-lez v1, :cond_2

    sget v1, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sFpsTarget:I

    if-lez v1, :cond_1

    const-wide/32 v2, 0x3b9aca00

    int-to-long v4, v1

    div-long/2addr v2, v4

    goto :goto_0

    :cond_1
    const-wide/32 v2, 0x7f2815

    :goto_0
    invoke-virtual {p0, v0, v2, v3}, Landroid/os/PerformanceHintManager;->createHintSession([IJ)Landroid/os/PerformanceHintManager$Session;

    move-result-object p0

    sput-object p0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sAdpfSession:Landroid/os/PerformanceHintManager$Session;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_2
    :goto_1
    return-void
.end method

.method public static onSurfaceCreated(Landroid/app/Activity;Landroid/view/SurfaceHolder;)V
    .locals 1

    sget-boolean p0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sNativeLoaded:Z

    if-eqz p0, :cond_1

    sget-boolean p0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sLtpoSync:Z

    if-eqz p0, :cond_1

    if-eqz p1, :cond_1

    :try_start_0
    invoke-interface {p1}, Landroid/view/SurfaceHolder;->getSurface()Landroid/view/Surface;

    move-result-object p0

    if-eqz p0, :cond_1

    sget p1, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sFpsTarget:I

    if-lez p1, :cond_0

    int-to-float p1, p1

    goto :goto_0

    :cond_0
    const/high16 p1, 0x42f00000    # 120.0f

    :goto_0
    invoke-static {p0, p1}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->nativeApplySurfaceFrameRate(Landroid/view/Surface;F)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_1
    return-void
.end method

.method public static onGameResume()V
    .locals 2

    sget-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sNativeLoaded:Z

    if-eqz v0, :cond_1

    :try_start_0
    sget-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sGpuBoost:Z

    if-eqz v0, :cond_0

    const/4 v0, 0x1

    invoke-static {v0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->nativeSetAdrenoTurbo(Z)Z

    :cond_0
    const/4 v0, 0x1

    sget-boolean v1, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sSmartAffinity:Z

    invoke-static {v0, v1}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->nativeOnGameState(ZZ)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_1
    return-void
.end method

.method public static onGamePause()V
    .locals 1

    sget-boolean v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sNativeLoaded:Z

    if-eqz v0, :cond_0

    :try_start_0
    const/4 v0, 0x0

    invoke-static {v0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->nativeSetAdrenoTurbo(Z)Z

    invoke-static {v0, v0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->nativeOnGameState(ZZ)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_0
    return-void
.end method

.method public static onGameDestroy()V
    .locals 2

    invoke-static {}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->onGamePause()V

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x1f

    if-lt v0, v1, :cond_0

    :try_start_0
    sget-object v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sAdpfSession:Landroid/os/PerformanceHintManager$Session;

    if-eqz v0, :cond_0

    const/4 v1, 0x0

    sput-object v1, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sAdpfSession:Landroid/os/PerformanceHintManager$Session;

    invoke-virtual {v0}, Landroid/os/PerformanceHintManager$Session;->close()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_0
    return-void
.end method

.method public static getBgTimeoutMs()I
    .locals 1

    sget v0, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->sBgTimeoutMs:I

    return v0
.end method
