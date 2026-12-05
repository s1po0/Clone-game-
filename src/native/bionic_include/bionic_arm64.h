#ifndef BIONIC_ARM64_H
#define BIONIC_ARM64_H

#include <stdarg.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

typedef long ssize_t;
typedef int pid_t;
typedef unsigned int mode_t;
typedef unsigned long pthread_t;

/* Android Bionic LP64 pthread_mutex_t (40 bytes) */
typedef struct {
    int32_t __private[10];
} pthread_mutex_t;

#define PTHREAD_MUTEX_INITIALIZER { { 0 } }

/* Linux / Bionic aarch64 open() flags (asm-generic/fcntl.h) */
#define O_RDONLY  00000000
#define O_WRONLY  00000001
#define O_RDWR    00000002
#define O_CREAT   00000100
#define O_TRUNC   00001000
#define O_CLOEXEC 02000000

/* access() mode */
#define F_OK 0

/* Android Bionic LP64 RTLD_DEFAULT */
#define RTLD_DEFAULT ((void *)0)

/* Linux / Bionic aarch64 dirent (matches kernel linux_dirent64: d_name at offset 19) */
typedef struct DIR DIR;
struct dirent {
    uint64_t d_ino;
    int64_t d_off;
    unsigned short d_reclen;
    unsigned char d_type;
    char d_name[256];
};

/* Linux / Bionic LP64 cpu_set_t (1024 bits = 128 bytes) */
typedef struct {
    unsigned long __bits[16];
} cpu_set_t;

#define CPU_ZERO(setp) do { \
    for (size_t __i = 0; __i < 16; __i++) (setp)->__bits[__i] = 0UL; \
} while (0)

#define CPU_SET(cpu, setp) do { \
    size_t __c = (size_t)(cpu); \
    if (__c < 1024) (setp)->__bits[__c / 64] |= (1UL << (__c % 64)); \
} while (0)

/* Bionic libc / libdl / liblog functions */
int __system_property_get(const char *name, char *value);
int __android_log_print(int prio, const char *tag, const char *fmt, ...);

int open(const char *pathname, int flags, ...);
ssize_t read(int fd, void *buf, size_t count);
ssize_t write(int fd, const void *buf, size_t count);
int close(int fd);
int access(const char *pathname, int mode);
int rename(const char *oldpath, const char *newpath);
int unlink(const char *pathname);
int mkdir(const char *pathname, mode_t mode);

DIR *opendir(const char *name);
struct dirent *readdir(DIR *dirp);
int closedir(DIR *dirp);

int ioctl(int fd, int request, ...);
int setenv(const char *name, const char *value, int overwrite);
int sched_setaffinity(pid_t pid, size_t cpusetsize, const cpu_set_t *mask);
int usleep(unsigned int usec);
pid_t getpid(void);

int atoi(const char *nptr);
size_t strlen(const char *s);
int strcmp(const char *s1, const char *s2);
int strncmp(const char *s1, const char *s2, size_t n);
char *strstr(const char *haystack, const char *needle);
void *memset(void *s, int c, size_t n);
void *memcpy(void *dest, const void *src, size_t n);

int pthread_mutex_lock(pthread_mutex_t *mutex);
int pthread_mutex_unlock(pthread_mutex_t *mutex);
int pthread_create(pthread_t *thread, const void *attr, void *(*start_routine)(void *), void *arg);
int pthread_detach(pthread_t thread);

void *dlsym(void *handle, const char *symbol);

#endif
