#! /bin/sh

set -e -u

main() {
  ARCHITECTURE="$(uname -m)"
  install -D -m 0755 "tools/hermes-${ARCHITECTURE}" /usr/local/bin/hermes
}

main "${@}"
