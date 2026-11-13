#!/bin/sh
set -eu

PKG_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
MAKEFILE=$PKG_DIR/Makefile
COREMARK_SH=$PKG_DIR/coremark.sh
UCI_DEFAULT=$PKG_DIR/coremark

fail() {
	echo "FAIL: $*" >&2
	exit 1
}

# The package must not install a first-boot cron-producing uci-default.
[ ! -e "$UCI_DEFAULT" ] || fail "uci-defaults cron installer still exists"
! grep -Fq 'etc/uci-defaults/xxx-coremark' "$MAKEFILE" || \
	fail "Makefile still installs the cron-producing uci-default"

# Installation must not append an unattended benchmark to root's crontab.
! grep -Fq '0 4 * * * /etc/coremark.sh' "$MAKEFILE" || \
	fail "postinst still schedules an unattended benchmark"
! grep -Fq 'crontab /etc/crontabs/root' "$MAKEFILE" || \
	fail "postinst still rewrites root's crontab"

# A manually invoked benchmark must leave existing cron entries untouched.
! grep -Fq 'crontab /etc/crontabs/root' "$COREMARK_SH" || \
	fail "manual benchmark still rewrites root's crontab"
! grep -Fq 'sed -i.*coremark.*crontab' "$COREMARK_SH" || \
	fail "manual benchmark still deletes crontab entries"

grep -Fq 'PKG_RELEASE:=2' "$MAKEFILE" || fail "package release was not bumped"

echo "PASS: coremark has no default unattended cron"
