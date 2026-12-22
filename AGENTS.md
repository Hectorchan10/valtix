# AGENTS

This repository includes agent skills for working with Valtix.

## Skills

- Public (shipped with the package): `skills/valtix-usage/SKILL.md`
- Project copy (for local agents): `.agents/skills/valtix/SKILL.md`

Use `skills/valtix-usage/SKILL.md` as the canonical skill.

## How to use

- Read the relevant skill before making changes.
- For Valtix work, start with `skills/valtix-usage/SKILL.md`.

## Replicate the skill in another project

Dart package convention: package skills live under `skills/<package>-<name>/SKILL.md`.

Copy the public skill:

```bash
cp -R skills/valtix-usage /path/to/other-project/skills/
```

Or install from the package (when published/consumed as dependency):

```bash
dart run skills@ get
```
