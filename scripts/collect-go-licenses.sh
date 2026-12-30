#!/bin/sh

# Copyright (C) 2026  Arkadiusz Dzięgielewski

# This file is part of mikrotik-tailscale

# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.

# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.

# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.

# SPDX-License-Identifier: GPL-3.0-or-later

# Collect license/notice texts for the Go standard library and every
# third-party Go module that is actually linked into ./cmd/tailscaled under
# the selected build tags. Duplicate license texts are emitted only once,
# followed by the list of modules they apply to.
#
# Usage: collect-go-licenses.sh OUTPUT TAGS
# Must be run from the Tailscale source root with GOOS/GOARCH/GOARM matching
# the build whose binary will be shipped.

set -eu

out="${1:?usage: $0 OUTPUT TAGS}"
tags="${2:-}"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/files" "$tmp/refs"

if [ -n "$tags" ]; then
  go list -deps -tags "$tags" \
    -f '{{if .Module}}{{if not .Module.Main}}{{.Module.Path}}@{{.Module.Version}}	{{.Module.Dir}}{{end}}{{end}}' \
    ./cmd/tailscaled
else
  go list -deps \
    -f '{{if .Module}}{{if not .Module.Main}}{{.Module.Path}}@{{.Module.Version}}	{{.Module.Dir}}{{end}}{{end}}' \
    ./cmd/tailscaled
fi | sed '/^[[:space:]]*$/d' | sort -u > "$tmp/modules"

: > "$tmp/hashes"
: > "$tmp/missing"

emit_license() {
  src="$1"
  label="$2"
  hash="$(sha256sum "$src" | awk '{print $1}')"

  if [ ! -f "$tmp/files/$hash" ]; then
    cp "$src" "$tmp/files/$hash"
    basename "$src" > "$tmp/files/$hash.name"
    : > "$tmp/refs/$hash"
    printf '%s\n' "$hash" >> "$tmp/hashes"
  fi

  printf '%s\n' "$label" >> "$tmp/refs/$hash"
}

# Go runtime and standard library (linked into every Go binary).
goroot="$(go env GOROOT)"
go_version="$(go env GOVERSION)"
for f in "$goroot/LICENSE" "$goroot/PATENTS"; do
  if [ -f "$f" ]; then
    emit_license "$f" "Go standard library and runtime ($go_version)"
  fi
done

while IFS='	' read -r label dir; do
  [ -n "$label" ] || continue
  find "$dir" -maxdepth 1 -type f \( \
      -iname 'licen[cs]e*' -o \
      -iname 'copying*' -o \
      -iname 'notice*' -o \
      -iname 'patents*' -o \
      -iname 'copyright*' -o \
      -iname 'unlicense*' \
    \) | sort > "$tmp/found"

  if [ -s "$tmp/found" ]; then
    while IFS= read -r f; do
      emit_license "$f" "$label"
    done < "$tmp/found"
  else
    printf '%s\n' "$label" >> "$tmp/missing"
  fi
done < "$tmp/modules"

{
  cat <<'EOF'
Third-party Go components included in the mikrotik-tailscale image
===================================================================

This file is generated during the image build. It lists the Go standard
library/runtime and the third-party Go modules linked into the tailscale
binary, together with the license and notice texts shipped in their module
sources. Exact module versions are also pinned by Tailscale's go.mod/go.sum
at the Tailscale version selected by the project release tag recorded in
the image's OCI labels and Dockerfile.

Each unique license text is reproduced once below, followed by every
component it applies to.
EOF

  while IFS= read -r hash; do
    name="$(cat "$tmp/files/$hash.name")"
    printf '\n================================================================================\n'
    printf 'License file: %s\n' "$name"
    printf 'Applies to:\n'
    sort -u "$tmp/refs/$hash" | sed 's/^/  - /'
    printf '%s\n' '--------------------------------------------------------------------------------'
    cat "$tmp/files/$hash"
  done < "$tmp/hashes"

  if [ -s "$tmp/missing" ]; then
    printf '\n================================================================================\n'
    printf 'Components with no license file in their module root\n'
    printf '--------------------------------------------------------------------------------\n'
    sort -u "$tmp/missing"
  fi
} > "$out"
