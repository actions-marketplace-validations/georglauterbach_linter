#! /usr/bin/env bash

# Runs a built container image against small example projects and checks the result
#
# $1 :: container image to test

set -eE -u -o pipefail
shopt -s inherit_errexit

readonly IMAGE=${1:?container image required}

PROJECT=$(mktemp -d)
readonly PROJECT
trap 'rm -rf -- "${PROJECT:?}"' EXIT

FAILED=false

# Runs only one linter on ${PROJECT} and compares the exit status
#
# $1     :: description
# $2     :: expected exit status
# $3     :: linter to enable (name used in environment variables)
# ${@:4} :: additional arguments for `docker run` (optional)
function check() {
  local description=${1} expected=${2} enabled=${3}
  shift 3

  local linter status=0 output
  local -a arguments=()
  for linter in ACTIONLINT EDITORCONFIG_CHECKER HADOLINT SHELLCHECK YAMLLINT ZIZMOR; do
    [[ ${linter} == "${enabled}" ]] || arguments+=(--env "ENABLE_${linter}=false")
  done

  output=$(docker run --rm --volume "${PROJECT}:/tmp:ro" "${arguments[@]}" "${@}" "${IMAGE}" 2>&1) || status=${?}

  if [[ ${status} -eq ${expected} ]]; then
    printf 'ok: %s\n' "${description}"
  else
    printf 'FAILED: %s (exit status %s instead of %s)\n%s\n' "${description}" "${status}" "${expected}" "${output}" >&2
    FAILED=true
  fi
}

chmod 755 "${PROJECT}"
mkdir "${PROJECT}/layout" "${PROJECT}/out" "${PROJECT}/node_modules"
printf 'root = true\n\n[*]\ntrim_trailing_whitespace = true\n' > "${PROJECT}/.editorconfig"

printf 'trailing \n' > "${PROJECT}/out/file.txt"
check 'editorconfig-checker skips ignored directories' 0 EDITORCONFIG_CHECKER
printf 'trailing \n' > "${PROJECT}/layout/file.txt"
check 'editorconfig-checker checks directories with similar names' 1 EDITORCONFIG_CHECKER

# shellcheck disable=SC2016 # the variable is part of the example
printf '#! /bin/sh\necho $1\n' > "${PROJECT}/node_modules/script.sh"
check 'shellcheck skips ignored directories' 0 SHELLCHECK
check 'shellcheck uses a custom find expression' 1 SHELLCHECK --env 'FIND_COMMAND_SHELLCHECK=-name *.sh'
cp "${PROJECT}/node_modules/script.sh" "${PROJECT}/layout/script.sh"
check 'shellcheck reports findings' 1 SHELLCHECK

check 'an invalid find expression fails' 1 HADOLINT --env 'FIND_COMMAND_HADOLINT=-unknown Containerfile'
check 'a missing configuration file fails' 1 HADOLINT --env CONFIG_FILE_HADOLINT=missing.yaml
check 'an invalid value for ENABLE_ fails' 1 NONE --env ENABLE_HADOLINT=maybe

if ${FAILED}; then
  exit 1
fi
