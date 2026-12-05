/*
 * s23ultra_opt.c — Native ARM64 Hardware Optimization Engine for GTA V Mobile
 * Tuned specifically for Samsung Galaxy S23 Ultra (SM-S918*, Snapdragon 8 Gen 2
 * for Galaxy SM8550-AC 1+2+2+3, Adreno 740, UFS 4.0, 120Hz LTPO AMOLED)
 * with graceful fallback across all ARM64 Android devices.
 */

#include <jni.h>
#include "bionic_arm64.h"

#define LOG_TAG "S23UltraOpt"
#define LOGI(...) __android_log_print(4, LOG_TAG, __VA_ARGS__)
#define LOGW(...) __android_log_print(5, LOG_TAG, __VA_ARGS__)

/* Qualcomm KGSL ioctl definitions for Adreno 740 GPU Boost */
struct kgsl_device_getproperty {
    unsigned int type;
    void *value;
    size_t sizebytes;
};

/* _IOW(0x09, 0x32, struct kgsl_device_getproperty) on LP64 (sizeof = 24 = 0x18) */
#define IOCTL_KGSL_SETPROPERTY ((int)0x40180932)
#define KGSL_PROP_PWRCTRL      0x0000000eU

/* Hardware capability bitflags */
#define HW_S23_ULTRA      (1 << 0)
#define HW_SD8_GEN2       (1 << 1)
#define HW_ADRENO_7XX     (1 << 2)
#define HW_BIG_LITTLE_8C  (1 << 3)
#define HW_RAM_12GB_PLUS  (1 << 4)

static pthread_mutex_t g_kgsl_lock = PTHREAD_MUTEX_INITIALIZER;
static int g_kgsl_fd = -1;
static volatile int g_affinity_running = 0;
static volatile int g_game_active = 0;

static void trim_newline(char *s) {
    if (!s) return;
    size_t n = strlen(s);
    while (n > 0 && (s[n - 1] == '\n' || s[n - 1] == '\r' || s[n - 1] == ' ' || s[n - 1] == '\t')) {
        s[--n] = '\0';
    }
}

static int read_small_file(const char *path, char *buf, size_t cap) {
    if (!cap) return -1;
    buf[0] = '\0';
    int fd = open(path, O_RDONLY | O_CLOEXEC);
    if (fd < 0) return -1;
    ssize_t n = read(fd, buf, cap - 1);
    close(fd);
    if (n <= 0) return -1;
    buf[n] = '\0';
    trim_newline(buf);
    return (int)n;
}

static uint64_t read_total_ram_kb(void) {
    char buf[512];
    if (read_small_file("/proc/meminfo", buf, sizeof(buf)) <= 0) return 0;
    char *p = strstr(buf, "MemTotal:");
    if (!p) return 0;
    p += 9;
    while (*p == ' ' || *p == '\t') p++;
    uint64_t kb = 0;
    while (*p >= '0' && *p <= '9') {
        kb = kb * 10ULL + (uint64_t)(*p - '0');
        p++;
    }
    return kb;
}

static int read_cpu_capacities(int caps[16], int max_cpus) {
    int count = 0;
    char path[128];
    char buf[64];
    for (int i = 0; i < max_cpus && i < 16; i++) {
        snprintf(path, sizeof(path), "/sys/devices/system/cpu/cpu%d/cpu_capacity", i);
        if (read_small_file(path, buf, sizeof(buf)) > 0) {
            caps[i] = atoi(buf);
            count = i + 1;
        } else {
            caps[i] = -1;
        }
    }
    return count;
}

static int detect_hw_flags(char *out_model, size_t model_cap,
                           char *out_soc, size_t soc_cap,
                           char *out_gpu, size_t gpu_cap) {
    int flags = 0;
    char model[96] = {0};
    char soc[96] = {0};
    char board[96] = {0};
    char gpu[96] = {0};

    __system_property_get("ro.product.model", model);
    if (!model[0]) __system_property_get("ro.product.vendor.model", model);
    __system_property_get("ro.soc.model", soc);
    __system_property_get("ro.board.platform", board);
    read_small_file("/sys/class/kgsl/kgsl-3d0/gpu_model", gpu, sizeof(gpu));

    /* Samsung Galaxy S23 Ultra SKUs: SM-S918B/U/U1/W/N/0, SC-52D, SCG20 */
    if (strncmp(model, "SM-S918", 7) == 0 ||
        strcmp(model, "SC-S918") == 0 ||
        strcmp(model, "SC-52D") == 0 ||
        strcmp(model, "SCG20") == 0) {
        flags |= HW_S23_ULTRA;
    }

    /* Snapdragon 8 Gen 2 / for Galaxy (SM8550 / kalama) */
    if (strstr(soc, "SM8550") != NULL ||
        strcmp(board, "kalama") == 0 ||
        (flags & HW_S23_ULTRA)) {
        flags |= HW_SD8_GEN2;
    }

    /* Adreno 7xx (Adreno 740 on S23 Ultra = "Adreno740") */
    if (strncmp(gpu, "Adreno7", 7) == 0 ||
        strncmp(gpu, "Adreno 7", 8) == 0 ||
        (flags & HW_SD8_GEN2)) {
        flags |= HW_ADRENO_7XX;
    }

    int caps[16];
    int ncpu = read_cpu_capacities(caps, 16);
    if (ncpu >= 8) {
        int min_c = 99999, max_c = 0;
        for (int i = 0; i < ncpu; i++) {
            if (caps[i] > 0) {
                if (caps[i] < min_c) min_c = caps[i];
                if (caps[i] > max_c) max_c = caps[i];
            }
        }
        if (max_c > min_c) flags |= HW_BIG_LITTLE_8C;
    }

    uint64_t total_kb = read_total_ram_kb();
    if (total_kb >= 9600000ULL) {
        flags |= HW_RAM_12GB_PLUS;
    }

    if (out_model && model_cap) snprintf(out_model, model_cap, "%s", model[0] ? model : "Android ARM64");
    if (out_soc && soc_cap) snprintf(out_soc, soc_cap, "%s", soc[0] ? soc : (board[0] ? board : "ARMv8"));
    if (out_gpu && gpu_cap) snprintf(out_gpu, gpu_cap, "%s", gpu[0] ? gpu : ((flags & HW_S23_ULTRA) ? "Adreno 740" : "Vulkan GPU"));
    return flags;
}

static void copy_file_if_missing(const char *src_path, const char *dst_path) {
    if (access(dst_path, F_OK) == 0) return;

    int in_fd = open(src_path, O_RDONLY | O_CLOEXEC);
    if (in_fd < 0) return;

    char tmp_path[512];
    snprintf(tmp_path, sizeof(tmp_path), "%s.tmp", dst_path);
    int out_fd = open(tmp_path, O_WRONLY | O_CREAT | O_TRUNC | O_CLOEXEC, 0600);
    if (out_fd < 0) {
        close(in_fd);
        return;
    }

    char buf[32768];
    ssize_t r;
    int ok = 1;
    while ((r = read(in_fd, buf, sizeof(buf))) > 0) {
        ssize_t off = 0;
        while (off < r) {
            ssize_t w = write(out_fd, buf + off, (size_t)(r - off));
            if (w <= 0) { ok = 0; break; }
            off += w;
        }
        if (!ok) break;
    }
    close(in_fd);
    close(out_fd);
    if (ok) {
        rename(tmp_path, dst_path);
    } else {
        unlink(tmp_path);
    }
}

JNIEXPORT jint JNICALL
Java_com_thegwchr_fuzzy_S23UltraOptimizer_nativeDetectHardware(JNIEnv *env, jclass clazz) {
    (void)env;
    (void)clazz;
    return (jint)detect_hw_flags(NULL, 0, NULL, 0, NULL, 0);
}

JNIEXPORT jstring JNICALL
Java_com_thegwchr_fuzzy_S23UltraOptimizer_nativeGetHardwareLabel(JNIEnv *env, jclass clazz) {
    (void)clazz;
    char model[96], soc[96], gpu[96], summary[320];
    int flags = detect_hw_flags(model, sizeof(model), soc, sizeof(soc), gpu, sizeof(gpu));
    if (flags & HW_S23_ULTRA) {
        snprintf(summary, sizeof(summary),
                 "Galaxy S23 Ultra (%s) • Snapdragon 8 Gen 2 (3.36 GHz) • Adreno 740%s",
                 model, (flags & HW_RAM_12GB_PLUS) ? " • 12GB LPDDR5X" : " • 8GB LPDDR5X");
    } else if (flags & HW_SD8_GEN2) {
        snprintf(summary, sizeof(summary),
                 "%s • Snapdragon 8 Gen 2 (%s) • %s", model, soc, gpu);
    } else {
        snprintf(summary, sizeof(summary), "%s • %s • %s", model, soc, gpu);
    }
    return (*env)->NewStringUTF(env, summary);
}

JNIEXPORT jstring JNICALL
Java_com_thegwchr_fuzzy_S23UltraOptimizer_nativePrepareUfsShaderCache(
        JNIEnv *env, jclass clazz, jstring internalDirJ, jstring externalUserDirJ, jboolean enableUfs) {
    (void)clazz;
    if (!enableUfs || !internalDirJ) {
        return (*env)->NewStringUTF(env, "");
    }
    const char *internal_dir = (*env)->GetStringUTFChars(env, internalDirJ, NULL);
    const char *external_dir = externalUserDirJ ? (*env)->GetStringUTFChars(env, externalUserDirJ, NULL) : NULL;
    if (!internal_dir) {
        if (external_dir) (*env)->ReleaseStringUTFChars(env, externalUserDirJ, external_dir);
        return (*env)->NewStringUTF(env, "");
    }

    char cache_dir[512];
    snprintf(cache_dir, sizeof(cache_dir), "%s/shader-cache", internal_dir);
    mkdir(cache_dir, 0700);

    /* One-time fast migration of compiled Vulkan pipeline cache from FUSE external storage */
    char marker[540];
    snprintf(marker, sizeof(marker), "%s/.migrated_v1", cache_dir);
    if (external_dir && access(marker, F_OK) != 0) {
        char ext_cache[512];
        snprintf(ext_cache, sizeof(ext_cache), "%s/shader-cache", external_dir);
        DIR *d = opendir(ext_cache);
        if (d) {
            struct dirent *de;
            while ((de = readdir(d)) != NULL) {
                if (de->d_name[0] == '.') continue;
                char src[600], dst[600];
                snprintf(src, sizeof(src), "%s/%s", ext_cache, de->d_name);
                snprintf(dst, sizeof(dst), "%s/%s", cache_dir, de->d_name);
                copy_file_if_missing(src, dst);
            }
            closedir(d);
        }
        int mfd = open(marker, O_WRONLY | O_CREAT | O_TRUNC | O_CLOEXEC, 0600);
        if (mfd >= 0) close(mfd);
    }

    /* Pre-set GTAV_VULKAN_CACHE_PATH before libgtav.so runs (libgtav uses overwrite=0) */
    setenv("GTAV_VULKAN_CACHE_PATH", cache_dir, 1);
    LOGI("Direct UFS 4.0 Vulkan shader cache active: %s", cache_dir);

    (*env)->ReleaseStringUTFChars(env, internalDirJ, internal_dir);
    if (external_dir) (*env)->ReleaseStringUTFChars(env, externalUserDirJ, external_dir);
    return (*env)->NewStringUTF(env, cache_dir);
}

JNIEXPORT jboolean JNICALL
Java_com_thegwchr_fuzzy_S23UltraOptimizer_nativeSetAdrenoTurbo(
        JNIEnv *env, jclass clazz, jboolean enable) {
    (void)env;
    (void)clazz;
    jboolean ok = JNI_FALSE;

    /* 1. Invoke libfzvulkan's adrenotools_set_turbo if symbol is loaded */
    typedef bool (*pfn_adreno_turbo)(bool);
    pfn_adreno_turbo fn = (pfn_adreno_turbo)dlsym(RTLD_DEFAULT, "adrenotools_set_turbo");
    if (fn) {
        if (fn(enable ? true : false)) {
            ok = JNI_TRUE;
        }
    }

    /* 2. Direct KGSL_PROP_PWRCTRL ioctl on /dev/kgsl-3d0 with clean FD lifecycle on pause */
    pthread_mutex_lock(&g_kgsl_lock);
    if (enable) {
        if (g_kgsl_fd < 0) {
            g_kgsl_fd = open("/dev/kgsl-3d0", O_RDWR | O_CLOEXEC);
        }
        if (g_kgsl_fd >= 0) {
            unsigned int pwrctrl = 0; /* 0 = disable aggressive downclocking (GPU Turbo ON) */
            struct kgsl_device_getproperty prop;
            prop.type = KGSL_PROP_PWRCTRL;
            prop.value = &pwrctrl;
            prop.sizebytes = sizeof(pwrctrl);
            if (ioctl(g_kgsl_fd, IOCTL_KGSL_SETPROPERTY, &prop) == 0) {
                ok = JNI_TRUE;
                LOGI("Adreno KGSL GPU Boost enabled (KGSL_PROP_PWRCTRL=0)");
            }
        }
    } else {
        if (g_kgsl_fd >= 0) {
            unsigned int pwrctrl = 1; /* 1 = restore normal KGSL power management */
            struct kgsl_device_getproperty prop;
            prop.type = KGSL_PROP_PWRCTRL;
            prop.value = &pwrctrl;
            prop.sizebytes = sizeof(pwrctrl);
            ioctl(g_kgsl_fd, IOCTL_KGSL_SETPROPERTY, &prop);
            close(g_kgsl_fd);
            g_kgsl_fd = -1;
            ok = JNI_TRUE;
            LOGI("Adreno KGSL GPU Boost released for background power saving");
        }
    }
    pthread_mutex_unlock(&g_kgsl_lock);
    return ok;
}

static void apply_cluster_affinity_pass(void) {
    int caps[16];
    int ncpu = read_cpu_capacities(caps, 16);
    if (ncpu < 6) return;

    int max_cap = 0, min_cap = 99999;
    for (int i = 0; i < ncpu; i++) {
        if (caps[i] > 0) {
            if (caps[i] > max_cap) max_cap = caps[i];
            if (caps[i] < min_cap) min_cap = caps[i];
        }
    }
    if (max_cap <= min_cap) return;

    /* Find second-highest tier threshold (e.g. Cortex-A715 = 757 on S23 Ultra SM8550-AC) */
    int second_cap = 0;
    for (int i = 0; i < ncpu; i++) {
        if (caps[i] < max_cap && caps[i] > second_cap) {
            second_cap = caps[i];
        }
    }

    cpu_set_t engine_set, render_set, gyro_set, bg_set;
    CPU_ZERO(&engine_set);
    CPU_ZERO(&render_set);
    CPU_ZERO(&gyro_set);
    CPU_ZERO(&bg_set);

    int render_count = 0;
    for (int i = 0; i < ncpu; i++) {
        if (caps[i] <= 0) continue;
        if (caps[i] == max_cap || (second_cap > min_cap && caps[i] == second_cap)) {
            /* On S23 Ultra: cpu7 (X3 3.36GHz) + cpu5,cpu6 (A715 2.80GHz) */
            CPU_SET(i, &engine_set);
        }
        if (caps[i] > min_cap && caps[i] < max_cap) {
            /* On S23 Ultra: cpu3,cpu4 (A710 2.80GHz) + cpu5,cpu6 (A715 2.80GHz) */
            CPU_SET(i, &render_set);
            CPU_SET(i, &gyro_set);
            render_count++;
        }
        if (caps[i] == min_cap) {
            /* On S23 Ultra: cpu0,cpu1,cpu2 (A510 2.02GHz) */
            CPU_SET(i, &bg_set);
            CPU_SET(i, &gyro_set);
        }
    }

    /* Fallback for 2-cluster big.LITTLE (no mid tier: min_cap and max_cap only) */
    if (render_count == 0) {
        for (int i = 0; i < ncpu; i++) {
            if (caps[i] == max_cap) {
                CPU_SET(i, &engine_set);
                CPU_SET(i, &render_set);
                CPU_SET(i, &gyro_set);
            }
        }
    }

    DIR *d = opendir("/proc/self/task");
    if (!d) return;

    struct dirent *de;
    int tuned_engine = 0, tuned_render = 0;
    while ((de = readdir(d)) != NULL) {
        if (de->d_name[0] < '0' || de->d_name[0] > '9') continue;
        pid_t tid = (pid_t)atoi(de->d_name);
        if (tid <= 0) continue;

        char comm_path[128], comm[64];
        snprintf(comm_path, sizeof(comm_path), "/proc/self/task/%d/comm", (int)tid);
        if (read_small_file(comm_path, comm, sizeof(comm)) <= 0) continue;

        if (strstr(comm, "EngineThread") != NULL ||
            strcmp(comm, "GTAVMain") == 0 ||
            strcmp(comm, "MainThread") == 0) {
            if (sched_setaffinity(tid, sizeof(cpu_set_t), &engine_set) == 0) tuned_engine++;
        } else if (strstr(comm, "RenderThread") != NULL ||
                   strstr(comm, "SubRender") != NULL ||
                   strstr(comm, "RageRender") != NULL) {
            if (sched_setaffinity(tid, sizeof(cpu_set_t), &render_set) == 0) tuned_render++;
        } else if (strcmp(comm, "GTAVGyro") == 0) {
            sched_setaffinity(tid, sizeof(cpu_set_t), &gyro_set);
        } else if (strcmp(comm, "crash-relay") == 0 ||
                   strcmp(comm, "gtav-battery") == 0 ||
                   strcmp(comm, "HeapTaskDaemon") == 0 ||
                   strcmp(comm, "FinalizerDaemon") == 0) {
            sched_setaffinity(tid, sizeof(cpu_set_t), &bg_set);
        }
    }
    closedir(d);
    if (tuned_engine || tuned_render) {
        LOGI("Smart cluster affinity applied: engine=%d render=%d threads", tuned_engine, tuned_render);
    }
}

static void *affinity_worker(void *arg) {
    (void)arg;
    /* Staggered passes catch threads created during RAGE init & Story/Online world load */
    const unsigned int delays_ms[] = { 1500, 3000, 5000, 8000 };
    for (size_t i = 0; i < sizeof(delays_ms) / sizeof(delays_ms[0]); i++) {
        usleep(delays_ms[i] * 1000U);
        if (!g_game_active) break;
        apply_cluster_affinity_pass();
    }
    g_affinity_running = 0;
    return NULL;
}

JNIEXPORT void JNICALL
Java_com_thegwchr_fuzzy_S23UltraOptimizer_nativeOnGameState(
        JNIEnv *env, jclass clazz, jboolean active, jboolean smartAffinity) {
    (void)env;
    (void)clazz;
    g_game_active = active ? 1 : 0;
    if (active && smartAffinity && !g_affinity_running) {
        g_affinity_running = 1;
        pthread_t th;
        if (pthread_create(&th, NULL, affinity_worker, NULL) == 0) {
            pthread_detach(th);
        } else {
            g_affinity_running = 0;
        }
    }
}

JNIEXPORT jintArray JNICALL
Java_com_thegwchr_fuzzy_S23UltraOptimizer_nativeCollectCriticalTids(JNIEnv *env, jclass clazz) {
    (void)clazz;
    jint tids[16];
    int count = 0;
    tids[count++] = (jint)getpid();

    DIR *d = opendir("/proc/self/task");
    if (d) {
        struct dirent *de;
        while ((de = readdir(d)) != NULL && count < 16) {
            if (de->d_name[0] < '0' || de->d_name[0] > '9') continue;
            int tid = atoi(de->d_name);
            if (tid <= 0 || tid == (int)getpid()) continue;

            char comm_path[128], comm[64];
            snprintf(comm_path, sizeof(comm_path), "/proc/self/task/%d/comm", tid);
            if (read_small_file(comm_path, comm, sizeof(comm)) <= 0) continue;

            if (strstr(comm, "Engine") != NULL ||
                strstr(comm, "Render") != NULL ||
                strcmp(comm, "GTAVMain") == 0) {
                tids[count++] = (jint)tid;
            }
        }
        closedir(d);
    }

    jintArray arr = (*env)->NewIntArray(env, count);
    if (arr) {
        (*env)->SetIntArrayRegion(env, arr, 0, count, tids);
    }
    return arr;
}

JNIEXPORT void JNICALL
Java_com_thegwchr_fuzzy_S23UltraOptimizer_nativeApplySurfaceFrameRate(
        JNIEnv *env, jclass clazz, jobject surface, jfloat fps) {
    (void)clazz;
    if (!surface || fps < 0.0f) return;

    typedef void *(*pfn_from_surface)(JNIEnv *, jobject);
    typedef void (*pfn_release)(void *);
    typedef int32_t (*pfn_set_frame_rate)(void *, float, int8_t);

    pfn_from_surface fn_from = (pfn_from_surface)dlsym(RTLD_DEFAULT, "ANativeWindow_fromSurface");
    pfn_release fn_rel = (pfn_release)dlsym(RTLD_DEFAULT, "ANativeWindow_release");
    pfn_set_frame_rate fn_set = (pfn_set_frame_rate)dlsym(RTLD_DEFAULT, "ANativeWindow_setFrameRate");

    if (fn_from && fn_rel && fn_set) {
        void *win = fn_from(env, surface);
        if (win) {
            int8_t compat = (fps > 0.0f) ? 1 : 0;
            int32_t rc = fn_set(win, fps, compat);
            LOGI("LTPO ANativeWindow_setFrameRate(%.1f Hz, compat=%d) -> rc=%d", fps, (int)compat, (int)rc);
            fn_rel(win);
        }
    }
}
