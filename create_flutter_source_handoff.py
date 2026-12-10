"""Create a readable Flutter/Dart source handoff for AI context.

Run this script from the Flutter application repository root.

Included:
- Every pubspec.yaml in the repository, including custom packages
- Dart source files under lib/, test/, integration_test/, and tool/
- Dart source files in nested custom packages

Excluded:
- Android, iOS, web, desktop platform folders
- Build outputs, caches, IDE metadata, generated handoff files
- Lockfiles, assets, binaries, environment files, signing files, and credentials
"""

from __future__ import annotations

import argparse
import hashlib
from datetime import UTC, datetime
from pathlib import Path

DEFAULT_OUTPUT_NAME = "flutter-starter-kit-readable-source-handoff.md"

EXCLUDED_DIRECTORIES = {
    ".dart_tool",
    ".git",
    ".idea",
    ".vscode",
    "android",
    "build",
    "coverage",
    "dist",
    "ios",
    "linux",
    "macos",
    "node_modules",
    "windows",
    "web",
    'tool',
}

# Dart files are included only when they live below one of these source roots.
# This covers the main app and recursively discovered custom packages.
ALLOWED_DART_SOURCE_DIRECTORIES = {
    "lib",
    "test",
    "integration_test",
    "bin",
    "example",
}

SENSITIVE_FILE_NAMES = {
    "firebase_options.dart",
}

SENSITIVE_NAME_FRAGMENTS = (
    "credential",
    "keystore",
    "secret",
    "service_account",
    "service-account",
)


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Create a readable AI context handoff for a Flutter repository."
    )
    parser.add_argument(
        "--output",
        default=DEFAULT_OUTPUT_NAME,
        help=f"Output Markdown filename (default: {DEFAULT_OUTPUT_NAME}).",
    )
    parser.add_argument(
        "--include-generated",
        action="store_true",
        help="Include generated Dart files such as *.g.dart and *.freezed.dart.",
    )
    parser.add_argument(
        "--include-tests",
        action=argparse.BooleanOptionalAction,
        default=True,
        help="Include test and integration_test Dart files (default: true).",
    )
    return parser.parse_args()


def is_excluded_path(relative: Path) -> bool:
    return any(part in EXCLUDED_DIRECTORIES for part in relative.parts)


def is_generated_dart(path: Path) -> bool:
    name = path.name
    return (
        name.endswith(".g.dart")
        or name.endswith(".freezed.dart")
        or name.endswith(".gen.dart")
        or name.endswith(".mocks.dart")
        or name in {
            "app_localizations.dart",
            "app_localizations_en.dart",
            "generated_plugin_registrant.dart",
        }
        or "generated" in path.parts
    )


def looks_sensitive(path: Path) -> bool:
    lowered = path.name.lower()
    return (
        lowered in SENSITIVE_FILE_NAMES
        or any(fragment in lowered for fragment in SENSITIVE_NAME_FRAGMENTS)
    )


def belongs_to_source_tree(relative: Path) -> bool:
    return any(part in ALLOWED_DART_SOURCE_DIRECTORIES for part in relative.parts[:-1])


def should_include(
    root: Path,
    path: Path,
    output_name: str,
    include_generated: bool,
    include_tests: bool,
) -> bool:
    if not path.is_file():
        return False

    relative = path.relative_to(root)
    if is_excluded_path(relative):
        return False
    if path.name == output_name or looks_sensitive(relative):
        return False

    if path.name == "pubspec.yaml":
        return True

    if path.suffix.lower() != ".dart":
        return False
    if not belongs_to_source_tree(relative):
        return False
    if not include_tests and any(
        part in {"test", "integration_test"} for part in relative.parts
    ):
        return False
    if not include_generated and is_generated_dart(relative):
        return False

    return True


def longest_backtick_run(text: str) -> int:
    longest = 0
    current = 0
    for character in text:
        if character == "`":
            current += 1
            longest = max(longest, current)
        else:
            current = 0
    return longest


def read_text(path: Path) -> str:
    try:
        return path.read_text(encoding="utf-8")
    except UnicodeDecodeError:
        return path.read_text(encoding="utf-8", errors="replace")


def render_file(root: Path, path: Path) -> str:
    relative = path.relative_to(root).as_posix()
    content = read_text(path)
    fence = "`" * max(3, longest_backtick_run(content) + 1)
    language = "yaml" if path.name == "pubspec.yaml" else "dart"
    trailing_newline = "" if content.endswith("\n") else "\n"
    return (
        f"\n\n## FILE: {relative}\n\n"
        f"{fence}{language}\n"
        f"{content}{trailing_newline}"
        f"{fence}\n"
    )


def package_name(pubspec: Path) -> str:
    for line in read_text(pubspec).splitlines():
        stripped = line.strip()
        if stripped.startswith("name:"):
            return stripped.partition(":")[2].strip().strip("'\"") or pubspec.parent.name
    return pubspec.parent.name


def main() -> None:
    args = parse_args()
    root = Path.cwd().resolve()
    root_pubspec = root / "pubspec.yaml"

    if not root_pubspec.is_file():
        raise SystemExit(
            "Run this script from the Flutter repository root. "
            "The root pubspec.yaml was not found."
        )

    output_path = Path(args.output)
    if output_path.is_absolute() or output_path.parent != Path("."):
        raise SystemExit("--output must be a filename written in the repository root.")
    if output_path.suffix.lower() != ".md":
        raise SystemExit("--output must use the .md extension.")

    files = tuple(
        sorted(
            (
                path
                for path in root.rglob("*")
                if should_include(
                    root,
                    path,
                    output_path.name,
                    args.include_generated,
                    args.include_tests,
                )
            ),
            key=lambda path: path.relative_to(root).as_posix().lower(),
        )
    )

    if not files:
        raise SystemExit("No eligible pubspec.yaml or Dart files were discovered.")

    pubspecs = tuple(path for path in files if path.name == "pubspec.yaml")
    dart_files = tuple(path for path in files if path.suffix.lower() == ".dart")
    packages = tuple(
        sorted(
            (
                (package_name(path), path.parent.relative_to(root).as_posix() or ".")
                for path in pubspecs
            ),
            key=lambda item: item[1].lower(),
        )
    )

    inventory = "\n".join(
        f"- `{path.relative_to(root).as_posix()}`" for path in files
    )
    package_inventory = "\n".join(
        f"- `{name}` at `{location}`" for name, location in packages
    )

    generated_policy = "included" if args.include_generated else "excluded"
    test_policy = "included" if args.include_tests else "excluded"
    created = datetime.now(UTC).isoformat()

    header = f"""# Flutter Starter Kit Readable Source Handoff

Created: {created}
Repository root: {root.name}
Packages discovered: {len(pubspecs)}
Dart files included: {len(dart_files)}
Total files included: {len(files)}
Generated Dart files: {generated_policy}
Tests: {test_policy}

This document contains the actual readable contents of the Flutter application
and its custom Dart/Flutter packages. It is intended to provide an AI assistant
with implementation context without including platform boilerplate or binaries.

Included:
- Root and nested `pubspec.yaml` files
- Dart files from source, tests, integration tests, tools, examples, and bins
- Custom packages nested anywhere in the repository

Excluded:
- Android, iOS, web, Windows, macOS, and Linux platform directories
- `.dart_tool`, build outputs, coverage, Git, and IDE metadata
- Assets, lockfiles, binaries, environment files, and signing material
- Known generated Dart files unless `--include-generated` was supplied
- `firebase_options.dart` and suspiciously named credential/secret files

> Important: Review this handoff before sharing it. Source code can still contain
> hard-coded tokens or private URLs that cannot be detected reliably by filename.

## Package inventory

{package_inventory}

## File inventory

{inventory}
"""

    body = "".join(render_file(root, path) for path in files)
    destination = root / output_path.name
    destination.write_text(header + body, encoding="utf-8", newline="\n")

    digest = hashlib.sha256(destination.read_bytes()).hexdigest()
    print("Created Flutter source handoff successfully.")
    print(f"Path: {destination}")
    print(f"Packages: {len(pubspecs)}")
    print(f"Dart files: {len(dart_files)}")
    print(f"Total files: {len(files)}")
    print(f"Size: {destination.stat().st_size} bytes")
    print(f"SHA-256: {digest}")
    print("The output contains readable source code, not Base64.")


if __name__ == "__main__":
    main()
