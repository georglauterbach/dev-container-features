#! /bin/sh

set -e -u

if [ ! -d .github ] || [ ! -d src ] || [ ! -d test ]; then
  echo 'Execute this script from the repository root' >&2
  exit 1
fi

# The checksums below belong to these versions; update them together.
readonly HERMES_VERSION=19.0.1
readonly SHELLCHECK_VERSION=0.12.0

TMP_DIR="$(mktemp -d)"
readonly TMP_DIR
trap 'rm -r -f -- "${TMP_DIR:?}"' EXIT

# $1 :: URL
# $2 :: expected SHA-256 checksum
# $3 :: output file
download() {
  wget --quiet --output-document="${3}" "${1}"
  echo "${2}  ${3}" | sha256sum --check --quiet -
}

# A Feature is published as a single package for all architectures. Hence, we
# acquire all of them, and `install.sh` chooses the one that is required.
#
# $1 :: architecture (as printed by `uname -m`)
# $2 :: SHA-256 checksum of the hermes binary
acquire_hermes() {
  download \
    "https://github.com/georglauterbach/hermes/releases/download/v${HERMES_VERSION}/hermes-v${HERMES_VERSION}-${1}-unknown-linux-musl" \
    "${2}" "${TMP_DIR}/hermes-${1}"
  install -D -m 0755 "${TMP_DIR}/hermes-${1}" "src/hermes/tools/hermes-${1}"
}

# $1 :: architecture (as printed by `uname -m`)
# $2 :: SHA-256 checksum of the ShellCheck archive
acquire_shellcheck() {
  download \
    "https://github.com/koalaman/shellcheck/releases/download/v${SHELLCHECK_VERSION}/shellcheck-v${SHELLCHECK_VERSION}.linux.${1}.tar.xz" \
    "${2}" "${TMP_DIR}/shellcheck-${1}.tar.xz"
  tar -xJf "${TMP_DIR}/shellcheck-${1}.tar.xz" -C "${TMP_DIR}" "shellcheck-v${SHELLCHECK_VERSION}/shellcheck"
  install -D -m 0755 "${TMP_DIR}/shellcheck-v${SHELLCHECK_VERSION}/shellcheck" "src/lang-sh/tools/shellcheck-${1}"
}

rm -r -f src/hermes/tools src/lang-sh/tools

acquire_hermes x86_64  d5b913229ee221305c4371df796a608143c4d3956cdcfde4dabe4b616358a6e1
acquire_hermes aarch64 44e16f3483fc2ecf07f05c0756ec68d65b2cebe39707009ac92a172ebcbc00ac

acquire_shellcheck x86_64  28827970d4166f58329182a0593f506ea54b40e34f18414ff43392baff9dc754
acquire_shellcheck aarch64 ce1d8583a588c1065afc6808ee2d80746d463228323281e625300b3c5df35491
