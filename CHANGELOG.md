# Changelog

## Unreleased

- Aligned the README and banner with the BLACKARCH OPS repositories.
- Clarified local scoping, report handling, and hardening limits.
- Included the upstream MIT license and ignored local report filenames.

## 1.0.0 — Hardened fork

- Hardened fork of AnLoMinus/Diablo.
- Removed the untrusted cross-repository `source` line.
- Implemented helper functions missing from upstream.
- Added strict input validation for project name, host, domain, URL, email and phone.
- Quoted all variable expansions.
- Restricted reports to a dedicated `chmod 700` directory with `umask 077`.
- Added per-tool existence checks and a `DIABLO_TIMEOUT` timeout.
- Added a confirmation gate before active reconnaissance.
- Replaced emoji with Nerd Font glyphs and recoloured the ASCII logo.
