#!/usr/bin/env python3
"""
Builds libs23ultra_opt.so for arm64-v8a using zig cc + Bionic DT_NEEDED stubs
and 16KB page size alignment (-Wl,-z,max-page-size=16384).
"""
import os
import subprocess
import sys
import tempfile
import jdk4py

REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC_C = os.path.join(REPO_ROOT, "src", "native", "s23ultra_opt.c")
DEFAULT_OUT = "/tmp/apk293/lib/arm64-v8a/libs23ultra_opt.so"

STUBS = {
    "libc.so": """
        int __system_property_get(const char *n, char *v) { return 0; }
        int open(const char *p, int f, ...) { return 0; }
        long read(int fd, void *b, unsigned long c) { return 0; }
        long write(int fd, const void *b, unsigned long c) { return 0; }
        int close(int fd) { return 0; }
        int access(const char *p, int m) { return 0; }
        int rename(const char *a, const char *b) { return 0; }
        int unlink(const char *p) { return 0; }
        int mkdir(const char *p, unsigned int m) { return 0; }
        int stat(const char *p, void *s) { return 0; }
        void *opendir(const char *p) { return 0; }
        void *readdir(void *d) { return 0; }
        int closedir(void *d) { return 0; }
        int ioctl(int fd, unsigned long req, ...) { return 0; }
        int setenv(const char *n, const char *v, int o) { return 0; }
        int sched_setaffinity(int pid, unsigned long sz, const void *m) { return 0; }
        int usleep(unsigned int u) { return 0; }
        int getpid(void) { return 0; }
        long sysconf(int n) { return 0; }
        int snprintf(char *s, unsigned long n, const char *fmt, ...) { return 0; }
        int atoi(const char *s) { return 0; }
        unsigned long strlen(const char *s) { return 0; }
        int strcmp(const char *a, const char *b) { return 0; }
        int strncmp(const char *a, const char *b, unsigned long n) { return 0; }
        char *strstr(const char *h, const char *n) { return 0; }
        void *memset(void *s, int c, unsigned long n) { return s; }
        void *memcpy(void *d, const void *s, unsigned long n) { return d; }
        int pthread_mutex_lock(void *m) { return 0; }
        int pthread_mutex_unlock(void *m) { return 0; }
        int pthread_create(void *t, const void *a, void *(*f)(void *), void *arg) { return 0; }
        int pthread_detach(unsigned long t) { return 0; }
    """,
    "libdl.so": """
        void *dlsym(void *h, const char *s) { return 0; }
        void *dlopen(const char *p, int f) { return 0; }
    """,
    "liblog.so": """
        int __android_log_print(int p, const char *t, const char *fmt, ...) { return 0; }
    """,
    "libandroid.so": """
        void *ANativeWindow_fromSurface(void *env, void *s) { return 0; }
        void ANativeWindow_release(void *w) {}
        int ANativeWindow_setFrameRate(void *w, float r, signed char c) { return 0; }
    """,
}


def zig_cc(args):
    cmd = [sys.executable, "-m", "ziglang", "cc"] + args
    subprocess.run(cmd, check=True)


def main():
    out_so = sys.argv[1] if len(sys.argv) > 1 else DEFAULT_OUT
    os.makedirs(os.path.dirname(out_so), exist_ok=True)

    bionic_inc = os.path.join(REPO_ROOT, "src", "native", "bionic_include")
    jdk_inc = os.path.join(os.path.dirname(os.path.dirname(str(jdk4py.JAVA))), "include")
    jdk_inc_linux = os.path.join(jdk_inc, "linux")

    with tempfile.TemporaryDirectory() as tmp:
        for soname, code in STUBS.items():
            c_file = os.path.join(tmp, soname + ".c")
            so_file = os.path.join(tmp, soname)
            with open(c_file, "w") as f:
                f.write(code)
            zig_cc([
                "-target", "aarch64-linux-android",
                "-shared", "-nostdlib", "-fPIC",
                f"-Wl,-soname,{soname}",
                c_file, "-o", so_file,
            ])

        zig_cc([
            "-target", "aarch64-linux-android",
            "-O2", "-fPIC", "-shared", "-nostdlib",
            f"-I{bionic_inc}", f"-I{jdk_inc}", f"-I{jdk_inc_linux}",
            "-Wl,-soname,libs23ultra_opt.so",
            "-Wl,-z,max-page-size=16384",
            "-Wl,--no-undefined",
            "-Wl,--no-as-needed",
            SRC_C,
            os.path.join(tmp, "libc.so"),
            os.path.join(tmp, "libdl.so"),
            os.path.join(tmp, "liblog.so"),
            os.path.join(tmp, "libandroid.so"),
            "-o", out_so,
        ])

    print(f"Built {out_so} ({os.path.getsize(out_so)} bytes)")


if __name__ == "__main__":
    main()
