![BLACKARCH OPS Diablo — Lab Scoping and Reporting](assets/diablo-banner.webp)

<h1 align="center">BlackArch OPS | Diablo</h1>
<p align="center"><strong>BLACKARCH OPS | Research &amp; Investigation</strong></p>

<p align="center">
  <a href="https://blackarch.org/"><img alt="BlackArch" src="https://img.shields.io/badge/BlackArch-101015?style=for-the-badge&amp;logo=archlinux&amp;logoColor=E82127"></a>
  <a href="https://archlinux.org/"><img alt="Arch Linux" src="https://img.shields.io/badge/Arch_Linux-101015?style=for-the-badge&amp;logo=archlinux&amp;logoColor=E82127"></a>
  <img alt="Bash" src="https://img.shields.io/badge/Bash-101015?style=for-the-badge&amp;logo=gnubash&amp;logoColor=E82127">
  <a href="LICENSE"><img alt="MIT License" src="https://img.shields.io/badge/License-MIT-101015?style=for-the-badge&amp;labelColor=E82127"></a>
</p>

<p align="center">
  <a href="#project-at-a-glance">Overview</a> ·
  <a href="#repository-layout">Repository layout</a> ·
  <a href="docs/LOCAL_REPORTING.md">Local reporting</a> ·
  <a href="SECURITY.md">Security</a>
</p>

Diablo is a Bash utility for recording the scope of a security lab and writing local Markdown reports. This repository contains the BLACKARCH OPS fork of [AnLoMinus/Diablo](https://github.com/AnLoMinus/Diablo).

> [!IMPORTANT]
> Keep real reports private. Use synthetic data in issues, examples, and screenshots. Any network operation requires explicit authorization for its target and scope.

## Project at a glance

| Field | Details |
| :--- | :--- |
| Environment | BlackArch / Arch Linux. Local planning and reporting run as a regular user. |
| Interface | Interactive Bash menu. A Nerd Font is optional for menu icons. |
| Entry point | `diablo.sh` in the repository root |
| Input | Project name and target host, with optional domain, URL, email, and phone |
| Output | One Markdown report per project. The default output directory is relative to the working directory. |
| License | MIT, with the original author credited. See [LICENSE](LICENSE). |

## Repository layout

| Path | Purpose |
| :--- | :--- |
| `diablo.sh` | Executable Bash entry point and report-writing logic |
| [assets/diablo-banner.webp](assets/diablo-banner.webp) | BLACKARCH OPS artwork |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Local data flow, input checks, and the limits of the safeguards |
| [docs/LOCAL_REPORTING.md](docs/LOCAL_REPORTING.md) | Planning walkthrough, output settings, and existing-report choices |
| [examples/lab-report.md](examples/lab-report.md) | Synthetic report showing the output format |
| [SECURITY.md](SECURITY.md) | Safe report handling and defect reporting |
| [CHANGELOG.md](CHANGELOG.md) | Changes made in this fork |
| [LICENSE](LICENSE) | Upstream MIT license and attribution |
| `.gitignore` | Excludes the default report directory and local report filenames |

## Technical modules

| Module | Behavior | Reference |
| :--- | :--- | :--- |
| Planning | Validates the project name and target fields. Planning itself makes no network requests. | [Input and data flow](docs/ARCHITECTURE.md) |
| Reporting | Creates a local Markdown report and asks whether to append, overwrite, or cancel when the file exists. | [Reporting workflow](docs/LOCAL_REPORTING.md) |
| Report privacy | Sets a restrictive umask when writing reports. Existing directories and files retain their permissions. | [Handling reports](SECURITY.md#handling-reports) |

## Local verification

Check Bash syntax from the repository root.

```bash
bash -n ./diablo.sh
```

> [!NOTE]
> The local report check used synthetic data. It verified report creation, file permissions, and the existing-report choices. See the [sample report](examples/lab-report.md) for the resulting format.

[BLACKARCH OPS profile](https://github.com/Sylviomanuel-netizen)
