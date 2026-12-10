#!/usr/bin/env python3
"""Generate an LLM-friendly source handoff for a Flutter/Dart starter kit.

Run this script from the project root, or pass --root. It creates one Markdown
or plain-text file containing project instructions, architecture context, a
filtered tree, package summaries, and relevant source/configuration files.

No third-party Python packages are required.
"""

from __future__ import annotations

import argparse
import datetime as dt
import fnmatch
import hashlib
import os
import re
import sys
from dataclasses import dataclass
from pathlib import Path
from typing import Iterable, Iterator, Sequence

DEFAULT_OUTPUT = "flutter-starter-kit-source-handoff.md"

# Directories that are generated, private, editor-specific, or too noisy for an LLM.
EXCLUDED_DIR_NAMES = {
    ".dart_tool", ".git", ".gradle", ".idea", ".kotlin", ".pub-cache",
    ".vscode", "build", "coverage", "DerivedData", "Pods", "node_modules",
    "xcuserdata", "ephemeral", ".firebase", ".fvm",
}

# Exact files that should never be copied into a handoff.
EXCLUDED_FILE_NAMES = {
    ".env", ".env.local", ".env.development", ".env.production", ".env.test",
    "google-services.json", "GoogleService-Info.plist", "key.properties",
    "local.properties", "firebase-debug.log", "service-account.json",
    "credentials.json", "secrets.json", "pubspec.lock",
    DEFAULT_OUTPUT,
}

EXCLUDED_GLOBS = (
    "*.jks", "*.keystore", "*.p12", "*.pfx", "*.pem", "*.key", "*.cer",
    "*.crt", "*.der", "*.mobileprovision", "*.g.dart", "*.freezed.dart",
    "*.mocks.dart", "*.gen.dart", "*.gr.dart", "*.config.dart", "*.iml",
    "*.lock", "*.log", "*.bin", "*.class", "*.jar", "*.apk", "*.aab",
    "*.ipa", "*.so", "*.dylib", "*.dll", "*.exe", "*.zip", "*.tar",
    "*.gz", "*.7z", "*.png", "*.jpg", "*.jpeg", "*.gif", "*.webp",
    "*.ico", "*.ttf", "*.otf", "*.woff", "*.woff2", "*.pdf",
)

# Text formats worth including. Unknown extensions are skipped by default.
ALLOWED_SUFFIXES = {
    ".dart", ".yaml", ".yml", ".json", ".md", ".txt", ".xml", ".html",
    ".css", ".js", ".ts", ".kt", ".kts", ".java", ".swift", ".m",
    ".h", ".plist", ".xcconfig", ".properties", ".gradle", ".sh", ".ps1",
    ".arb", ".rules",
}

ALLOWED_EXTENSIONLESS = {
    "README", "LICENSE", "CHANGELOG", "Makefile", "Podfile", "Gemfile",
}

# Files placed early in the handoff because they explain the system most efficiently.
PRIORITY_NAMES = {
    "README.md": 0,
    "pubspec.yaml": 1,
    "analysis_options.yaml": 2,
    "l10n.yaml": 3,
    "build.yaml": 4,
    "codemagic.yaml": 5,
    "firebase.json": 6,
    "AI_USAGE_GUIDE.md": 7,
}

SECRET_PATTERNS = (
    re.compile(r"(?i)(api[_-]?key|client[_-]?secret|access[_-]?token|refresh[_-]?token|password|private[_-]?key)\s*[:=]\s*['\"]?([^\s,'\"]+)") ,
    re.compile(r"-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----"),
    re.compile(r"AIza[0-9A-Za-z_-]{30,}"),
    re.compile(r"(?i)Bearer\s+[A-Za-z0-9._~+/=-]{16,}"),
)

LANGUAGE_BY_SUFFIX = {
    ".dart": "dart", ".yaml": "yaml", ".yml": "yaml", ".json": "json",
    ".md": "markdown", ".xml": "xml", ".html": "html", ".css": "css",
    ".js": "javascript", ".ts": "typescript", ".kt": "kotlin",
    ".kts": "kotlin", ".java": "java", ".swift": "swift", ".m": "objective-c",
    ".h": "c", ".plist": "xml", ".sh": "bash", ".ps1": "powershell",
    ".arb": "json", ".properties": "properties", ".gradle": "groovy",
}


@dataclass(frozen=True)
class SourceFile:
    path: Path
    relative: Path
    size: int
    priority: tuple[int, int, str]


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Generate an LLM-friendly Flutter starter-kit source handoff."
    )
    parser.add_argument("--root", type=Path, default=Path.cwd(), help="Project root. Default: current directory")
    parser.add_argument("--output", type=Path, default=None, help="Output .md or .txt path")
    parser.add_argument("--format", choices=("md", "txt"), default=None, help="Output format; inferred from --output when omitted")
    parser.add_argument("--max-file-bytes", type=int, default=300_000, help="Skip individual files larger than this")
    parser.add_argument("--max-total-bytes", type=int, default=8_000_000, help="Maximum combined source bytes")
    parser.add_argument("--include-tests", action="store_true", help="Include test files and test directories")
    parser.add_argument("--include-platforms", action="store_true", help="Include Android, iOS, and web implementation files")
    parser.add_argument("--no-redact", action="store_true", help="Disable inline secret redaction. Not recommended")
    return parser.parse_args()


def is_under_named_dir(path: Path, names: set[str]) -> bool:
    return any(part in names for part in path.parts[:-1])


def is_test_path(relative: Path) -> bool:
    return "test" in relative.parts or "integration_test" in relative.parts or relative.name.endswith("_test.dart")


def is_platform_path(relative: Path) -> bool:
    return bool(relative.parts) and relative.parts[0] in {"android", "ios", "web", "linux", "macos", "windows"}


def has_excluded_glob(name: str) -> bool:
    return any(fnmatch.fnmatch(name, pattern) for pattern in EXCLUDED_GLOBS)


def should_include(relative: Path, args: argparse.Namespace, output_relative: Path | None) -> bool:
    if output_relative is not None and relative == output_relative:
        return False
    if is_under_named_dir(relative, EXCLUDED_DIR_NAMES):
        return False
    if relative.name in EXCLUDED_FILE_NAMES or relative.name.startswith(".env"):
        return False
    if has_excluded_glob(relative.name):
        return False
    if not args.include_tests and is_test_path(relative):
        return False
    if not args.include_platforms and is_platform_path(relative):
        return False
    if relative.name.startswith(".") and relative.name not in {".firebaserc", ".gitignore"}:
        return False
    if relative.suffix.lower() in ALLOWED_SUFFIXES:
        return True
    return relative.name in ALLOWED_EXTENSIONLESS


def source_priority(relative: Path) -> tuple[int, int, str]:
    name_priority = PRIORITY_NAMES.get(relative.name, 50)
    top = relative.parts[0] if relative.parts else ""
    area_priority = {
        "lib": 10,
        "packages": 20,
        "tool": 30,
        "assets": 40,
        "android": 60,
        "ios": 61,
        "web": 62,
    }.get(top, 5)
    return (name_priority, area_priority, relative.as_posix().lower())


def collect_sources(root: Path, args: argparse.Namespace, output: Path) -> list[SourceFile]:
    output_relative = None
    try:
        output_relative = output.relative_to(root)
    except ValueError:
        pass

    files: list[SourceFile] = []
    for current, dirs, names in os.walk(root):
        current_path = Path(current)
        dirs[:] = sorted(d for d in dirs if d not in EXCLUDED_DIR_NAMES)
        for name in sorted(names):
            path = current_path / name
            try:
                relative = path.relative_to(root)
                size = path.stat().st_size
            except (OSError, ValueError):
                continue
            if not should_include(relative, args, output_relative):
                continue
            if size > args.max_file_bytes:
                continue
            files.append(SourceFile(path, relative, size, source_priority(relative)))
    return sorted(files, key=lambda item: item.priority)


def redact_secrets(text: str) -> tuple[str, int]:
    count = 0

    def replace_assignment(match: re.Match[str]) -> str:
        nonlocal count
        count += 1
        return f"{match.group(1)}=<REDACTED>"

    text = SECRET_PATTERNS[0].sub(replace_assignment, text)
    for pattern in SECRET_PATTERNS[1:]:
        matches = list(pattern.finditer(text))
        count += len(matches)
        text = pattern.sub("<REDACTED_SECRET>", text)
    return text, count


def read_text(path: Path) -> str | None:
    try:
        data = path.read_bytes()
    except OSError:
        return None
    if b"\x00" in data[:8192]:
        return None
    for encoding in ("utf-8", "utf-8-sig", "cp1252"):
        try:
            return data.decode(encoding)
        except UnicodeDecodeError:
            continue
    return None


def build_tree(files: Sequence[SourceFile]) -> str:
    lines: list[str] = []
    for item in sorted(files, key=lambda f: f.relative.as_posix().lower()):
        depth = len(item.relative.parts) - 1
        lines.append(f"{'  ' * depth}- {item.relative.name}")
    return "\n".join(lines)


def discover_packages(files: Sequence[SourceFile]) -> list[str]:
    packages: set[str] = set()
    for item in files:
        parts = item.relative.parts
        if len(parts) >= 3 and parts[0] == "packages":
            # Capture the nearest directory containing pubspec.yaml.
            if item.relative.name == "pubspec.yaml":
                packages.add(item.relative.parent.as_posix())
    return sorted(packages)


def architecture_rules() -> str:
    return """- Preserve the existing offline-first, zero-developer-paid-infrastructure design.
- Build feature slices in this order: Models -> Client -> Repository -> BLoC/Cubit -> UI.
- Reuse existing packages before creating duplicate clients, repositories, storage abstractions, widgets, or design tokens.
- Keep UI styling in `packages/app_ui`; do not introduce feature-local colors, spacing, typography, or button systems when an existing token/component fits.
- Treat anonymous use as a first-class path. Authentication must not become mandatory unless the requested feature explicitly requires it.
- Add user-facing strings through the existing localization system rather than hard-coded UI text.
- Keep error handling explicit across client, repository, state-management, and UI boundaries.
- Maintain ads and subscription behavior already wired into the starter kit. Use the existing purchase client/repository and subscription UI instead of adding a second billing stack.
- Firebase/Google Cloud is the primary notification architecture. `fcm_hub_client` is an optional outbound adapter, not a required core dependency.
- Do not add a developer-paid backend merely for convenience. Device networking is allowed when useful, but features should remain functional offline whenever their domain permits.
- Add or update tests beside the affected package/feature. Do not ship placeholder implementations, mock production data, TODO comments, or dead code.
- Before editing, identify the exact existing extension points and list the files that will change. Prefer the smallest coherent change that matches current conventions."""


def render_header(fmt: str, root: Path, included: int, skipped_budget: int, digest: str) -> str:
    stamp = dt.datetime.now(dt.timezone.utc).replace(microsecond=0).isoformat()
    title = "Flutter Starter Kit Source Handoff"
    if fmt == "md":
        return f"""# {title}

Generated: `{stamp}`  
Project root name: `{root.name}`  
Included source files: `{included}`  
Skipped by total-size budget: `{skipped_budget}`  
Handoff SHA-256 input digest: `{digest}`

## Purpose

This file gives an AI coding assistant enough project context to extend this Flutter starter kit without inventing a parallel architecture. The source snapshot is filtered to remove generated output, caches, binaries, common credentials, and other low-value material.

## Mandatory implementation rules

{architecture_rules()}
"""
    return f"""{title}
{'=' * len(title)}

Generated: {stamp}
Project root name: {root.name}
Included source files: {included}
Skipped by total-size budget: {skipped_budget}
Handoff SHA-256 input digest: {digest}

PURPOSE
-------
This file gives an AI coding assistant enough project context to extend this Flutter starter kit without inventing a parallel architecture. The source snapshot is filtered to remove generated output, caches, binaries, common credentials, and other low-value material.

MANDATORY IMPLEMENTATION RULES
------------------------------
{architecture_rules()}
"""


def fence_for(text: str) -> str:
    longest = max((len(m.group(0)) for m in re.finditer(r"`+", text)), default=0)
    return "`" * max(3, longest + 1)


def main() -> int:
    args = parse_args()
    root = args.root.expanduser().resolve()
    if not root.is_dir():
        print(f"error: project root does not exist or is not a directory: {root}", file=sys.stderr)
        return 2

    fmt = args.format
    if args.output is None:
        output = root / (DEFAULT_OUTPUT if fmt != "txt" else "flutter-starter-kit-source-handoff.txt")
    else:
        output = args.output.expanduser()
        if not output.is_absolute():
            output = root / output
        output = output.resolve()

    if fmt is None:
        fmt = "txt" if output.suffix.lower() == ".txt" else "md"
    if output.suffix.lower() not in {".md", ".txt"}:
        output = output.with_suffix(".txt" if fmt == "txt" else ".md")

    sources = collect_sources(root, args, output)
    selected: list[tuple[SourceFile, str]] = []
    used = 0
    skipped_budget = 0
    redactions = 0
    digest = hashlib.sha256()

    for item in sources:
        text = read_text(item.path)
        if text is None:
            continue
        encoded_size = len(text.encode("utf-8"))
        if used + encoded_size > args.max_total_bytes:
            skipped_budget += 1
            continue
        if not args.no_redact:
            text, count = redact_secrets(text)
            redactions += count
        used += encoded_size
        digest.update(item.relative.as_posix().encode("utf-8"))
        digest.update(b"\0")
        digest.update(text.encode("utf-8"))
        selected.append((item, text.rstrip()))

    selected_files = [item for item, _ in selected]
    packages = discover_packages(selected_files)
    parts = [render_header(fmt, root, len(selected), skipped_budget, digest.hexdigest())]

    if fmt == "md":
        parts.append("\n## Project map\n\n```text\n" + build_tree(selected_files) + "\n```\n")
        parts.append("\n## Local packages\n\n" + ("\n".join(f"- `{p}`" for p in packages) or "- None detected") + "\n")
        parts.append(f"\n## Safety notes\n\n- Inline secret-like values redacted: `{redactions}`\n- Generated Dart files, lock files, build output, caches, binaries, signing material, Firebase app credentials, and environment files are excluded by default.\n- Review the handoff before sharing it outside your development environment.\n")
        parts.append("\n## Source snapshot\n")
        for item, text in selected:
            language = LANGUAGE_BY_SUFFIX.get(item.relative.suffix.lower(), "text")
            fence = fence_for(text)
            parts.append(f"\n### `{item.relative.as_posix()}`\n\n{fence}{language}\n{text}\n{fence}\n")
    else:
        parts.append("\nPROJECT MAP\n-----------\n" + build_tree(selected_files) + "\n")
        parts.append("\nLOCAL PACKAGES\n--------------\n" + ("\n".join(f"- {p}" for p in packages) or "- None detected") + "\n")
        parts.append(f"\nSAFETY NOTES\n------------\n- Inline secret-like values redacted: {redactions}\n- Generated files, caches, binaries, signing material, Firebase app credentials, and environment files are excluded by default.\n- Review the handoff before external sharing.\n")
        parts.append("\nSOURCE SNAPSHOT\n---------------\n")
        for item, text in selected:
            marker = f"FILE: {item.relative.as_posix()}"
            parts.append(f"\n{'=' * len(marker)}\n{marker}\n{'=' * len(marker)}\n{text}\n")

    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text("\n".join(parts).rstrip() + "\n", encoding="utf-8", newline="\n")

    print(f"[HANDOFF GENERATED] {output}")
    print(f"files: {len(selected)}")
    print(f"source bytes: {used}")
    print(f"redactions: {redactions}")
    print(f"skipped by budget: {skipped_budget}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
