# vi: lbr noet sw=2 ts=2 tw=79 wrap
# SPDX-FileCopyrightText: 2023-2026 David Rabkin
# SPDX-License-Identifier: 0BSD
#
# Lints the project with whichever linters are installed, skipping the
# missing ones. Command output streams to the console through the shellbase
# loggers, while the script itself prints only OK to stdout, which redo
# captures as the target. Dash and mksh check syntax one file per
# invocation: a POSIX shell reads only its first operand as the script and
# hands any further operands to it as positional parameters, so files after
# the first would be silently skipped rather than checked.
#
# Declares the shell, since the file has no shebang. Has variables that
# appear unused and does not follow base.sh:
#  shellcheck disable=SC1091,SC2034 shell=sh
redo-ifchange \
	./.conform.yaml \
	./.github/*.yml \
	./.github/workflows/*.yml \
	./*.do \
	./app/* \
	./cfg/* \
	./Containerfile \
	./*.toml \
	./README.adoc
readonly \
	BASE_APP_VERSION=0.9.20261216 \
	BASE_MIN_VERSION=0.9.20260707
. base.sh
cmd_runif actionlint
for f in ./*.do ./app/* ./cfg/*.sh; do
	cmd_runif dash -n "$f"
	cmd_runif mksh -n "$f"
done
cmd_runif hadolint ./Containerfile
cmd_runif lychee \
	--no-progress \
	./.github/pages/*.html \
	./app/* \
	./Containerfile \
	./README.adoc
cmd_runif reuse lint
cmd_runif shellcheck \
	./*.do \
	./app/* \
	./cfg/*.sh
cmd_runif shfmt --diff \
	./*.do \
	./app/* \
	./cfg/*.sh
cmd_runif tombi format --check
cmd_runif tombi lint
cmd_runif typos
cmd_runif vale sync
cmd_runif vale ./README.adoc
cmd_runif yamllint \
	./.conform.yaml \
	./.github/*.yml \
	./.github/workflows/*.yml \
	./cfg/*.yml
cmd_runif zizmor --offline ./.github/
printf OK
