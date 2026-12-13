#!/usr/bin/env bash
set -eu
curl -fsSL -X PATCH \
  -H "Authorization: Bearer ${GH_TOKEN_FOR_PKG}" \
  -H "Accept: application/vnd.github+json" \
  "https://api.github.com/orgs/Observe-Life/packages/container/prefect-check" \
  -d '{"package_type":"container","visibility":"public"}'
echo org-package-visibility-set-public
