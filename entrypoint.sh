#! /usr/bin/env bash

# Runs all enabled linters in the current directory and
# exits with a non-zero status if at least one of them fails

set -eE -u -o pipefail
shopt -s inherit_errexit

SCRIPT=linter
LOG_LEVEL=${LOG_LEVEL:-info}

# shellcheck source=libbash
source /etc/linters/libbash log utils

function log() { libbash::log::log "${@}" ; }

function run_linter() {
  local name=${1:?linter name required}
  local config_file_argument=${2:?linter configuration argument required}

  local name_env=${name//-/_}
  name_env=${name_env^^}

  local -n enabled=ENABLE_${name_env}
  local -n config_file=CONFIG_FILE_${name_env}
  local -n version=VERSION_${name_env}
  local -n custom_arguments=CUSTOM_ARGUMENTS_${name_env}
  local -n find_command=FIND_COMMAND_${name_env}

  local SCRIPT="${SCRIPT}: ${name}"

  log info "version = ${version}"

  case "${enabled,,}" in
    ( 'true' )  log info "enabled = true"             ;;
    ( 'false' ) log info "enabled = false" ; return 0 ;;
    ( * )
      log error "enabled = ${enabled,,} (unknown)"
      return 1
      ;;
  esac

  log debug "configuration file = ${config_file:--}"
  if [[ -n ${config_file} ]]; then
    if [[ ! -f ${config_file} ]]; then
      log warn "configuration file '${config_file}' found = false"
      return 1
    fi

    if [[ ! -r ${config_file} ]]; then
      log warn "configuration file '${config_file}' can be read = false"
      return 1
    fi

    custom_arguments=("${config_file_argument}" "${config_file}" "${custom_arguments[@]}")
  fi

  if [[ -z ${find_command} ]]; then
    log trace "command = ${name}${custom_arguments[*]+ ${custom_arguments[*]}}"
    if ${name} "${custom_arguments[@]}"; then
      log info 'success = true'
      return 0
    else
      log warn 'success = false'
      return 1
    fi
  fi

  local -a find_command_arguments find_command_results
  IFS=" " read -r -a find_command_arguments <<< "${find_command}"
  log trace "find command = find . ${find_command_arguments[*]} -type f -print0"
  mapfile -d '' find_command_results < <(find . "${find_command_arguments[@]}" -type f -print0)
  # `mapfile` does not notice when `find` fails
  if ! wait "${!}"; then
    log error 'searching for files failed'
    return 1
  fi

  log debug "number of files to check = ${#find_command_results[*]}"
  log trace "command per file = ${name}${custom_arguments[*]+ ${custom_arguments[*]}}"

  local file success=true
  for file in "${find_command_results[@]}"; do
    ${name} "${custom_arguments[@]}" "${file}" || success=false
  done

  if ${success}; then
    log info 'success = true'
  else
    log warn 'success = false'
    return 1
  fi
}

function parse_environment() {
  readonly ENABLE_ACTIONLINT=${ENABLE_ACTIONLINT:-true}
  readonly ENABLE_EDITORCONFIG_CHECKER=${ENABLE_EDITORCONFIG_CHECKER:-true}
  readonly ENABLE_HADOLINT=${ENABLE_HADOLINT:-true}
  readonly ENABLE_SHELLCHECK=${ENABLE_SHELLCHECK:-true}
  readonly ENABLE_YAMLLINT=${ENABLE_YAMLLINT:-true}
  readonly ENABLE_ZIZMOR=${ENABLE_ZIZMOR:-true}

  IFS=" " read -r -a CUSTOM_ARGUMENTS_ACTIONLINT \
    <<< "${CUSTOM_ARGUMENTS_ACTIONLINT--color -shellcheck $(command -v shellcheck)}"
  IFS=" " read -r -a CUSTOM_ARGUMENTS_EDITORCONFIG_CHECKER \
    <<< "${CUSTOM_ARGUMENTS_EDITORCONFIG_CHECKER--color}"
  IFS=" " read -r -a CUSTOM_ARGUMENTS_HADOLINT \
    <<< "${CUSTOM_ARGUMENTS_HADOLINT-}"
  IFS=" " read -r -a CUSTOM_ARGUMENTS_SHELLCHECK \
    <<< "${CUSTOM_ARGUMENTS_SHELLCHECK---enable=all --severity=style}"
  IFS=" " read -r -a CUSTOM_ARGUMENTS_YAMLLINT \
    <<< "${CUSTOM_ARGUMENTS_YAMLLINT---strict --format github .}"
  IFS=" " read -r -a CUSTOM_ARGUMENTS_ZIZMOR \
    <<< "${CUSTOM_ARGUMENTS_ZIZMOR---quiet --persona=pedantic --no-online-audits --no-progress --format github --strict-collection .}"

  local configuration_file_dir=/etc/linters/configuration
  readonly configuration_file_dir

  readonly CONFIG_FILE_ACTIONLINT=${CONFIG_FILE_ACTIONLINT-}
  readonly CONFIG_FILE_EDITORCONFIG_CHECKER=${CONFIG_FILE_EDITORCONFIG_CHECKER-${configuration_file_dir}/editorconfig_checker.json}
  readonly CONFIG_FILE_HADOLINT=${CONFIG_FILE_HADOLINT-${configuration_file_dir}/hadolint.yaml}
  readonly CONFIG_FILE_SHELLCHECK=${CONFIG_FILE_SHELLCHECK-}
  readonly CONFIG_FILE_YAMLLINT=${CONFIG_FILE_YAMLLINT-${configuration_file_dir}/yamllint.yaml}
  readonly CONFIG_FILE_ZIZMOR=${CONFIG_FILE_ZIZMOR-${configuration_file_dir}/zizmor.yaml}

  # The same directories that the configuration files of `editorconfig-checker` and `yamllint` ignore
  local ignore='-type d ( -name .cache -or -name .nx -or -name .pnpm -or -name .pnpm-store'
  ignore+=' -or -name .pytest_cache -or -name .ruff_cache -or -name .tox -or -name .venv'
  ignore+=' -or -name build -or -name dist -or -name node_modules -or -name out'
  ignore+=' -or -name site -or -name target -or -name tmp -or -name vendor ) -prune'
  readonly ignore

  readonly FIND_COMMAND_ACTIONLINT=${FIND_COMMAND_ACTIONLINT-}
  readonly FIND_COMMAND_EDITORCONFIG_CHECKER=${FIND_COMMAND_EDITORCONFIG_CHECKER-}
  readonly FIND_COMMAND_HADOLINT=${FIND_COMMAND_HADOLINT-"( ${ignore} -or -name Dockerfile -or -name Containerfile )"}
  readonly FIND_COMMAND_SHELLCHECK=${FIND_COMMAND_SHELLCHECK-"( ${ignore} -or -name *.sh )"}
  readonly FIND_COMMAND_YAMLLINT=${FIND_COMMAND_YAMLLINT-}
  readonly FIND_COMMAND_ZIZMOR=${FIND_COMMAND_ZIZMOR-}

  if ! [[ -v GITHUB_TOKEN || -v GH_TOKEN || -v ZIZMOR_GITHUB_TOKEN ]]; then
    export ZIZMOR_OFFLINE=true
  fi
}

function main() {
  log info "starting georglauterbach/linter@${VCS_VERSION:?} (${VCS_REVISION:?})"
  parse_environment

  local success=true
  function run() { run_linter "${@}" || success=false ; }
  run actionlint -config-file
  run editorconfig-checker -config
  run hadolint --config
  run shellcheck --rcfile
  run yamllint --config-file
  run zizmor --config

  if ${success}; then
    log info 'success = true'
    libbash::utils::exit_success
  else
    log error 'success = false'
    libbash::utils::exit_failure 1
  fi
}

main "${@}"
