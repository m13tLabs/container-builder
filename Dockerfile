ARG MANIFEST_TOOL_VERSION=alpine
# renovate: datasource=docker depName=moby/buildkit
ARG BUILDKIT_VERSION=v0.35.2

FROM mplatform/manifest-tool:${MANIFEST_TOOL_VERSION} AS manifest-tool
FROM moby/buildkit:${BUILDKIT_VERSION} AS buildkit

FROM alpine:3.22
# git/pigz/xz are runtime deps of buildkitd (git contexts, layer compression)
# hadolint ignore=DL3018
RUN apk add --no-cache skopeo ca-certificates git pigz xz
COPY --from=manifest-tool /manifest-tool /usr/local/bin/manifest-tool
COPY --from=buildkit /usr/bin/buildctl /usr/bin/buildkitd /usr/bin/buildkit-runc /usr/bin/buildctl-daemonless.sh /usr/local/bin/

ARG APP_VERSION=dev
ARG BUILD_DATE

LABEL org.opencontainers.image.authors='Martin Reinhardt (martin@m13t.de)' \
    org.opencontainers.image.created=$BUILD_DATE \
    org.opencontainers.image.version=$APP_VERSION \
    org.opencontainers.image.title='container-builder' \
    org.opencontainers.image.description='BuildKit, skopeo and manifest-tool in one image for building and publishing multi-arch container images' \
    org.opencontainers.image.url='https://github.com/m13tLabs/container-builder' \
    org.opencontainers.image.documentation='https://github.com/m13tLabs/container-builder#readme' \
    org.opencontainers.image.source='https://github.com/m13tLabs/container-builder' \
    org.opencontainers.image.licenses='MIT'
