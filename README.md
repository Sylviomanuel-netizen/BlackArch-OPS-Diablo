![BLACKARCH OPS Diablo banner](assets/diablo-banner.webp)

<h1 align="center">BlackArch OPS | Diablo</h1>
<p align="center"><strong>Lab scoping and Markdown reporting</strong></p>

<p align="center">
  <a href="https://blackarch.org/"><img alt="BlackArch" src="https://img.shields.io/badge/BlackArch-101015?style=for-the-badge&amp;logo=archlinux&amp;logoColor=E82127"></a>
  <a href="https://archlinux.org/"><img alt="Arch Linux" src="https://img.shields.io/badge/Arch_Linux-101015?style=for-the-badge&amp;logo=archlinux&amp;logoColor=E82127"></a>
  <img alt="Bash" src="https://img.shields.io/badge/Bash-101015?style=for-the-badge&amp;logo=gnubash&amp;logoColor=E82127">
  <a href="LICENSE"><img alt="MIT License" src="https://img.shields.io/badge/License-MIT-101015?style=for-the-badge&amp;labelColor=E82127"></a>
</p>

Diablo is a Bash utility for recording the scope of a security lab and writing local Markdown reports. This repository contains the BLACKARCH OPS fork of [AnLoMinus/Diablo](https://github.com/AnLoMinus/Diablo).

> Use network features only within an explicitly authorized scope. Reports can contain sensitive information. Review and redact them before sharing.

## Repository layout

| Path | Purpose |
| --- | --- |
| `diablo.sh` | Executable Bash entry point in the repository root |
| [assets/](assets/) | README banner |
| [CHANGELOG.md](CHANGELOG.md) | Fork history |
| [SECURITY.md](SECURITY.md) | Scope, report handling, and defect reporting |
| [LICENSE](LICENSE) | Upstream MIT license and attribution |

## Local planning and reports

The **Planning and Scoping** menu records a project name and target metadata without contacting the target. The optional domain, URL, email, and phone fields can be left blank.

By default, reports are written to `./diablo-reports/<project>-Diablo-Log.md`. Set `DIABLO_OUT` to use another directory you control. The script uses a restrictive umask when creating reports. Check ownership and permissions when reusing an existing directory or report.

Bash can check the script's syntax before opening the menu.

```bash
bash -n ./diablo.sh
```

A Nerd Font is optional and is used to display menu icons.

## Hardening in this fork

- Removed the startup dependency on a script sourced from another checkout.
- Added input checks for project names and target fields, and quoted tool arguments.
- Added a dedicated local report directory and a prompt before overwriting existing reports.
- Added a confirmation prompt before active network operations. The prompt does not enforce target authorization.
- An optional timeout is available when the system provides the `timeout` utility.

See [Security](SECURITY.md) for scope and reporting guidance.

[BLACKARCH OPS profile](https://github.com/Sylviomanuel-netizen)
