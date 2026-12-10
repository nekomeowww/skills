# Skills

A collection of reusable agent skills organized by suite under `skills/`.

## Suites

| Suite | Skills | Description |
| :--- | :--- | :--- |
| [`polish-repo-with-alint`](./skills/polish-repo-with-alint/README.md) | `polish-repo`, `polish-repo-auto`, `scouting-for-ecosystem`, `imitate-code-taste`, `imitate-review-taste`, `house-keeping` | End-to-end repository polishing, ecosystem scouting, PR review taste distillation, `alint` rule calibration, and post-sprint housekeeping. |

## Installation

```bash
# Install with the skills CLI
npx skills add nekomeowww/skills

# Or clone and symlink a suite into your local skills directory
git clone https://github.com/nekomeowww/skills.git skills
ln -sfn "$(pwd)/skills/skills/polish-repo-with-alint/"* ~/.agents/skills/
```
