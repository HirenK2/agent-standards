## Coding standards

These rules apply to anyone writing or reviewing code here, including any AI coding agent.
Where this project's own instructions say something different, the project wins.

### Before writing

- Read the code around what you are changing and follow the patterns already there. Where that
  code breaks one of these rules, follow the rule in what you write and leave the old code alone.
- Confirm architecture decisions before implementing them: a new class or interface, a new
  dependency between systems or assemblies, a change to how two systems communicate, or a
  change to a public API. An implementation detail of an agreed design needs no confirmation.

### Design

- Follow Clean Code, SOLID, KISS and DRY.
- Keep it proportionate. No interface, layer or generic without a need that exists now.
  Prefer the simplest design that does not block known growth.
- When the simple version breaks one of these rules in a way that matters, say so instead of
  picking a side silently.
- Organise folders by feature. No catch-all `Common`, `Misc` or `Interfaces` folder.

### Writing

- Names carry the meaning. No explanatory comments; tool directives are the only exception.
- No magic numbers. Give a value in a comparison a name.
- Guard clauses over nesting: return early and keep the main path at one indent level.
- Values someone will tune live in configuration or data, not as literals in code.
- Expected failures are return values. Exceptions are for programmer error.
- Times are stored and compared in UTC, and converted to local time only to show them.
- One fact lives in one place, in code and in documents.

### Working

- Stay inside the task. Do not edit another area to make your own code work.
- Look at a file before overwriting or deleting it.
- Commit and push only when asked. Never commit secrets.
- Before saying a change is done, run `bash .agents/standards/lint.sh <changed files>`.
- Report what was tested and what was not. A failing check is reported with its output.
