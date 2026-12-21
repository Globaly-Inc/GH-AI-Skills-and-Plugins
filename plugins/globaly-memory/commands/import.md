---
description: Import memories from claude-mem, Hindsight, Claude memory files and EchoMem into GlobalyOS Memory (shows a preview and asks first)
argument-hint: "[--source claude-mem,hindsight,claude-memory,echomem] [--project <folder name>]"
---

# Import memories into GlobalyOS Memory

Bring memories from other memory tools on this computer into GlobalyOS Memory, through the
GlobalyOS connector's `memory_session_start` and `memory_session_end`. Each batch goes through the
Memory learner, which masks secrets, merges duplicates, replaces outdated memories and saves to the
brand mapped to the project folder in Memory › Connect (unmapped folders save to the company).

Arguments from the person: `$ARGUMENTS` (optional `--source` and `--project`, passed to the script
as they are).

Never read, change or delete the other tools' files yourself; the script reads them read-only.
Never print memory text in the chat: show counts only.

## 1. EchoMem (only if it is in this session)

Skip this step if `--source` is given and does not include `echomem`, or if no EchoMem MCP tool
(`get_memories_by_time_range`) is available: the preview then says "EchoMem: not found".

Otherwise call `get_memories_by_time_range` from 2000-01-01 to now. If it says the vault is locked,
tell the person to run `echomem-mcp unlock` in their own terminal and carry on without EchoMem.
If it returns memories, write them with the Write tool to a new file in the system temp folder as a
JSON list of `{"date", "title", "content", "project"}` (project = the folder path or name if the
memory has one, else leave it out), and pass that file as `--echomem-file <path>` below.

## 2. Preview (always, sends nothing)

```bash
python3 "${CLAUDE_PLUGIN_ROOT}/scripts/import_memories.py" plan $ARGUMENTS [--echomem-file <path>]
```

Show the person the preview lines as they are (per source and project folder: memories and
batches; sources not found; the total and the AI credit note). The last two lines give
`PLAN_FILE=` and `BATCHES=`; keep them, do not show the file's contents.

If `BATCHES=0`, say there is nothing to import, delete the plan file (and the EchoMem file) and stop.

## 3. Ask before sending

Ask the person to confirm, with AskUserQuestion when available: "Send N batches to GlobalyOS
Memory? Each batch is one learner run that uses AI credits." Offer to narrow with `--source` or
`--project` instead (then run step 2 again). Send nothing unless they confirm.

## 4. Send, batch by batch

For each n from 1 to BATCHES:

1. `python3 "${CLAUDE_PLUGIN_ROOT}/scripts/import_memories.py" show <PLAN_FILE> <n>` prints one batch
   as JSON.
2. Call `memory_session_start` with its `client_session_id`, `source_app`, `project_label` and
   `title`. If it returns saved = false, stop at once and tell the person: an admin must switch on
   "Terminal coding apps" in Settings › AI › Memory, then run the import again.
3. Call `memory_session_end` with the same `client_session_id` and `summary` = the batch's `summary`,
   exactly as printed.
4. Report progress in one short line every 10 batches (for example "Sent 20 of 64").

If a call fails for another reason, say which batch and stop; running the command again is safe,
because each batch's id comes from its text and a batch the server already has is not learned twice.

## 5. Finish

Delete the plan file and the EchoMem file. Tell the person how many batches were sent per source,
that the learner works through them in the background, and that the memories appear in Memory in
GlobalyOS under the brand mapped to each project folder.
