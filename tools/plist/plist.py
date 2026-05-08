#!/usr/bin/env python3
"""
mac_prefs_export.py
Scan macOS preference directories, read all plist files, and write a single,
deterministic, diff-friendly text report.

Usage:
  python3 mac_prefs_export.py
  python3 mac_prefs_export.py --output /tmp/prefs.txt
  python3 mac_prefs_export.py --no-root --no-network --extra-dir /opt/custom/prefs
"""

from __future__ import annotations

import argparse
import base64
import datetime as dt
import hashlib
import json
import os
import plistlib
import stat
import subprocess
from pathlib import Path
from typing import Any, Dict, Iterable, List, Optional, Tuple, Union, Set

# ---------- Preference locations (comprehensive, deduplicated at runtime) ----------

def default_pref_dirs(home: Path) -> List[Path]:
    """
    Return canonical preference directories to scan.
    Includes user, per-host, system, managed, and network scopes.
    """
    return [
        # User scope
        home / "Library" / "Preferences",
        home / "Library" / "Preferences" / "ByHost",
        # System scope
        Path("/Library/Preferences"),
        Path("/Library/Preferences/ByHost"),
        Path("/Library/Managed Preferences"),
        Path("/Library/Preferences/SystemConfiguration"),
        # Root (system user) scope
        Path("/var/root/Library/Preferences"),
        # Network home / shared (often absent on standalone Macs)
        Path("/Network/Library/Preferences"),
        # System defaults (read-only)
        Path("/System/Library/Preferences"),
    ]


# ---------- Plist loading with robust fallbacks ----------

def is_plist_path(p: Path) -> bool:
    return p.suffix.lower() == ".plist"

def try_plistlib_load(path: Path) -> Optional[Any]:
    try:
        with path.open("rb") as f:
            return plistlib.load(f)
    except Exception:
        return None

def try_plutil_convert_read(path: Path) -> Optional[Any]:
    """
    Fallback: use /usr/bin/plutil to convert to XML and parse.
    Works for corrupted headers or exotic binary formats that plistlib rejects.
    """
    plutil = "/usr/bin/plutil"
    if not Path(plutil).exists():
        return None
    try:
        proc = subprocess.run(
            [plutil, "-convert", "xml1", "-o", "-", str(path)],
            check=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
        )
        return plistlib.loads(proc.stdout)
    except Exception:
        return None

def load_plist(path: Path) -> Tuple[Optional[Any], str]:
    """
    Attempt to load a plist and return (object, method_used).
    method_used ∈ {"plistlib", "plutil", "error"}
    """
    obj = try_plistlib_load(path)
    if obj is not None:
        return obj, "plistlib"
    obj = try_plutil_convert_read(path)
    if obj is not None:
        return obj, "plutil"
    return None, "error"


# ---------- Deterministic normalization for diff-friendliness ----------

JSONScalar = Union[str, int, float, bool, None]
JSONType = Union[JSONScalar, Dict[str, Any], List[Any]]

def _bytes_fingerprint(b: bytes) -> Dict[str, JSONScalar]:
    sha = hashlib.sha256(b).hexdigest()
    return {"type": "bytes", "length": len(b), "sha256": sha}

def _date_iso(d: dt.datetime) -> str:
    # Normalize to ISO-8601 with 'Z' if UTC; preserve timezone offset otherwise.
    if d.tzinfo is None:
        # Treat naive as UTC for stability (macOS plists are often UTC)
        return d.replace(tzinfo=dt.timezone.utc).isoformat().replace("+00:00", "Z")
    if d.tzinfo == dt.timezone.utc:
        return d.isoformat().replace("+00:00", "Z")
    return d.isoformat()

def normalize(obj: Any) -> JSONType:
    """
    Convert plist types into a JSON-friendly, deterministic structure:
    - dicts: keys sorted
    - lists/tuples: element-wise normalize
    - datetime: ISO-8601 string
    - bytes: summarized with length and sha256 (stable for diffs)
    - data blobs embedded by some tools (NSKeyedArchiver) will become bytes summaries
    """
    if isinstance(obj, dict):
        return {str(k): normalize(obj[k]) for k in sorted(obj.keys(), key=lambda x: str(x))}
    if isinstance(obj, (list, tuple)):
        return [normalize(x) for x in obj]
    if isinstance(obj, (str, int, float, bool)) or obj is None:
        return obj
    if isinstance(obj, bytes):
        return _bytes_fingerprint(obj)
    if isinstance(obj, dt.datetime):
        return _date_iso(obj)
    # Fallback: stringify any exotic object deterministically
    return {"type": type(obj).__name__, "repr": repr(obj)}


def dump_normalized_json(obj: Any) -> str:
    return json.dumps(normalize(obj), ensure_ascii=False, sort_keys=True, indent=2)


# ---------- Filesystem scan ----------

def walk_plists(dirs: Iterable[Path], follow_symlinks: bool) -> List[Path]:
    seen: Set[Path] = set()
    results: List[Path] = []
    p = None
    for base in dirs:
        try:
            if not base.exists():
                continue
            for p in base.rglob("*.plist") if follow_symlinks else _rglob_no_follow(base, "*.plist"):
                # Deduplicate by real path to avoid cycles
                rp = p.resolve()
                if rp not in seen and is_plist_path(rp):
                    seen.add(rp)
                    results.append(rp)
        except PermissionError:
            # Skip unreadable directory trees
            if not isinstance(p, Path): p = ""
            print(f"Unable to read in {base}", f"{p}")
            continue
    # Stable order: by directory then filename
    results.sort(key=lambda x: str(x))
    return results

def _rglob_no_follow(base: Path, pattern: str) -> Iterable[Path]:
    # Path.rglob always follows symlinks; implement manual walk to control this.
    stack = [base]
    while stack:
        d = stack.pop()
        try:
            for entry in d.iterdir():
                try:
                    if entry.is_symlink():
                        continue
                    if entry.is_dir():
                        stack.append(entry)
                    elif entry.is_file() and entry.match(pattern):
                        yield entry
                except PermissionError:
                    continue
        except PermissionError:
            continue


# ---------- Reporting ----------

def file_metadata(p: Path) -> Dict[str, JSONScalar]:
    try:
        st = p.stat()
    except Exception:
        return {"exists": False}
    mode = stat.S_IMODE(st.st_mode)
    return {
        "exists": True,
        "size": st.st_size,
        "mode_octal": f"{mode:04o}",
        "mtime": dt.datetime.utcfromtimestamp(st.st_mtime).replace(tzinfo=dt.timezone.utc).isoformat().replace("+00:00", "Z"),
        "uid": st.st_uid,
        "gid": st.st_gid,
    }

def read_and_format_plist(p: Path) -> str:
    meta = file_metadata(p)
    obj, method = load_plist(p)
    header = "=" * 80
    lines = [
        header,
        f"PLIST: {p}",
        f"METHOD: {method}",
        f"METADATA: {json.dumps(meta, sort_keys=True)}",
        header,
    ]
    if obj is None:
        lines.append("ERROR: Unable to parse plist.")
        return "\n".join(lines) + "\n\n"
    lines.append(dump_normalized_json(obj))
    lines.append("")  # trailing newline
    return "\n".join(lines) + "\n"

def write_report(paths: List[Path], out_path: Path) -> None:
    out_path.parent.mkdir(parents=True, exist_ok=True)
    with out_path.open("w", encoding="utf-8") as f:
        # Preamble with environment info
        f.write("=" * 80 + "\n")
        f.write("RUN INFO\n")
        f.write("=" * 80 + "\n")
        f.write(f"TimestampUTC: {dt.datetime.utcnow().replace(tzinfo=dt.timezone.utc).isoformat().replace('+00:00','Z')}\n")
        # sw_vers for context (best-effort)
        try:
            sv = subprocess.run(["/usr/bin/sw_vers"], check=True, capture_output=True, text=True)
            f.write(sv.stdout.strip() + "\n")
        except Exception:
            pass
        f.write(f"User: {os.environ.get('USER','')}\n")
        f.write(f"Host: {os.uname().nodename}\n\n")

        # Directory manifest
        f.write("DIRECTORIES SCANNED\n")
        f.write("-" * 80 + "\n")
        for p in paths:
            f.write(str(p) + "\n")
        f.write("\n")

        # Content sections
        for p in paths:
            # Each individual plist section is appended as discovered
            try:
                report = read_and_format_plist(p)
            except Exception as e:
                report = (
                    "=" * 80
                    + f"\nPLIST: {p}\nMETHOD: error\nMETADATA: {json.dumps(file_metadata(p), sort_keys=True)}\n"
                    + "=" * 80
                    + f"\nERROR: {type(e).__name__}: {e}\n\n"
                )
            f.write(report)


# ---------- CLI ----------

def parse_args() -> argparse.Namespace:
    home = Path.home()
    parser = argparse.ArgumentParser(description="Export macOS preference plists into a single diff-friendly text file.")
    parser.add_argument("--output", type=Path, default=Path.cwd() / f"mac_prefs_{dt.datetime.now().strftime('%Y%m%d_%H%M%S')}.txt",
                        help="Output file path.")
    parser.add_argument("--no-root", action="store_true", help="Exclude /var/root preferences.")
    parser.add_argument("--no-network", action="store_true", help="Exclude /Network/Library/Preferences.")
    parser.add_argument("--no-system", action="store_true", help="Exclude /System and /Library scopes.")
    parser.add_argument("--follow-symlinks", action="store_true", help="Follow symlinks when scanning (off by default).")
    parser.add_argument("--extra-dir", action="append", default=[], help="Additional directory to scan (may be repeated).")
    parser.add_argument("--only-user", action="store_true", help="Scan only current user's ~/Library/Preferences and ByHost.")
    parser.add_argument("--max-files", type=int, default=0, help="Optional cap on number of plists to include (0 = no cap).")
    args = parser.parse_args()

    # Build directory list
    dirs = []
    if args.only_user:
        dirs = [home / "Library" / "Preferences", home / "Library" / "Preferences" / "ByHost"]
    else:
        dirs = default_pref_dirs(home)

    if args.no_system:
        # Keep only user dirs (and optionally network/root if toggled on)
        keep: List[Path] = [
            home / "Library" / "Preferences",
            home / "Library" / "Preferences" / "ByHost",
        ]
        if not args.no_root:
            keep.append(Path("/var/root/Library/Preferences"))
        if not args.no_network:
            keep.append(Path("/Network/Library/Preferences"))
        dirs = keep

    if args.no_root:
        dirs = [d for d in dirs if not str(d).startswith("/var/root")]
    if args.no_network:
        dirs = [d for d in dirs if not str(d).startswith("/Network")]

    # Add extra dirs
    for ed in args.extra_dir:
        dirs.append(Path(ed))

    # Deduplicate while preserving order
    seen: Set[Path] = set()
    final_dirs: List[Path] = []
    for d in dirs:
        rp = d
        if rp not in seen:
            seen.add(rp)
            final_dirs.append(rp)

    args._dirs = final_dirs  # attach for later use
    return args


def main() -> None:
    args = parse_args()
    plist_paths = walk_plists(args._dirs, follow_symlinks=args.follow_symlinks)
    if args.max_files and args.max_files > 0:
        plist_paths = plist_paths[: args.max_files]
    write_report(plist_paths, args.output)
    print(f"Wrote: {args.output}")

if __name__ == "__main__":
    main()
