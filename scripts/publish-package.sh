#!/usr/bin/env bash
set -eu
curl -fsSL -X PATCH \
  -H "Authorization: Bearer ${GH_TOKEN_FOR_PKG}" \
  -H "Accept: application/vnd.github+json" \
  "https://api.github.com/user/packages/container/prefect-check" \
  -d '{"package_type":"container","visibility":"public"}'
echo package-visibility-set-public
