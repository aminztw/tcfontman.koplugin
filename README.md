<div align="center">

# tcfontman.koplugin — 繁中字型管理

**專為 KOReader 打造的繁體中文開源字型商店與管理工具**

不用再插線接電腦、不用自己找載點解壓縮。  
連上 Wi-Fi，在 Kindle／Kobo 閱讀器上點一下，就能把 **15 款精選繁體中文、簡轉繁與注音字型** 裝進閱讀器。

![KOReader Plugin](https://img.shields.io/badge/KOReader-Plugin-2ea44f)
![Platform](https://img.shields.io/badge/Platform-Kindle%20%7C%20Kobo%20%7C%20Android-blue)
![Curated Fonts](https://img.shields.io/badge/Curated%20Fonts-15%20%E6%AC%BE%E7%B2%BE%E9%81%B8-orange)
![Security](https://img.shields.io/badge/Security-SHA--256%20%E9%A9%97%E8%AD%89-6f42c1)
![Fonts License](https://img.shields.io/badge/Fonts%20License-SIL%20OFL%201.1%20%2F%20IPA-lightgrey)

[✨ 核心亮點](#features) · [🎯 3 秒懶人選字](#quick-pick) · [📚 15 款精選字型](#fonts) · [🚀 3 步驟安裝](#install) · [📱 平台支援](#platforms) · [❓ 常見問題](#faq) · [🔧 技術細節](#technical)

</div>

---

<a id="features"></a>
## ✨ 為什麼你會愛上 tcfontman？

- **免插線、免翻 GitHub、一鍵安裝**：告別找載點、解壓全字重壓縮包、再傳進閱讀器的繁瑣流程；在閱讀器上點一下即從官方 GitHub 原站串流下載，自動只擷取最適合閱讀的單一字重並清理暫存檔。
- **簡體電子書自動轉繁體（共 8 款簡轉繁字型）**：涵蓋明體、黑體、楷體、圓體、手寫與注音，免改 EPUB 書檔，套用字型就能將簡體書自動轉成繁體正字（部分款式更支援台灣用語轉換）。
- **專為 E-Ink 與老花眼調校的大字卡片介面**：純黑高對比、大字號排版，6 吋 Kindle 一頁剛好顯示 3 張卡片（15 款剛好 5 整頁），支援觸控滑動與實體翻頁鍵；點進詳情即可**即時用該字型試讀繁中預覽句**。
- **治癒選字困難症**：內建 `全部 / ★精選 / 簡轉繁 / 純繁體` 篩選、閱讀定位標籤、已裝同類字型溫和提醒、4 頁免捲動「新手說明」卡片，以及「字型血緣族譜」。
- **與原生系統共用一套字型，不浪費空間**：自動偵測 Kindle（`/mnt/us/fonts/`）與 Kobo（`/mnt/onboard/fonts/`），原生書櫃與 KOReader 共用一份字型檔；裝置裡原本就有的同名字型也可一鍵「納入管理（不重下）」。
- **零夾帶、全開源、SHA-256 逐檔校驗**：外掛本體**不包含任何字型檔案**、絕不修改字型原始資料；所有檔案皆由官方 GitHub 串流下載並逐檔驗證 SHA-256，針對閱讀器低記憶體環境打造。

---

<a id="quick-pick"></a>
## 🎯 新手 3 秒懶人選字指南

打開外掛不知道先裝哪一套？直接照你的閱讀習慣挑就好：

| 你的閱讀習慣 | 直接裝這幾套 | 一句話理由 |
| --- | --- | --- |
| **第一次裝、無腦萬用（`★精選` 鐵三角）** | **繁媛明朝**（小說）＋**白鷺楷**（散文）＋**繁媛黑體**（工具書） | 三款皆支援簡轉繁，先裝這三套就能應付 90% 的書！ |
| **只看純繁體書、追求台灣原味** | **芫荽**（台標硬筆楷）＋**霞鶩新緻宋＋**（古典鉛字宋體）＋**jf open 粉圓**（輕巧圓體） | 不改寫原書字詞，保留最道地的台灣繁中與紙本鉛字感。 |
| **讀散文、詩集、輕小說想換心情** | **辰宇落雁體**（鋼筆手寫）、**888LXGW 文楷**、**888cute 可愛體**、**888zen 禪體** | 手寫與文楷風格各異，依當下書種切換更有閱讀儀式感。 |
| **親子共讀與注音學習** | **字嗨注音標楷**（最像國小課本）、**注音粉圓**（2.5 MB 超輕巧）、**888Bopomofo 注音**（簡繁童書通吃）、**注音芫荽** | 從國小課本筆劃到簡體童書自動轉繁加注音，一次備齊。 |

---

<a id="fonts"></a>
## 📚 15 款官方開源字型總覽

清單中所有字型皆已核對官方 GitHub Releases／Tag（完整連結與雜湊記錄於 [`fonts.json`](fonts.json)）。  
為了確保跨平台原生系統相容性，**僅安裝單一 `.ttf`**（避開 `.ttc`）；其中 **14 款為 `SIL OFL 1.1`** 授權，**1 款（霞鶩新緻宋＋）為 `IPA Font License 1.0`** 授權。

### 1. 簡轉繁推薦字型（7 款正文／風格＋下方 1 款簡轉繁注音，共 8 款）

| 字型名稱 | 定位與風格 | 特色亮點 | 容量 | 官方來源 |
| --- | --- | --- | --- | --- |
| **繁媛明朝（Medium）** `★精選` | 小說首選・明體 | OpenType 連字自動處理一簡對多繁；可選台灣用語 `-TW` 或標準版 | 安裝約 6.7 MB（壓縮包 ~27 MB 自動擷取） | [`ayaka14732/FanWunMing`](https://github.com/ayaka14732/FanWunMing) `v2.100` |
| **白鷺楷（Medium）** `★精選` | 紙本楷書・粗楷 | 筆畫紮實好讀；提供台灣用語 `-TW` 與穩定通用 `-T` 雙版本 | 9.7 MB (`-TW`) / 14.1 MB (`-T`) | [`huthief/BailuKai`](https://github.com/huthief/BailuKai) `20261012` |
| **繁媛黑體（Medium）** `★精選` | 工具書首選・黑體 | 筆畫俐落護眼，適合財經／技術書；可選 `-TW` 或標準版 | 安裝約 5.0 MB（壓縮包 ~21 MB 自動擷取） | [`ayaka14732/FanWunHak`](https://github.com/ayaka14732/FanWunHak) `v2.100` |
| **888LXGW 文楷（Medium）** | 柔和文楷・簡體長文 | OpenCC `s2tw` 台灣正體文楷，溫潤耐看、不改原書詞彙 | 8.6 MB | [`tbdavid2019/fonts-TW`](https://github.com/tbdavid2019/fonts-TW) `2026-11-15` |
| **888Roundhand 圓體（Medium）** | 沉穩圓體・端正長文 | 臺灣圓體底本 `s2tw`，比粉圓更沉穩耐讀 | 8.3 MB | [`tbdavid2019/fonts-TW`](https://github.com/tbdavid2019/fonts-TW) `2026-11-15` |
| **888cute 可愛體（Regular）** | 手寫可愛・散文輕小說 | 內海字體底本 `s2tw`，補字齊全、讀起來輕鬆愉快 | 8.2 MB | [`tbdavid2019/fonts-TW`](https://github.com/tbdavid2019/fonts-TW) `2026-11-15` |
| **888zen 禪體（Regular）** | 日系手寫圓黑 | 苦累蛙圓體＋Noto 補字 `s2tw`，筆觸俏皮有個性 | 8.1 MB | [`tbdavid2019/fonts-TW`](https://github.com/tbdavid2019/fonts-TW) `2026-11-15` |

### 2. 純繁體質感字型（4 款）

| 字型名稱 | 定位與風格 | 特色亮點 | 容量 | 官方來源 |
| --- | --- | --- | --- | --- |
| **芫荽（Regular）** | 台灣標準・硬筆楷體 | 台灣教育部標準字形，補足台灣常用字、客語與台語用字 | 4.6 MB（解壓 9.0 MB） | [`ButTaiwan/iansui`](https://github.com/ButTaiwan/iansui) `v1.020` |
| **霞鶩新緻宋＋（Plus）** | 古典鉛字・修長宋體 | 日本 IPAmj 獨立血統（非思源系），紙本書卷味濃厚（授權：`IPA Font License 1.0`） | 12.2 MB | [`lxgw/LxgwNeoZhiSong`](https://github.com/lxgw/LxgwNeoZhiSong) `v1.071` |
| **jf open 粉圓（v2.1）** | 輕巧圓體・輕鬆閱讀 | justfont 台灣繁中圓體，活潑親切、檔案超輕巧 | 4.7 MB | [`justfont/open-huninn-font`](https://github.com/justfont/open-huninn-font) `v2.1` |
| **辰宇落雁體（v2.0）** | 台灣原創鋼筆手寫 | 100% 台灣原創，筆跡溫柔有溫度；電子紙建議適度開啟字型加粗 | 9.1 MB | [`Chenyu-otf/chenyuluoyan_thin`](https://github.com/Chenyu-otf/chenyuluoyan_thin) `v2.0` |

### 3. 親子注音專區（4 款）

| 字型名稱 | 定位與風格 | 特色亮點 | 容量 | 官方來源 |
| --- | --- | --- | --- | --- |
| **字嗨注音標楷（Regular）** | 課本標楷・認字首選 | 台灣全字庫正楷＋注音，筆順最貼近國小課本（純繁） | 9.1 MB（解壓 16.3 MB） | [`ButTaiwan/bpmfvs`](https://github.com/ButTaiwan/bpmfvs) `v1.500` |
| **注音芫荽（BpmfIansui）** | 硬筆楷注音 | 芫荽字體＋注音 IVS，清爽自然（純繁） | 3.6 MB（解壓 7.1 MB） | [`ButTaiwan/bpmfvs`](https://github.com/ButTaiwan/bpmfvs) `v1.500` |
| **注音粉圓（Regular）** | 可愛童書・超輕巧 | jf open 粉圓＋注音，下載僅 2.5 MB（純繁） | 2.5 MB（解壓 4.4 MB） | [`ButTaiwan/bpmfvs`](https://github.com/ButTaiwan/bpmfvs) `v1.500` |
| **888Bopomofo 注音（Regular）** | 簡轉繁注音・簡繁通吃 | 注音芫荽＋Noto 補字 `s2tw`，看簡體童書也能自動轉繁體加注音 | 9.1 MB | [`tbdavid2019/fonts-TW`](https://github.com/tbdavid2019/fonts-TW) `2026-11-15` |

### 🧬 字型血緣族譜（跨家族挑字最有換風格感）

想讓書櫃的字型之間明顯有差別？建議跨不同血緣家族搭配：

- **`Klee One` 家族**：芫荽、白鷺楷、888LXGW 文楷、注音芫荽、888Bopomofo 注音
- **`台灣全字庫正楷`（獨立血統）**：字嗨注音標楷（最貼近國小課本標楷）
- **`思源宋體` 家族**：繁媛明朝（`思源宋體 → 源樣明體 → 繁媛明朝`）
- **`思源黑體`／`小杉圓體` 家族**：繁媛黑體（思源黑體）、jf open 粉圓與注音粉圓（小杉圓體）、888Roundhand 圓體（兩者混血）
- **`瀨戶字體`（SetoFont）**：888cute 可愛體
- **`紅道字體`（Zen Kurenaido）**：888zen 禪體
- **`日本 IPAex／IPAmj 明朝`（獨立血統）**：霞鶩新緻宋＋
- **`100% 台灣原創鋼筆手寫`（獨立血統）**：辰宇落雁體

> 所有字型的完整下載網址、解壓規則、檔案大小與 SHA-256 校驗值皆記錄於 [`fonts.json`](fonts.json)。

---

<a id="install"></a>
## 🚀 3 步驟快速安裝與使用

### 步驟 1：下載外掛

- **最簡單**：點本頁右上方 **`Code` → `Download ZIP`**，解壓後將資料夾重新命名為 `tcfontman.koplugin`。
- **或使用 Git**：
  ```bash
  git clone https://github.com/aminztw/tcfontman.koplugin.git
  ```

### 步驟 2：複製到裝置的 `koreader/plugins/` 目錄

將整個 `tcfontman.koplugin/` 資料夾放進對應路徑：

- **Kindle**：`/mnt/us/koreader/plugins/tcfontman.koplugin/`
- **Kobo**：`/mnt/onboard/.adds/koreader/plugins/tcfontman.koplugin/`
- **Android**：`/sdcard/koreader/plugins/tcfontman.koplugin/`

### 步驟 3：重啟 KOReader 並開始挑字

開啟主選單 → **工具（扳手圖示）→ 更多工具 → 繁中字型管理**，就能進入全螢幕大字卡片主畫面：

- **快速篩選**：點選 `全部 / ★精選 / 簡轉繁 / 純繁體` 立即縮小範圍，支援左右滑動或實體翻頁鍵翻頁。
- **試讀與比較**：點選卡片進入詳情頁，可看「怎麼挑？」比較建議；已安裝的字型會**即時以該字型渲染繁中試讀預覽句**（簡轉繁附簡體測試句，注音附注音預覽句）。
- **新手懶人卡（右上角「說明」）**：4 頁免捲動卡片（`3步驟 / 懶人組 / 簡轉繁 / 小提醒`），零閱讀負擔。
- **進階選項（右上角「設定」）**：切換安裝位置、設定 HTTPS GitHub 下載加速鏡像與連線測試、更新遠端字型清單、查看裝置空間與診斷資訊。

> [!TIP]
> **免重裝外掛也能同步最新字型清單！**  
> 日後只要在右上角 **「設定 → 更新遠端字型清單」** 貼上以下網址，就能直接抓取最新的 `fonts.json`：
> ```text
> https://raw.githubusercontent.com/aminztw/tcfontman.koplugin/main/fonts.json
> ```

---

<a id="platforms"></a>
## 📱 平台支援與字型存放位置

外掛會自動透過 `Device:isKindle()`、`Device:isKobo()`、`Device:isAndroid()` 偵測裝置，並支援兩種安裝位置切換：

| 平台 | 原生系統共用模式 | KOReader 專用隔離模式 | 備註 |
| --- | --- | --- | --- |
| **Kindle** | `/mnt/us/fonts/`（預設） | `koreader/fonts/tc_downloader/` | 原生系統主要在 **AZW3 / KFX** 支援自訂字型（不支援舊版 MOBI 與 `.ttc`）；KOReader 已預設掃描 `/mnt/us/fonts/` |
| **Kobo** | `/mnt/onboard/fonts/`（預設） | `koreader/fonts/tc_downloader/` | 多字重遵循 `FontName-Regular / Medium` 命名慣例；KOReader 已預設掃描 `/mnt/onboard/fonts/`；**原生書櫃（Nickel）需完整重開機** |
| **Android（預留）** | `/sdcard/fonts/` | `koreader/fonts/tc_downloader/`（預設） | HyRead Gaze Pro XC 與 BOOX NeoReader 皆讀取此目錄；Android 11+ 需開啟 KOReader 的「所有檔案存取權限」 |

在設定中的 **「查看字型目錄與掃描狀態」** 可即時確認目標資料夾是否已被 KOReader `FontList` 納入掃描，避免重複存兩份字型。

---

<a id="faq"></a>
## ❓ 常見問題

<details>
<summary><b>Kindle 安裝後在原生書櫃看不到字型？</b></summary>

Kindle 原生系統主要只在 **AZW3 / KFX** 格式的書籍支援自訂字型，舊版 MOBI 不支援；KOReader 內部則可直接套用所有安裝好的字型。
</details>

<details>
<summary><b>Kobo 安裝後 KOReader 看得到，但原生書櫃（Nickel）沒出現？</b></summary>

請在 Kobo 上執行一次**完整重開機**，讓 Nickel 重新索引 `/mnt/onboard/fonts/`。
</details>

<details>
<summary><b>Android（HyRead Gaze Pro XC）的芫荽撞名警告是什麼？</b></summary>

HyRead Gaze Pro XC 內建書櫃已預載芫荽，若於 `/sdcard/fonts/` 共用模式安裝可能撞名；外掛會在安裝前彈出確認提示，建議改用 **KOReader 專用隔離模式**。
</details>

<details>
<summary><b>注音字型的破音字怎麼沒有自動切換？</b></summary>

`BpmfIansui`、`888Bopomofo`、`BpmfZihiKaiStd`、`BpmfHuninn` 皆採用注音 IVS 規格；一般 EPUB 若未內嵌 IVS 異體字選擇子標記，破音字會一律顯示預設的第一讀音。
</details>

<details>
<summary><b>這個外掛安全嗎？會修改字型或夾帶不明檔案嗎？</b></summary>

本外掛為純開源 Lua 外掛，**本體不包含任何字型二進位檔**，也不會修改字型的內部 `name` 表或字重。所有字型皆從官方 GitHub 來源串流下載，並在寫入前逐檔校驗 SHA-256 與字型檔頭（magic bytes）。
</details>

---

<a id="technical"></a>
## 🔧 技術細節與專案架構

<details>
<summary><b>下載安全與低記憶體機制（Kindle / Kobo 友善設計）</b></summary>

1. **磁碟空間預檢與低記憶體防護**：下載前以 `df -Pk` 檢查暫存與目標分割區剩餘空間；進入子行程前執行 `collectgarbage("collect")` 降低 `fork()` Copy-On-Write 記憶體峰值。
2. **即時進度與可取消子行程**：透過 `Trapper:dismissableRunInSubprocess` 執行下載，父行程每秒輪詢暫存檔大小與階段檔，於輕量 E-Ink 卡片顯示「已下載 / 總大小（百分比）」與階段。支援觸控或按鍵取消（含 0.15 秒防誤觸），取消時依 PID 檔案終止殘留 `curl` / `wget` 子行程，避免孤兒行程。
3. **工具退回鏈與精準狀態碼**：優先使用 `curl`（透過 `-w '%{http_code}'` 與 `--retry 2 --retry-delay 2 --max-filesize` 取得真實狀態碼與錯誤訊息）→ `GNU wget`（自動跳過通常缺乏 TLS 1.2/1.3 的 BusyBox `wget`）→ KOReader 內建 `ssl.https` / `socket.http` + `socketutil.file_sink`（含容量上限 `capped_sink` 與逾時／TLS／4xx／5xx 分類）。HTTP 4xx 立即停止，不做無意義重試。
4. **可選 HTTPS GitHub 鏡像（強制 SHA-256 守衛）**：僅允許 `https://` 鏡像前綴、白名單 GitHub 網域且具備合法 64 字元 SHA-256 雜湊值的項目啟用鏡像，防止遭竄改的鏡像替換字型檔。
5. **串流寫入與 SHA-256 校驗**：全程串流寫入 `koreader/cache/tcfontman/*.tmp`，並以 64 KiB 分塊串流計算 SHA-256，避免吃爆 Kindle / Kobo 記憶體。
6. **ZIP 防護與篩選解壓**：優先以 KOReader 內建 `ffi/archiver`（libarchive）僅擷取目標字型與授權檔，退回方式為 `unzip -p`；解壓前檢查條目數上限（5,000）、解壓總容量上限（256 MB）與相對路徑安全性，拒絕 `..` 與絕對路徑。
7. **檔頭檢查與防滿盤寫入**：檢查檔頭 magic bytes，確認為合法 `.ttf` / `.otf`（拒絕 `.ttc` 與 HTML 錯誤頁）；寫入與複製全程檢查 `write` + `flush` + `close`，狀態檔（`installed.json`／遠端快取清單）採原子替換，避免寫入失敗損毀既有紀錄。
8. **覆蓋確認與暫存清理**：寫入目標目錄前檢查是否已有同名檔，提供「覆蓋／跳過」確認；結束後清理所有 `.tmp`、`.code`、`.err`、`.pid`、`.status` 與解壓暫存檔。

</details>

<details>
<summary><b>目錄結構與模組職責</b></summary>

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

</details>

---

## 🙏 致謝與授權

- 感謝所有無私奉獻的開源字型作者與維護者：[`huthief`](https://github.com/huthief/BailuKai)、[`ButTaiwan`](https://github.com/ButTaiwan/iansui)、[`ayaka14732`](https://github.com/ayaka14732/FanWunMing)、[`justfont`](https://github.com/justfont/open-huninn-font)、[`tbdavid2019`](https://github.com/tbdavid2019/fonts-TW)、[`lxgw`](https://github.com/lxgw/LxgwNeoZhiSong)、[`Chenyu-otf`](https://github.com/Chenyu-otf/chenyuluoyan_thin) 以及 KOReader 開發社群。
- 下載安全機制與卡片式介面設計靈感參考自 [`ultimatejimmy/storefront.koplugin`](https://github.com/ultimatejimmy/storefront.koplugin) 與 [`justrals/KindleFetch`](https://github.com/justrals/KindleFetch)。
- 各款字型皆保有其原始開源授權（`SIL OFL 1.1`／`IPA Font License 1.0`），若官方壓縮包內含授權文字檔，外掛會在安裝時一併自動擷取保留。
