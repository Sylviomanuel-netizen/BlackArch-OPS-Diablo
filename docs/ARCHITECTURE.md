# Local architecture

Diablo keeps the interactive menu, input validation, and Markdown writer in `diablo.sh`. The menu calls `plan_target` for local planning and reporting.

## Planning data flow

| Stage | What happens |
| :--- | :--- |
| Collect | Prompts for a project name and target host. Domain, URL, email, and phone are optional. |
| Validate | Checks the input format and prompts again on invalid input. Project names allow 1–64 characters and start with a letter or digit. Remaining characters can include letters, digits, dots, underscores, and hyphens. |
| Resolve output | Uses `DIABLO_OUT` when set. Otherwise, the output directory is `diablo-reports` under the working directory. The filename is derived from the validated project name. |
| Handle an existing report | Prompts to append, overwrite, or cancel. |
| Write | Records the start time, report date, and target metadata in Markdown. Unprovided optional fields are rendered as em dashes. |

See the [sample report](../examples/lab-report.md) and [local reporting guide](LOCAL_REPORTING.md).

## Safeguards and their scope

| Safeguard | Scope |
| :--- | :--- |
| Startup independence | The fork removed the startup dependency on a script sourced from another checkout. |
| Input and path handling | Format checks constrain the project name used in the filename. Use a report directory you own and trust, including any existing files at the destination. |
| File permissions | A new report is created under `umask 077`. The script requests mode `700` for a newly created output directory. Existing permissions need to be checked separately. |
| Report history | Appending adds another planning section to the same file. Overwriting replaces the prior contents. |
| Network authorization | The script prompts before active network operations. The operator must independently verify authorization and scope. |

See [Security and research scope](../SECURITY.md) for report handling and defect reporting.
