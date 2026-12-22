#!/bin/sh
set -eu

exec valgrind --error-exitcode=99 \
    --leak-check=full --show-leak-kinds=all --errors-for-leak-kinds=all \
    --leak-resolution=med --track-origins=yes --vgdb=no "$@"
