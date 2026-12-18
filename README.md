# Offline Amateur Radio Software Backup

I put this script together with help from ChatGPT to keep a collection of ham radio installers ready for an offline backup. I run it on Linux before syncing files to an external drive.

The script checks the installers already in my collection and the ones waiting to be synced. It shows what's missing or outdated, then asks before downloading anything. It leaves older versions in place. You handle the actual drive sync separately.

Checks, automatic downloads and saved files appear A–Z by program name, then by platform or package label. Checks run in parallel, but results keep their alphabetical order. Browser-assisted CHIRP downloads come last. The saved-file summary lists them under C.

## Getting started

Choose **Code → Download ZIP** on GitHub and extract it. You can also use just [run_radio_backup.sh](run_radio_backup.sh). The script includes the download catalog and can run from any folder.

You need Linux, Python 3.10 or newer, `sh`, `realpath` and an internet connection. No administrator privileges or extra Python packages are needed. The script uses `curl` when available for SourceForge and `xdg-open` to open the CHIRP page. If the browser does not launch, open the printed link yourself.

**Before your first run**, check [where the files go](#where-the-files-go). The reference folder must already exist.

### From a terminal on Linux

Open a terminal in the extracted project folder. This method works without Konsole and is expected to work on most modern Linux distributions, including Ubuntu. It has been tested on CachyOS.

```fish
./run_radio_backup.sh
```

If you see **Permission denied**, make the script executable once and try again.

```fish
chmod +x run_radio_backup.sh
./run_radio_backup.sh
```

You can also run it without changing the file permissions.

```fish
sh ./run_radio_backup.sh
```

### Double-click on KDE Plasma

With Konsole installed, double-click **run_radio_backup.sh** in Dolphin. Choose **Execute** if asked. If it opens in an editor, right-click the file and enable **Properties → Permissions → Is executable**. If your file manager still opens an editor, use the terminal instructions above.

### Preview or download

To check links without saving installers, creating folders or opening a browser, run this from the project folder.

```fish
sh ./run_radio_backup.sh --check
```

For a one-time preview using different folders, supply your own paths.

```fish
sh ./run_radio_backup.sh --check --reference "$HOME/Radio/Archive" --sync "$HOME/Radio/Pending"
```

In an interactive run, review the filenames and total size. Type **y** and press Enter to download the listed files. Press **Enter** alone to skip them. The CHIRP browser step has its own prompt.

## Where the files go

If you're starting from scratch, create an empty reference folder first. If your archive is on an external drive, connect it before running the script.

| Folder | Default location | How it's used |
| --- | --- | --- |
| Reference | `~/Desktop/Ham Radio Files/Install Files/` | Reads the existing collection. Stops if the folder is missing. |
| Sync | `~/Desktop/To Be Synced/Ham Radio Files/Install Files/` | Checks pending files and saves new downloads here. Created during an interactive run if needed. |

Keep installers directly in each folder. The script skips subfolders. Choose a sync location that supports hard links, such as a local ext4 or Btrfs folder. If your backup drive uses exFAT, stage the files locally first.

## What the statuses mean

The script shows this guide at startup in a terminal. Set `SHOW_STATUS_GUIDE = False` near the top of the script to hide it. To see just the guide without checking any files, run `sh ./run_radio_backup.sh --statuses`.

| Status | Meaning |
| --- | --- |
| **CURRENT** | The latest release passed checks in your backup folder. |
| **STAGED** | The latest release passed checks in your sync folder. |
| **MATCH** | Size, header and format match. No version or checksum to compare. |
| **NEWER** | Your local version is newer. The script skips the older release. |
| **MISSING** | Neither folder has a matching installer. |
| **UPDATE** | A newer release or changed package is available. |
| **DIFFERENT** | A local copy of the same release failed a check. |
| **REFRESH** | The script offers a fresh copy of that same release. |
| **SAVED** | The verified file is in your sync folder. |
| **IMPORTED** | A verified CHIRP download moved into your sync folder. |
| **EXISTS** | CHIRP is already verified locally. No new copy was found. |
| **DUPLICATE** | The verified CHIRP copy was kept and the new duplicate deleted. |
| **LOCAL** | CHIRP matches a local checksum list. Latest release unknown. |
| **WARNING** | A local CHIRP verification check failed. See the reason shown. |
| **BROWSER** | The CHIRP browser step could not finish. See the reason shown. |
| **UNAVAILABLE** | The script could not confirm this file is ready to download. |
| **FAILED** | This file is still unavailable or could not be saved or verified. |

For example, **DIFFERENT** followed by **REFRESH** describes one file. The first line explains what the script found, and the second offers a fresh download. **SAVED** confirms the download succeeded.

## Customize your copy

Open `run_radio_backup.sh` in a text editor such as Kate and find **EDIT THESE** near the top. Leave the defaults to check 60 backup targets.

- Change `REFERENCE` and `SYNC` to select your folders. Keep the quotes and use full paths or paths starting with `~/`.
- Set `JAVA_X86`, `JAVA_X64` or `WINRAR_ENGLISH_X64` to `False` to skip that installer. The Java web installer is excluded.
- Set `HAMRS_PRO = False` to skip all HAMRS Pro builds.
- Set `HAMRS_PRO_MAC = False` to skip just its Mac installer. Use the same pattern for the other programs.

Save the file before running it. Keep your changes when replacing the script with a newer copy. If you used optional `settings.local.json` or `software.local.json` files from an earlier version, those still override the corresponding built-in settings when placed next to the script.

## Which files does it download?

| Project | Linux | Windows | macOS |
| --- | --- | --- | --- |
| [HAMRS Pro](https://hamrs.app/) | Intel/AMD 64-bit AppImage | x64 EXE | Apple Silicon DMG |
| [WSJT-X](https://wsjtx.github.io/wsjtx/downloads.html) | Intel/AMD 64-bit AppImage | x64 EXE | Apple Silicon PKG |
| [WS – Digital Mode Suite](https://sourceforge.net/projects/wsjt-x-improved/files/) | — | Standard x64 EXE | — |
| [GridTracker2](https://gridtracker.org/index.php/downloads/gridtracker-downloads) | Intel/AMD 64-bit AppImage | Windows 10/11 EXE | Universal DMG for macOS 12+ |
| [SDRconnect](https://www.sdrplay.com/sdrconnect/) | x64 offline ZIP | x64 EXE | Apple Silicon DMG |
| [SDR#](https://airspy.com/download/) | — | x86 and x64 ZIP | — |
| [Spy Server and ADSB Spy](https://airspy.com/download/) | — | Spy Server x64 and ADSB Spy Win32 ZIP | — |
| [SDR++ Nightly](https://www.sdrpp.org/) | — | x64 ZIP | Apple Silicon ZIP |
| [SDR Console](https://www.sdr-radio.com/download) | — | 32-bit and 64-bit release EXEs | — |
| [CHIRP Next](https://archive.chirpmyradio.com/chirp_next/) | x86_64 AppImage | Installer EXE | Apple Silicon app ZIP |
| [VARA](https://downloads.winlink.org/VARA%20Products/) | — | Chat, FM, HF, SAT and Terminal setup ZIPs | — |
| [Winlink](https://downloads.winlink.org/User%20Programs/) | — | Express installer and Standard Forms ZIPs | — |
| [Sorcerer Decoder](https://m0taz.co.uk/2016/03/sorcerer-decoding/) · [alternate](https://www.kd0cq.com/2013/07/sorcerer-decoder-download/) | — | ZIP | — |
| [ADIF Master](https://www.dxshell.com/adif-master.html) | — | Setup ZIP | — |
| [JTSync](https://www.dxshell.com/jtsync.html) | — | 32-bit and 64-bit setup and portable ZIPs | — |
| [GridCalculator](https://www.dxshell.com/grid-calculator.html) | — | ZIP | — |
| [MMSSTV](https://hamsoft.ca/pages/mmsstv.php) | — | EXE | — |
| [SatDump](https://www.satdump.org/download.htm) | — | x64 installer | Silicon DMG |
| [fldigi, flrig, flmsg and flamp](https://sourceforge.net/projects/fldigi/files/) | — | Four setup EXEs | — |
| [Ham2K Official and Next](https://ham2k.com/downloads/) | x64 AppImages | x64 EXEs | Universal DMGs |
| [JS8Call](https://github.com/js8call/js8call/releases) | x86_64 AppImage | Win64 EXE | DMG |
| [JS8Call Improved](https://js8call.com/downloads.html) | x86_64 AppImage | Installer EXE | Apple Silicon DMG |
| [Java Offline](https://www.java.com/en/download/manual.jsp) | — | x86 (i586) and x64 offline EXEs | — |
| [WinRAR](https://www.win-rar.com/download.html?&L=0) | — | English x64 EXE | — |

These are files to save for later. The script never runs the installers.

### Release channels and exceptions

SDR++ follows the [Nightly build](https://github.com/AlexandreRouma/SDRPlusPlus/releases/tag/nightly) linked by the project. It can change with every commit. Ham2K checks Official (prod) and Next independently and prints their current labels. Even the official channel can be labelled beta. Disable these switches if you only want stable packages.

### SDRconnect Linux x64 offline backup

The Linux ZIP is enabled by default. Set `SDRCONNECT_LINUX_X64 = False` to skip it. If you use a personal catalog, include the Linux entry in it.

The script reads [SDRplay’s installer](https://www.sdrplay.com/software/install.sh) as data to identify the exact SDRconnect and RigControl builds. It checks the [Linux x64 download](https://www.sdrplay.com/sdrconnect/) and retrieves both published SHA-256 values. After confirmation it saves **one ZIP**. Move it intact to your backup. The filename includes both build IDs and a fingerprint. A matching earlier `SDRconnect-offline-x64.zip` is also recognized.

Inside are `install.sh`, `sdrconnect-linux-x64-files.tar.gz` and `SDRconnect-offline-notes.txt`. The script checks both inner packages against the installer’s expected names, the included checksums and separately fetched publisher checksums. Unexpected entries or mismatches prevent publication. Keep downloaded packages in your personal backup and out of the public repository.

To reinstall later, extract the ZIP into an empty folder and follow the notes. The backup script never executes the installer or accepts a licence. A separate offline test used existing CachyOS libraries, isolated system folders and simulated sudo. RigControl opened normally. SDRconnect opened when its bundled HarfBuzz library loaded first. The notes include this workaround. A fresh system may need additional libraries. Radio hardware and audio were not tested.

### When CHIRP needs your browser

If CHIRP blocks the script, the other downloads can still finish. At the end of an interactive run, the script offers to open the [CHIRP archive](https://archive.chirpmyradio.com/chirp_next/) in your default browser. The automatic prompt lists only the files it will download. The browser prompt follows separately. Declining the browser check counts those items as skipped. Their latest versions remain unconfirmed.

1. Type `y` and press Enter to open the archive. If the browser does not open, follow the link printed in your terminal.
2. Choose the newest `next-YYYYMMDD` folder. Save **SHA256SUM** and the requested installers from that same folder to the Downloads folder shown in your terminal. Look for the Windows installer EXE, Apple Silicon arm64.app.zip and Linux x86_64.AppImage. Keep the original filenames. Browser suffixes like ` (1)` are supported.
3. Wait until downloads finish. Return to your terminal and press Enter. The script checks the files against the downloaded SHA-256 list, then moves verified installers into the sync folder. If an installer in your backup or sync folder and a new download both match the same SHA-256, **DUPLICATE** confirms the new download was deleted. The existing copy stays in place. **EXISTS** means a verified copy was already there and no new matching download was found. It removes the browser step’s new checksum list only after all requested checks pass. It preserves rejected files, older checksum lists and unrelated downloads.

Only files added or changed during the browser step are considered for import. A local checksum list establishes a match to the selected release. It cannot establish that you chose the latest folder. A preview with `--check` never opens a browser or moves files.

## When is it finished?

Wait for **========== Complete ==========**. This means the run has ended, including when some links failed. Review the unavailable or failed count before syncing. The elapsed time includes the confirmation prompt. Only verified files saved during this run count toward the downloaded total. Individual sizes and totals use decimal MB up to 1,000 MB and GB above that.

## How are the files checked?

The script reads project download pages or release metadata. It checks size and format, tests ZIP entries without extracting them, and compares SHA-256 when available from GitHub, SourceForge, WinRAR, Ham2K or CHIRP. The two Sorcerer mirrors may package the same executable differently. For version 1.0.1 the script compares the executable inside the archive to a recorded SHA-256 observed on both mirrors. This does not establish who published the executable or whether it is safe to run. Size and format alone cannot prove a file is authentic. A successful link check also can't guarantee a full download will finish.

For filenames that stay the same across releases, a **MATCH** checks the size, first 512 bytes and format. A change elsewhere in a file of the same size can go undetected. When the script finds a changed file with a name already in the sync folder, it can add a size and fingerprint suffix to protect the existing copy.

## Testing and license

The expanded catalog was checked on CachyOS. Live probes reached 57 of 60 enabled targets. The Linux ZIP passed a full download and repeat checks in both folders. The CHIRP archive returned HTTP 403, so its discovery and checksum handling were tested with simulated responses. The browser handoff was tested with simulated downloads. Sample full transfers included both Java offline installers, WinRAR, ADSB Spy, ADIF Master, VARA Chat, Sorcerer, MMSSTV, fldigi and Ham2K. The backup script never ran the installers.

The updater is distributed under the [Apache License 2.0](LICENSE). Each downloaded program has its own license.
