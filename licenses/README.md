# License notices

This directory is copied into the published image at `/licenses/`. It
documents the licenses of the components contained in the image and where
their corresponding source can be obtained.

The image is an aggregate of separately licensed components. `mikrotik-tailscale`
itself is licensed under GPL-3.0-or-later; the other components retain their
own licenses as described below.

## mikrotik-tailscale

The Dockerfile, build scripts, configuration, patches, and RouterOS script
are part of `mikrotik-tailscale` and are licensed under
GPL-3.0-or-later. The full license text is in `GPL-3.0-or-later.txt` (a copy
of the repository's `COPYING`).

Corresponding source: the project repository at the release tag recorded in
the image's `org.opencontainers.image.version` label.

## Tailscale

The combined `tailscale`/`tailscaled` binary is built from Tailscale source
(BSD-3-Clause, full text in `Tailscale-BSD-3-Clause.txt`; the exact release
version is pinned by `ARG TAILSCALE_VERSION` in the Dockerfile at the
project release tag recorded in the image's OCI labels) with
`patches/stderr_verbosity_filter.go` (GPL-3.0-or-later) injected into the
build. The resulting combined binary is conveyed under GPL-3.0-or-later,
while Tailscale's BSD-3-Clause notice and disclaimer are retained in
`Tailscale-BSD-3-Clause.txt`.

Corresponding source: the exact Tailscale release tag pinned by
`ARG TAILSCALE_VERSION` in the Dockerfile (upstream:
`https://github.com/tailscale/tailscale`), plus the patch, feature tag
selection, and build steps in this repository at the same release tag.

## BusyBox

A custom static BusyBox build is included at `/bin/busybox` (with applet
symlinks). BusyBox is licensed under GPL-2.0-only; the full license text and
BusyBox's GPL version note are in `BusyBox-GPL-2.0-only.txt`.

Corresponding source: the BusyBox tarball for the version pinned by
`ARG BUSYBOX_VERSION` in the Dockerfile (`https://busybox.net/downloads/`),
plus `busybox-applets.config` and the build steps in this repository at the
same release tag.

## musl

BusyBox is statically linked against musl libc (1.2.x as shipped by the
Alpine 3.24 build environment), licensed under the MIT license. The full
copyright and license text is in `musl-COPYRIGHT.txt`.

Corresponding source: musl as shipped by the Alpine build environment used
in the Dockerfile (`https://musl.libc.org/`).

## CA certificates

The image contains the Mozilla CA certificate bundle from Alpine's
`ca-certificates-bundle` package (taken from the `golang` Alpine builder
stage image). Alpine declares that package as `MPL-2.0 AND MIT`; the
license texts are in `MPL-2.0.txt` and `CA-Certificates-MIT.txt`.

Corresponding source: Mozilla's `certdata.txt` and Alpine's
`ca-certificates` package (`https://gitlab.alpinelinux.org/alpine/ca-certificates`).

## Go runtime and third-party Go modules

The Tailscale binary is built with Go. The Go standard library/runtime
(BSD-3-Clause plus patent grant) and third-party Go modules linked into the
binary have their license and notice texts collected in
`Go-Third-Party-Notices.txt` at build time.

Corresponding source: the Go distribution used in the builder stage, and the
module versions pinned in Tailscale's `go.mod`/`go.sum` at the Tailscale
version shown above (fetchable via the Go module proxy).

## Corresponding source for releases

Published images are built from this repository at the same immutable tag
recorded in `org.opencontainers.image.version` (with the source commit in
`org.opencontainers.image.revision`). The Dockerfile, patches, applet
configuration, and build scripts at that tag, together with the upstream
source versions they pin and fetch, constitute the corresponding source for
the binaries in the image.
