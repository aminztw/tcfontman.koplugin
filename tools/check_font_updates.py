#!/usr/bin/env python3
"""Check upstream sources for all fonts listed in tcfontman.koplugin/fonts.json."""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import pathlib
import re
import sys
import time
import urllib.error
import urllib.request

CNS_DATASET_URL = "https://data.gov.tw/dataset/5961"
CNS_RELEASE_TXT_URL = "https://data.cns11643.gov.tw/opendata/release.txt"
CNS_NEWS_URL = "https://www.cns11643.gov.tw/newsList.jsp?ID=1"
USER_AGENT = "tcfontman.koplugin-upstream-font-checker/1.0"

DEFAULT_CATALOG_PATH = pathlib.Path(__file__).resolve().parents[1] / "fonts.json"

CNS_FILE_VER_RE = re.compile(
    r"檔案名稱：(Fonts_(?:Sung|Kai)\.zip)\s*\r?\n\s*版本：(\d{8})"
)
CNS_TOP_UPDATE_RE = re.compile(
    r"更新日期：(\d{4}-\d{2}-\d{2})(?:\(最新\))?\s*\r?\n更新項目：\s*\r?\n(.*?)(?:\r?\n詳細資料請參考|\r?\n-{5,}|\Z)",
    re.S,
)
ROC_VERSION_RE = re.compile(r"^(\d{3})(\d{2})")


def _strip_bom(text: str) -> str:
    return text.lstrip("\ufeff")


def fetch_text(
    url: str,
    headers: dict[str, str] | None = None,
    timeout: int = 25,
    retries: int = 2,
) -> str:
    req_headers = {"User-Agent": USER_AGENT}
    if headers:
        req_headers.update(headers)
    last_exc: BaseException | None = None
    for attempt in range(retries + 1):
        req = urllib.request.Request(url, headers=req_headers)
        try:
            with urllib.request.urlopen(req, timeout=timeout) as resp:
                charset = resp.headers.get_content_charset() or "utf-8"
                return resp.read().decode(charset, errors="replace")
        except urllib.error.HTTPError as exc:
            if exc.code in (403, 404, 422):
                raise
            last_exc = exc
        except (urllib.error.URLError, TimeoutError, OSError) as exc:
            last_exc = exc
        if attempt < retries:
            time.sleep(2**attempt)
    raise RuntimeError(f"Failed to fetch {url} after {retries + 1} attempts: {last_exc}")


def fetch_github_latest(repo: str, token: str | None = None) -> dict[str, str]:
    headers = {"Accept": "application/vnd.github+json"}
    if token:
        headers["Authorization"] = f"Bearer {token}"

    rel_url = f"https://api.github.com/repos/{repo}/releases/latest"
    try:
        data = json.loads(fetch_text(rel_url, headers=headers))
        tag = str(data.get("tag_name", "")).strip()
        if not tag:
            raise ValueError(f"Empty tag_name in latest release for {repo}")
        published_raw = str(data.get("published_at") or "")
        return {
            "version": tag,
            "published": published_raw[:10] if len(published_raw) >= 10 else "",
            "url": str(data.get("html_url") or f"https://github.com/{repo}/releases"),
        }
    except urllib.error.HTTPError as exc:
        if exc.code != 404:
            raise

    tags_url = f"https://api.github.com/repos/{repo}/tags?per_page=1"
    tags = json.loads(fetch_text(tags_url, headers=headers))
    if not isinstance(tags, list) or not tags:
        raise ValueError(f"No releases or tags found for {repo}")
    tag = str(tags[0].get("name", "")).strip()
    if not tag:
        raise ValueError(f"Empty tag name for {repo}")
    return {
        "version": tag,
        "published": "",
        "url": f"https://github.com/{repo}/tags",
    }


def parse_cns11643_release_txt(text: str) -> dict[str, object]:
    cleaned = _strip_bom(text)
    versions: dict[str, str] = {}
    for filename, ver in CNS_FILE_VER_RE.findall(cleaned):
        versions[filename] = ver
    if "Fonts_Sung.zip" not in versions or "Fonts_Kai.zip" not in versions:
        raise ValueError("Could not parse Fonts_Sung.zip / Fonts_Kai.zip versions from CNS 11643 release.txt")

    latest_date = ""
    notes = ""
    match = CNS_TOP_UPDATE_RE.search(cleaned)
    if match:
        latest_date = match.group(1)
        lines = [line.strip() for line in match.group(2).splitlines() if line.strip()]
        notes = "\n".join(lines[:10])
    return {
        "versions": versions,
        "latest_date": latest_date,
        "notes": notes,
    }


def compare_cns_version(font: dict, upstream_ver: str) -> tuple[bool, str]:
    cur_upstream = str(font.get("upstream_version") or "").strip()
    if cur_upstream:
        return (cur_upstream != upstream_ver), cur_upstream

    cur_ver = str(font.get("version") or "").strip()
    roc_match = ROC_VERSION_RE.match(cur_ver)
    if roc_match:
        greg_year = int(roc_match.group(1)) + 1911
        month = roc_match.group(2)
        cur_ym = f"{greg_year:04d}{month}"
        return (upstream_ver[:6] > cur_ym), cur_ver
    return (cur_ver != upstream_ver), cur_ver


def is_cns_font(font: dict) -> bool:
    return (
        font.get("homepage") == CNS_DATASET_URL
        or str(font.get("id") or "").startswith("cns_")
    )


def _cns_zip_name_for_font(font: dict) -> str:
    fid = str(font.get("id") or "").lower()
    if "kai" in fid:
        return "Fonts_Kai.zip"
    return "Fonts_Sung.zip"


def check_catalog(
    catalog: dict,
    token: str | None = None,
    github_fetcher=None,
    cns_fetcher=None,
) -> dict[str, object]:
    fonts = catalog.get("fonts", [])
    gh_fetch = github_fetcher or (lambda repo: fetch_github_latest(repo, token=token))
    cns_fetch = cns_fetcher or (lambda: parse_cns11643_release_txt(fetch_text(CNS_RELEASE_TXT_URL)))

    gh_groups: dict[str, list[dict]] = {}
    gh_order: list[str] = []
    cns_fonts: list[dict] = []

    for font in fonts:
        if is_cns_font(font):
            cns_fonts.append(font)
            continue
        repo = str(font.get("repo") or "").strip()
        if not repo:
            continue
        if repo not in gh_groups:
            gh_groups[repo] = []
            gh_order.append(repo)
        gh_groups[repo].append(font)

    rows: list[dict[str, object]] = []
    errors: list[dict[str, str]] = []
    updates: list[dict[str, object]] = []

    for repo in gh_order:
        group = gh_groups[repo]
        font_names = [str(f.get("id") or f.get("name")) for f in group]
        cur_versions = sorted({str(f.get("version") or "").strip() for f in group})
        cur_display = ", ".join(cur_versions)
        try:
            latest = gh_fetch(repo)
            up_ver = str(latest["version"]).strip()
            published = str(latest.get("published") or "")
            url = str(latest.get("url") or f"https://github.com/{repo}/releases")
            changed = any(str(f.get("version") or "").strip() != up_ver for f in group)
            row = {
                "source": repo,
                "kind": "github",
                "fonts": font_names,
                "current": cur_display,
                "upstream": up_ver,
                "published": published,
                "url": url,
                "status": "update_available" if changed else "up_to_date",
                "changed": changed,
                "notes": "",
            }
            rows.append(row)
            if changed:
                updates.append(row)
        except Exception as exc:
            msg = str(exc)
            errors.append({"source": repo, "error": msg})
            rows.append(
                {
                    "source": repo,
                    "kind": "github",
                    "fonts": font_names,
                    "current": cur_display,
                    "upstream": "",
                    "published": "",
                    "url": f"https://github.com/{repo}/releases",
                    "status": "error",
                    "changed": False,
                    "notes": msg,
                }
            )

    if cns_fonts:
        try:
            cns_info = cns_fetch()
            cns_versions = cns_info["versions"]
            cns_date = str(cns_info.get("latest_date") or "")
            cns_notes = str(cns_info.get("notes") or "")
            for font in cns_fonts:
                zip_name = _cns_zip_name_for_font(font)
                up_ver = str(cns_versions[zip_name])
                changed, cur_display = compare_cns_version(font, up_ver)
                row = {
                    "source": f"CNS11643 ({zip_name})",
                    "kind": "cns11643",
                    "fonts": [str(font.get("id") or font.get("name"))],
                    "current": cur_display,
                    "upstream": up_ver,
                    "published": cns_date,
                    "url": CNS_DATASET_URL,
                    "status": "update_available" if changed else "up_to_date",
                    "changed": changed,
                    "notes": cns_notes if changed else "",
                }
                rows.append(row)
                if changed:
                    updates.append(row)
        except Exception as exc:
            msg = str(exc)
            errors.append({"source": "CNS11643", "error": msg})
            rows.append(
                {
                    "source": "CNS11643 (release.txt)",
                    "kind": "cns11643",
                    "fonts": [str(f.get("id") or f.get("name")) for f in cns_fonts],
                    "current": ", ".join(
                        sorted({str(f.get("upstream_version") or f.get("version") or "") for f in cns_fonts})
                    ),
                    "upstream": "",
                    "published": "",
                    "url": CNS_DATASET_URL,
                    "status": "error",
                    "changed": False,
                    "notes": msg,
                }
            )

    sig_payload = json.dumps(
        sorted((str(u["source"]), str(u["upstream"])) for u in updates),
        ensure_ascii=False,
    ).encode("utf-8")
    signature = hashlib.sha256(sig_payload).hexdigest()[:12] if updates else ""

    return {
        "changed": bool(updates),
        "update_count": len(updates),
        "signature": signature,
        "updates": updates,
        "errors": errors,
        "rows": rows,
    }


def format_summary_markdown(result: dict[str, object]) -> str:
    changed = bool(result["changed"])
    rows = result["rows"]
    updates = result["updates"]
    errors = result["errors"]

    lines = [
        "### Upstream Font Update Check (`tcfontman.koplugin`)",
        "",
        f"- Updates available: **{'Yes' if changed else 'No'}** ({len(updates)} source(s))",
    ]
    if errors:
        lines.append(f"- Check warnings: **{len(errors)}** source(s) failed")
    lines.extend(
        [
            "",
            "| Source | Catalog Fonts | Current | Upstream | Published | Status |",
            "| --- | --- | --- | --- | --- | --- |",
        ]
    )
    for row in rows:
        status = row["status"]
        if status == "update_available":
            label = "Update available"
        elif status == "up_to_date":
            label = "Up to date"
        else:
            label = "Check failed"
        fonts_text = ", ".join(f"`{fid}`" for fid in row["fonts"])
        up_text = f"`{row['upstream']}`" if row["upstream"] else "—"
        pub_text = row["published"] or "—"
        lines.append(
            f"| [`{row['source']}`]({row['url']}) | {fonts_text} | `{row['current']}` | {up_text} | {pub_text} | {label} |"
        )

    if updates:
        lines.extend(["", "#### Actionable Updates", ""])
        for u in updates:
            lines.append(
                f"- **{u['source']}**: `{u['current']}` → `{u['upstream']}` ({u['url']})"
            )
            if u.get("notes"):
                for note_line in str(u["notes"]).splitlines():
                    lines.append(f"  - {note_line}")
        lines.extend(
            [
                "",
                "#### Update Checklist",
                "",
                "- Verify new asset download URL, `download_size`, `installed_size`, and `sha256`.",
                "- For CNS 11643, update mirror release assets (if applicable) and bump `version` + `upstream_version`.",
                "- Update `fonts.json` (`catalog_version`, `updated_at`) and run `luajit test.lua`.",
            ]
        )

    if errors:
        lines.extend(["", "#### Check Warnings", ""])
        for err in errors:
            lines.append(f"- `{err['source']}`: {err['error']}")

    return "\n".join(lines) + "\n"


def write_github_output(path: pathlib.Path, result: dict[str, object], summary: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    safe_summary = "\n".join(
        line + " " if line.strip() == "EOF" else line
        for line in summary.rstrip("\n").splitlines()
    )
    payload = (
        f"changed={'true' if result['changed'] else 'false'}\n"
        f"update_count={result['update_count']}\n"
        f"signature={result['signature']}\n"
        f"summary<<EOF\n{safe_summary}\nEOF\n"
    )
    with path.open("a", encoding="utf-8") as fh:
        fh.write(payload)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--catalog-file",
        type=pathlib.Path,
        default=DEFAULT_CATALOG_PATH,
        help="Path to fonts.json.",
    )
    parser.add_argument(
        "--summary-out",
        type=pathlib.Path,
        help="Write Markdown summary report to this path.",
    )
    parser.add_argument(
        "--json-out",
        type=pathlib.Path,
        help="Write machine-readable JSON result to this path.",
    )
    parser.add_argument(
        "--github-output",
        type=pathlib.Path,
        help="Append changed/update_count/signature/summary outputs for GitHub Actions.",
    )
    parser.add_argument(
        "--fail-on-error",
        action="store_true",
        help="Exit non-zero if any upstream source check fails.",
    )
    args = parser.parse_args()

    catalog = json.loads(args.catalog_file.read_text(encoding="utf-8"))
    token = os.environ.get("GH_TOKEN") or os.environ.get("GITHUB_TOKEN") or None
    result = check_catalog(catalog, token=token)
    summary = format_summary_markdown(result)

    if args.summary_out is not None:
        args.summary_out.parent.mkdir(parents=True, exist_ok=True)
        args.summary_out.write_text(summary, encoding="utf-8")

    if args.json_out is not None:
        args.json_out.parent.mkdir(parents=True, exist_ok=True)
        args.json_out.write_text(
            json.dumps(result, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
        )

    if args.github_output is not None:
        write_github_output(args.github_output, result, summary)

    sys.stdout.write(summary)

    total_rows = len(result["rows"])
    total_errors = len(result["errors"])
    if total_rows > 0 and total_errors == total_rows:
        return 1
    if args.fail_on_error and total_errors > 0:
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
