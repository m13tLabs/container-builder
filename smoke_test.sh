#!/usr/bin/env bash
# Smoke test run by docker-ci.yml with $IMAGE set to the freshly built tag.
set -euo pipefail
: "${IMAGE:?IMAGE must be set to the image tag under test}"

for cmd in "buildctl --version" "buildkitd --version" "skopeo --version" "manifest-tool --version"; do
  echo "+ $cmd"
  docker run --rm --entrypoint sh "$IMAGE" -c "$cmd"
done
