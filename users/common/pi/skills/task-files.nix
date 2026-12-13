{
  imports = [ ../tools/task-dir ];

  home.file.".pi/agent/skills/task-files/SKILL.md".text = ''
    ---
    name: task-files
    description: Use before creating scratch files, or when saving or resuming from a task note.
    ---

    ## Scratch work

    Use the folder printed by `pi-task-dir` by default. If a task folder is
    supplied, use it instead.

    Scratch work, including temporary scripts and downloads, MUST stay in
    the task folder.

    When using the default task folder, run `pi-task-dir <label>` to create
    a fresh subfolder.

    ## Notes

    Task notes MUST be saved as `agent-notes.md` at the root of the task folder.

    Read the supplied note before resuming work.
  '';
}
