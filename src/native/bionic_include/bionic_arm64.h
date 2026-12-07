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

typedef struct {
    int32_t __private[10];
} pthread_mutex_t;

#define PTHREAD_MUTEX_INITIALIZER { { 0 } }

struct timespec {
    long tv_sec;
    long tv_nsec;
};

#define CLOCK_MONOTONIC 1

#define O_RDONLY  00000000
#define O_WRONLY  00000001
#define O_RDWR    00000002
#define O_CREAT   00000100
#define O_TRUNC   00001000
#define O_CLOEXEC 02000000

#define F_OK 0

#define RTLD_DEFAULT ((void *)0)
#define RTLD_NOW     2
#define RTLD_NOLOAD  4

#define PROT_READ    0x1
#define PROT_WRITE   0x2
#define _SC_PAGESIZE 0x27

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

int ioctl(int fd, int request, ...);
int setenv(const char *name, const char *value, int overwrite);
char *getenv(const char *name);
int usleep(unsigned int usec);
int clock_gettime(int clk_id, struct timespec *tp);
int nanosleep(const struct timespec *req, struct timespec *rem);
pid_t getpid(void);

void *malloc(size_t size);
void *calloc(size_t nmemb, size_t size);
void free(void *ptr);

int atoi(const char *nptr);
size_t strlen(const char *s);
int strcmp(const char *s1, const char *s2);
int strncmp(const char *s1, const char *s2, size_t n);
char *strstr(const char *haystack, const char *needle);
void *memset(void *s, int c, size_t n);
void *memcpy(void *dest, const void *src, size_t n);

int pthread_mutex_lock(pthread_mutex_t *mutex);
int pthread_mutex_unlock(pthread_mutex_t *mutex);

int mprotect(void *addr, size_t len, int prot);
long sysconf(int name);

void *dlopen(const char *filename, int flags);
void *dlsym(void *handle, const char *symbol);

#endif
