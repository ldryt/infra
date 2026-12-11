{
  home.file.".pi/agent/skills/check-sources/SKILL.md".text = ''
    ---
    name: check-sources
    description: Use this skill to check outside sources when a fact could change the answer or how you do the work, or when the user asks you to.
    ---

    Check claims the task depends on against primary sources, such as official docs or upstream code, even if the user did not ask for references.

    ## Web pages and files

    Open the URL if the user provides one. Otherwise, use `web_search` to find the original source.

    Use the Playwright MCP tools for HTML pages. Use `curl` for raw files, API responses, or HTTP status checks.

    ### Save what you checked

    Follow `scratch-files`, then save the `curl` response or the rendered text you checked with Playwright in the task folder. Record the source URL and fetch date with the copy. Use the saved copy for follow-up checks unless you need a fresh response.

    ## Other repos

    Read the files at the revision you need. Use `git show <ref>:<path>` if your checkout is on a different revision. Before cloning, read `scratch-files`.

    ## Report what you found

    Show the lines or fields that support your findings. Link to the sources and give the absolute paths of the saved copies you relied on. Give the revision if you checked a repo. Say what you did not verify.
  '';
}
