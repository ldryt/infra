{ config, lib, ... }:
let
  taskRoot = "${config.home.homeDirectory}/.pi/agent/tasks";
in
{
  home.activation.createPiTaskRoot = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p -m 700 -- ${lib.escapeShellArg taskRoot}
  '';

  home.file.".pi/agent/skills/scratch-files/SKILL.md".text = ''
    ---
    name: scratch-files
    description: Read this before creating a temporary file or checkout.
    ---

    Reuse the folder the user gives you. Otherwise, create or reuse the session folder with `bash`:

    ```sh
    mkdir -pm 700 -- ${lib.escapeShellArg taskRoot}/"''${PI_SESSION_ID:?}"
    ```

    Keep all scratch work for this session in that folder. Move or rename files as needed, but don't delete them.
  '';

  home.file.".pi/agent/skills/task-notes/SKILL.md".text = ''
    ---
    name: task-notes
    description: Use at the start of a long task, or later if you need a checklist to keep track of the work.
    ---

    Keep `notes.md` in the folder from `scratch-files`. Read existing notes before resuming.

    Start with a checklist. If work has already started, record what's done and what's left. Update the notes after each checklist item.

    If the user asks not to write files, keep the checklist in chat.
  '';
}
