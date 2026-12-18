# Offline Amateur Radio Software Backup

Keep the project self-contained. The four distributed files are `run_radio_backup.sh`, `README.md`, `AGENTS.md` and `LICENSE`. Edit the executable directly. It contains a POSIX shell entry point, Python 3.10+ standard library code and the software catalog. No build step is required.

## User workflow

- Preserve double-click operation on KDE Plasma with Konsole and normal terminal input. The script must work alone in a folder with spaces. Keep documentation commands fish-compatible.
- Keep the folder and installer switches in **EDIT THESE**. Retain command-line overrides and compatibility with optional local settings. Avoid personal paths in distributed files.
- Treat the reference folder as read-only. Compare both folders by program, platform, architecture and numeric version. Never overwrite, delete or execute installers. Leave synchronization to the user.
- Keep `--check` free of filesystem changes. Report unavailable links individually. Ask before full transfers, verify temporary downloads and publish without replacing existing files.

## Adding software

Use official stable release sources. Add a program switch, individual installer switches and specific filename templates in `SOFTWARE`. Update discovery and format verification as needed. Keep the README table in sync.

Distinguish HAMRS Pro from HAMRS, official WSJT-X from WS Suite, and the universal GridTracker2 DMG from Big Sur. Select the standard dated WS Suite Windows build, excluding legacy, AL and widescreen variants.

## Verification

Run `sh -n run_radio_backup.sh` and `sh ./run_radio_backup.sh --help`. Test a standalone copy with temporary folders. Check disabled platforms, missing and staged installers, cancellation, link failures and checksum rejection. Use `--check` for live probes. Distinguish those from full transfers and graphical launch tests. Preserve the executable bit in Git and the ZIP.

## Additional sources

Follow SDR++ Nightly on both platforms and the two Ham2K manifests separately. Print their release channels. SDRconnect Linux x64 is enabled by default. Pair the installer and archive in one offline ZIP. Read installer metadata without executing it. Check both inner archives against exact build names and both included and separately published checksums. Test rejection of mismatched builds and repeat detection. Keep the SDR Console beta section out of release matching. Compare both JS8Call DMGs against the exact requested version because their filenames can overlap.

Preserve per-session MMSSTV links, SourceForge SHA-256 checks, both Sorcerer mirrors and the CHIRP browser fallback. Keep fixed-name comparisons distinct from hash verification. Test multiple spaces in VARA filenames, reissued ZIPs, repeated runs with an existing staged copy and manual CHIRP checksums. Never extract or execute downloaded applications.

Offer the CHIRP browser step last, only in interactive mode. Match new or changed downloads against the selected platforms and one same-release SHA256SUM. Verify a temporary copy before publishing and only remove the unchanged source after success. Preserve unrelated files and conflicts. Delete a newly downloaded CHIRP duplicate only after the retained copy and the new one both match the same SHA-256 and remain unchanged. Remove only the unchanged checksum list from the current browser step after all requested checks pass. A declined browser check counts as skipped. Show the automatic queue and its confirmation before browser instructions. Test rejection of stale, mixed and mismatched downloads.

Java follows the Windows Offline labels and checks the final i586 or x64 filename. Exclude web installers. Select the English x64 WinRAR release and SHA-256 from the same table row.
