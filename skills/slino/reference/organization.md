# Organization operations

Use one `/mcp` endpoint for trees, independent collections and specialized reads. Follow the older catalog fallback only when your client lacks a tool or field.

## New branches with create_pages

Keep sections read together in Markdown. Use `children` when each part needs its own address and should inherit the parent's access and go to Trash with it. For example, create a handbook with separately opened chapters:

```json
{
  "workspaceId": "WORKSPACE_ID",
  "requestId": "handbook-RANDOM_UUID",
  "pages": [
    {
      "title": "Handbook",
      "emoji": "📘",
      "body": "## Purpose\nHow we work together.",
      "children": [{ "title": "First week", "emoji": "👋" }]
    }
  ]
}
```

The call creates the whole tree atomically, up to 100 total Pages and 10 new levels. `requestId` is required for trees and optional for flat batches. Root entries may name an already saved `parentId`; nested children cannot have `parentId` or `position`. Omit child `visibility` or use `inherit`; children cannot choose a different audience. Receipts are flattened depth-first: parent, its descendants, then the next sibling. Reuse their saved IDs and versions instead of assuming there is one receipt per root.

For Tasks and other tracked items, set the typed Status property on every record, including nested items. Ordinary Page tools use property keys and typed values with Select option IDs. A Markdown heading named Status does not set a property.

If Status was added after the Pages, read the current Type and records. Patch only missing values with both the Page's `expectedVersion` and the Type's `expectedTypeVersion`. On conflict, reread; preserve a person's corrected value. Verify all intended records with `query_pages` using the Type, scope and a Status property filter, including an `empty` filter to catch omissions.

## A new directory with create_collection

Use this only for a new directory of independent records, not chapters sharing a parent's lifecycle. Search for existing Pages and Types first. Omit existing records from `newRecords`; the View finds accessible matching records without copying or moving them.

- Required: `workspaceId`, `requestId`, `title` and `emoji` for the host.
- Optional: host `body`, and `visibility: "workspace" | "private"` applying to the host and all new records. When omitted, normal creation defaults apply independently; never infer access from the host.
- Choose exactly one Type source: `typeId` plus `expectedTypeVersion` for an existing Type, or `type: {name, pluralName, emoji, fields?}` to create one. Reusing a Type does not edit it.
- Each new field is `{key, label, kind, options?, default?}`. Supported kinds are `text`, `number`, `boolean`, `date`, `select` and `multi_select`. Choice `options` are an array of labels; `default`, when used for a choice field, is one option label.
- Optional `newRecords` has up to 99 entries: `{title, emoji, body?, properties?}`. Properties are keyed by field **label**, not key, and use plain values or choice labels: `{"Email":"lee@example.com","Status":"Active","Tags":["Partner"]}`. Field and choice labels are trimmed and matched case-insensitively. Ambiguous labels require ordinary tools with explicit keys and IDs; do not guess.
- Omit `view` for a table, or pass `{layout, properties?, groupBy?, dateProperty?}`. Layout is `table`, `list`, `gallery`, `board` or `calendar`. `properties` is an array of field labels. A board requires `groupBy` naming a single-select field; a calendar requires `dateProperty` naming a date field. Omit both on other layouts.

Example: a new Contacts directory with a new Contact Type and one independent record:

```json
{
  "workspaceId": "WORKSPACE_ID",
  "requestId": "contacts-RANDOM_UUID",
  "title": "Contacts",
  "emoji": "📇",
  "visibility": "private",
  "type": {
    "name": "Contact",
    "pluralName": "Contacts",
    "emoji": "👤",
    "fields": [
      { "key": "email", "label": "Email", "kind": "text" },
      {
        "key": "status",
        "label": "Status",
        "kind": "select",
        "options": ["Active", "Inactive"],
        "default": "Active"
      }
    ]
  },
  "view": { "layout": "table", "properties": ["Email", "Status"] },
  "newRecords": [
    {
      "title": "Lee",
      "emoji": "👤",
      "properties": { "Email": "lee@example.com", "Status": "Active" }
    }
  ]
}
```

The atomic result contains `host`, `type`, `view` and `newRecords` receipts. The host is untyped and top-level; new records are also top-level, not its children. Its one Type-only View shows active accessible matches at every depth, including matching existing Pages. It has no subset filter. Trashing or sharing the host does not trash or share the records. Type metadata is workspace-wide even when the host and records are private; keep private content out of Type names and field definitions.

For a new tab or subset on a saved Page, use `create_views` or `patch_views`, not another collection. For records in an existing View, inspect its saved filters and use `create_pages` with the required Type, parent and properties.

Both tree creation and collection creation accept `changeGroupId` and `changeTitle` beside `workspaceId`. Retry an identical call with the same `requestId` within 24 hours, even after its group has closed. A changed payload needs a new ID only for a deliberately new save. If the original result is no longer accessible, check what remains before creating again.

## One specialized read with inspect_workspace

Put `workspaceId` outside `request`; put `operation` and the selected read's other arguments inside it. This dispatches one read, not a batch, and returns the original result plus `operation`.

```json
{
  "workspaceId": "WORKSPACE_ID",
  "request": { "operation": "read_page_access", "pageId": "PAGE_ID" }
}
```

Use these names as `request.operation` even if the client also lists them as tools: `read_page_access`, `read_sidebar`, `list_comments`, `list_changes`, `list_page_revisions`, `read_page_revision`, `list_view_revisions`, `read_view_revision`, `list_type_revisions` and `read_type_revision`. Each keeps its original arguments, pagination and access checks. For files, call `read_files` directly.

## Older catalog fallback

Use the schemas the connected client actually exposes. If `children` is absent, create flat batches of parents first, then use their receipt IDs as `parentId` in later batches. Group related writes with `start_change_group` and `finish_change_group`; each call is atomic, not the whole sequence. Omit `requestId` if the old flat schema lacks it, and search for saved Pages before retrying an unknown outcome.

If `create_collection` is absent, reuse or create a Type with ordinary Type tools, create the untyped host and independent top-level records with flat `create_pages`, then use `create_views` for a Type-only View of active matches at all depths. Ordinary tools require property keys, typed values and Select option IDs, not the collection shorthand. Check `list_views` before adding a tab in case a Type supplied it. If `inspect_workspace` is absent, call the original specialized read directly. Reconnect or refresh the catalog to discover additions; do not switch endpoints or assume old names were removed.
