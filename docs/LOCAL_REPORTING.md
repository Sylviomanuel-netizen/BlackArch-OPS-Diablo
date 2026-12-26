# Local planning and reporting

Use **Planning and Scoping** to record lab scope and write a local Markdown report. This workflow runs as a regular user and works offline.

## Create a report

1. Review `diablo.sh` and run `bash -n ./diablo.sh` from the repository root.
2. In the menu, choose **Planning and Scoping**.
3. Enter a project name such as `example-lab` and a target such as `127.0.0.1`. The target is recorded as text in this step. Leave the optional fields blank for a basic example.
4. Read the path printed by Diablo and open the report locally. Compare the report with the [synthetic example](../examples/lab-report.md).

| Setting | Default | Effect |
| :--- | :--- | :--- |
| Working directory | Directory from which you launch the script | Base directory for the default report location |
| `DIABLO_OUT` | `$PWD/diablo-reports` | Overrides the output directory |
| Report filename | `<project>-Diablo-Log.md` | Generated from the validated project name |

## Reusing a project name

| Choice | Result |
| :--- | :--- |
| Append | Adds a new planning section to the existing report. |
| Overwrite | Replaces the file contents with the current planning section. Retain a copy first if the previous report matters. |
| Cancel | Stops the report write and returns to the menu. |

> [!IMPORTANT]
> Keep the output directory private, check permissions on existing reports, and leave sensitive fields blank when they are unnecessary. Local report files are ignored by Git under the default directory or when they keep the generated filename pattern.

For the underlying behavior, see [Local architecture](ARCHITECTURE.md). To report a defect, see [Security](../SECURITY.md).
