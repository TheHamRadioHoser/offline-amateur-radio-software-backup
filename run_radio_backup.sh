#!/bin/sh
# Offline Amateur Radio Software Backup | Apache-2.0
set -eu
self=$(realpath -- "$0")
if [ "${1:-}" = "--in-terminal" ]; then
    shift
elif [ ! -t 0 ] || [ ! -t 1 ]; then
    exec konsole --separate --hold -e /bin/sh "$self" --in-terminal "$@"
fi
# Keep standard input available for the download prompt.
exec python3 -I -B -u -c "$(cat <<'END_RADIO_PYTHON'
"""Interactive stable installer downloader for Python 3.10+."""

# ==================== EDIT THESE ====================
SHOW_STATUS_GUIDE = True  # Show the status guide when starting in a terminal.

# Use full paths or start with ~/ for your home directory.
REFERENCE = "~/Desktop/Ham Radio Files/Install Files"
SYNC = "~/Desktop/To Be Synced/Ham Radio Files/Install Files"

# Change True to False to skip a program or an individual installer.
# Keep quotation marks, commas and capitalization as shown.

# ADIF Master
ADIF_MASTER = True

# ADSB Spy
ADSB_SPY = True

# CHIRP Next
CHIRP_NEXT = True
CHIRP_NEXT_WINDOWS = True
CHIRP_NEXT_MAC_ARM = True
CHIRP_NEXT_LINUX = True

# flamp
FLAMP = True

# fldigi
FLDIGI = True

# flmsg
FLMSG = True

# flrig
FLRIG = True

# GridCalculator
GRID_CALCULATOR = True

# GridTracker2
GRIDTRACKER2 = True
GRIDTRACKER2_LINUX = True  # Linux x64
GRIDTRACKER2_WINDOWS = True  # Windows 10/11
GRIDTRACKER2_MAC = True  # Mac 12+

# Ham2K next
HAM2K_NEXT = True
HAM2K_NEXT_WINDOWS = True
HAM2K_NEXT_MAC = True
HAM2K_NEXT_LINUX = True

# Ham2K prod
HAM2K_PROD = True
HAM2K_PROD_WINDOWS = True
HAM2K_PROD_MAC = True
HAM2K_PROD_LINUX = True

# HAMRS Pro
HAMRS_PRO = True
HAMRS_PRO_LINUX = True  # Linux x64
HAMRS_PRO_WINDOWS = True  # Windows x64
HAMRS_PRO_MAC = True  # Mac ARM64

# Java Offline
JAVA = True
JAVA_X86 = True
JAVA_X64 = True

# JS8Call
JS8CALL = True
JS8CALL_WINDOWS = True
JS8CALL_MAC = True
JS8CALL_LINUX = True

# JS8Call Improved
JS8CALL_IMPROVED = True
JS8CALL_IMPROVED_WINDOWS = True
JS8CALL_IMPROVED_MAC_ARM = True
JS8CALL_IMPROVED_LINUX = True

# JTSync
JTSYNC = True
JTSYNC_SETUP32 = True
JTSYNC_SETUP64 = True
JTSYNC_PORTABLE32 = True
JTSYNC_PORTABLE64 = True

# MMSSTV
MMSSTV = True

# SatDump
SATDUMP = True
SATDUMP_WINDOWS = True
SATDUMP_MAC_ARM = True

# SDR Console
SDR_CONSOLE = True
SDR_CONSOLE_WIN32 = True
SDR_CONSOLE_WIN64 = True

# SDR#
SDRSHARP = True
SDRSHARP_X86 = True
SDRSHARP_X64 = True

# SDR++
# Both platforms follow the nightly channel linked by sdrpp.org.
SDRPP = True
SDRPP_WINDOWS_NIGHTLY = True
SDRPP_MAC_ARM_NIGHTLY = True

# SDRconnect
SDRCONNECT = True
SDRCONNECT_WINDOWS = True
SDRCONNECT_MAC_ARM = True
SDRCONNECT_LINUX_X64 = True  # Offline ZIP including install.sh, both packages and notes

# Sorcerer Decoder
SORCERER = True

# Spy Server
SPYSERVER = True

# VARA
VARA = True
VARA_CHAT = True
VARA_FM = True
VARA_HF = True
VARA_SAT = True
VARA_TERMINAL = True

# Winlink
WINLINK = True
WINLINK_EXPRESS = True
WINLINK_STANDARD_FORMS = True

# WinRAR English
WINRAR_ENGLISH_X64 = True

# WS Suite
WS_SUITE = True
WS_SUITE_WINDOWS = True  # Windows x64

# WSJT-X
WSJTX = True
WSJTX_LINUX = True  # Linux x64
WSJTX_WINDOWS = True  # Windows x64
WSJTX_MAC = True  # Mac ARM64

# ================= END OF SETTINGS =================


# Status key for the terminal and --statuses
STATUS_GUIDE = """========== Status guide ==========
  CURRENT      The latest release passed checks in your backup folder.
  STAGED       The latest release passed checks in your sync folder.
  MATCH        Size, header and format match. No version or checksum to compare.
  NEWER        Your local version is newer. The script skips the older release.
  MISSING      Neither folder has a matching installer.
  UPDATE       A newer release or changed package is available.
  DIFFERENT    A local copy of the same release failed a check.
  REFRESH      The script offers a fresh copy of that same release.
  SAVED        The verified file is in your sync folder.
  IMPORTED     A verified CHIRP download moved into your sync folder.
  EXISTS       CHIRP is already verified locally. No new copy was found.
  DUPLICATE    The verified CHIRP copy was kept and the new duplicate deleted.
  LOCAL        CHIRP matches a local checksum list. Latest release unknown.
  WARNING      A local CHIRP verification check failed. See the reason shown.
  BROWSER      The CHIRP browser step could not finish. See the reason shown.
  UNAVAILABLE  The script could not confirm this file is ready to download.
  FAILED       This file is still unavailable or could not be saved or verified.
"""

# Software sources and stable installer filename patterns
SOFTWARE = [
    {
        "enabled": HAMRS_PRO,
        "name": "HAMRS Pro",
        "page": "https://hamrs.app/",
        "host": "hamrs-dist.s3.amazonaws.com",
        "files": {
            "Linux x64": "hamrs-pro-{version}-linux-x86_64.AppImage" if HAMRS_PRO_LINUX else None,
            "Windows x64": "hamrs-pro-{version}-win-x64.exe" if HAMRS_PRO_WINDOWS else None,
            "Mac ARM64": "hamrs-pro-{version}-mac-arm64.dmg" if HAMRS_PRO_MAC else None,
        },
    },
    {
        "enabled": WSJTX,
        "name": "WSJT-X",
        "page": "https://wsjtx.github.io/wsjtx/downloads.html",
        "api": "https://api.github.com/repos/WSJTX/wsjtx/releases/latest",
        "host": "github.com",
        "files": {
            "Linux x64": "wsjtx-{version}-linux-x86_64.AppImage" if WSJTX_LINUX else None,
            "Windows x64": "wsjtx-{version}-win64.exe" if WSJTX_WINDOWS else None,
            "Mac ARM64": "wsjtx-{version}-arm64-macOS.pkg" if WSJTX_MAC else None,
        },
    },
    {
        "enabled": WS_SUITE,
        "name": "WS Suite",
        "page": "https://sourceforge.net/projects/wsjt-x-improved/files/",
        "host": "sourceforge.net",
        "files": {
            "Windows x64": "WS-{version}-win64_{date}.exe" if WS_SUITE_WINDOWS else None,
        },
    },
    {
        "enabled": GRIDTRACKER2,
        "name": "GridTracker2",
        "page": "https://gridtracker.org/index.php/downloads/gridtracker-downloads",
        "host": "download2.gridtracker.org",
        "files": {
            "Linux x64": "GridTracker2-{version}-x86_64.AppImage" if GRIDTRACKER2_LINUX else None,
            "Windows 10/11": "GridTracker2-{version}-setup.exe" if GRIDTRACKER2_WINDOWS else None,
            "Mac 12+": "GridTracker2-{version}.dmg" if GRIDTRACKER2_MAC else None,
        },
    },
    dict(name='SDRconnect', enabled=SDRCONNECT, kind='sdrconnect',
         page='https://www.sdrplay.com/sdrconnect/',
         files={
             "WINDOWS": "SDRconnect_windows-x64.exe" if SDRCONNECT_WINDOWS else None,
             "MAC_ARM": "SDRconnect_darwin-arm64.dmg" if SDRCONNECT_MAC_ARM else None,
             "LINUX_X64": "sdrconnect-linux-x64-files.tar.gz" if SDRCONNECT_LINUX_X64 else None,
         }),
    dict(name='SDR#', enabled=SDRSHARP, kind='html',
         page='https://airspy.com/download/',
         files={
             "X86": "sdrsharp-x86.zip" if SDRSHARP_X86 else None,
             "X64": "sdrsharp-x64.zip" if SDRSHARP_X64 else None,
         }),
    dict(name='Spy Server', enabled=SPYSERVER, kind='html',
         page='https://airspy.com/download/',
         files={
             "WINDOWS": "spyserver_x64.zip" if SPYSERVER else None,
         }),
    dict(name='ADSB Spy', enabled=ADSB_SPY, kind='html',
         page='https://airspy.com/download/',
         files={
             "WINDOWS": "airspy_adsb_win32.zip" if ADSB_SPY else None,
         }),
    dict(name='SDR++ Nightly', enabled=SDRPP, kind='sdrpp',
         page='https://api.github.com/repos/AlexandreRouma/SDRPlusPlus/releases/latest',
         files={
             "WINDOWS": "sdrpp_windows_x64.zip" if SDRPP_WINDOWS_NIGHTLY else None,
             "MAC_ARM_NIGHTLY": "sdrpp_macos_arm.zip" if SDRPP_MAC_ARM_NIGHTLY else None,
         }),
    dict(name='SDR Console', enabled=SDR_CONSOLE, kind='console',
         page='https://www.sdr-radio.com/download',
         files={
             "WIN32": "SDR-Radio V{version}, 32-bit, {stamp}.exe" if SDR_CONSOLE_WIN32 else None,
             "WIN64": "SDR-Radio V{version}, 64-bit, {stamp}.exe" if SDR_CONSOLE_WIN64 else None,
         }),
    dict(name='CHIRP Next', enabled=CHIRP_NEXT, kind='chirp',
         page='https://archive.chirpmyradio.com/chirp_next/',
         files={
             "WINDOWS": "chirp-{date}-installer.exe" if CHIRP_NEXT_WINDOWS else None,
             "MAC_ARM": "chirp-{date}-arm64.app.zip" if CHIRP_NEXT_MAC_ARM else None,
             "LINUX": "Chirp-{date}-x86_64.AppImage" if CHIRP_NEXT_LINUX else None,
         }),
    dict(name='VARA', enabled=VARA, kind='html',
         page='https://downloads.winlink.org/VARA%20Products/',
         files={
             "CHAT": "VARA Chat v{version} setup.zip" if VARA_CHAT else None,
             "FM": "VARA FM v{version} setup.zip" if VARA_FM else None,
             "HF": "VARA HF v{version} setup.zip" if VARA_HF else None,
             "SAT": "VARA SAT v{version} setup.zip" if VARA_SAT else None,
             "TERMINAL": "VARA Terminal v{version} setup.zip" if VARA_TERMINAL else None,
         }),
    dict(name='Winlink', enabled=WINLINK, kind='html',
         page='https://downloads.winlink.org/User%20Programs/',
         files={
             "EXPRESS": "Winlink_Express_install_{dash}.zip" if WINLINK_EXPRESS else None,
             "STANDARD_FORMS": "Standard_Forms.zip" if WINLINK_STANDARD_FORMS else None,
         }),
    dict(name='Sorcerer Decoder', enabled=SORCERER, kind='html',
         page='https://m0taz.co.uk/2016/03/sorcerer-decoding/',
         fallback='https://www.kd0cq.com/2013/07/sorcerer-decoder-download/',
         files={
             "WINDOWS": "sorcerer-v{version}.zip" if SORCERER else None,
         }),
    dict(name='ADIF Master', enabled=ADIF_MASTER, kind='html',
         page='https://www.dxshell.com/adif-master.html',
         files={
             "WINDOWS": "ADIFMasterSetup.zip" if ADIF_MASTER else None,
         }),
    dict(name='JTSync', enabled=JTSYNC, kind='html',
         page='https://www.dxshell.com/jtsync.html',
         files={
             "SETUP32": "JTSyncSetup32.zip" if JTSYNC_SETUP32 else None,
             "SETUP64": "JTSyncSetup64.zip" if JTSYNC_SETUP64 else None,
             "PORTABLE32": "JTSync32.zip" if JTSYNC_PORTABLE32 else None,
             "PORTABLE64": "JTSync64.zip" if JTSYNC_PORTABLE64 else None,
         }),
    dict(name='GridCalculator', enabled=GRID_CALCULATOR, kind='html',
         page='https://www.dxshell.com/grid-calculator.html',
         files={
             "WINDOWS": "GridCalculator.zip" if GRID_CALCULATOR else None,
         }),
    dict(name='MMSSTV', enabled=MMSSTV, kind='mmsstv',
         page='https://hamsoft.ca/pages/mmsstv.php',
         files={
             "WINDOWS": "_mmsstv_MMSSTV{revision}.exe" if MMSSTV else None,
         }),
    dict(name='SatDump', enabled=SATDUMP, kind='html',
         page='https://www.satdump.org/download.htm',
         api='https://api.github.com/repos/SatDump/SatDump/releases/latest',
         host='github.com',
         files={
             "WINDOWS": "SatDump-Windows_x64_Installer.exe" if SATDUMP_WINDOWS else None,
             "MAC_ARM": "SatDump-macOS-Silicon.dmg" if SATDUMP_MAC_ARM else None,
         }),
    dict(name='fldigi', enabled=FLDIGI, kind='fl',
         page='https://sourceforge.net/projects/fldigi/files/fldigi/',
         files={
             "WINDOWS": "fldigi-{version}_setup.exe" if FLDIGI else None,
         }),
    dict(name='flrig', enabled=FLRIG, kind='fl',
         page='https://sourceforge.net/projects/fldigi/files/flrig/',
         files={
             "WINDOWS": "flrig-{version}_setup.exe" if FLRIG else None,
         }),
    dict(name='flmsg', enabled=FLMSG, kind='fl',
         page='https://sourceforge.net/projects/fldigi/files/flmsg/',
         files={
             "WINDOWS": "flmsg-{version}_setup.exe" if FLMSG else None,
         }),
    dict(name='flamp', enabled=FLAMP, kind='fl',
         page='https://sourceforge.net/projects/fldigi/files/flamp/',
         files={
             "WINDOWS": "flamp-{version}_setup.exe" if FLAMP else None,
         }),
    dict(name='Ham2K prod', enabled=HAM2K_PROD, kind='halo',
         page='https://updates.ham2k.net/halo-prod/latest.json',
         files={
             "WINDOWS": "halo-prod-{version}-({build})-installer.exe" if HAM2K_PROD_WINDOWS else None,
             "MAC": "halo-prod-{version}-({build}).dmg" if HAM2K_PROD_MAC else None,
             "LINUX": "halo-prod-{version}-({build})-x64.AppImage" if HAM2K_PROD_LINUX else None,
         }),
    dict(name='Ham2K next', enabled=HAM2K_NEXT, kind='halo',
         page='https://updates.ham2k.net/halo-next/latest.json',
         files={
             "WINDOWS": "halo-next-{version}-({build})-installer.exe" if HAM2K_NEXT_WINDOWS else None,
             "MAC": "halo-next-{version}-({build}).dmg" if HAM2K_NEXT_MAC else None,
             "LINUX": "halo-next-{version}-({build})-x64.AppImage" if HAM2K_NEXT_LINUX else None,
         }),
    dict(name='JS8Call', enabled=JS8CALL, kind='html',
         page='https://api.github.com/repos/js8call/js8call/releases/latest',
         api='https://api.github.com/repos/js8call/js8call/releases/latest',
         host='github.com',
         files={
             "WINDOWS": "js8call-{version}-win64.exe" if JS8CALL_WINDOWS else None,
             "MAC": "JS8Call_{version}.dmg" if JS8CALL_MAC else None,
             "LINUX": "js8call_{version}-x86_64.AppImage" if JS8CALL_LINUX else None,
         }),
    dict(name='JS8Call Improved', enabled=JS8CALL_IMPROVED, kind='html',
         page='https://js8call.com/downloads.html',
         api='https://api.github.com/repos/JS8Call-improved/JS8Call-improved/releases/latest',
         host='github.com',
         files={
             "WINDOWS": "JS8Call-{version}-installer.exe" if JS8CALL_IMPROVED_WINDOWS else None,
             "MAC_ARM": "JS8Call_{version}.dmg" if JS8CALL_IMPROVED_MAC_ARM else None,
             "LINUX": "JS8Call-v{version}-x86_64.AppImage" if JS8CALL_IMPROVED_LINUX else None,
         }),
    dict(name='Java Offline', enabled=JAVA, kind='java',
         page='https://www.java.com/en/download/manual.jsp',
         files={'x86': 'jre-{build}u{update}-windows-i586.exe' if JAVA_X86 else None,
                'x64': 'jre-{build}u{update}-windows-x64.exe' if JAVA_X64 else None}),
    dict(name='WinRAR English', enabled=WINRAR_ENGLISH_X64, kind='winrar',
         page='https://www.win-rar.com/download.html?&L=0',
         files={'x64': 'winrar-x64-{build}.exe'}),
]

# Download and verification logic
import argparse
import html
import zipfile
import tarfile
import gzip
import zlib
import http.cookiejar
from urllib.request import HTTPCookieProcessor
from urllib.parse import quote
from functools import lru_cache
import hashlib
import json
import os
import re
import shutil
import sys
import subprocess
from contextlib import contextmanager
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass, replace
from html.parser import HTMLParser
from http.client import HTTPException
from pathlib import Path
from urllib.error import HTTPError
from urllib.parse import urlsplit, urljoin, unquote
from urllib.request import Request, build_opener, HTTPRedirectHandler

ERRORS = (OSError, HTTPException, ValueError, KeyError, TypeError, RuntimeError, IndexError, zipfile.BadZipFile, tarfile.TarError, zlib.error, EOFError, subprocess.SubprocessError)


class SecureRedirect(HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        if urlsplit(newurl).scheme != 'https':
            raise ValueError('Non-HTTPS redirect')
        return super().redirect_request(req, fp, code, msg, headers, newurl)


def size_text(count):
    if count > 1_000_000_000:
        return f'{count / 1_000_000_000:.2f} GB'
    return f'{count / 1_000_000:.1f} MB'


def finish(start, saved=0, failures=0):
    minutes, seconds = divmod(int(time.monotonic() - start), 60)
    hours, minutes = divmod(minutes, 60)
    print(f'\nSuccessfully downloaded: {size_text(saved)}')
    print(f'Elapsed time: {hours:02d}:{minutes:02d}:{seconds:02d}')
    if failures:
        print(f'Attention: {failures} unavailable or failed. See details above.')
    print('You may now close this window.')
    print('========== Complete ==========')
    return int(bool(failures))


def use_curl(url):
    return (urlsplit(url).hostname in ('sourceforge.net', 'downloads.sourceforge.net')
            and shutil.which('curl') is not None)


@contextmanager
def sourceforge_stream(url, sample=False):
    # SourceForge can reject urllib with HTTP 403. Keep HTTPS and verify the
    # selected standard Windows build against its published SHA-256.
    args = ['curl', '-q', '--fail', '--silent', '--show-error', '--location',
            '--proto', '=https', '--connect-timeout', '15', '--speed-limit', '1',
            '--speed-time', '30', '--max-time', '45' if sample or
            urlsplit(url).hostname == 'sourceforge.net' else '1800']
    if sample:
        args.extend(['--range', '0-511', '--max-filesize', '512', '--include'])
    with subprocess.Popen(args + [url], stdout=subprocess.PIPE, stderr=subprocess.PIPE) as proc:
        try:
            yield proc.stdout
            if proc.stdout.read(1):
                raise ValueError('Unexpected extra response data')
            if proc.wait(timeout=10):
                raise OSError(proc.stderr.read(1024).decode(errors='replace').strip() or
                              f'curl exited with status {proc.returncode}')
        finally:
            if proc.poll() is None:
                proc.kill()


def read_page(url):
    with (sourceforge_stream(url) if use_curl(url) else fetch(url)) as response:
        body = response.read(8_000_000)
    return body.decode('utf-8')


def fetch(url, sample=False, session=None):
    if urlsplit(url).scheme != 'https':
        raise ValueError('HTTPS required')
    headers = {'User-Agent': 'offline-amateur-radio-software-backup/1.0', 'Accept-Encoding': 'identity'}
    if sample:
        headers['Range'] = 'bytes=0-511'
    for attempt in range(3):
        try:
            return (session or build_opener(SecureRedirect())).open(Request(url, headers=headers), timeout=30)
        except (OSError, HTTPException) as exc:
            if attempt == 2 or (isinstance(exc, HTTPError) and exc.code < 500 and exc.code != 429):
                raise
            time.sleep(1 + attempt)


class Links(HTMLParser):
    def __init__(self, html):
        super().__init__()
        self.links = []
        self.feed(html)

    def handle_starttag(self, tag, attrs):
        if tag == 'a' and (url := dict(attrs).get('href')):
            self.links.append(url)


@dataclass
class File:
    name: str
    url: str
    size: int = 0
    sha: str = ''
    session: object = None
    backup: str = ''
    head: bytes = b''
    program: str = ''
    kit: tuple = ()



@lru_cache(maxsize=32)
def listing(page):
    return read_page(page)


def chirp_files(sums, folder):
    items = re.findall(r'(?m)^([0-9a-fA-F]{64})[ \t]+\*?([\w.-]+)\s*$', sums)
    return [File(name, folder+name, sha=digest.lower()) for digest,name in items
            if re.fullmatch(r'chirp-\d{8}-(?:installer\.exe|arm64\.app\.zip|x86_64\.AppImage)', name, re.I)]


def downloads_dir():
    if shutil.which('xdg-user-dir'):
        result = subprocess.run(['xdg-user-dir','DOWNLOAD'], capture_output=True, text=True)
        path = Path(result.stdout.strip())
        if result.returncode == 0 and path.is_absolute():
            return path
    return Path.home() / 'Downloads'


def stamp(path):
    info = path.lstat()
    return info.st_dev, info.st_ino, info.st_size, info.st_mtime_ns, info.st_ctime_ns


def browser_files(folder):
    # Only consider final filenames, including browser copies like "SHA256SUM (1)".
    result = {}
    for p in folder.iterdir():
        if not re.match(r'(?i)^(?:chirp-\d{8}-|SHA256SUM\b)', p.name):
            continue
        try:
            if not p.is_symlink() and p.is_file():
                result[p] = stamp(p)
        except FileNotFoundError:
            continue
    return result


def original_name(path):
    return re.sub(r' ?\(\d+\)(?=\.|$)', '', path.name).lower()


def import_chirp(file, fresh, args):
    candidates = [p for p in fresh if original_name(p) == file.name.lower()]
    match = matcher('chirp-{date}-'+file.name.split('-',2)[2])
    for folder in (args.sync, args.reference):
        for p in folder.iterdir():
            if not p.is_file() or p.is_symlink() or not match(p.name):
                continue
            if version(match(p.name)) > version(match(file.name)):
                return 'NEWER', p.name
            if p.name.lower() == file.name.lower():
                try:
                    retained = stamp(p)
                    verify(p, replace(file, size=retained[2]))
                except ERRORS:
                    if folder == args.sync:
                        raise ValueError('Conflicting file in sync folder left untouched')
                    continue
                where = 'sync folder' if folder == args.sync else 'backup folder'
                if len(candidates) > 1:
                    raise ValueError('Multiple new copies of '+file.name)
                if candidates:
                    src = candidates[0]
                    if src.is_symlink() or stamp(src) != fresh[src]:
                        raise ValueError('Download changed during verification')
                    verify(src, replace(file, size=fresh[src][2]))
                    if src.samefile(p) or src.parent.samefile(args.sync) or src.parent.samefile(args.reference):
                        raise ValueError('Downloads overlaps the backup or sync folder. Kept both files.')
                    if stamp(p) != retained or stamp(src) != fresh[src] or p.is_symlink() or src.is_symlink():
                        raise ValueError('File changed during verification. Kept both files.')
                    src.unlink()
                    return 'DUPLICATE', f'{p.name} (kept in {where}, removed new download)'
                return 'EXISTS', f'{p.name} (verified in {where})'
    if len(candidates) != 1:
        raise ValueError('Expected one new download of '+file.name)
    src = candidates[0]
    if stamp(src) != fresh[src] or src.is_symlink():
        raise ValueError('Download changed during import')
    file.size = fresh[src][2]
    with tempfile.NamedTemporaryFile(dir=args.sync, suffix='.part') as tmp:
        with src.open('rb') as stream:
            shutil.copyfileobj(stream, tmp, 1024**2)
        tmp.flush()
        os.fsync(tmp.fileno())
        verify(Path(tmp.name), file)
        os.link(tmp.name, args.sync / file.name)
    # Cross-filesystem move: only remove the unchanged source after publication.
    try:
        if stamp(src) == fresh[src]:
            src.unlink()
        else:
            print('Source changed, left in Downloads:', src.name)
    except OSError:
        print('Verified copy saved. Could not remove source:', src.name)
    return 'IMPORTED', file.name


def browser_chirp(needed, args, done):
    folder = downloads_dir()
    page = 'https://archive.chirpmyradio.com/chirp_next/'
    print('\n========== CHIRP Next | Browser check ==========')
    print('Automatic verification was unavailable. This does not mean updates are needed.')
    print('Choose the newest next-YYYYMMDD folder.')
    print('Save these files from the SAME release to', folder)
    for template in needed:
        print('  •', template.replace('{date}', 'YYYYMMDD'))
    print('  • SHA256SUM (if it opens as text, press Ctrl+S to save it)')
    print('Verified new installers move to', args.sync)
    print('If a verified copy already exists in backup or sync, the new duplicate is deleted.')
    print('After successful verification, the new checksum file will be removed.')
    if input('Open CHIRP download page? [y/N] ').strip().lower() not in ('yes','y'):
        count = len(needed)
        print(f'Browser check skipped. Latest CHIRP versions unconfirmed for {count} file(s).')
        needed.clear()
        return 0, count
    before = browser_files(folder)
    print(page)
    try:
        if subprocess.run(['xdg-open', page], timeout=15).returncode:
            print('Open the link above manually.')
    except (OSError, subprocess.SubprocessError):
        print('If the browser did not open, use the link above.')
    input('When every download has finished, press Enter to verify and move the files. ')
    fresh = {p:s for p,s in browser_files(folder).items() if before.get(p) != s}
    lists = [p for p in fresh if original_name(p) in ('sha256sum','sha256sum.txt')]
    if len(lists) != 1 or fresh[lists[0]][2] > 100000:
        raise ValueError('Expected one new SHA256SUM file. Nothing moved.')
    entries = chirp_files(lists[0].read_text(encoding='utf-8-sig'), '')
    if len({file.name.split('-')[1] for file in entries}) != 1:
        raise ValueError('Invalid or mixed-release SHA256SUM. Nothing moved.')
    saved = skipped = 0
    verified_all = True
    for template in list(needed):
        try:
            matches = [f for f in entries if matcher(template)(f.name)]
            if len(matches) != 1:
                raise ValueError('Missing or ambiguous checksum')
            file = matches[0]
            known = needed[template][1]
            if known and (known.name.lower() != file.name.lower() or known.sha != file.sha):
                raise ValueError('Browser file differs from online release or checksum')
            status, name = import_chirp(file, fresh, args)
            if status == 'NEWER':
                verified_all = False
            report(status, name, 32)
            if status == 'IMPORTED':
                saved += file.size
                done.append(row('CHIRP Next', name)+' (browser download, SHA-256 verified)')
            else:
                skipped += 1
            del needed[template]
        except ERRORS as exc:
            needed[template] = (f'CHIRP {template}: {exc}', None)
    manifest = lists[0]
    if not needed and verified_all:
        try:
            if stamp(manifest) == fresh[manifest] and not manifest.is_symlink():
                manifest.unlink()
                print('Removed verified checksum list:', manifest.name)
            else:
                print('Checksum file changed. Left in Downloads.')
        except OSError as exc:
            print('Could not remove checksum list:', exc)
    else:
        print('Verification incomplete. Kept', manifest.name)
    return saved, skipped


def manual_chirp(app, local, sync):
    # A manually saved checksum file can verify the local set, never prove freshness.
    print('CHIRP unavailable. Run without --check for browser assistance.')
    manifest = sync / 'SHA256SUM'
    if not manifest.is_file() or manifest.stat().st_size > 100000:
        return
    try:
        items = chirp_files(manifest.read_text(), '')
        for file in items:
            if not any(matcher(t)(file.name) for t in app['files'].values()):
                continue
            for path in local:
                if path.name.lower() == file.name.lower():
                    file.size = path.stat().st_size
                    verify(path, file)
                    report('LOCAL', file.name+' (SHA-256 matches local list, latest release unknown)', 36)
    except ERRORS as exc:
        report('WARNING', f'CHIRP local verification: {exc}', 33)


def extra(app):
    kind, page = app['kind'], app['page']
    if kind == 'java':
        body = listing(page)
        tag = re.search(r'Version\s+(\d+)\s+Update\s+(\d+)', body, re.I)
        if not tag:
            raise ValueError('Unable to identify Java release')
        links = re.findall(r'<a\b[^>]*href="(https://javadl\.oracle\.com/[^"]+)"[^>]*>\s*Windows Offline( \(64-bit\))?\s*</a>', body, re.I)
        return [File(f'jre-{tag[1]}u{tag[2]}-windows-{"x64" if label else "i586"}.exe',
                     html.unescape(url)) for url, label in links]
    if kind == 'winrar':
        results = []
        for row in re.split(r'</tr\s*>', listing(page), flags=re.I):
            link = re.search(r'href="(https://www\.win-rar\.com/fileadmin/winrar-versions/winrar/(winrar-x64-\d+\.exe))"[^>]*>\s*WinRAR [\d.]+ English 64 bit\s*</a>', row, re.I)
            digest = re.search(r'class="shacontent">\s*([a-f0-9]{64})\s*<',row,re.I)
            if link and digest:
                results.append(File(link[2], link[1], sha=digest[1]))
        return results
    if kind == 'mmsstv':
        # HamSoft issues a per-session download link.
        session = build_opener(SecureRedirect(), HTTPCookieProcessor(http.cookiejar.CookieJar()))
        with fetch(page, session=session) as response:
            body = response.read(2_000_000).decode(errors='replace')
        return [File('_mmsstv_'+name, urljoin(page, href), session=session)
                for href, name in re.findall(r'href="(\?dwn=[a-f0-9]+)">\s*(MMSSTV\d+[A-Z]*\.exe)', body, re.I)]
    if kind == 'halo':
        manifest = json.loads(listing(page))
        app['release_label'] = manifest.get('label')
        return [File(a['filename'], a['url'], sha=a['sha256'])
                for a in manifest['platforms'].values()
                if a.get('url','').startswith('https://updates.ham2k.net/') and a.get('sha256')]
    if kind == 'sdrpp':
        release = json.loads(listing(page.removesuffix('/latest')+'/tags/nightly'))
        if release['tag_name'] != 'nightly' or release['draft']:
            raise ValueError('No published nightly')
        return [File(item['name'], item['browser_download_url'], item['size'],
                     (item.get('digest') or '').removeprefix('sha256:'))
                for item in release['assets']]
    if kind == 'fl':
        data = listing(page).partition('net.sf.files =')[2].lstrip()
        items = json.JSONDecoder().raw_decode(data)[0]
        return [File(name, 'https://downloads.sourceforge.net/project/fldigi/'+meta['full_path'],
                     sha=meta['sha256']) for name, meta in items.items()
                if meta.get('full_path') == app['name']+'/'+name and name.endswith('_setup.exe')
                and re.fullmatch('[a-fA-F0-9]{64}',meta.get('sha256') or '')]
    if kind == 'chirp':
        folders = [link for link in Links(listing(page)).links
                   if re.fullmatch(r'next-20[0-9]{6}/',link)]
        if not folders:
            raise ValueError('No dated CHIRP Next folder')
        folder = page+max(folders)
        return chirp_files(listing(folder+'SHA256SUM'), folder)
    if kind == 'sdrconnect':
        names = {'windows-x64':'SDRconnect_windows-x64.exe',
                 'macos-arm64':'SDRconnect_darwin-arm64.dmg',
                 'linux-x64-files':'sdrconnect-linux-x64-files.tar.gz'}
        files = []
        for link in re.findall(r'data-downloadurl="([^"]+)"', listing(page)):
            part = re.fullmatch(r'https://(?:www\.)?sdrplay\.com/download/sdrconnect-([\w-]+)/\?.+',link)
            if part and part[1] in names:
                files.append(File(names[part[1]],html.unescape(link)))
        return files
    if kind == 'console':
        body = listing(page).partition('id="Release"')[2].partition('id="Beta"')[0]
        files = []
        for link in Links(body).links:
            if not link.startswith('https://www.dropbox.com/'):
                continue
            name = unquote(urlsplit(link).path.split('/')[-1])
            m = re.fullmatch(r'SDR-Radio[ -]V([\d.]+)(?:, |-|_)(32|64)-bit(?:, |-|_)([\d_-]+)\.exe', name)
            if m:
                files.append(File(f'SDR-Radio V{m[1]}, {m[2]}-bit, {m[3]}.exe', link.replace('dl=0','dl=1')))
        return files
    files = {}
    for source in (page, app.get('fallback')):
        if not source:
            continue
        try:
            body = listing(source)
        except ERRORS:
            if app.get('fallback'):
                continue
            raise
        for href in Links(body).links:
            url = urljoin(source, href)
            parts = urlsplit(url)
            if parts.scheme != 'https' or parts.hostname != urlsplit(source).hostname:
                continue
            name = unquote(parts.path.split('/')[-1])
            if not name.lower().endswith('.zip'):
                continue
            if name in files and source != page:
                files[name].backup = url
            else:
                files[name] = File(name, url.replace(' ','%20'))
    return list(files.values())


def discover(app):
    page = app['page']
    if 'kind' in app and 'api' not in app:
        return extra(app)
    body = read_page(app.get('api', page))
    if 'api' in app:
        release = json.loads(body)
        if release['draft'] or release['prerelease'] or re.search('nightly|beta|alpha|preview', release.get('tag_name',''), re.I):
            raise ValueError('No stable release')
        return [File(a['name'], a['browser_download_url'], a['size'],
                     (a.get('digest') or '').removeprefix('sha256:'))
                for a in release['assets'] if urlsplit(a['browser_download_url']).hostname == app['host']]
    files = []
    for href in Links(body).links:
        url = urljoin(page, href)
        parts = urlsplit(url)
        if parts.hostname != app['host'] or parts.scheme != 'https':
            continue
        if parts.hostname == 'sourceforge.net':
            # Only the main WS release channel, including the dated Windows build.
            rel = url.removeprefix(page).removesuffix('/download')
            if not re.fullmatch(r'WS_v[0-9.]+/WS-[0-9.]+-win64_\d+\.exe', rel, re.I):
                continue
            name = rel.split('/')[-1]
            listing = read_page(page + rel.split('/')[0] + '/')
            data = listing.partition('net.sf.files =')[2].lstrip()
            meta = json.JSONDecoder().raw_decode(data)[0][name]
            if meta['full_path'] != rel:
                raise ValueError('SourceForge path mismatch')
            if not re.fullmatch(r'[a-fA-F0-9]{64}', meta.get('sha256') or ''):
                raise ValueError('Missing WS Suite SHA-256')
            files.append(File(name, 'https://downloads.sourceforge.net/project/wsjt-x-improved/' + rel,
                              sha=meta['sha256']))
        else:
            files.append(File(unquote(parts.path.split('/')[-1]), url))
    return files


def matcher(template):
    tokens = {'version': r'\d+(?:\.\d+)+', 'date': r'\d{6,8}', 'dash': r'\d+(?:-\d+)+',
              'build': r'\d+', 'update': r'\d+', 'stamp': r'\d{4}-\d\d-\d\d_\d{4}', 'revision': r'\d+[A-Za-z]*'}
    pattern = re.escape(template).replace(r'\ ', ' +')
    for token, expr in tokens.items():
        pattern = pattern.replace(re.escape('{'+token+'}'), f'(?P<{token}>{expr})')
    return re.compile(pattern, re.I | re.ASCII).fullmatch


def version(match):
    return tuple(int(x) if x.isdigit() else x.upper()
                 for field in match.groups() for x in re.findall(r'\d+|[a-zA-Z]+',field))


def tagged(file):
    token = (file.sha or hashlib.sha256(file.head).hexdigest())[:12]
    stem, suffix = os.path.splitext(file.name)
    return f'{stem} ({file.size}-{token}){suffix}'


def check_format(name, head):
    magic = {'.exe': b'MZ', '.appimage': b'\x7fELF', '.pkg': b'xar!', '.dmg': b'', '.zip': b'PK'+bytes([3,4]), '.gz': bytes([31,139])}
    if len(head) < 512 or head.lstrip().startswith(b'<') or not head.startswith(magic[Path(name).suffix.lower()]):
        raise ValueError('Unexpected installer format')


SDR_BASE = 'https://www.sdrplay.com/software/'
SDR_ARCHIVE = 'sdrconnect-linux-x64-files.tar.gz'
SDR_NOTES = 'SDRconnect-offline-notes.txt'


def sdr_metadata(name, limit):
    with fetch(SDR_BASE + name) as response:
        data = response.read(limit + 1)
    if not data or len(data) > limit:
        raise ValueError('Invalid SDRplay metadata: ' + name)
    return data


def sdr_plan(file):
    # Read the script as data only. Never source it or run its commands.
    script = sdr_metadata('install.sh', 512_000)
    text = script.decode('utf-8')
    if not text.startswith('#!/bin/bash') or not all(flag in text for flag in ('NOTSUPPORTED', 'DONOTDOWNLOAD')):
        raise ValueError('Unexpected SDRplay offline installer')
    builds, hashes = [], {}
    for product in ('SDRCONNECT', 'RIGCONTROL'):
        ids = re.findall(rf'^{product}_GITBUILD="([a-fA-F0-9]{{6,64}})"$', text, re.M)
        expected = product.lower() + '_linux-x64_${' + product + '_GITBUILD}.tar.gz'
        if len(ids) != 1 or text.splitlines().count(f'{product}_TAR_X86_64="{expected}"') != 1:
            raise ValueError('Unrecognized installer build for ' + product)
        builds.append(ids[0])
        name = product.lower() + '_linux-x64_' + ids[0] + '.tar.gz'
        checksum = sdr_metadata(name + '.sha256', 512)
        hashes[name] = sdr_hash(name, checksum)
    file.kit = (script, hashes)
    tag = hashlib.sha256(script + ''.join(hashes.values()).encode()).hexdigest()[:12]
    file.name = f'SDRconnect-offline-x64-{builds[0]}-{builds[1]}-{tag}.zip'


def sdr_hash(name, data):
    match = re.fullmatch(r'([a-fA-F0-9]{64})[ \t]+\*?(?:\./)?' + re.escape(name), data.decode('ascii').strip())
    if not match:
        raise ValueError('Incorrect checksum entry for ' + name)
    return match[1].lower()


def verify_kit(path, file):
    script, hashes = file.kit
    with zipfile.ZipFile(path) as kit:
        if sorted(kit.namelist()) != sorted(['install.sh', SDR_ARCHIVE, SDR_NOTES]):
            raise ValueError('Unexpected offline ZIP contents')
        if kit.getinfo('install.sh').file_size != len(script) or kit.read('install.sh') != script:
            raise ValueError('Installer has changed')
        if not 0 < kit.getinfo(SDR_NOTES).file_size < 64000 or b'DONOTDOWNLOAD=1' not in kit.read(SDR_NOTES):
            raise ValueError('Missing offline instructions')
        if kit.getinfo(SDR_ARCHIVE).file_size != file.size:
            raise ValueError('Archive size changed')
        expected = set(hashes) | {n+'.sha256' for n in hashes}
        # Inspect the four regular files as streams. Never unpack vendor paths.
        with kit.open(SDR_ARCHIVE) as raw, gzip.GzipFile(fileobj=raw) as gz, tarfile.open(fileobj=gz, mode='r|') as tar:
            for member in tar:
                name = member.name.removeprefix('./')
                if name not in expected or not member.isfile():
                    raise ValueError('Archive does not match installer: ' + name)
                expected.remove(name)
                if name.endswith('.sha256'):
                    base = name.removesuffix('.sha256')
                    data = tar.extractfile(member).read(513)
                    if len(data) > 512 or sdr_hash(base, data) != hashes[base]:
                        raise ValueError('Checksum list mismatch for ' + base)
                else:
                    digest = hashlib.sha256()
                    stream = tar.extractfile(member)
                    for block in iter(lambda: stream.read(1024**2), b''):
                        digest.update(block)
                    if digest.hexdigest() != hashes[name]:
                        raise ValueError('SHA-256 mismatch for ' + name)
            if expected:
                raise ValueError('Missing archive members: ' + ', '.join(sorted(expected)))
            # Read through the gzip trailer and ZIP CRC.
            while gz.read(1024**2):
                pass


def download_kit(file, folder):
    script, hashes = file.kit
    notes = """SDRconnect and RigControl | Linux x64 offline reinstall

Extract this ZIP into an empty folder. From that folder in Konsole run

    tar -xzf sdrconnect-linux-x64-files.tar.gz
    sha256sum -c *.tar.gz.sha256

Stop unless both checks say OK. Keep both inner .tar.gz files and both
.sha256 files beside install.sh. Review the installer and its licence.
Only when ready to install on CachyOS, run

    env NOTSUPPORTED=1 DONOTDOWNLOAD=1 /bin/bash ./install.sh

This changes your system. DONOTDOWNLOAD uses the files in this folder.
NOTSUPPORTED skips dependency checks. You need the libraries installed
already, including a compatible Hamlib. This is not a full OS backup.

Try the normal launcher first. If SDRconnect crashes at startup, this
one-time launch workaround worked in a December 2026 CachyOS test

    env LD_PRELOAD=/opt/sdrconnect/libHarfBuzzSharp.so /opt/sdrconnect/SDRconnect

That isolated test used SDRconnect 136f71c1e and RigControl 67e0f84.
Radio hardware and audio were not tested. Other builds may differ.
Source https://www.sdrplay.com/sdrconnect/

SHA-256 of this installer (calculated locally) and publisher checksums
for the two inner packages follow.

"""
    notes += hashlib.sha256(script).hexdigest() + '  install.sh\n'
    notes += ''.join(f'{digest}  {name}\n' for name,digest in hashes.items())
    with tempfile.NamedTemporaryFile(dir=folder, suffix='.part') as tmp:
        with zipfile.ZipFile(tmp, 'w', compression=zipfile.ZIP_STORED) as kit:
            kit.writestr('install.sh', script)
            kit.writestr(SDR_NOTES, notes)
            with kit.open(SDR_ARCHIVE, 'w') as entry, fetch(file.url) as response:
                if response.status != 200:
                    raise ValueError('Expected complete Linux archive')
                count = 0
                while block := response.read(1024**2):
                    count += len(block)
                    if count > file.size:
                        raise ValueError('Oversized Linux archive')
                    entry.write(block)
                    if sys.stdout.isatty():
                        print(f'\r{file.name}  {count/file.size:.0%}', end='', flush=True)
        tmp.flush()
        os.fsync(tmp.fileno())
        verify_kit(Path(tmp.name), file)
        os.link(tmp.name, folder / file.name)


def probe(file):
    try:
        probe_one(file)
        if file.name == SDR_ARCHIVE:
            sdr_plan(file)
    except ERRORS:
        if not file.backup:
            raise
        file.url, file.backup = file.backup, ''
        probe_one(file)


def probe_one(file):
    if use_curl(file.url):
        with sourceforge_stream(file.url, True) as response:
            packet = response.read(131072)
        headers, head = packet[:-512], packet[-512:]
        last = headers.rstrip().split(b'\r\n\r\n')[-1]
        match = re.search(rb'(?im)^content-range:\s*bytes 0-511/(\d+)\s*$', last)
        if not match or not headers.endswith(b'\r\n\r\n') or int(match[1]) < 1024:
            raise ValueError('Unexpected SourceForge range response')
        file.size = int(match[1])
        check_format(file.name, head)
        return
    with (fetch(file.url, True, file.session) if file.session else fetch(file.url, True)) as r:
        if file.name.startswith('jre-') and not urlsplit(r.url).path.endswith('/'+file.name):
            raise ValueError('Unexpected Java offline installer redirect')
        if r.status == 206:
            match = re.fullmatch(r'bytes 0-511/(\d+)', r.headers.get('Content-Range', ''))
            if not match:
                raise ValueError('Invalid partial response')
            size = int(match[1])
        elif r.status == 200:
            size = int(r.headers.get('Content-Length', 0))
        else:
            raise ValueError(f'HTTP {r.status}')
        if size < 1024 or (file.size and file.size != size):
            raise ValueError('Missing or inconsistent file size')
        file.size = size
        file.head = r.read(512)
        check_format(file.name, file.head)


def sorcerer_payload(path):
    # Both supplied mirrors and the older package with the extra PDF guide
    # contained the same executable. This is a comparison, not a publisher signature.
    with zipfile.ZipFile(path) as archive:
        members = [i for i in archive.infolist() if i.filename.lower().endswith('.exe')]
        if len(members) != 1 or members[0].filename.lower() != 'sorcerer-v1.0.1.exe' or members[0].file_size > 20_000_000:
            return False
        return hashlib.sha256(archive.read(members[0])).hexdigest() == (
            '0d10a5b5a30163b68a2ee9544221e23cdae654a71cb94eb10e14ddbe878c5000')


def verify(path, file):
    if file.name.lower() == 'sorcerer-v1.0.1.zip':
        if not sorcerer_payload(path):
            raise ValueError('Unrecognized Sorcerer executable')
        if path.name.lower() == file.name.lower():
            return
    if path.stat().st_size != file.size:
        raise ValueError('Incorrect file size')
    with path.open('rb') as stream:
        head = stream.read(512)
        check_format(file.name, head)
        if file.head and head != file.head:
            raise ValueError('Different file header')
        if file.name.lower().endswith('.zip'):
            try:
                with zipfile.ZipFile(stream) as archive:
                    if not archive.infolist() or archive.testzip():
                        raise ValueError('ZIP integrity check failed')
            except zipfile.BadZipFile as exc:
                raise ValueError('Invalid ZIP archive') from exc
        if file.name.lower().endswith('.dmg'):
            stream.seek(-512, 2)
            if stream.read(4) != b'koly':
                raise ValueError('Invalid DMG trailer')
        if file.sha:
            stream.seek(0)
            digest = hashlib.sha256()
            for block in iter(lambda: stream.read(1024**2), b''):
                digest.update(block)
            if digest.hexdigest() != file.sha.lower():
                raise ValueError('SHA-256 mismatch')


def download(file, folder):
    if shutil.disk_usage(folder).free < file.size:
        raise OSError('Insufficient disk space')
    if file.kit:
        return download_kit(file, folder)
    with tempfile.NamedTemporaryFile(dir=folder, suffix='.part') as tmp:
        via_curl = use_curl(file.url)
        with (sourceforge_stream(file.url) if via_curl else fetch(file.url, session=file.session) if file.session else fetch(file.url)) as r:
            if not via_curl and r.status != 200:
                raise ValueError('Expected a complete download')
            while block := r.read(1024**2):
                if tmp.tell() + len(block) > file.size:
                    raise ValueError('Response larger than expected')
                tmp.write(block)
                if sys.stdout.isatty():
                    print(f'\r{file.name}  {tmp.tell()/file.size:.0%}', end='', flush=True)
        tmp.flush()
        os.fsync(tmp.fileno())
        verify(Path(tmp.name), file)
        # Publish atomically without replacing an existing file.
        os.link(tmp.name, folder / file.name)


def row(program, text):
    return f'{program:<18}  {text}'


def report(status, message, color):
    if sys.stdout.isatty() and 'NO_COLOR' not in os.environ:
        status = f'\033[{color}m{status:<10}\033[0m'
    print(f'{status:<10} {message}')


def main():
    start = time.monotonic()
    saved = 0
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true', help='Check only, never download installers')
    parser.add_argument('--reference', type=Path, help='Existing installer collection')
    parser.add_argument('--sync', type=Path, help='Separate folder for new installers')
    parser.add_argument('--config', type=Path, help='Software catalog JSON file')
    parser.add_argument('--statuses', action='store_true', help='Show the status guide and exit')
    args = parser.parse_args()
    if args.statuses or (SHOW_STATUS_GUIDE and sys.stdout.isatty()):
        print(STATUS_GUIDE)
    if args.statuses:
        return 0
    base = Path(sys.argv[0]).resolve().parent
    settings = base / 'settings.local.json'
    paths = json.loads(settings.read_text(encoding='utf-8')) if settings.exists() else {}
    if not isinstance(paths, dict) or paths.keys() - {'reference', 'sync'}:
        raise ValueError('Expected reference and/or sync in settings.local.json')
    for key, default in [('reference', REFERENCE), ('sync', SYNC)]:
        path = getattr(args, key)
        if path is None:
            path = Path(paths.get(key, default)).expanduser()
            if not path.is_absolute():
                raise ValueError(f'Use a full path or ~/ for {key} in settings.local.json')
        setattr(args, key, path.expanduser())
    local_catalog = base / 'software.local.json'
    if args.config is None and local_catalog.exists():
        args.config = local_catalog
    catalog = SOFTWARE
    if args.config is not None:
        print('Catalog:', args.config)
        catalog = json.loads(args.config.read_text(encoding='utf-8'))
    apps = []
    for app in catalog:
        if app.get('enabled', True):
            files = {key: app['files'][key] for key in sorted(app['files'], key=str.casefold)
                     if app['files'][key]}
            if files:
                apps.append(dict(app, files=files))
    # Preserve this order when consuming futures, regardless of network timing.
    apps.sort(key=lambda app: app['name'].casefold())
    if not apps:
        print('No installers selected.')
        return finish(start)
    print('Reference:', args.reference, '\nSync to:  ', args.sync)
    if not args.reference.is_dir() or args.sync.resolve() == args.reference.resolve():
        raise ValueError('Select an existing reference folder and a separate sync folder')
    if not args.check:
        args.sync.mkdir(parents=True, exist_ok=True)
    local = [p for folder in (args.reference, args.sync) if folder.exists()
             for p in folder.iterdir() if p.is_file()]
    pending, failures, done = [], [], []
    needed, chirp_links = {}, {}
    skipped = 0
    if any(app.get('kind') == 'sdrpp' for app in apps):
        print('SDR++ follows the nightly channel.')
    print('Checking release pages and installer links…', flush=True)
    with ThreadPoolExecutor(max_workers=5) as pool:
        sources = [pool.submit(discover, app) for app in apps]
        checks = []
        for app, source in zip(apps, sources):
            if args.check and app.get('kind') == 'chirp' and source.exception() is not None:
                manual_chirp(app, local, args.sync)
            if app.get('kind') == 'halo' and source.exception() is None and app.get('release_label'):
                print(f"{app['name']}: {app['release_label']}")
            for platform, template in app['files'].items():
                title = row(app['name'], platform)
                match = matcher(template)
                try:
                    choices = [f for f in source.result() if match(f.name)]
                    if not choices:
                        raise ValueError('No matching stable file')
                    file = replace(max(choices, key=lambda f: version(match(f.name))), program=app['name'])
                    if not re.fullmatch(r'[A-Za-z0-9_][A-Za-z0-9_., ()-]+', file.name):
                        raise ValueError('Unsafe filename')
                    if app.get('kind') == 'chirp':
                        chirp_links[file.url] = template
                    checks.append((file, match, template, app, pool.submit(probe, file)))
                except ERRORS as exc:
                    issue = f"{title} — {exc}  {app.get('api', app['page'])}"
                    if app.get('kind') == 'chirp' and not args.check:
                        needed[template] = (issue, None)
                    else:
                        failures.append(issue)
        for file, match, template, app, check in checks:
            try:
                try:
                    check.result()
                except ERRORS as exc:
                    if file.url in chirp_links and not args.check:
                        needed[template] = (f'{file.name} — {exc}', file)
                        continue
                    raise
                if file.kit:
                    # Build IDs are hashes. Compare the actual contents, never sort hashes as versions.
                    candidates = [p for p in local if p.name.lower().startswith('sdrconnect-offline-x64')
                                  and p.suffix.lower() == '.zip']
                    for path in sorted(candidates, key=lambda p: p.name != file.name):
                        try:
                            verify_kit(path, file)
                        except ERRORS as exc:
                            if path.name == file.name:
                                report('DIFFERENT', row(file.program, f'{path.name} — {exc}'), 33)
                            continue
                        report('STAGED' if path.parent == args.sync else 'CURRENT', row(file.program, path.name), 32)
                        skipped += 1
                        break
                    else:
                        if (args.sync / file.name).exists():
                            raise ValueError('Conflicting staged kit left untouched')
                        pending.append(file)
                        report('UPDATE' if candidates else 'MISSING', row(file.program, file.name), 33)
                    continue
                latest = version(match(file.name))
                # Exact names can be reused across releases. Compare their contents.
                fixed = '{' not in template
                existing = sorted((version(match(p.name)), p) for p in local if match(p.name))
                if template == 'JS8Call_{version}.dmg':
                    existing = [(v,p) for v,p in existing if v == latest]
                if fixed:
                    # A deterministic suffix protects a different staged copy.
                    alternate = tagged(file)
                    existing += [(latest,p) for p in local if p.name.lower() == alternate.lower()]
                if existing and existing[-1][0] > latest:
                    report('NEWER', row(file.program, existing[-1][1].name), 36)
                    skipped += 1
                    continue
                same = [p for v, p in existing if v == latest]
                if same:
                    for p in same:
                        try:
                            verify(p, file)
                            status = 'STAGED' if p.parent == args.sync else 'CURRENT'
                            if fixed and not file.sha:
                                status = 'MATCH'
                            report(status, row(file.program, p.name), 32)
                            skipped += 1
                            break
                        except (ValueError,zipfile.BadZipFile,zlib.error) as exc:
                            if not fixed:
                                report('DIFFERENT', row(file.program, f'{p.name} — {exc}'), 33)
                    else:
                        if fixed:
                            if any(p.parent == args.sync for p in same):
                                if (args.sync / alternate).exists():
                                    raise ValueError('Conflicting staged update left untouched')
                                file.name = alternate
                            pending.append(file)
                            report('UPDATE', row(file.program, file.name), 33)
                            continue
                        if any(p.parent == args.sync for p in same):
                            raise ValueError('Conflicting sync file left untouched')
                        pending.append(file)
                        report('REFRESH', row(file.program, file.name), 33)
                    continue
                pending.append(file)
                report('UPDATE' if existing else 'MISSING', row(file.program, file.name), 33)
            except ERRORS as exc:
                failures.append(row(file.program, f'{file.name} — {exc}  {file.url}'))
    for issue in sorted(failures, key=str.casefold):
        report('UNAVAILABLE', issue, 31)
    total = size_text(sum(f.size for f in pending))
    print('\n========== Automatic downloads ==========')
    print(f'{skipped} skipped, {len(pending)} ready ({total}), {len(failures)} unavailable.')
    if args.check or not (pending or needed):
        return finish(start, saved, len(failures))
    if pending:
        for file in pending:
            print('  •',row(file.program, file.name), f'({size_text(file.size)})')
        target = pending[0].program if len(pending) == 1 else f'these {len(pending)} files'
        if input(f'Download {target} automatically ({total})? [y/N] ').strip().lower() not in ('yes','y'):
            print('No downloads started.')
            pending = []
    for file in pending:
        try:
            print('Downloading', row(file.program, file.name), f'({size_text(file.size)})', flush=True)
            try:
                download(file, args.sync)
            except ERRORS:
                if not file.backup:
                    raise
                file.url, file.backup, file.size, file.head = file.backup, '', 0, b''
                print('Trying alternate mirror for', file.name)
                probe(file)
                download(file, args.sync)
            saved += file.size
            done.append(row(file.program, file.name) + (' (both builds and SHA-256 verified)' if file.kit else ' (SHA-256 verified)' if file.sha else ' (size and format verified)'))
        except ERRORS as exc:
            if file.url in chirp_links:
                needed[chirp_links[file.url]] = (f'{file.name} — {exc}', file)
            else:
                failures.append(row(file.program, f'{file.name} — {exc}  {file.url}'))
        if sys.stdout.isatty():
            print()
    if needed:
        try:
            moved, duplicates = browser_chirp(needed, args, done)
            saved += moved
            skipped += duplicates
        except ERRORS as exc:
            report('BROWSER', str(exc), 33)
        failures.extend(reason for reason,_ in needed.values())
    print(f'\nDownloaded {len(done)}, skipped {skipped}, unavailable or failed {len(failures)}.')
    # Insert browser imports at C while keeping each program's platform order.
    for item in sorted(done, key=lambda line: line.partition('  ')[0].casefold()):
        report('SAVED', item, 32)
    for issue in sorted(failures, key=str.casefold):
        report('FAILED', issue, 31)
    return finish(start, saved, len(failures))


if __name__ == '__main__':
    try:
        sys.argv.pop(0)
        sys.exit(main())
    except (KeyboardInterrupt, EOFError):
        sys.exit('Cancelled.')
    except ERRORS as exc:
        sys.exit(f'Error: {exc}')
END_RADIO_PYTHON
)" "$self" "$@"
