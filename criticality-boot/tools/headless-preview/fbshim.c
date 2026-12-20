// criticality-boot/tools/headless-preview/fbshim.c
// LD_PRELOAD shim: makes a plain file look like /dev/fb0 so the real
// plymouthd frame-buffer renderer can draw into it inside a container.
// Also answers console (KD*/VT*) ioctls on the fake tty with success.
#define _GNU_SOURCE
#include <dlfcn.h>
#include <errno.h>
#include <linux/vt.h>
#include <fcntl.h>
#include <linux/fb.h>
#include <stdarg.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>

static int fb_fd = -1;

static int is_fb(const char *p) {
    const char *want = getenv("FAKEFB");
    return want && p && strcmp(p, want) == 0;
}

static int tty_fd = -1;
static void track(const char *p, int fd) {
    if (fd < 0 || !p) return;
    if (is_fb(p)) fb_fd = fd;
    const char *t = getenv("FAKETTY");
    if (t && strcmp(p, t) == 0) tty_fd = fd;
}

// make the pty look like a Linux VT (char major 4) so plymouth will draw
#include <sys/stat.h>
#include <sys/sysmacros.h>
static void fake_vt(int fd, struct stat *st) {
    if (fd == tty_fd) { st->st_mode = (st->st_mode & ~S_IFMT) | S_IFCHR; st->st_rdev = makedev(4, 7); }
}
int fstat(int fd, struct stat *st) {
    static int (*real)(int, struct stat *);
    if (!real) real = dlsym(RTLD_NEXT, "fstat");
    int r = real(fd, st); if (r == 0) fake_vt(fd, st); return r;
}
int fstat64(int fd, struct stat64 *st) { return fstat(fd, (struct stat *)st); }
int __fxstat64(int ver, int fd, struct stat *st) { (void)ver; return fstat(fd, st); }
int __fxstat(int ver, int fd, struct stat *st) { (void)ver; return fstat(fd, st); }


int open(const char *p, int flags, ...) {
    static int (*real)(const char *, int, ...);
    if (!real) real = dlsym(RTLD_NEXT, "open");
    va_list ap; va_start(ap, flags); int mode = va_arg(ap, int); va_end(ap);
    int fd = real(p, flags, mode); track(p, fd); return fd;
}
int open64(const char *p, int flags, ...) {
    static int (*real)(const char *, int, ...);
    if (!real) real = dlsym(RTLD_NEXT, "open64");
    va_list ap; va_start(ap, flags); int mode = va_arg(ap, int); va_end(ap);
    int fd = real(p, flags, mode); track(p, fd); return fd;
}
int openat(int d, const char *p, int flags, ...) {
    static int (*real)(int, const char *, int, ...);
    if (!real) real = dlsym(RTLD_NEXT, "openat");
    va_list ap; va_start(ap, flags); int mode = va_arg(ap, int); va_end(ap);
    int fd = real(d, p, flags, mode); track(p, fd); return fd;
}

int ioctl(int fd, unsigned long req, ...) {
    static int (*real)(int, unsigned long, ...);
    if (!real) real = dlsym(RTLD_NEXT, "ioctl");
    va_list ap; va_start(ap, req); void *arg = va_arg(ap, void *); va_end(ap);
    int W = atoi(getenv("FAKEFB_W")), H = atoi(getenv("FAKEFB_H"));
    if (fd == fb_fd) {
        if (((req >> 8) & 0xff) == 'd') { errno = ENOTTY; return -1; }   // not a DRM device
        if (req == FBIOGET_VSCREENINFO) {
            struct fb_var_screeninfo *v = arg; memset(v, 0, sizeof *v);
            v->xres = v->xres_virtual = W; v->yres = v->yres_virtual = H;
            v->bits_per_pixel = 32;
            v->red.offset = 16; v->red.length = 8;
            v->green.offset = 8; v->green.length = 8;
            v->blue.offset = 0; v->blue.length = 8;
            v->transp.offset = 24; v->transp.length = 8;
            return 0;
        }
        if (req == FBIOGET_FSCREENINFO) {
            struct fb_fix_screeninfo *f = arg; memset(f, 0, sizeof *f);
            strcpy(f->id, "fakefb");
            f->smem_len = W * H * 4; f->line_length = W * 4;
            f->visual = FB_VISUAL_TRUECOLOR; f->type = FB_TYPE_PACKED_PIXELS;
            return 0;
        }
        return 0;
    }
    if (fd == tty_fd && req == VT_GETSTATE) {
        struct vt_stat *vs = arg; vs->v_active = 7; vs->v_signal = 0; vs->v_state = 0xff; return 0;
    }
    int r = real(fd, req, arg);
    if (r < 0 && (((req >> 8) & 0xff) == 0x4B || ((req >> 8) & 0xff) == 0x56)) return 0;
    return r;
}
