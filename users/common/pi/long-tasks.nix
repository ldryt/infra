let
  taskRoot = "~/.pi/agent/tasks/";
in
{
  home.file.".pi/agent/APPEND_SYSTEM.md".text = ''
    ## Task files

    Keep scratch files, notes, and reports in a private folder for each task under `${taskRoot}`. Reuse the folder I give you when resuming, even if it is elsewhere. Create new task folders with mode 0700. Put files that belong in the project in its worktree.
  '';

  home.file.".pi/agent/skills/long-task/SKILL.md".text = ''
    ---
    name: long-task
    description: Keep notes so a long task can be picked up later.
    disable-model-invocation: true
    ---

    If the user points you to existing notes, read them first and pick up where you left off. Otherwise, start a `notes.md` in a private task folder under `${taskRoot}`.

    Write down the goal, what you’ve verified, and what’s next. Update the notes as you finish each part of the task. Keep them out of Git and leave out secrets and transcripts. Tell the user where to find them.
  '';
}
