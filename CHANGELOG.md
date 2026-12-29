# Changelog

All notable changes to this project will be documented in this file. The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased](https://github.com/georglauterbach/linter/compare/v0.7.0...HEAD)

> [!NOTE]
>
> Changes and additions listed here have not been released yet.

- **Updated**
  - Copier project template: 0.5.1 -> 0.5.3

## [v0.7.0](https://github.com/georglauterbach/linter/releases/tag/v0.7.0)

- **Updated**
  - Copier project template: 0.4.9 -> 0.5.1
  - `libbash`: 12.1.2 -> 13.0.0
- **Changed**
  - (breaking) `hadolint` and `shellcheck` now skip the same directories as `editorconfig-checker` and `yamllint` by default
  - (breaking) renamed the environment variable `VSC_REVISION` in the container image to `VCS_REVISION`
  - the Ubuntu base image is now pinned by tag and digest
- **Fixed**
  - (breaking) `editorconfig-checker` no longer skips directories whose names merely end like an ignored directory (e.g., `layout/` because of `out/`)
  - (breaking) a failing `find` (e.g., because of a typo in `FIND_COMMAND_`) is now reported as a failure
  - the container image can now be built on ARM
  - the release workflow no longer fails when the GitHub release already exists
- **Added**
  - the checksums of all downloaded linters are now verified
  - tests for the entrypoint script
  - usage examples and `LOG_LEVEL` in the README
- **Removed**
  - label `org.opencontainers.image.base.digest`

## [v0.6.5](https://github.com/georglauterbach/linter/releases/tag/v0.6.5)

- **Added**
  - ignore lists now contain more Python-related directories

## [v0.6.4](https://github.com/georglauterbach/linter/releases/tag/v0.6.4)

- **Added**
  - `node_modules/` is also now ignores by `editorconfig-checker` and `yamllint`
  - more "const-correctness" to variables that are immutable
- **Changed**
  - the README is now more readable and contains extra information about argument splitting and escaping as well as information about `FIND_COMMAND_`
  - allow "unsetting" custom arguments (to an empty string and hence, no arguments at all)

## [v0.6.3](https://github.com/georglauterbach/linter/releases/tag/v0.6.3)

- **Changed**
  - improved list of ignored paths for `editorconfig-checker` and `yamllint`

## [v0.6.2](https://github.com/georglauterbach/linter/releases/tag/v0.6.2)

- **Changes**
  - `yamllint`'s configuration `rules.quoted-strings.quote-type` is now "`consistent`" instead of "`any`"

## [v0.6.1](https://github.com/georglauterbach/linter/releases/tag/v0.6.1)

- **Fixed**
  - removed inputs and environment variable mappings from action; easily set them yourself like so:

      ```yaml
      - name: Run Linter
        uses: georglauterbach/linter@v0.6.1
        env:
          LOG_LEVEL: trace
          CONFIG_FILE_ACTIONLINT: .github/linter/actionlint.yaml
          ENABLE_ZIZMOR: false
      ```

## [v0.6.0](https://github.com/georglauterbach/linter/releases/tag/v0.6.0)

- **Updated**
  - Ubuntu base image: 6a06111 -> 29ac5e6
  - (breaking) `shellcheck`: 0.11.0 -> 0.12.0
  - `libbash`: 12.1.1 -> 12.1.2
- **Changed**
  - (breaking) streamlined environment variable names and entrypoint script [`entrypoint.sh`](entrypoint.sh)
  - (breaking) removed configuration files for `shellcheck` and `yamllint`
  - (breaking) added `shellcheck` 0.12 configuration keys to [`.editorconfig`](.editorconfig)

## [v0.5.0](https://github.com/georglauterbach/linter/releases/tag/v0.5.0)

- **Updated**
  - Ubuntu base image: 26.04 -> 26.10
  - `editorconfig-checker`: 3.8.0 -> 4.0.2
  - `hadolint`: 2.14.0 -> 2.15.1
  - `yamllint`: 1.37.1-1 -> 1.38.0-1
  - `zizmor`: 1.26.1 -> 1.33.1
  - Copier project template: 0.4.0 -> 0.4.3
- **Changed**
  - `wget` is now directly piped into `tar` to get rid of intermediate commands
- **Fixed**
  - `LABEL org.opencontainers.image.base.name` is now correctly set to `docker.io/ubuntu`
- **Added**
  - the linter version and commit are now displayed on startup on log level `DEBUG` or higher
  - Hadolint now ignores [`DL4006`](https://github.com/hadolint/hadolint/wiki/DL4006) because `SHELL` is not part of the OCI specification
  - in case neither `GITHUB_TOKEN`, `GH_TOKEN` nor `ZIZMOR_GITHUB_TOKEN` is set, `ZIZMOR_OFFLINE` is explicitly set to `true` to avoid a warning about the default offline mode

## [v0.4.5](https://github.com/georglauterbach/linter/releases/tag/v0.4.5)

- **Changed**
  - updated Ubuntu base image ([#7](https://github.com/georglauterbach/linter/pull/7))
- **Added**
  - integrated [project template](https://github.com/georglauterbach/template)

## [v0.4.4](https://github.com/georglauterbach/linter/releases/tag/v0.4.4)

- **Added**
  - added `.copier-answers.yml` to the list of ignored files for YAMLlint

## [v0.4.3](https://github.com/georglauterbach/linter/releases/tag/v0.4.3)

- **Added**
  - zizmor rule `pinned-images` to the list of ignored rules

## [v0.4.2](https://github.com/georglauterbach/linter/releases/tag/v0.4.2)

- **Added**
  - added `pnpm-lock.yaml` to the list of ignored files for YAMLlint

## [v0.4.1](https://github.com/georglauterbach/linter/releases/tag/v0.4.1)

- **Fixed**
  - replaced wrong `SHELLCHECK_CUSTOM_ARGUMENTS` with `YAMLLINT_CUSTOM_ARGUMENTS`

## [v0.4.0](https://github.com/georglauterbach/linter/releases/tag/v0.4.0)

- **Added**
  - allow setting custom arguments for linters
- **Changed**
  - renamed `Dockerfile` -> `Containerfile`
  - updated `libbash`
  - updated ECC & Zizmor

## [v0.3.2](https://github.com/georglauterbach/linter/releases/tag/v0.3.2)

- **Changed**
  - added new files and directories to ignore list of EditorConfig-Checker linter

## [v0.3.1](https://github.com/georglauterbach/linter/releases/tag/v0.3.1)

- **Fixed**
  - updated version in [`action.yml`](./action.yml)

## [v0.3.0](https://github.com/georglauterbach/linter/releases/tag/v0.3.0)

- **Changed**
  - updated Zizmor from 1.23.1 to 1.24.1

## [v0.2.2](https://github.com/georglauterbach/linter/releases/tag/v0.2.2)

- **Changed**
  - updated `libbash` from 12.1.0 to 12.1.1
  - in [`Dockerfile`](./Dockerfile)
    - updated base image
    - updated label `org.opencontainers.image.description`
    - removed pinning of auxiliary packages
    - collapsed multiple cleanup commands into one
- **Added**
  - Dependabot configuration for the Docker ecosystem
  - funding option in GitHub

## [v0.2.1](https://github.com/georglauterbach/linter/releases/tag/v0.2.1)

- **Added**
  - zizmor rule `secrets-outside-env` is now disabled by default

## [v0.2.0](https://github.com/georglauterbach/linter/releases/tag/v0.2.0)

- **Changed**
  - updated [yamllint configuration](./configuration/yamllint.yaml)

## [v0.1.1](https://github.com/georglauterbach/linter/releases/tag/v0.1.1)

- **Changed**
  - silenced output from `apt` in [`Dockerfile`](./Dockerfile)

## [v0.1.0](https://github.com/georglauterbach/linter/releases/tag/v0.1.0)

- **Added**
  - Initial release
