# Agent standards

One set of coding standards that you install into a project once. AI coding agents then follow
it without being told in every session, and a script checks the parts a script can check.

Written for Unity and C#. The core rules apply to any language.

## What the rules cover

| Area | Examples |
| --- | --- |
| Design | Clean Code, SOLID, KISS, DRY, nothing built without a current need, folders by feature |
| Writing | No explanatory comments, no magic numbers, guard clauses, one fact in one place |
| Working | Confirm architecture decisions first, stay inside the task, report what was not tested |
| Unity and C# | Region layout, naming, braces, serialized fields, events, debug guards, prefab changes |

The lint script checks comments, braces, regions, unguarded `Debug.Log` and debug UI, device
local time, `FormerlySerializedAs`, asset menu paths and components added to prefab instances in
scenes. The rest is for the agent and the reviewer.

These are one developer's preferences. Read [core.md](standards/core.md) and
[unity-csharp.md](standards/unity-csharp.md) and change what does not fit you.

## Requirements

- PowerShell 5.1 or later, for the installer.
- Bash, for the lint script. On Windows it comes with [Git for Windows](https://git-scm.com/download/win):
  run the script from Git Bash.
- Git, only if you use `-Private`.

## Install

Get the kit with the command below, or use **Code, Download ZIP** and unzip it.

```bash
git clone https://github.com/HirenK2/agent-standards.git
```

In PowerShell, from the kit folder:

```powershell
.\install.ps1 "D:\path\to\your\project"
```

If Windows refuses to run the script:

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1 "D:\path\to\your\project"
```

On macOS or Linux, install [PowerShell](https://learn.microsoft.com/powershell/scripting/install/installing-powershell)
and run `pwsh ./install.ps1 /path/to/your/project`.

Then start a new agent session in the project. To check that it worked, ask the agent:
"What coding standards do you see here?" It should list the rules above.

| Option | What it does |
| --- | --- |
| `-LintScope "Assets/MyCode"` | Names the folder the lint script checks |
| `-Private` | Keeps the kit out of your commits, through `.git/info/exclude` |

Without `-Private`, commit the installed files and everyone who clones the project has the
standards with nothing to install.

## Use

- Work as usual. The rules load from `AGENTS.md`.
- Ask for a **standards review**, or run `/standards-review` where your agent supports skills.
- Run the checks yourself, or in CI:

```bash
bash .agents/standards/lint.sh
```

With no arguments it checks the folders in `.agents/lint-scope`, one per line. Give it files or
folders to check only those, which is the way to start in a project with older code.

## What lands in a project

| Path | What it is |
| --- | --- |
| `AGENTS.md` | Core rules, in a marked block. Your own text is kept |
| `.agents/standards/` | Full rules and the lint script |
| `.agents/skills/standards-review/` | Review skill |
| `.claude/skills/standards-review/` | The same skill for Claude Code |
| `.agents/lint-scope` | The folders to check. Yours to edit, never overwritten |
| `CLAUDE.md` | Only if you have one: a line that imports `AGENTS.md` |

## Agent support

The rules need an agent that reads `AGENTS.md`. Codex, Cursor and Copilot do. Claude Code does
from version 2.1.277, or through the import line. Some agents need a setting that names the
file. Skill folders differ between agents, so in any of them you can also just ask for a review
against the standards.

## Change the rules

Project exceptions go in the project's own `AGENTS.md`, outside the marked block, or in
`CLAUDE.md`. They win over the kit.

To change the rules for every project, edit `standards/`, raise `VERSION` and run the installer
again. It replaces the `standards` folder, the review skill and the marked block, so do not edit
those inside a project.

## Remove

Delete `.agents/standards`, `.agents/lint-scope`, both `standards-review` skill folders, the
marked block in `AGENTS.md`, and the `@AGENTS.md` line in `CLAUDE.md` if the installer added it.

## License

[MIT](LICENSE). The installer puts a copy in `.agents/standards/`.
