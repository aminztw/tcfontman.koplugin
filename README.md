# tcfontman.koplugin — 繁中字型管理

專為 KOReader 打造的繁體中文開源字型下載與管理外掛。**外掛本體不包含任何字型二進位檔**，亦不修改字型內部 `name` 表或字重，所有字型皆從官方 GitHub 來源串流下載、校驗 SHA-256 後再安裝。

- **第一階段目標平台**：Kindle 與 Kobo（KOReader）
- **第二階段預留平台**：Android（HyRead Gaze Pro XC、文石 BOOX 等）
- **格式策略**：僅安裝單一 `.ttf` / `.otf`，嚴格避開 `.ttc` / `.otc` 以確保跨平台原生系統相容性

---

## 目錄結構與模組職責

```text
tcfontman.koplugin/
├── _meta.lua        # 外掛中繼資訊（顯示名稱：「繁中字型管理」）
├── fonts.json       # 獨立字型清單（來源、版本、大小、SHA-256、解壓規則、警告；支援遠端更新）
├── platform.lua     # 平台適配層（Kindle / Kobo / Android 偵測、目標目錄、KOReader 掃描路徑驗證）
├── catalog.lua      # 清單載入與驗證（含路徑安全檢查）、TW/TC 變體解析、installed.json 原子寫入管理
├── mirror.lua       # 可選 HTTPS-only GitHub 鏡像策略（強制 SHA-256 守衛）與快速連線探測
├── progress.lua     # 即時下載進度輪詢與輕量可取消 E-Ink 狀態提示（支援觸控與按鍵）
├── downloader.lua   # 低記憶體串流下載（curl/GNU wget/LuaSec）、容量上限、PID 清理、SHA-256 校驗、ZIP 炸彈防護與解壓
├── ui.lua           # 新手友善高對比 E-Ink 卡片式主畫面、即時試讀預覽詳情頁、白話說明與設定視窗
├── main.lua         # KOReader 單一主選單入口與安裝／設定互動流程
└── README.md        # 本說明文件
```

---

## 平台支援與存放策略

外掛會自動透過 `Device:isKindle()`、`Device:isKobo()`、`Device:isAndroid()` 偵測平台，並提供兩種安裝位置切換：

| 平台 | 原生系統共用模式 | KOReader 專用隔離模式 | 備註 |
| --- | --- | --- | --- |
| **Kindle** | `/mnt/us/fonts/`（預設） | `koreader/fonts/tc_downloader/` | 原生系統主要在 **AZW3 / KFX** 支援自訂字型（不支援舊版 MOBI 與 `.ttc`）；KOReader 已預設掃描 `/mnt/us/fonts/` |
| **Kobo** | `/mnt/onboard/fonts/`（預設） | `koreader/fonts/tc_downloader/` | 多字重遵循 `FontName-Regular / Medium` 命名慣例；KOReader 已預設掃描 `/mnt/onboard/fonts/`；**原生書櫃（Nickel）需完整重開機** |
| **Android（預留）** | `/sdcard/fonts/` | `koreader/fonts/tc_downloader/`（預設） | HyRead Gaze Pro XC 與 BOOX NeoReader 皆讀取此目錄；Android 11+ 需開啟 KOReader 的「所有檔案存取權限」 |

外掛選單中的 **「查看字型目錄與掃描狀態」** 可即時確認目標目錄是否已被 KOReader `FontList` 納入掃描路徑，避免重複儲存兩份字型。

---

## 精選 15 款字體清單（已核對官方 GitHub，6 吋 Kindle 剛好 5 整頁）

| # | 字型名稱 | Repo / 版本 | 格式 | 授權 | 實際下載連結與檔名 | 大小 / SHA-256 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 白鷺楷（Medium） | `huthief/BailuKai` `20261012` | `.ttf`（簡轉繁 `-TW` / `-T`） | SIL OFL 1.1 | `.../releases/download/20261012/BailuKai-Medium-{TW,T}.ttf` | TW 9.7 MB (`abd8d945...3942`) / T 14.1 MB (`69e14b7a...d78f`) |
| 2 | 芫荽（Regular） | `ButTaiwan/iansui` `v1.020` | `.zip` → `.ttf` | SIL OFL 1.1 | `.../releases/download/v1.020/iansui.zip`（只取 `Iansui-Regular.ttf`＋`OFL.txt`） | 4.6 MB（解壓 9.0 MB） / `28d58aef...48a6` |
| 3 | 繁媛明朝（Medium） | `ayaka14732/FanWunMing` `v2.100` | `.zip` → `.ttf`（簡轉繁 `-TW` / 標準） | SIL OFL 1.1 | `.../releases/download/v2.100/FanWunMing{-TW,}.zip`（只取 Medium 單一 `.ttf`＋`LICENSE`） | TW 27.2 MB（解壓 6.7 MB） / 標準 27.3 MB（解壓 6.7 MB） |
| 4 | 繁媛黑體（Medium） | `ayaka14732/FanWunHak` `v2.100` | `.zip` → `.ttf`（簡轉繁 `-TW` / 標準） | SIL OFL 1.1 | `.../releases/download/v2.100/FanWunHak{-TW,}.zip`（只取 Medium 單一 `.ttf`＋`LICENSE`） | TW 20.7 MB（解壓 5.0 MB） / 標準 20.8 MB（解壓 5.0 MB） |
| 5 | jf open 粉圓（v2.1） | `justfont/open-huninn-font` `v2.1` | `.ttf` | SIL OFL 1.1 | `.../releases/download/v2.1/jf-openhuninn-2.1.ttf` | 4.7 MB / `9d5bf493...c825` |
| 6 | 注音芫荽（BpmfIansui） | `ButTaiwan/bpmfvs` `v1.500` | `.zip` → `.ttf` | SIL OFL 1.1 | `.../releases/download/v1.500/BpmfIansui.zip`（只取 `BpmfIansui-Regular.ttf`＋授權檔） | 3.6 MB（解壓 7.1 MB） / `5389a80b...24a6` |
| 7 | 888Roundhand 圓體（Medium） | `tbdavid2019/fonts-TW` `2026-11-15` | `.ttf`（簡轉繁 `s2tw`） | SIL OFL 1.1 | `.../2026-11-15/888Roundhand圓體/888Roundhand-Medium_TC.ttf` | 8.3 MB / `eaf93f7a...a8f1` |
| 8 | 888cute 可愛體（Regular） | `tbdavid2019/fonts-TW` `2026-11-15` | `.ttf`（簡轉繁 `s2tw`） | SIL OFL 1.1 | `.../2026-11-15/888cute可愛體/888cuteFont-Regular_TC.ttf` | 8.2 MB / `510b7ad8...bb9d` |
| 9 | 888zen 禪體（Regular） | `tbdavid2019/fonts-TW` `2026-11-15` | `.ttf`（簡轉繁 `s2tw`） | SIL OFL 1.1 | `.../2026-11-15/888zen禪體/888zen-Regular_TC.ttf` | 8.1 MB / `53c37de5...b5b0` |
| 10 | 888Bopomofo 注音（Regular） | `tbdavid2019/fonts-TW` `2026-11-15` | `.ttf`（簡轉繁 `s2tw`） | SIL OFL 1.1 | `.../2026-11-15/888Bopomofo注音/888Bopomofo-Regular_TC.ttf` | 9.1 MB / `5b054e83...e252` |
| 11 | 888LXGW 文楷（Medium） | `tbdavid2019/fonts-TW` `2026-11-15` | `.ttf`（簡轉繁 `s2tw`） | SIL OFL 1.1 | `.../2026-11-15/888LXGW文楷/888LXGW-Medium_TC.ttf` | 8.6 MB / `0931da8d...ecb1` |
| 12 | 霞鶩新緻宋＋（Plus） | `lxgw/LxgwNeoZhiSong` `v1.071` | `.ttf` | IPA Font License 1.0 | `.../releases/download/v1.071/LXGWNeoZhiSongPlus.ttf` | 12.2 MB / `00426a21...7ffa` |
| 13 | 辰宇落雁體（v2.0） | `Chenyu-otf/chenyuluoyan_thin` `v2.0` | `.ttf` | SIL OFL 1.1 | `.../releases/download/v2.0/ChenYuluoyan-2.0-Thin.ttf` | 9.1 MB / `1289e42a...53db` |
| 14 | 字嗨注音標楷（Regular） | `ButTaiwan/bpmfvs` `v1.500` | `.zip` → `.ttf` | SIL OFL 1.1 | `.../releases/download/v1.500/BpmfZihiKaiStd.zip`（只取 `BpmfZihiKaiStd-Regular.ttf`＋授權檔） | 9.1 MB（解壓 16.3 MB） / `72872323...34af` |
| 15 | 注音粉圓（Regular） | `ButTaiwan/bpmfvs` `v1.500` | `.zip` → `.ttf` | SIL OFL 1.1 | `.../releases/download/v1.500/BpmfHuninn.zip`（只取 `BpmfHuninn-Regular.ttf`＋授權檔） | 2.5 MB（解壓 4.4 MB） / `25f144a9...1d2a` |

### 字型血緣族譜（跨家族挑字最有換風格感）

- **`Klee One` 家族**：芫荽、白鷺楷、888LXGW 文楷、注音芫荽、888Bopomofo 注音
- **`台灣全字庫正楷`（獨立血統）**：字嗨注音標楷（最貼近國小課本標楷）
- **`思源宋體` 家族**：繁媛明朝（`思源宋體 → 源樣明體 → 繁媛明朝`）
- **`思源黑體`／`小杉圓體` 家族**：繁媛黑體（思源黑體）、jf open 粉圓與注音粉圓（小杉圓體）、888Roundhand 圓體（兩者混血）
- **`瀨戶字體`（SetoFont）**：888cute 可愛體
- **`紅道字體`（Zen Kurenaido）**：888zen 禪體
- **`日本 IPAex／IPAmj 明朝`（獨立血統）**：霞鶩新緻宋＋
- **`100% 台灣原創鋼筆手寫`（獨立血統）**：辰宇落雁體

> **說明（繁媛明朝與繁媛黑體）**：兩款皆為 `v2.100` 官方 OpenType 連字簡轉繁字型（自動處理一簡對多繁），支援切換「台灣用語版（`-TW`）」與「標準字形版」。官方 Releases 僅提供全字重壓縮包，外掛下載後只會自動擷取 Medium 單一 `.ttf` 與 `LICENSE` 並清除壓縮包。  
> **說明（888 系列）**：來自 `tbdavid2019/fonts-TW`（`2026-11-15`），統一採用 OpenCC 1.4.2 `s2tw`（詞級消歧＋台灣正體字形），直接從官方 tag 下載單一 `.ttf`（8.1～9.1 MB），無需下載整包全字重壓縮檔。完整 SHA-256 皆記錄於 [fonts.json](fonts.json)。

---

## 安裝與使用方式

1. 將整個 `tcfontman.koplugin/` 資料夾複製到裝置的 `koreader/plugins/` 目錄下：
   - **Kindle**：`/mnt/us/koreader/plugins/tcfontman.koplugin/`
   - **Kobo**：`/mnt/onboard/.adds/koreader/plugins/tcfontman.koplugin/`
   - **Android**：`/sdcard/koreader/plugins/tcfontman.koplugin/`
2. 重新啟動 KOReader。
3. 開啟主選單 → **工具（扳手圖示）→ 更多工具 → 繁中字型管理**，直接進入全螢幕卡片式主畫面。
4. 介面設計特色（適合新手與 E-Ink 閱讀器）：
   - **全部字型 / 已安裝分頁＋情境篩選**：首頁提供 `全部 / ★精選 / 簡轉繁 / 純繁體` 一鍵篩選，幫新手先把 11 款縮成 3 款推薦鐵三角；支援左右滑動或實體翻頁鍵切換頁面。
   - **卡片定位徽章與一鍵安裝**：左側顯示閱讀定位（如 `★ 閱讀精選 · 小說首選`）、分類、`[簡轉繁]` 標籤、一句話特色與大小／狀態，右側直接提供高對比「安裝／更新／詳情／重裝」按鈕；雙版本字型會跳出白話二選一。
   - **詳情頁即時繁中試讀預覽與互補／替代比較**：點卡片即可查看說明、「怎麼挑？」比較提示與已裝同類溫和提醒；已安裝的字型會直接以該字型渲染繁體中文試讀預覽句（簡轉繁字型附簡體測試句，注音字型附注音預覽句）。
   - **新手說明（右上角「說明」）**：全新 4 頁卡片式大字引導（`3步驟 / 懶人組 / 簡轉繁 / 小提醒`），免捲動、支援點擊分頁與左右滑動翻頁。
   - **進階收合（右上角「設定」）**：集中管理安裝位置切換、HTTPS GitHub 下載加速鏡像與連線測試、遠端字型清單、裝置狀態與診斷（含剩餘空間與記憶體）以及授權與官方來源總覽。

---

## 下載與校驗流程（低記憶體設計）

1. **磁碟空間預檢與低記憶體防護**：下載前以 `df -Pk` 檢查暫存與目標分割區剩餘空間；進入子行程前執行 `collectgarbage("collect")` 降低 `fork()` Copy-On-Write 記憶體峰值。
2. **即時進度與可取消子行程**：透過 `Trapper:dismissableRunInSubprocess` 執行下載，父行程每秒輪詢暫存檔大小與階段檔，於輕量 E-Ink 卡片顯示「已下載 / 總大小（百分比）」與階段（下載中／改用鏡像下載中／校驗 SHA-256／解壓字型／寫入目標目錄）。支援觸控或按鍵取消（含 0.15 秒防誤觸），取消時會依 PID 檔案終止殘留 `curl` / `wget` 子行程，避免孤兒行程。
3. **工具退回鏈與精準狀態碼**：優先使用 `curl`（透過 `-w '%{http_code}'` 與 `--retry 2 --retry-delay 2 --max-filesize` 取得真實狀態碼與錯誤訊息）→ `GNU wget`（自動跳過通常缺乏 TLS 1.2/1.3 的 BusyBox `wget`）→ KOReader 內建 `ssl.https` / `socket.http` + `socketutil.file_sink`（含失控容量上限 `capped_sink` 與逾時／TLS／4xx／5xx 精準分類）。HTTP 4xx 會立即停止，不做無意義重試。
4. **可選 HTTPS GitHub 鏡像（強制 SHA-256 守衛）**：僅允許 `https://` 鏡像前綴、白名單 GitHub 網域且具備合法 64 字元 SHA-256 雜湊值的項目啟用鏡像，防止遭竄改的鏡像替換字型檔。
5. **串流寫入與 SHA-256 校驗**：全程串流寫入 `koreader/cache/tcfontman/*.tmp`，並以 64 KiB 分塊串流計算 SHA-256，避免吃爆 Kindle / Kobo 記憶體。
6. **ZIP 防護與篩選解壓**：優先以 KOReader 內建 `ffi/archiver`（libarchive）僅擷取目標字型與授權檔，退回方式為 `unzip -p`；解壓前檢查條目數上限（5,000）、解壓總容量上限（256 MB）與相對路徑安全性，拒絕 `..` 與絕對路徑。
7. **檔頭檢查與防滿盤寫入**：檢查檔頭 magic bytes，確認為合法 `.ttf` / `.otf`（拒絕 `.ttc` 與 HTML 錯誤頁）；寫入與複製全程檢查 `write` + `flush` + `close`，狀態檔（`installed.json`／遠端快取清單）採原子替換，避免寫入失敗損毀既有紀錄。
8. **覆蓋確認與暫存清理**：寫入目標目錄前檢查是否已有同名檔，提供「覆蓋／跳過」確認；結束後清理所有 `.tmp`、`.code`、`.err`、`.pid`、`.status` 與解壓暫存檔。

---

## 常見問題

- **Kindle 安裝後在原生書櫃看不到字型？**  
  Kindle 原生系統主要只在 **AZW3 / KFX** 書籍支援自訂字型，舊版 MOBI 不支援。
- **Kobo 安裝後 KOReader 看得到，但原生書櫃（Nickel）沒出現？**  
  請在 Kobo 上執行一次**完整重開機**，讓 Nickel 重新索引 `/mnt/onboard/fonts/`。
- **Android（HyRead Gaze Pro XC）的芫荽撞名警告是什麼？**  
  HyRead Gaze Pro XC 內建書櫃已預載芫荽，若於 `/sdcard/fonts/` 共用模式安裝可能撞名；外掛會在安裝前彈出確認提示，建議改用 KOReader 專用隔離模式。
- **注音芫荽（BpmfIansui）破音字怎麼沒有切換？**  
  `BpmfIansui` 採用注音 IVS 規格；一般 EPUB 若未內嵌 IVS 異體字選擇子標記，破音字會一律顯示預設的第一讀音。
