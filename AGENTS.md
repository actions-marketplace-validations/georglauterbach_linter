# linter - Agent Guide

A container image & GitHub Action that you can use to run multiple linters.

The container image is defined in [`Containerfile`](./Containerfile). It aims at being small and it does not contain programming-language-specific linters except for ShellCheck.

## Repository Layout

|Path|Purpose|
|:-|:-|
|`.github/`|GitHub-related content like CI/CD, issues, etc.|
|`action.yml`|GitHub Action that runs the released container image|
|`CHANGELOG.md`|Keep a Changelog history|
|`configuration/`|Default configuration files of the linters|
|`Containerfile`|Container image definition|
|`cspell.config.yaml`|Spell-check configuration|
|`entrypoint.sh`|Entrypoint of the container image that runs the linters|
|`libbash`|Vendored copy of [`libbash`](https://github.com/georglauterbach/libbash)|
|`README.md`|Project description|
|`tests/`|Tests that run against a built container image|

## Linters

Read through this repository's [`README.md`](./README.md) to find a description of all linters this project employs.
