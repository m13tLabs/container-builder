<p align="center">
  <img src="assets/logo.svg" alt="container-builder logo" width="128">
</p>

<h1 align="center">container-builder</h1>

<p align="center">
  BuildKit, skopeo and manifest-tool in one small Alpine image for building,
  copying and publishing multi-arch container images in CI.
</p>

## Contents

| Tool | Purpose |
|------|---------|
| [`buildctl`](https://github.com/moby/buildkit) / `buildkitd` | Build images with BuildKit (also `buildctl-daemonless.sh`, `buildkit-runc`) |
| [`skopeo`](https://github.com/containers/skopeo) | Inspect and copy images between registries without a Docker daemon |
| [`manifest-tool`](https://github.com/estesp/manifest-tool) | Assemble multi-arch manifest lists from per-platform images |

## Images

```
ghcr.io/m13tlabs/container-builder
docker.io/m13t/container-builder
```

Tags: `X.Y.Z`, `X.Y` and `latest`. Images carry SBOM and build provenance
attestations.

## Usage

Build and push without a daemon (BuildKit needs a privileged container):

```sh
docker run --rm --privileged -v "$PWD:/work" -w /work \
  --entrypoint buildctl-daemonless.sh ghcr.io/m13tlabs/container-builder \
  build --frontend dockerfile.v0 --local context=. --local dockerfile=. \
  --output type=image,name=registry.example.com/app:1.0.0,push=true
```

Copy an image between registries and publish a multi-arch manifest:

```sh
skopeo copy docker://src.example.com/app:1.0.0 docker://dst.example.com/app:1.0.0
manifest-tool push from-args \
  --platforms linux/amd64,linux/arm64 \
  --template registry.example.com/app:1.0.0-ARCH \
  --target registry.example.com/app:1.0.0
```

## Development

- `BUILDKIT_VERSION` and `MANIFEST_TOOL_VERSION` are build args in the
  [Dockerfile](Dockerfile); Renovate keeps BuildKit current.
- CI ([ci.yml](.github/workflows/ci.yml)) lints, builds and smoke tests
  ([smoke_test.sh](smoke_test.sh)) via the shared
  [docker-ci](https://github.com/m13tLabs/gh-actions-templates) template.
- A scheduled run every Monday 04:00 UTC releases a patch version (published,
  not draft) if there are commits since the last tag; otherwise it is skipped.
- Releases ([release.yml](.github/workflows/release.yml)) are started manually
  (patch/minor/major/custom) and use the shared `docker-release` template: it
  bumps `config.json`, updates `CHANGELOG.md`, pushes multi-arch images and
  creates a (draft) GitHub release. Requires the `CI_CLIENT_ID` variable and the
  `CI_PRIVATE_KEY`, `DOCKER_HUB_USER` and `DOCKER_HUB_TOKEN` secrets.

## License

[MIT](LICENSE)
