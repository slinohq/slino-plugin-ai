#!/usr/bin/env bash
# Builds the ZIP to upload to OpenAI (ChatGPT and Codex) from the committed
# tree: plugin.json at the root, mcp.json, the license, the skills, and the
# icons and onboarding skill plugin.json's OpenAI extension references.
# OpenAI requires each server's sign-in settings in mcp.json. The Agent Plugins
# schema doesn't allow them, so only the ZIP's copy carries them.
# Prints the ZIP's path.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

manifest=$(git show HEAD:plugin.json)
name=$(jq -r .name <<<"$manifest")
version=$(jq -r .version <<<"$manifest")
mapfile -t references < <(jq -r '.extensions["com.openai"] | (.interface | .logo, .logoDark, .composerIcon, .composerIconDark), .onboardingSkill | strings | ltrimstr("./")' <<<"$manifest")
# Staging replaces the live settings. The final four fields come from the
# portal comparison, not the public ZIP reference. Verify them before staging.
mcp=$(git show HEAD:mcp.json | jq '.mcpServers.slino |= (.extensions["com.openai"].auth = {
  type: "oauth",
  authorizationUrl: "https://slino.app/api/auth/oauth2/authorize",
  tokenUrl: "https://slino.app/api/auth/oauth2/token",
  client: { mode: "cimd" },
  authorizationServerBase: "https://slino.app/api/auth",
  resource: .url,
  defaultScopes: ["pages:read", "pages:write"],
  baseScopes: [],
  oidcEnabled: true,
  oidcConfigurationUrl: "https://slino.app/api/auth/.well-known/openid-configuration",
  oidcUserinfoEndpoint: "https://slino.app/api/auth/oauth2/userinfo",
  oidcScopesSupported: ["openid", "profile", "email", "offline_access", "pages:read", "pages:write"],
  scopesSupported: ["pages:read", "pages:write"],
  revocationUrl: "https://slino.app/api/auth/oauth2/revoke",
  tokenEndpointAuthMethodsSupported: ["client_secret_basic", "client_secret_post", "none", "private_key_jwt"],
  authorizationResponseIssParameterSupported: true
})')

out=dist/$name-openai-$version.zip
mkdir -p dist
rm -f "$out"
git archive --format=zip -o "$out" --add-virtual-file="mcp.json:$mcp" HEAD plugin.json LICENSE skills "${references[@]}"
echo "$out"
