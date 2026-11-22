# Skills mirror (read-only)

Source of truth: `~/.config/opencode/skills/` on the working machine.

This directory is a sanitized export for sharing only:

- personal paths, grid accounts, proxy paths, group names and analysis names
  are replaced with placeholders;
- this is **not** the copy that OpenCode loads;
- sync direction is always local -> this repository;
- never copy files from here back into `~/.config/opencode/skills/`.

To update a skill: edit it in `~/.config/opencode/skills/<name>/SKILL.md`,
re-run the export/sanitize step, review the diff for leaked paths, then commit.
