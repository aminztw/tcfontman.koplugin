#!/usr/bin/env python3
"""Offline unit tests for tools/check_font_updates.py."""

from __future__ import annotations

import json
import pathlib
import sys
import tempfile
import unittest

TOOLS_DIR = pathlib.Path(__file__).resolve().parent
REPO_ROOT = TOOLS_DIR.parent
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

import check_font_updates

SAMPLE_CNS_RELEASE_TXT = """\ufeff================================================================================
@檔案說明：

1.檔案名稱：release.txt
  版本：20261228
  下載路徑：https://data.cns11643.gov.tw/opendata/release.txt

2.檔案名稱：Fonts_Kai.zip
  版本：20261228
  下載路徑：https://data.cns11643.gov.tw/opendata/Fonts_Kai.zip

3.檔案名稱：Fonts_Sung.zip
  版本：20261228
  下載路徑：https://data.cns11643.gov.tw/opendata/Fonts_Sung.zip

================================================================================
@更新日誌：
--------------------------------------------------------------------------------
更新日期：2026-12-28(最新)
更新項目：
1.修正字形：
 (1)正宋體 TW-Sung-Ext-B.ttf 修正 9 字。
 (2)正楷體 TW-Kai.ttf 修正 79 字。

詳細資料請參考
https://www.cns11643.gov.tw/newsList.jsp?ID=1&ID2=277
"""


class CheckFontUpdatesTests(unittest.TestCase):
    def setUp(self) -> None:
        self.catalog = json.loads((REPO_ROOT / "fonts.json").read_text(encoding="utf-8"))

    def _build_matching_gh_map(self) -> dict[str, dict[str, str]]:
        mapping: dict[str, dict[str, str]] = {}
        for font in self.catalog["fonts"]:
            if check_font_updates.is_cns_font(font):
                continue
            repo = font["repo"]
            mapping[repo] = {
                "version": font["version"],
                "published": "2026-12-01",
                "url": f"https://github.com/{repo}/releases/tag/{font['version']}",
            }
        return mapping

    def test_parse_cns11643_release_txt(self) -> None:
        parsed = check_font_updates.parse_cns11643_release_txt(SAMPLE_CNS_RELEASE_TXT)
        self.assertEqual(parsed["versions"]["Fonts_Sung.zip"], "20261228")
        self.assertEqual(parsed["versions"]["Fonts_Kai.zip"], "20261228")
        self.assertEqual(parsed["latest_date"], "2026-12-28")
        self.assertIn("TW-Sung-Ext-B.ttf", parsed["notes"])

        with self.assertRaises(ValueError):
            check_font_updates.parse_cns11643_release_txt("empty invalid payload")

    def test_compare_cns_version(self) -> None:
        changed, cur = check_font_updates.compare_cns_version(
            {"version": "11512.1", "upstream_version": "20261228"},
            "20261228",
        )
        self.assertFalse(changed)
        self.assertEqual(cur, "20261228")

        changed_new, _ = check_font_updates.compare_cns_version(
            {"version": "11512.1", "upstream_version": "20261228"},
            "20270201",
        )
        self.assertTrue(changed_new)

        # ROC fallback when upstream_version is omitted
        fb_same, fb_cur = check_font_updates.compare_cns_version(
            {"version": "11512.1"},
            "20261228",
        )
        self.assertFalse(fb_same)
        self.assertEqual(fb_cur, "11512.1")

        fb_newer, _ = check_font_updates.compare_cns_version(
            {"version": "11512.1"},
            "20270201",
        )
        self.assertTrue(fb_newer)

    def test_check_catalog_all_up_to_date(self) -> None:
        gh_map = self._build_matching_gh_map()
        calls: list[str] = []

        def fake_gh(repo: str) -> dict[str, str]:
            calls.append(repo)
            return gh_map[repo]

        def fake_cns() -> dict[str, object]:
            return check_font_updates.parse_cns11643_release_txt(SAMPLE_CNS_RELEASE_TXT)

        result = check_font_updates.check_catalog(
            self.catalog,
            github_fetcher=fake_gh,
            cns_fetcher=fake_cns,
        )
        self.assertFalse(result["changed"])
        self.assertEqual(result["update_count"], 0)
        self.assertEqual(result["errors"], [])
        self.assertEqual(result["signature"], "")
        # Each GitHub repo is queried exactly once despite shared repos (bpmfvs, fonts-TW).
        self.assertEqual(len(calls), len(set(calls)))
        self.assertEqual(len(calls), 10)
        self.assertEqual(len(result["rows"]), 12)

        md = check_font_updates.format_summary_markdown(result)
        self.assertIn("Updates available: **No**", md)
        self.assertIn("Up to date", md)

    def test_check_catalog_detects_updates_and_tolerates_partial_error(self) -> None:
        gh_map = self._build_matching_gh_map()
        gh_map["ButTaiwan/iansui"] = {
            "version": "v1.030",
            "published": "2027-01-15",
            "url": "https://github.com/ButTaiwan/iansui/releases/tag/v1.030",
        }

        def fake_gh(repo: str) -> dict[str, str]:
            if repo == "lxgw/LxgwNeoZhiSong":
                raise RuntimeError("HTTP 503")
            return gh_map[repo]

        def fake_cns() -> dict[str, object]:
            return {
                "versions": {"Fonts_Sung.zip": "20270128", "Fonts_Kai.zip": "20261228"},
                "latest_date": "2027-01-28",
                "notes": "1.修正字形：TW-Sung.ttf 修正 5 字。",
            }

        result = check_font_updates.check_catalog(
            self.catalog,
            github_fetcher=fake_gh,
            cns_fetcher=fake_cns,
        )
        self.assertTrue(result["changed"])
        self.assertEqual(result["update_count"], 2)
        self.assertEqual(len(result["signature"]), 12)
        self.assertEqual(len(result["errors"]), 1)

        md = check_font_updates.format_summary_markdown(result)
        self.assertIn("Updates available: **Yes** (2 source(s))", md)
        self.assertIn("v1.030", md)
        self.assertIn("20270128", md)
        self.assertIn("Check Warnings", md)
        self.assertIn("HTTP 503", md)

        with tempfile.TemporaryDirectory() as tmpdir:
            out_path = pathlib.Path(tmpdir) / "gh_output.txt"
            check_font_updates.write_github_output(out_path, result, md)
            gh_text = out_path.read_text(encoding="utf-8")
            self.assertIn("changed=true\n", gh_text)
            self.assertIn("update_count=2\n", gh_text)
            self.assertIn(f"signature={result['signature']}\n", gh_text)
            self.assertIn("summary<<EOF\n", gh_text)


if __name__ == "__main__":
    unittest.main()
