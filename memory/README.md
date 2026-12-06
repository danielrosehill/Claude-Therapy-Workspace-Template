# Background context — how this workspace remembers

This workspace is issue-bounded on purpose. Who you are, who is in your life, what has already
happened to you and how you like to be spoken to are **not** issue-specific, and re-typing them
into every new workspace is the fastest way to stop opening new workspaces.

So that material lives once, outside any workspace, in a store you own.

## The three rules

1. **No model-managed memory.** The agent must not use any built-in, provider-side or
   automatic memory feature — not for retrieval, not for storage, not as a fallback. Durable
   context is files on disk in a documented format, or it does not exist.
2. **The store is portable.** Plain markdown with YAML frontmatter, readable and editable by
   hand with no agent running, exportable in one command. A directory, an Obsidian vault, a
   private git repo and an MCP-backed store are all valid backends because the payload is the
   same files.
3. **Nothing is written silently.** The agent proposes; the person confirms; then it writes.
   Inferences stay marked as inferences.

The canonical specification is the **Portable Context Contract**:
<https://github.com/danielrosehill/Context-Mgmt/blob/main/docs/personal-context/context-contract.md>

This file is the short version, kept here so the workspace still works cold, with no plugin
installed and no network.

## Configuration

`config.yaml` in this directory says where the store is and which slices of it this workspace
may read. Copy `config.example.yaml` to `config.yaml` and edit. **`config.yaml` is gitignored** —
it holds a local path, and the workspace should not carry it between machines.

```yaml
store:
  backend: filesystem
  path: ~/.claude-user-data/personal-context   # or wherever your store actually is
read:
  scopes: [general, career]        # this workspace's slices
  include_sensitive: false         # 'high' sensitivity entries excluded unless asked in session
write:
  mode: propose                    # propose | off
```

**The path is not fixed, and it is never inside `~/.claude`.** That directory belongs to Claude
Code — it holds the tool's state, not yours, and a context layer meant to outlive any one tool
does not live inside it. Where the store *does* live is resolved in this order:

1. `$PERSONAL_CONTEXT_STORE`, if set
2. `$CLAUDE_USER_DATA`, if set → `<that>/personal-context`
3. an existing plugin data root already on disk — `~/.claude-user-data`, then
   `${XDG_DATA_HOME:-~/.local/share}/claude-plugins` — adopted rather than duplicated
4. otherwise `~/.claude-user-data/personal-context`

`scripts/bootstrap.sh` probes the same list and writes the answer into `config.yaml`. If the
plugin is installed, `sh scripts/personal-context-paths.sh --json` in its directory is the reference
implementation and reports which rule fired.

## Read path

**If the `context-mgmt` plugin is installed:** run `/context-mgmt:personal-brief` with this
workspace's scopes. It assembles a scoped briefing and nothing more.

**If it is not:** read the store directly.

1. Read `<store>/INDEX.md` — a one-line-per-entry map of the whole store.
2. Select entries whose `scopes:` frontmatter intersects `read.scopes` in `config.yaml`.
3. Exclude `sensitivity: high` unless `include_sensitive: true` or the person raises the
   material themselves in this session.
4. Read only those files. Do not read the whole store "for background". A scoped brief that
   misses something is recoverable; a workspace about a job that has silently loaded everything
   about a marriage is not what was agreed.

Say in one line which entries you loaded. The person should always be able to see what you know.

## Write path

At the end of a session, or when `context-sync` runs:

1. Identify candidates — things learned this session that are **not issue-specific**: a person's
   role, a date, a long-standing pattern, a preference about how to be talked to.
2. Show each candidate as it would be written, with its proposed `type`, `scopes`,
   `sensitivity` and `source`.
3. Write only what is confirmed, one file per entry, and append to `<store>/INDEX.md`.
4. Never promote `source: inferred` to `stated` on your own. Never edit an existing entry's
   history section — append.

Issue-specific material stays here, in `sessions/` and `threads/`. The test is: *would this
still be true and useful in a workspace about something else?* If no, it does not go in the
store.

## Backends

| `backend` | `path` means | Notes |
| --- | --- | --- |
| `filesystem` | A directory | Default. `~/.claude-user-data/personal-context` |
| `obsidian` | A vault root | Same files; wikilinks between entries become a graph |
| `git` | A private repo working tree | Commit after each write; never a public remote |
| `mcp` | A server name in `.mcp.json` | The server must expose the same entry schema |

Adding a backend means teaching it the schema in the contract. It does not mean changing
anything in this workspace.
