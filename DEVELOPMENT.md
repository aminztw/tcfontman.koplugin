# 開發與進階說明

本文件整理 `tcfontman.koplugin` 的技術架構、平台路徑、安全下載機制、字體清單維護與打包規範。  
一般使用者與安裝教學請回到 [`README.md`](README.md)。

---

## 1. 取得原始碼與本機檢查

### 取得原始碼

```bash
git clone https://github.com/aminztw/tcfontman.koplugin.git
```

> 若從 GitHub 頁面的 `<> Code → Download ZIP` 下載原始碼壓縮檔，解壓後須手動將 `tcfontman.koplugin-main` 改名為 `tcfontman.koplugin`；一般使用者建議直接下載 [Releases](https://github.com/aminztw/tcfontman.koplugin/releases/latest) 中的 `tcfontman.koplugin.zip`。

### 本機語法與清單檢查

修改 `.lua` 或 `fonts.json` 後，建議先執行以下檢查：

```bash
# LuaJIT 位元碼語法檢查（所有外掛模組）
for f in *.lua; do
  luajit -bl "$f" > /dev/null && echo "OK: $f"
done

# 驗證 fonts.json 格式、唯一 ID、純 ASCII 網址與 64 字元 SHA-256
python3 - <<'EOF'
import json, re
with open("fonts.json", encoding="utf-8") as f:
    data = json.load(f)
ids = [item["id"] for item in data["fonts"]]
assert len(ids) == len(set(ids)), "Duplicate font id!"
for item in data["fonts"]:
    entries = list((item.get("variants") or {}).values()) or [item]
    for e in entries:
        assert e["url"].isascii(), f"Non-ASCII URL: {e['url']}"
        assert re.fullmatch(r"[0-9a-f]{64}", e["sha256"]), f"Invalid SHA-256: {item['id']}"
print(f"OK: {len(ids)} fonts validated")
EOF
```

---

## 2. 平台偵測與字體存放路徑

外掛透過 `Device:isKindle()`、`Device:isKobo()`、`Device:isAndroid()` 自動偵測裝置，並支援在「原生系統共用模式」與「KOReader 專用隔離模式」間切換：

| 平台 | 原生系統共用模式 | KOReader 專用隔離模式 | 備註 |
| --- | --- | --- | --- |
| **Kindle** | `/mnt/us/fonts/`（預設） | `koreader/fonts/tc_downloader/` | 原生系統主要支援 AZW3 / KFX（不支援 MOBI 與 `.ttc`）；KOReader 已預設掃描 `/mnt/us/fonts/` |
| **Kobo** | `/mnt/onboard/fonts/`（預設） | `koreader/fonts/tc_downloader/` | 多字重遵循 `FontName-Regular / Medium` 慣例；原生書櫃（Nickel）需完整重開機 |
| **Android（預留）** | `/sdcard/fonts/` | `koreader/fonts/tc_downloader/`（預設） | Android 11+ 需開啟 KOReader 的「所有檔案存取權限」 |

外掛設定中的 **「查看字型目錄與掃描狀態」** 可即時確認目標路徑是否已被 KOReader `FontList` 納入掃描，避免重複存兩份字型檔。

---

## 3. 專案目錄結構與模組職責

```text
tcfontman.koplugin/
├── _meta.lua        # 外掛中繼資訊（顯示名稱：「繁中字型管理」）
├── fonts.json       # 獨立字型清單（來源、版本、大小、SHA-256、解壓規則、警告；支援遠端更新）
├── platform.lua     # 平台適配層（Kindle / Kobo / Android 偵測、目標目錄、KOReader 掃描路徑驗證）
├── catalog.lua      # 清單載入與驗證、TW/TC 變體解析、installed.json 原子寫入管理
├── mirror.lua       # 可選 HTTPS-only GitHub 鏡像策略與快速連線探測
├── progress.lua     # 即時下載進度輪詢與輕量可取消 E-Ink 狀態提示
├── downloader.lua   # 低記憶體串流下載、容量上限、PID 清理、SHA-256 校驗與 ZIP 防護解壓
├── ui.lua           # 新手友善高對比 E-Ink 卡片介面、試讀預覽詳情頁、白話說明與設定視窗
├── main.lua         # KOReader 單一主選單入口與安裝／設定互動流程
├── CHANGELOG.md     # 版本更新紀錄
├── DEVELOPMENT.md   # 本開發與進階說明文件
├── LICENSE          # GNU AGPLv3 開源授權條款
└── README.md        # 面向一般使用者的介紹與安裝說明
```

> **KOReader 模組載入慣例**：外掛內部模組一律透過 `dofile(plugin_dir .. "/xxx.lua")` 載入（不使用 `require`），避免受 KOReader `package.path` 差異影響。

---

## 4. 低記憶體安全下載與校驗機制

1. **磁碟空間預檢與低記憶體防護**：下載前以 `df -Pk` 檢查暫存與目標分割區剩餘空間；進入子行程前執行 `collectgarbage("collect")` 降低 `fork()` Copy-On-Write 記憶體峰值。
2. **即時進度與可取消子行程**：透過 `Trapper:dismissableRunInSubprocess` 執行下載，父行程每秒輪詢進度；支援觸控或按鍵取消（含防誤觸），取消時依 PID 檔終止殘留 `curl` / `wget` 子行程，避免孤兒行程。
3. **工具退回鏈與精準狀態碼**：優先 `curl`（`-w '%{http_code}'`、`--retry 2 --retry-delay 2`、`--max-filesize`）→ `GNU wget`（自動跳過通常缺乏 TLS 1.2/1.3 的 BusyBox `wget`）→ 內建 `ssl.https` / `socket.http`（含 `capped_sink` 容量上限）；HTTP 4xx 立即停止，不做無意義重試。
4. **HTTPS-only GitHub 鏡像（強制 SHA-256 守衛）**：僅允許 `https://` 鏡像前綴、白名單 GitHub 網域且具備合法 64 字元 SHA-256 雜湊值的項目啟用鏡像，防止遭竄改的鏡像替換字型檔。
5. **串流寫入與 SHA-256 校驗**：全程串流寫入 `koreader/cache/tcfontman/*.tmp`，以 64 KiB 分塊串流計算 SHA-256，避免吃爆 Kindle / Kobo 記憶體。
6. **ZIP 防護與篩選解壓**：優先使用 KOReader 內建 `ffi/archiver`（退回 `unzip -p`），並檢查條目數上限（5,000）、解壓總容量上限（256 MB）與相對路徑安全性，拒絕 `..` 與絕對路徑。
7. **檔頭檢查與原子寫入**：檢查 magic bytes 確認為合法 `.ttf` / `.otf`（拒絕 `.ttc` 與 HTML 錯誤頁）；寫入與複製檢查 `write` + `flush` + `close`，`installed.json` 與遠端快取清單採原子替換。
8. **覆蓋確認與暫存清理**：寫入目標目錄前偵測同名檔，提供覆蓋／跳過確認；結束後清理所有 `.tmp`、`.code`、`.err`、`.pid`、`.status` 與解壓暫存檔。

---

## 5. 新增或更新字體（`fonts.json` 維護規範）

### 格式與安全性原則
- **僅收單一 `.ttf` / `.otf`**：嚴格避開 `.ttc` / `.otc`，確保跨平台原生系統相容性。
- **官方固定版本來源**：優先使用 GitHub Releases 或固定 Tag 連結（避免指向會變動的 `main` 分支）。
- **純 ASCII 網址**：若路徑含中文字元，請預先進行百分比編碼（percent-encoding）。
- **完整 SHA-256**：必填 64 字元小寫十六進位雜湊值（可用 `shasum -a 256 <file>` 取得）。

### 常用欄位說明

| 欄位 | 說明 |
| --- | --- |
| `id` | 唯一英文識別碼（`snake_case`） |
| `name` | 外掛顯示名稱（建議含字重或版本） |
| `category` | 分類（如 `楷體`、`明體`、`黑體`、`圓體`、`注音字體` 等） |
| `repo` / `homepage` | 官方 GitHub `owner/repo` 與首頁網址 |
| `license` | 授權名稱（如 `SIL OFL 1.1`、`IPA Font License 1.0`） |
| `version` | 官方 Release 版本號或 Tag |
| `format` | `ttf`、`otf` 或 `zip`（若為 `zip`，另填 `font_format`） |
| `url` / `variants` | 單一版本直接填 `url`；雙版本（如 `-TW` / `-T`）使用 `variants` 並指定 `default_variant` |
| `download_size` / `installed_size` | 精確位元組數（bytes） |
| `sha256` | 下載檔（`.ttf` / `.otf` 或 `.zip`）的 64 字元小寫 SHA-256 |
| `target_filename` | 安裝後寫入目標目錄的單一檔名（禁止路徑分隔符與 `..`） |
| `extract_file` | 若 `format` 為 `zip`，指定欲擷取的單一字型檔名 |
| `license_extract_files` | 若壓縮包內含授權文字檔，填入檔名陣列以一併保留 |
| `description` / `warnings` | 詳情頁說明與注意事項陣列 |

### 同步更新 UI 輔助資訊（可選）
新增字體後，建議一併在 `ui.lua` 補上對應 `id` 的：
- `FONT_SUMMARIES`：一句話特色（建議 ≤ 17 字，確保 6 吋 Kindle 一頁能顯示 3 張卡片）
- `FONT_BADGES`：卡片定位徽章
- `FONT_RELATIONS`：「怎麼挑？」比較提示與同類 `peers` 提醒
- `FONT_LINEAGES`：字型血緣族譜說明

---

## 6. 字體血緣族譜與授權補充

想跨家族挑字、讓書櫃字體更有差異感，可參考以下血緣分類：

- **`Klee One` 家族**：芫荽、白鷺楷、888LXGW 文楷、注音芫荽、888Bopomofo 注音
- **`台灣全字庫正楷`（獨立血統）**：字嗨注音標楷（最貼近國小課本標楷）
- **`思源宋體` 家族**：繁媛明朝（`思源宋體 → 源樣明體 → 繁媛明朝`）
- **`思源黑體`／`小杉圓體` 家族**：繁媛黑體（思源黑體）、jf open 粉圓與注音粉圓（小杉圓體）、888Roundhand 圓體（兩者混血）
- **`瀨戶字體`（SetoFont）**：888cute 可愛體
- **`紅道字體`（Zen Kurenaido）**：888zen 禪體
- **`日本 IPAex／IPAmj 明朝`（獨立血統）**：霞鶩新緻宋＋
- **`100% 台灣原創鋼筆手寫`（獨立血統）**：辰宇落雁體

技術與授權補充：
- **授權**：清單中 14 款為 `SIL OFL 1.1`，**霞鶩新緻宋＋** 為 `IPA Font License 1.0`；若官方壓縮包內含授權文字檔，外掛會在安裝時一併自動擷取保留。
- **繁媛明朝／繁媛黑體**：`v2.100` 官方 OpenType 連字簡轉繁，外掛會自動從全字重壓縮包擷取 Medium 單一 `.ttf`。
- **888 系列**：來自 `tbdavid2019/fonts-TW`（`2026-11-15`），統一採用 OpenCC 1.4.2 `s2tw`。
- 所有下載網址、解壓規則、大小與 SHA-256 校驗值皆記錄於 [`fonts.json`](fonts.json)。

---

## 7. 打包 Release ZIP 規範

發布新版 GitHub Release 時，請將檔案打包在頂層 `tcfontman.koplugin/` 目錄下（讓使用者解壓免改名），並排除開發與系統雜檔：

- **包含檔案**：`_meta.lua`、`platform.lua`、`catalog.lua`、`mirror.lua`、`progress.lua`、`downloader.lua`、`ui.lua`、`main.lua`、`fonts.json`、`LICENSE`、`CHANGELOG.md`、`README.md`
- **排除項目**：`.git/`、`.gitignore`、`.DS_Store`、`__MACOSX`、`DEVELOPMENT.md`（維持閱讀器外掛目錄精簡）
- **自動化發布**：推送 `v*` tag 時會自動觸發 `.github/workflows/release.yml`，打包 `tcfontman.koplugin.zip`、`tcfontman.koplugin.zip.sha256` 與 `plugin-manifest.json` 並上傳至 GitHub Release。
