# Slino plugin for AI apps

Connect [Slino](https://slino.app) to ChatGPT, Codex, Claude, Grok Build
(formerly Cursor), Grok Bot, and Rakazo. Your AI can then read, create, and
organize the Pages, Types, and Views in your Slino workspace, while you browse
and edit the same Pages in the app.

The plugin contains:

- The Slino MCP server, hosted at `https://slino.app/mcp`. You sign in with
  your Slino account and approve read or read-write access.
- The `slino` skill, which teaches your AI how to keep a workspace organized.

## Install

- **ChatGPT and Codex:** install
  [Slino from the plugin directory](https://chatgpt.com/plugins/plugin_asdk_app_6b06a76318cc8191b0e35269d4e4300e)
  they share, then sign in to Slino and approve access.
- **Claude:** add [Slino from the Claude plugin directory](https://claude.ai/customize/plugins/id/2840383b-de21-48b2-bfa3-3b9a8c6733f4%40anthropic-plugin-directory?via=directory),
  then sign in to Slino and approve access.
- **Rakazo:** install
  [Slino from Rakazo's integrations directory](https://rakazo.com/integrations/slino/),
  or add this repository from **Integrations → Add custom → From GitHub** on a
  self-hosted server, then sign in to Slino and approve access.
  [slino.app/connect/rakazo](https://slino.app/connect/rakazo) has the full
  steps.
- **Grok Build (formerly Cursor), Grok, and other apps:** add
  `https://slino.app/mcp` as a custom MCP server.
  [slino.app/connect](https://slino.app/connect) has the steps for each app.

You need a free Slino account. You can revoke a connection at any time from
**Connections** in Slino's account menu.

## What it can do

- Set up trackers as Pages with boards, tables, and calendars, and build
  Custom Views, such as flashcards or a checklist with progress.
- Search and read Pages and the files they reference.
- Create and update Pages, Types, and saved Views.
- See who changed a Page and restore an earlier version from its history.
- Move Pages to the trash. This is reversible; only you can delete permanently,
  in the Slino app.

The AI acts with your permissions and only in workspaces you belong to.

## Privacy

Slino's [privacy policy](https://slino.app/privacy) covers what Slino collects,
how it is used and stored, which providers process it, how long it is kept, and
how to reach us. The AI app you connect handles what it receives under its own
terms.

## Support

See [slino.app/support](https://slino.app/support) or email
[support@slino.app](mailto:support@slino.app).

## Layout

| Path | Used by |
| --- | --- |
| `plugin.json`, `mcp.json` | Agent Plugins format: OpenAI (ChatGPT and Codex) and Rakazo |
| `.cursor-plugin/plugin.json` | Grok Build (formerly Cursor) and Grok Bot |
| `claude/` | Claude, submitted as this folder |
| `skills/slino/SKILL.md` | All of them |
| `assets/` | Logos and icons |
| `scripts/`, `.github/workflows/` | CI checks; `scripts/build-openai-zip.sh` builds the OpenAI submission ZIP from the last commit |

Claude's directory accepts only the plugin's own files, so `claude/` holds
copies of the license, the skill, and the logo; CI checks that they match.
