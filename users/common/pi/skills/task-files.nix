{
  imports = [ ../tools/task-dir ];

  home.file.".pi/agent/skills/task-files/SKILL.md".text = ''
    ---
    name: task-files
    description: Use before creating scratch files or a checkout, or to save or resume from a note.
    ---

    ## Scratchpad

    Scratch work MUST stay in its designated folder. If no folder is supplied, use the private session folder from `pi-task-dir`. Run `pi-task-dir <label>` for a fresh session subfolder.

    ## Notes

    When saving findings or context worth keeping, run `pi-task-dir` without a label. The note MUST be written as `agent-notes.md` directly in the directory it prints.
    When resuming from a supplied note, read and update it.
  '';
}
