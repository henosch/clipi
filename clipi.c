/* clipi - kopiert Text ueber das Terminal in die Zwischenablage (OSC 52).
 * Geht auch per SSH: das Terminal auf dem eigenen Rechner uebernimmt den Text.
 * Bauen: cc -O2 -o clipi clipi.c
 * Fuer Linux auf dem Mac: zig cc -target aarch64-linux-musl -static -O2 -s -o clipi clipi.c
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#define VERSION "2.0"

static void die(const char *msg)
{
    fprintf(stderr, "clipi: %s\n", msg);
    exit(1);
}

static void usage(FILE *f, const char *p)
{
    fprintf(f, "clipi %s - Terminal Clipboard via OSC 52\n\n"
               "Usage:\n"
               "  %s [text]       Copy text to clipboard\n"
               "  %s --help       Show this help\n"
               "  echo text | %s  Copy from stdin\n"
               "  cat file | %s   Copy file to clipboard\n\n"
               "Requires terminal with OSC 52 support:\n"
               "  iTerm2, kitty, WezTerm, GNOME Terminal, Konsole\n", VERSION, p, p, p, p);
}

static unsigned char *buf;
static size_t len, cap;

static void need(size_t n)
{
    if (len + n <= cap) return;
    while (cap < len + n) cap = cap ? cap * 2 : 4096;
    if (!(buf = realloc(buf, cap))) die("out of memory");
}

static void add(const char *s, size_t n)
{
    need(n);
    memcpy(buf + len, s, n);
    len += n;
}

static void base64(FILE *f)
{
    static const char T[] = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    for (size_t i = 0; i < len; i += 3) {
        size_t rest = len - i;
        unsigned v = (unsigned)buf[i] << 16;
        if (rest > 1) v |= (unsigned)buf[i + 1] << 8;
        if (rest > 2) v |= buf[i + 2];
        putc(T[v >> 18], f);
        putc(T[v >> 12 & 63], f);
        putc(rest > 1 ? T[v >> 6 & 63] : '=', f);
        putc(rest > 2 ? T[v & 63] : '=', f);
    }
}

int main(int argc, char **argv)
{
    if (argc == 2 && (!strcmp(argv[1], "--help") || !strcmp(argv[1], "-h"))) {
        usage(stdout, argv[0]);
        return 0;
    }
    if (argc > 1) {
        for (int i = 1; i < argc; i++) {
            if (i > 1) add(" ", 1);
            add(argv[i], strlen(argv[i]));
        }
    } else {
        if (isatty(STDIN_FILENO)) {
            usage(stderr, argv[0]);
            return 1;
        }
        size_t n;
        do {
            need(4096);
            n = fread(buf + len, 1, 4096, stdin);
            len += n;
        } while (n);
        if (ferror(stdin)) die("read error");
    }
    /* Leerer Text wuerde die Zwischenablage loeschen */
    if (!len) die("nothing to copy");

    /* Auch bei umgeleiteter Ausgabe das Terminal erreichen */
    FILE *out = isatty(STDOUT_FILENO) ? stdout : fopen("/dev/tty", "w");
    if (!out) out = stdout;
    fputs("\033]52;c;", out);
    base64(out);
    putc('\a', out);
    if (fflush(out) || ferror(out)) die("write error");
    return 0;
}
