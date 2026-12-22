#!/bin/sh
set -eu

tmp=$(mktemp -d)
trap 'rm -f "$tmp/probe" "$tmp/log"; rmdir "$tmp"' EXIT

# 프로그램은 정상 종료하고, Valgrind만 오류를 감지해야 한다.
cc -O0 -x c -o "$tmp/probe" - <<'C'
#include <stdlib.h>

static volatile int *buffer;

int main(int argc, char **argv) {
    buffer = malloc(sizeof *buffer);
    if (!buffer) return 1;
    if (argc == 1) return 0;  /* 종료 시에도 참조 가능한 메모리 */
    if (argv[1][0] == 'l') {
        buffer = NULL;       /* 마지막 참조를 잃은 메모리 */
        return 0;
    }
    buffer[1] = 42;          /* 할당 범위 밖 쓰기 */
    free((void *)buffer);
    buffer = NULL;
    return 0;
}
C

expect_error() {
    expected=$1
    shift
    status=0
    ./scripts/valgrind.sh "$tmp/probe" "$@" >"$tmp/log" 2>&1 || status=$?
    if [ "$status" -ne 99 ] || ! grep -Fq "$expected" "$tmp/log"; then
        cat "$tmp/log" >&2
        exit 1
    fi
    echo "Valgrind rejected $expected (exit $status)"
}

expect_error "still reachable"
expect_error "definitely lost" leak
expect_error "Invalid write" invalid
