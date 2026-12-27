#! /bin/sh

. ./_harness.sh

# -----------------------------------------------
# ----  Basic Tests  ----------------------------
# -----------------------------------------------

assert_success 'program exists'               test -s /usr/local/bin/shellcheck
assert_success 'program is in PATH'           command -v shellcheck
assert_success "ENV 'DCF_LANG_SH_DIR' is set" test -n "${DCF_LANG_SH_DIR:-}"

assert_success "'libbash' exists and is not empty" test -s "${DCF_LANG_SH_DIR}/libbash"

# -----------------------------------------------
# ----  Apply ShellCheck  -----------------------
# -----------------------------------------------

TEST_WORK_DIR="$(mktemp -d)"
readonly TEST_WORK_DIR

# $1 :: ShellCheck code that must be reported
# $2 :: script to check
# shellcheck disable=SC2329
shellcheck_reports() {
  shellcheck --format=gcc "${2}" | grep -F "[${1}]"
}

# test 1: a clean script should pass shellcheck

CLEAN_SCRIPT="${TEST_WORK_DIR}/clean.sh"
cat > "${CLEAN_SCRIPT}" <<'SCRIPT'
#!/bin/sh
set -e -u
readonly GREETING="hello"
printf '%s\n' "${GREETING}"
SCRIPT

assert_success 'clean script passes shellcheck'  shellcheck "${CLEAN_SCRIPT}"

# test 2: SC2086 - unquoted variable (word splitting)

SC2086_SCRIPT="${TEST_WORK_DIR}/sc2086.sh"
cat > "${SC2086_SCRIPT}" <<'SCRIPT'
#!/bin/sh
MY_VAR="hello world"
echo $MY_VAR
SCRIPT

assert_success 'SC2086: unquoted variable' shellcheck_reports SC2086 "${SC2086_SCRIPT}"

# test 3: SC2046 - unquoted command substitution

SC2046_SCRIPT="${TEST_WORK_DIR}/sc2046.sh"
cat > "${SC2046_SCRIPT}" <<'SCRIPT'
#!/bin/sh
cp $(ls /tmp) /dest/
SCRIPT

assert_success 'SC2046: unquoted cmd subst' shellcheck_reports SC2046 "${SC2046_SCRIPT}"

# test 4: SC2164 - cd without error handling

SC2164_SCRIPT="${TEST_WORK_DIR}/sc2164.sh"
cat > "${SC2164_SCRIPT}" <<'SCRIPT'
#!/bin/sh
cd /some/directory
echo "arrived"
SCRIPT

assert_success 'SC2164: cd without || exit' shellcheck_reports SC2164 "${SC2164_SCRIPT}"

# test 5: SC2006 - backtick command substitution

SC2006_SCRIPT="${TEST_WORK_DIR}/sc2006.sh"
cat > "${SC2006_SCRIPT}" <<'SCRIPT'
#!/bin/sh
DATE=`date`
echo "${DATE}"
SCRIPT

assert_success 'SC2006: backtick substitution' shellcheck_reports SC2006 "${SC2006_SCRIPT}"

# test 6: SC2115 - rm -rf with unquoted variable in path

SC2115_SCRIPT="${TEST_WORK_DIR}/sc2115.sh"
cat > "${SC2115_SCRIPT}" <<'SCRIPT'
#!/bin/sh
DIR=""
rm -rf /${DIR}
SCRIPT

assert_success 'SC2115: risky rm -rf pattern' shellcheck_reports SC2115 "${SC2115_SCRIPT}"

finish
