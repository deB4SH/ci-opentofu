# ci-opentofu

Small CI image for running [OpenTofu](https://opentofu.io) pipelines.

The image layers the pinned `tofu` binary on top of a minimal Alpine base and adds
`git` and `curl`, so a single container can clone a repository and plan/apply OpenTofu
configurations. Everything runs as the unprivileged `worker` user (`uid:gid 1001:1001`).

## Contents

| Component | Version | Notes |
| --------- | ------- | ----- |
| Alpine | 3.20 | pinned by image digest |
| OpenTofu | 1.13.11 (`-minimal`) | copied from the upstream image by digest |
| git, curl | Alpine packages | installed via `apk add --no-cache` |

- Working directory: `/workspace`
- User: `worker` (`1001:1001`, `/sbin/nologin`)

## Usage

Mount your repository (and any state/credential config) into `/workspace`:

```sh
docker run --rm --volume "$PWD:/workspace" ghcr.io/deb4sh/ci-opentofu:<tag> \
  tofu plan
```

Because the image runs as uid `1001`, make sure mounted directories are writable by that
user, e.g. `chown -R 1001:1001 <dir>` on the host.

## Building

`build.sh` builds the image with `podman` (preferred) or `docker` and applies the tag:

```sh
./build.sh
```

- `REGISTRY` defaults to `ghcr.io/deb4sh`, image name `ci-opentofu`.
- Release builds (HEAD carries a git tag) are tagged `<git-tag>`.
- Untagged/development builds are tagged `<git-tag>-<unix-timestamp>`.
- `REPOSITORY` (build arg) selects the registry the OpenTofu base image is pulled from.

## Notes

Base images are referenced by `sha256` digest to keep builds reproducible and protect
against tag substitution. When bumping OpenTofu or Alpine, update the tag **and** the
digest.
