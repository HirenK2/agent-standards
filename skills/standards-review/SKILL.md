---
name: standards-review
description: Review code against this project's coding standards. Use when asked for a standards review, a code review before a commit or pull request, or a check of code quality, naming, structure or complexity.
---

# Standards review

Read only. Report findings and change nothing unless asked to fix them.

1. Read `.agents/standards/core.md`, and `.agents/standards/unity-csharp.md` if C#, prefabs or
   scenes are involved. Read the project's own `AGENTS.md` or `CLAUDE.md`: it wins over the kit.
2. Decide what to review. Use what was asked for. If nothing was named, review the uncommitted
   changes and the commits on this branch that the main branch does not have. Say which you used.
3. Run `bash .agents/standards/lint.sh <changed files>`, leaving out deleted files. Report its
   failures as it prints them. If it cannot run, say so.
4. Read the changed code for what a script cannot check:
   - a new class, interface or dependency that nobody confirmed
   - abstraction with no current need, or duplicated logic
   - names that need a comment to be understood
   - deep nesting, long methods, a type doing two jobs
   - tunable values written as literals
   - event subscriptions that are never removed
5. Report findings most serious first, each with `file:line`, what goes wrong and the fix.
   Separate problems the change added from ones that were already there. If nothing is wrong,
   say so and name what you did not check.
