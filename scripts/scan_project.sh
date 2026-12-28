#!/usr/bin/env bash
# scan_project.sh — Local-only project scanner for readme-wizard.
# Usage: scan_project.sh [PROJECT_DIR]   (defaults to current directory)
# Prints JSON to stdout with name, description, license, git_remote (owner/repo),
# git_remote_url, go_module, package_manager, ci, social_links, and tree (top 2
# levels, repo-browser style). No network calls; portable across macOS and Linux.

set -euo pipefail

PROJECT_DIR="${1:-.}"

if [ ! -d "$PROJECT_DIR" ]; then
  echo "scan_project.sh: not a directory: $PROJECT_DIR" >&2
  exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "scan_project.sh: python3 is required" >&2
  exit 1
fi

python3 - "$PROJECT_DIR" <<'PY'
import json
import os
import re
import subprocess
import sys

root = os.path.abspath(sys.argv[1])

# Tool/dependency/build entries that must never appear in a README tree (both
# depths). Entries starting with '.' (e.g. .git, .agents, .claude) are already
# excluded by the leading-dot check; non-hidden build dirs are listed here.
EXCLUDED_NAMES = {
    ".git", ".agents", ".claude",
    "node_modules", "bower_components", "dist", "build", "target", "out",
    "__pycache__", ".next", ".nuxt", ".turbo", ".cache", "coverage", ".vercel",
    ".serverless", ".gradle", ".venv", "venv", ".tox", "Pods",
}


def read_text(path, max_bytes=2_000_000):
    try:
        if not os.path.isfile(path) or os.path.getsize(path) > max_bytes:
            return ""
        with open(path, "r", encoding="utf-8", errors="replace") as f:
            return f.read()
    except OSError:
        return ""


def load_json(path):
    raw = read_text(path)
    if not raw:
        return {}
    try:
        data = json.loads(raw)
        return data if isinstance(data, dict) else {}
    except ValueError:
        # Lenient fallback for JSONC (e.g., deno.jsonc with // comments)
        stripped = re.sub(r"(?m)^\s*//.*$", "", raw)
        stripped = re.sub(r",\s*([}\]])", r"\1", stripped)
        try:
            data = json.loads(stripped)
            return data if isinstance(data, dict) else {}
        except ValueError:
            return {}


def strip_toml_comment(line):
    in_str = None
    escaped = False
    for i, ch in enumerate(line):
        if escaped:
            escaped = False
            continue
        if ch == "\\" and in_str == '"':
            escaped = True
            continue
        if in_str:
            if ch == in_str:
                in_str = None
        elif ch in ('"', "'"):
            in_str = ch
        elif ch == "#":
            return line[:i]
    return line


def parse_toml_simple(path):
    """Extract simple top-level key='str' pairs per [section] without tomllib."""
    sections = {}
    current = ""
    sections[current] = {}
    for raw_line in read_text(path).splitlines():
        line = strip_toml_comment(raw_line).strip()
        if not line:
            continue
        m_sec = re.match(r"^\[([^\]]+)\]$", line)
        if m_sec:
            current = m_sec.group(1).strip().strip('"')
            sections.setdefault(current, {})
            continue
        m_kv = re.match(r"^([A-Za-z0-9_.-]+)\s*=\s*(.+)$", line)
        if m_kv:
            key, val = m_kv.group(1), m_kv.group(2).strip()
            sections[current][key] = val
    return sections


def toml_str(val):
    if not val:
        return ""
    val = val.strip()
    m = re.match(r'^"((?:[^"\\]|\\.)*)"$', val, re.S)
    if m:
        try:
            return json.loads('"' + m.group(1) + '"')
        except ValueError:
            return m.group(1)
    m = re.match(r"^'([^']*)'$", val, re.S)
    if m:
        return m.group(1)
    # Inline table forms like { text = "MIT" } or { file = "LICENSE" }
    m_txt = re.search(r'\btext\s*=\s*"([^"]+)"', val)
    if m_txt:
        return m_txt.group(1)
    m_txt = re.search(r"\btext\s*=\s*'([^']+)'", val)
    if m_txt:
        return m_txt.group(1)
    return ""


def detect_license_from_file():
    for fname in ("LICENSE", "LICENSE.md", "LICENSE.txt", "LICENCE", "LICENCE.md", "COPYING"):
        text = read_text(os.path.join(root, fname), max_bytes=200_000)
        if not text:
            continue
        sample = text[:8000]
        if "GNU AFFERO GENERAL PUBLIC LICENSE" in sample:
            return "AGPL-3.0"
        if "GNU LESSER GENERAL PUBLIC LICENSE" in sample:
            return "LGPL-3.0" if "Version 3" in sample else "LGPL-2.1"
        if "GNU GENERAL PUBLIC LICENSE" in sample:
            if "Version 3" in sample:
                return "GPL-3.0"
            if "Version 2" in sample:
                return "GPL-2.0"
        if "Apache License" in sample and "Version 2.0" in sample:
            return "Apache-2.0"
        if "Mozilla Public License" in sample and "2.0" in sample:
            return "MPL-2.0"
        if "MIT License" in sample or "Permission is hereby granted, free of charge" in sample:
            return "MIT"
        if "ISC License" in sample or "Permission to use, copy, modify, and/or distribute" in sample:
            return "ISC"
        if "Redistribution and use in source and binary forms" in sample:
            return "BSD-3-Clause" if "Neither the name" in sample else "BSD-2-Clause"
        if "The Unlicense" in sample or "free and unencumbered software released into the public domain" in sample:
            return "Unlicense"
        return ""
    return ""


# ---------------------------------------------------------------------------
# Manifest parsing (name, description, license)
# ---------------------------------------------------------------------------
pkg_json = load_json(os.path.join(root, "package.json"))
deno_json = load_json(os.path.join(root, "deno.json")) or load_json(os.path.join(root, "deno.jsonc"))
pyproject = parse_toml_simple(os.path.join(root, "pyproject.toml"))
cargo = parse_toml_simple(os.path.join(root, "Cargo.toml"))
go_mod_text = read_text(os.path.join(root, "go.mod"))

name = ""
description = ""
license_id = ""

# Python (pyproject.toml [project] or [tool.poetry], setup.cfg, setup.py)
proj_tbl = pyproject.get("project", {})
poetry_tbl = pyproject.get("tool.poetry", {})
if proj_tbl:
    name = toml_str(proj_tbl.get("name", ""))
    description = toml_str(proj_tbl.get("description", ""))
    license_id = toml_str(proj_tbl.get("license", ""))
    if not license_id and re.search(r'file\s*=\s*["\']', proj_tbl.get("license", "")):
        license_id = detect_license_from_file()
elif poetry_tbl:
    name = toml_str(poetry_tbl.get("name", ""))
    description = toml_str(poetry_tbl.get("description", ""))
    license_id = toml_str(poetry_tbl.get("license", ""))

if not name and os.path.isfile(os.path.join(root, "setup.cfg")):
    cfg = read_text(os.path.join(root, "setup.cfg"))
    m_name = re.search(r"(?m)^name\s*=\s*(.+)$", cfg)
    m_desc = re.search(r"(?m)^description\s*=\s*(.+)$", cfg)
    m_lic = re.search(r"(?m)^license\s*=\s*(.+)$", cfg)
    if m_name:
        name = m_name.group(1).strip()
        description = m_desc.group(1).strip() if m_desc else description
        license_id = license_id or (m_lic.group(1).strip() if m_lic else "")

if not name and os.path.isfile(os.path.join(root, "setup.py")):
    setup_py = read_text(os.path.join(root, "setup.py"))
    m_name = re.search(r'name\s*=\s*["\']([^"\']+)["\']', setup_py)
    m_desc = re.search(r'description\s*=\s*["\']([^"\']+)["\']', setup_py)
    if m_name:
        name = m_name.group(1)
        description = m_desc.group(1) if m_desc else description

# Rust (Cargo.toml [package])
if not name and cargo.get("package"):
    pkg_tbl = cargo["package"]
    name = toml_str(pkg_tbl.get("name", ""))
    description = description or toml_str(pkg_tbl.get("description", ""))
    license_id = license_id or toml_str(pkg_tbl.get("license", ""))

# Deno (deno.json / deno.jsonc)
if not name and deno_json:
    name = str(deno_json.get("name", "") or "")
    description = description or str(deno_json.get("description", "") or "")

# Node / general (package.json)
if pkg_json:
    name = name or str(pkg_json.get("name", "") or "")
    description = description or str(pkg_json.get("description", "") or "")
    lic = pkg_json.get("license")
    if not license_id:
        if isinstance(lic, str):
            license_id = lic
        elif isinstance(lic, dict) and isinstance(lic.get("type"), str):
            license_id = lic["type"]

# Gradle (settings.gradle / settings.gradle.kts)
if not name:
    for fname in ("settings.gradle", "settings.gradle.kts"):
        st = read_text(os.path.join(root, fname))
        m = re.search(r'''rootProject\.name\s*=\s*["']([^"']+)["']''', st)
        if m:
            name = m.group(1)
            break
    if not description:
        for fname in ("build.gradle", "build.gradle.kts"):
            bt = read_text(os.path.join(root, fname))
            m = re.search(r'''^\s*description\s*(?:=)?\s*["']([^"']+)["']''', bt, re.M)
            if m:
                description = m.group(1)
                break

# Go module path (go.mod)
go_module = ""
m_mod = re.search(r'(?m)^\s*module\s+(?:"([^"]+)"|(\S+))', go_mod_text)
if m_mod:
    go_module = (m_mod.group(1) or m_mod.group(2)).strip()
    if not name and go_module:
        name = go_module.rstrip("/").rsplit("/", 1)[-1]

# License fallback from LICENSE file (avoid SPDX expressions with '+' clutter? keep as-is)
if not license_id:
    license_id = detect_license_from_file()

# Clean newlines in description
description = " ".join(str(description).split())

# ---------------------------------------------------------------------------
# Package manager detection
# Supported: npm, yarn, pnpm, pip, cargo, go (go.mod/go.sum), gradle, deno
# ---------------------------------------------------------------------------
package_manager = ""
pm_field = str(pkg_json.get("packageManager", "") or "") if pkg_json else ""
m_pm = re.match(r"^(npm|yarn|pnpm)@", pm_field)
if m_pm:
    package_manager = m_pm.group(1)
elif os.path.isfile(os.path.join(root, "pnpm-lock.yaml")) or os.path.isfile(os.path.join(root, "pnpm-workspace.yaml")):
    package_manager = "pnpm"
elif os.path.isfile(os.path.join(root, "yarn.lock")) or os.path.isfile(os.path.join(root, ".yarnrc.yml")):
    package_manager = "yarn"
elif os.path.isfile(os.path.join(root, "package-lock.json")):
    package_manager = "npm"
elif os.path.isfile(os.path.join(root, "package.json")) and not (
    os.path.isfile(os.path.join(root, "deno.json"))
    or os.path.isfile(os.path.join(root, "deno.jsonc"))
    or os.path.isfile(os.path.join(root, "deno.lock"))
):
    package_manager = "npm"
elif os.path.isfile(os.path.join(root, "deno.json")) or os.path.isfile(os.path.join(root, "deno.jsonc")) or os.path.isfile(os.path.join(root, "deno.lock")):
    package_manager = "deno"
elif any(os.path.isfile(os.path.join(root, f)) for f in ("requirements.txt", "pyproject.toml", "setup.py", "setup.cfg", "Pipfile")):
    package_manager = "pip"
elif os.path.isfile(os.path.join(root, "Cargo.toml")) or os.path.isfile(os.path.join(root, "Cargo.lock")):
    package_manager = "cargo"
elif os.path.isfile(os.path.join(root, "go.mod")) or os.path.isfile(os.path.join(root, "go.sum")):
    package_manager = "go"
elif any(os.path.isfile(os.path.join(root, f)) for f in ("build.gradle", "build.gradle.kts", "settings.gradle", "settings.gradle.kts", "gradlew")):
    package_manager = "gradle"

# ---------------------------------------------------------------------------
# Git remote -> owner/repo (local git config / git CLI only; no network calls)
# ---------------------------------------------------------------------------
git_remote_url = ""
try:
    proc = subprocess.run(
        ["git", "-C", root, "remote", "get-url", "origin"],
        capture_output=True, text=True, timeout=5,
    )
    if proc.returncode == 0:
        git_remote_url = proc.stdout.strip().splitlines()[0].strip() if proc.stdout.strip() else ""
except Exception:
    git_remote_url = ""

if not git_remote_url:
    cfg_text = read_text(os.path.join(root, ".git", "config"))
    m_remote = re.search(
        r'(?ms)\[remote\s+"origin"\].*?^\s*url\s*=\s*(.+?)\s*$',
        cfg_text,
    )
    if m_remote:
        git_remote_url = m_remote.group(1).strip()

git_remote = ""
if git_remote_url:
    m_url = re.match(r"^(?:ssh://)?(?:[^@/]+@)?([^/:]+)[:/](.+)$", git_remote_url)
    path_part = ""
    if git_remote_url.startswith("http://") or git_remote_url.startswith("https://"):
        m_http = re.match(r"^https?://[^/]+/(.+)$", git_remote_url)
        path_part = m_http.group(1) if m_http else ""
    elif m_url:
        path_part = m_url.group(2)
    path_part = path_part.strip("/")
    if path_part.endswith(".git"):
        path_part = path_part[:-4]
    parts = [p for p in path_part.split("/") if p]
    if len(parts) >= 2:
        git_remote = parts[-2] + "/" + parts[-1]
    elif len(parts) == 1:
        # Not owner/repo shaped; leave git_remote empty per spec
        git_remote = ""

# ---------------------------------------------------------------------------
# CI setup detection (local files only)
# ---------------------------------------------------------------------------
ci = []
gh_workflows_dir = os.path.join(root, ".github", "workflows")
if os.path.isdir(gh_workflows_dir):
    try:
        wf_files = sorted(
            f for f in os.listdir(gh_workflows_dir)
            if (f.endswith(".yml") or f.endswith(".yaml"))
            and os.path.isfile(os.path.join(gh_workflows_dir, f))
        )
    except OSError:
        wf_files = []
    for wf in wf_files:
        content = read_text(os.path.join(gh_workflows_dir, wf), max_bytes=200_000)
        m_name = re.search(r"(?m)^name\s*:\s*(.+?)\s*$", content)
        wf_name = m_name.group(1).strip().strip('"').strip("'") if m_name else ""
        ci.append({
            "provider": "github-actions",
            "file": wf,
            "path": ".github/workflows/" + wf,
            "name": wf_name,
        })

other_ci = [
    (".gitlab-ci.yml", "gitlab-ci", ".gitlab-ci.yml", "GitLab CI"),
    (".circleci/config.yml", "circleci", "config.yml", "CircleCI"),
    (".travis.yml", "travis-ci", ".travis.yml", "Travis CI"),
    ("azure-pipelines.yml", "azure-pipelines", "azure-pipelines.yml", "Azure Pipelines"),
    ("bitbucket-pipelines.yml", "bitbucket-pipelines", "bitbucket-pipelines.yml", "Bitbucket Pipelines"),
    ("Jenkinsfile", "jenkins", "Jenkinsfile", "Jenkins"),
    (".drone.yml", "drone", ".drone.yml", "Drone CI"),
]
for rel_path, provider, base_file, label in other_ci:
    if os.path.isfile(os.path.join(root, rel_path)):
        ci.append({
            "provider": provider,
            "file": base_file,
            "path": rel_path,
            "name": label,
        })

# ---------------------------------------------------------------------------
# Social links found in local project files only
# ---------------------------------------------------------------------------
SOCIAL_PATTERNS = [
    re.compile(r"https?://(?:www\.)?youtube\.com/(?:channel/[A-Za-z0-9_-]+|@[A-Za-z0-9_.-]+|c/[A-Za-z0-9_.-]+|user/[A-Za-z0-9_.-]+)"),
    re.compile(r"https?://(?:www\.)?(?:discord\.gg/[A-Za-z0-9-]+|discord\.com/invite/[A-Za-z0-9-]+)"),
    re.compile(r"https?://(?:www\.)?(?:twitter\.com|x\.com)/[A-Za-z0-9_]{1,30}"),
    re.compile(r"https?://(?:www\.)?linkedin\.com/(?:in|company)/[A-Za-z0-9_%.-]+"),
    re.compile(r"https?://bsky\.app/profile/[A-Za-z0-9_.:-]+"),
    re.compile(r"https?://(?:www\.)?twitch\.tv/[A-Za-z0-9_]+"),
]
SOCIAL_EXCLUDED_TAILS = {
    "intent", "share", "home", "search", "hashtag", "i", "login", "signup",
    "directory", "videos", "settings", "download", "downloads",
}

candidate_files = []
try:
    for entry in os.listdir(root):
        if entry.startswith("."):
            continue
        full = os.path.join(root, entry)
        if not os.path.isfile(full):
            continue
        low = entry.lower()
        if low.startswith("readme") or entry in (
            "package.json", "pyproject.toml", "Cargo.toml", "composer.json",
            "deno.json", "deno.jsonc", "mkdocs.yml", "CONTRIBUTING.md",
        ):
            if "lock" not in low:
                candidate_files.append(full)
except OSError:
    pass

social_links = []
seen_social = set()
for fpath in sorted(candidate_files):
    text = read_text(fpath)
    if not text:
        continue
    for pat in SOCIAL_PATTERNS:
        for match in pat.findall(text):
            url = match.rstrip(").,;'\"")
            last_seg = url.rstrip("/").rsplit("/", 1)[-1].lower().lstrip("@")
            if last_seg in SOCIAL_EXCLUDED_TAILS:
                continue
            if url not in seen_social:
                seen_social.add(url)
                social_links.append(url)

# ---------------------------------------------------------------------------
# Directory structure (top 2 levels, repo-browser style)
# - Exclude hidden files/folders and tool/build folders (node_modules, dist, build, etc.)
# - Omit root '.' entry
# - Directories before files, alphabetized within each group, trailing '/' on dirs
# - Depth 1 at column 0, depth 2 indented by 2 spaces
# ---------------------------------------------------------------------------
def list_level(dir_path):
    try:
        entries = list(os.scandir(dir_path))
    except OSError:
        return [], []
    dirs, files = [], []
    for e in entries:
        n = e.name
        if n.startswith(".") or n in EXCLUDED_NAMES:
            continue
        try:
            is_dir = e.is_dir(follow_symlinks=False)
        except OSError:
            continue
        if is_dir:
            dirs.append(n)
        else:
            files.append(n)
    key_fn = lambda s: (s.lower(), s)
    return sorted(dirs, key=key_fn), sorted(files, key=key_fn)


tree_lines = []
top_dirs, top_files = list_level(root)
for d in top_dirs:
    tree_lines.append(d + "/")
    sub_dirs, sub_files = list_level(os.path.join(root, d))
    for sd in sub_dirs:
        tree_lines.append("  " + sd + "/")
    for sf in sub_files:
        tree_lines.append("  " + sf)
for f in top_files:
    tree_lines.append(f)

tree = "\n".join(tree_lines)

result = {
    "name": name or "",
    "description": description or "",
    "license": license_id or "",
    "git_remote": git_remote or "",
    "git_remote_url": git_remote_url or "",
    "go_module": go_module or "",
    "package_manager": package_manager or "",
    "ci": ci,
    "social_links": social_links,
    "tree": tree,
}

print(json.dumps(result, indent=2, ensure_ascii=False))
PY
