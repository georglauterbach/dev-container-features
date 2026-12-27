#! /bin/sh

set -e -u

readonly DCF_LANG_SH_DIR="${DCF_LANG_SH_DIR:?}"

main() {
  install -D -m 0644 libraries/libbash "${DCF_LANG_SH_DIR}/libbash"

  ARCHITECTURE="$(uname -m)"
  install -D -m 0755 "tools/shellcheck-${ARCHITECTURE}" /usr/local/bin/shellcheck
}

main "${@}"
