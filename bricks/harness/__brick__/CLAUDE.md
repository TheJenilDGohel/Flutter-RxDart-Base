# {{project_name}} — Claude Code memory

@AGENTS.md

## Claude Code specifics
- Android package `{{android_package_name}}`, iOS bundle id `{{ios_bundle_id}}`.
- Skills (`.agents/skills/`) carry the procedures; path-scoped rules in `.claude/rules/` load when matching files are touched.
- In FVM projects (`.fvm/` or `.fvmrc`), prefix CLI commands with `fvm`.
