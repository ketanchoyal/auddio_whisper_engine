#!/usr/bin/env bash
set -euo pipefail

WHISPER_COMMIT="96ec4d9823e9d0211944172da35f9f29134af990" # v1.9.6
WHISPER_REPO="https://github.com/ggml-org/whisper.cpp.git"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${SCRIPT_DIR}/../third_party/whisper.cpp"

if [ -d "${DEST}/.git" ]; then
  CURRENT="$(git -C "${DEST}" rev-parse HEAD)"
  if [ "${CURRENT}" != "${WHISPER_COMMIT}" ]; then
    echo "Updating whisper.cpp to pinned commit ${WHISPER_COMMIT}"
    git -C "${DEST}" fetch --depth 1 origin "${WHISPER_COMMIT}"
    git -C "${DEST}" checkout --force "${WHISPER_COMMIT}"
  else
    echo "whisper.cpp already at pinned commit ${WHISPER_COMMIT}"
  fi
else
  mkdir -p "${DEST}"
  git -C "${DEST}" init -q
  git -C "${DEST}" remote add origin "${WHISPER_REPO}"
  git -C "${DEST}" fetch --depth 1 origin "${WHISPER_COMMIT}"
  git -C "${DEST}" checkout --force "${WHISPER_COMMIT}"
  echo "Fetched whisper.cpp @ ${WHISPER_COMMIT}"
fi

PATCH_FILE="${SCRIPT_DIR}/../patches/whisper_median_filter.patch"
if [ -f "${PATCH_FILE}" ]; then
  if git -C "${DEST}" apply --check "${PATCH_FILE}" >/dev/null 2>&1; then
    echo "Applying whisper_median_filter.patch to whisper.cpp..."
    git -C "${DEST}" apply "${PATCH_FILE}"
  elif git -C "${DEST}" apply --reverse --check "${PATCH_FILE}" >/dev/null 2>&1; then
    echo "whisper_median_filter.patch is already applied to whisper.cpp."
  else
    echo "WARNING: whisper_median_filter.patch could not be applied cleanly." >&2
  fi
fi
