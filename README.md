![BLACKARCH OPS | Diablo](<BlackArch OPS Diablo Banner.png>)

<h1 align="center">BlackArch OPS | Diablo</h1>
<p align="center"><strong>BLACKARCH OPS | Research &amp; Investigation</strong></p>

<p align="center">
  <img alt="BlackArch" src="https://img.shields.io/badge/BlackArch-101015?style=for-the-badge&amp;logo=archlinux&amp;logoColor=E82127">
  <img alt="Arch Linux" src="https://img.shields.io/badge/Arch_Linux-101015?style=for-the-badge&amp;logo=archlinux&amp;logoColor=E82127">
  <img alt="Bash" src="https://img.shields.io/badge/Bash-101015?style=for-the-badge&amp;logo=gnubash&amp;logoColor=E82127">
  <img alt="Nmap" src="https://img.shields.io/badge/Nmap-101015?style=for-the-badge&amp;logo=nmap&amp;logoColor=E82127">
  <img alt="Masscan" src="https://img.shields.io/badge/Masscan-101015?style=for-the-badge&amp;logoColor=E82127&amp;logo=data:image/svg%2Bxml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgd2lkdGg9IjI0IiBoZWlnaHQ9IjI0IiBmaWxsPSJub25lIiBzdHJva2U9IiNFODIxMjciIHN0cm9rZS13aWR0aD0iMiIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48Y2lyY2xlIGN4PSIxMiIgY3k9IjEyIiByPSI5Ii8+PHBhdGggZD0iTTEyIDN2NG0wIDEwdjRtOS05aC00bTAgMTBINF05IDloNG0xMCAwaDQiLz48L3N2Zz4%3B">
  <img alt="Defensive Lab" src="https://img.shields.io/badge/Defensive_Lab-101015?style=for-the-badge&amp;logoColor=E82127&amp;logo=data:image/svg%2Bxml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgd2lkdGg9IjI0IiBoZWlnaHQ9IjI0IiBmaWxsPSJub25lIiBzdHJva2U9IiNFODIxMjciIHN0cm9rZS13aWR0aD0iMiIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNOSAzaDZtLTUgMHY3TDQgMTlhMSAxIDAgMCAwIDEgMmgxNGExIDEgMCAwIDAgMS0ybC02LTlWM003IDE1aDEwIi8%2BPC9zdmc%2B">
</p>

Hardened command-line reconnaissance wrapper for authorized penetration testing, with structured Markdown reporting.

> **ISOLATION FIRST:** Run only on systems you own or are explicitly authorized to test. This publication focuses on defensive observation and authorized laboratory use, not unauthorized access.

## Project at a glance

| **FIELD** | **DETAILS** |
|:---|:---|
| Environment | BlackArch Linux, authorized laboratory guest |
| Language | Bash |
| Interface | Menu-driven terminal UI with Nerd Font icons |
| Reporting | Per-project Markdown log (`<project>-Diablo-Log.md`) |
| Scope | Authorized targets only; no credential bypass or persistence |
| Publication | Hardened fork of AnLoMinus/Diablo, MIT |

## 01 / Hardening changes

| **CHANGE** | **PURPOSE** |
|:---|:---|
| Removed cross-repo `source` | No untrusted file executes on start-up |
| Implemented missing helpers | Eliminates undefined functions from upstream |
| Input validation | Project name, host, domain, URL, email and phone checked before use |
| Quoted expansions | No word-splitting or glob-induced argument injection |
| Dedicated report directory | `./diablo-reports` created with `umask 077` and `700` permissions |
| Tool existence checks | Missing tools are reported and skipped, not fatal |
| Per-tool timeout | `DIABLO_TIMEOUT` (default 300 s) bounds every scan |
| Confirmation gate | Active reconnaissance requires typing `YES` |

## 02 / Configuration

| **VARIABLE** | **DEFAULT** | **PURPOSE** |
|:---|:---|:---|
| `DIABLO_OUT` | `$PWD/diablo-reports` | Report output directory |
| `DIABLO_TIMEOUT` | `300` | Per-tool timeout in seconds |

## 03 / Usage

```bash
chmod +x diablo.sh
./diablo.sh
```

| **KEY** | **MODULE** |
|:---|:---|
| `1` / `p` / `plan` | Planning and Scoping |
| `2` | Reconnaissance and Vulnerability Assessment |
| `a` | Anonymity Surfing (anonsurf) |
| `x` | Exit |

## 04 / Reporting

Each project writes `<project>-Diablo-Log.md` inside the report directory. Every tool invocation is recorded in a fenced code block with its exit status; tools that are unavailable are recorded as `skipped` rather than failing the run.

## Security and release status

Hardened fork maintained for defensive research and authorized testing. See [Security](SECURITY.md) and [Changelog](CHANGELOG.md).

**BLACKARCH OPS | Observe. Validate. Report. Preserve.**

[BLACKARCH OPS profile](https://github.com/Sylviomanuel-netizen) · [VM Hardening Guide](https://github.com/Sylviomanuel-netizen/BlackArch-VM-Hardening-Guide) · [Hydra Lab](https://github.com/Sylviomanuel-netizen/BlackArch-OPS-Hydra-Lab) · [Traffic Ops](https://github.com/Sylviomanuel-netizen/BlackArch-OPS-Traffic-Ops) · [Slow HTTP Defense](https://github.com/Sylviomanuel-netizen/BlackArch-OPS-Slow-HTTP-Defense)
