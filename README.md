<div align="center">

# tcfontman.koplugin — 繁中字型管理

在 Kindle、Kobo 或 Android 閱讀器上連 Wi-Fi 直接下載並管理 15 款免費開源繁中、簡轉繁與注音字型，並與原廠書櫃共用資料夾不重複佔空間。

[![Release](https://img.shields.io/github/v/release/aminztw/tcfontman.koplugin?label=Release&style=flat-square&color=2f363d)](https://github.com/aminztw/tcfontman.koplugin/releases/latest)
[![Platforms](https://img.shields.io/badge/Platforms-Kindle%20%7C%20Kobo%20%7C%20Android-586069?style=flat-square)](#快速安裝)
[![License](https://img.shields.io/badge/License-MIT-586069?style=flat-square)](LICENSE)

[⬇️ 下載最新版](https://github.com/aminztw/tcfontman.koplugin/releases/latest/download/tcfontman.koplugin.zip) · [🚀 快速安裝](#快速安裝) · [⭐ 核心特色](#核心特色) · [📚 15 款字型清單](#fonts) · [❓ 常見問題](#常見問題) · [📝 更新紀錄](CHANGELOG.md) · [🛠️ 開發說明](DEVELOPMENT.md) · [🌐 English](#english)

</div>

---

| <img src="https://raw.githubusercontent.com/aminztw/tcfontman.koplugin/assets/screenshots/home.png" width="240" alt="主畫面大字卡片" /> | <img src="https://raw.githubusercontent.com/aminztw/tcfontman.koplugin/assets/screenshots/detail.png" width="240" alt="詳情頁即時試讀預覽" /> | <img src="https://raw.githubusercontent.com/aminztw/tcfontman.koplugin/assets/screenshots/guide.png" width="240" alt="使用指南" /> |
| :---: | :---: | :---: |
| **主畫面卡片**<br />大字卡片，6 吋螢幕一頁 3 張 | **詳情頁即時試讀**<br />裝完當場預覽（圖為注音芫荽） | **使用指南**<br />內建 4 頁圖解操作指引 |

<a id="核心特色"></a>
## ⭐ 核心特色

- **閱讀器上直接下載安裝**：連上 Wi-Fi 點「安裝」就好，不用接電腦解壓縮或丟檔案；下載前會先檢查剩餘空間，畫面即時顯示進度、點一下就能取消。
- **看簡體書自動轉繁體**：其中 8 款支援「簡轉繁」，套用後不必改書檔，簡體書就會直接顯示為繁體（部分也支援台灣慣用詞轉換）。
- **專為電子紙排的大字卡片**：字大、對比清楚，6 吋 Kindle 一頁剛好顯示 3 張卡片；裝完後可以在詳情頁直接用該字型試讀預覽。
- **不重複佔空間**：預設與 Kindle／Kobo 原生書櫃共用同一個字型資料夾，也能把裝置裡原本裝好的同名字型直接納入管理。
- **來源單純**：外掛本身不夾帶字型檔，點安裝才從原作者 GitHub 抓檔並驗證完整性。

<a id="快速安裝"></a>
## 🚀 快速安裝

> [!TIP]
> 若使用繁中直排版 **[KOReader TW](https://github.com/aminztw/koreader-tw)**，本外掛**已內建並置於「工具 → 繁中字型管理」**；原版 KOReader 單獨安裝則位於「工具 → 更多工具 → 繁中字型管理」。

### 1. 下載外掛

直接下載最新版：**[tcfontman.koplugin.zip](https://github.com/aminztw/tcfontman.koplugin/releases/latest/download/tcfontman.koplugin.zip)**（也可至 [Releases 頁面](https://github.com/aminztw/tcfontman.koplugin/releases/latest) 下載）。解壓縮後會直接得到 `tcfontman.koplugin/` 資料夾，不用改名。

### 2. 放進閱讀器

接上傳輸線，把整個 `tcfontman.koplugin/` 資料夾複製到對應位置：

- **Kindle**：`koreader/plugins/tcfontman.koplugin/`
- **Kobo**：`.adds/koreader/plugins/tcfontman.koplugin/`（看不到 `.adds` 的話，請先在電腦開啟「顯示隱藏檔案」）
- **Android（HyRead、文石 BOOX 等）**：`/sdcard/koreader/plugins/tcfontman.koplugin/`

### 3. 重開 KOReader 並開啟

重新啟動 KOReader，點上方選單 **工具 → 更多工具 → 繁中字型管理**（KOReader TW 為 **工具 → 繁中字型管理**）即可開始下載。

- 上方的 `全部 / ★精選 / 簡轉繁 / 純繁體` 可以快速篩選，左右滑動或按翻頁鍵換頁。
- 點卡片可看介紹，已安裝的字型可直接試讀效果。
- 右上角 **說明** 有 4 頁操作指引，**設定** 可切換字型存放資料夾、測試連線或設定加速鏡像。

<a id="quick-pick"></a>
## 🧭 不知道怎麼挑？先看這裡

| 閱讀需求 | 建議安裝 | 說明 |
| --- | --- | --- |
| **一般閱讀（點首頁「`★精選`」）** | **繁媛明朝**（小說）＋**白鷺楷**（散文）＋**繁媛黑體**（工具書） | 三款都能自動簡轉繁，基本涵蓋多數書種。 |
| **只看繁體書** | **芫荽**（硬筆楷）＋**霞鶩新緻宋＋**（古典宋體）＋**jf open 粉圓**（圓體） | 不改寫原書字詞，保留原始繁中內容與字形。 |
| **散文、詩集或輕小說** | **辰宇落雁體**（鋼筆手寫）、**888LXGW 文楷**、**888cute 可愛體**、**888zen 禪體** | 手寫與文楷風格較輕鬆，適合當作替換字型。 |
| **親子共讀（附注音）** | **字嗨注音標楷**（近國小課本）、**注音粉圓**（檔案最小）、**888Bopomofo 注音**（簡體童書也能轉繁＋注音）、**注音芫荽** | 涵蓋課本楷體、輕量圓體與簡轉繁注音字型。 |

<a id="fonts"></a>
## 📚 收錄的 15 款免費字型

全部採用免費開源授權，下載時直接連線至原作者的 GitHub 頁面（完整欄位紀錄於 [`fonts.json`](fonts.json)）。

<details>
<summary><b>展開查看全部 15 款字型清單與大小</b></summary>

### 1. 簡轉繁（7 款正文／手寫＋下方 1 款注音，共 8 款）

| 字型名稱 | 風格與適用情境 | 約略大小 | 官方來源 |
| --- | --- | --- | --- |
| **繁媛明朝（Medium）** `★精選` | 經典明體，適合長篇小說；可選「台灣用語版」或「標準版」 | 安裝約 6.7 MB（自動只留單一字重） | [`FanWunMing`](https://github.com/ayaka14732/FanWunMing) |
| **白鷺楷（Medium）** `★精選` | 紮實耐讀的楷書；可選「台灣用語版」或「穩定通用版」 | 9.7 MB / 14.1 MB | [`BailuKai`](https://github.com/huthief/BailuKai) |
| **繁媛黑體（Medium）** `★精選` | 清晰俐落的現代黑體，適合財經與工具書；可選「台灣用語版」或「標準版」 | 安裝約 5.0 MB（自動只留單一字重） | [`FanWunHak`](https://github.com/ayaka14732/FanWunHak) |
| **888LXGW 文楷（Medium）** | 柔和耐看的文楷，保留原書用詞不改寫 | 8.6 MB | [`fonts-TW`](https://github.com/tbdavid2019/fonts-TW) |
| **888Roundhand 圓體（Medium）** | 比粉圓更端正的圓體，適合長時間閱讀 | 8.3 MB | [`fonts-TW`](https://github.com/tbdavid2019/fonts-TW) |
| **888cute 可愛體（Regular）** | 輕鬆的手寫風格，適合散文與輕小說 | 8.2 MB | [`fonts-TW`](https://github.com/tbdavid2019/fonts-TW) |
| **888zen 禪體（Regular）** | 帶點手寫筆意的日系圓黑體 | 8.1 MB | [`fonts-TW`](https://github.com/tbdavid2019/fonts-TW) |

### 2. 純繁體（4 款）

| 字型名稱 | 風格與適用情境 | 約略大小 | 官方來源 |
| --- | --- | --- | --- |
| **芫荽（Regular）** | 台灣硬筆楷體，常用字與台客語用字齊全 | 約 9.0 MB（下載 4.6 MB） | [`iansui`](https://github.com/ButTaiwan/iansui) |
| **霞鶩新緻宋＋（Plus）** | 古典修長的鉛字宋體 | 12.2 MB | [`LxgwNeoZhiSong`](https://github.com/lxgw/LxgwNeoZhiSong) |
| **jf open 粉圓（v2.1）** | 台灣圓體，檔案小、筆劃乾淨 | 4.7 MB | [`open-huninn-font`](https://github.com/justfont/open-huninn-font) |
| **辰宇落雁體（v2.0）** | 台灣鋼筆手寫字（電子紙建議稍微調高「字型加粗」） | 9.1 MB | [`chenyuluoyan_thin`](https://github.com/Chenyu-otf/chenyuluoyan_thin) |

### 3. 注音字型（4 款）

| 字型名稱 | 風格與適用情境 | 約略大小 | 官方來源 |
| --- | --- | --- | --- |
| **字嗨注音標楷（Regular）** | 接近國小課本的標楷體配注音（純繁） | 約 16.3 MB（下載 9.1 MB） | [`bpmfvs`](https://github.com/ButTaiwan/bpmfvs) |
| **注音芫荽（BpmfIansui）** | 硬筆楷配注音，適合親子共讀（純繁） | 約 7.1 MB（下載 3.6 MB） | [`bpmfvs`](https://github.com/ButTaiwan/bpmfvs) |
| **注音粉圓（Regular）** | 圓體配注音，下載只要 2.5 MB（純繁） | 約 4.4 MB（下載 2.5 MB） | [`bpmfvs`](https://github.com/ButTaiwan/bpmfvs) |
| **888Bopomofo 注音（Regular）** | 支援簡轉繁的注音字型，簡體童書也能轉繁加注音 | 9.1 MB | [`fonts-TW`](https://github.com/tbdavid2019/fonts-TW) |

</details>

<a id="常見問題"></a>
## ❓ 常見問題

<details>
<summary>Kindle 裝完後，為什麼在原生書櫃看不到字型？</summary>

Kindle 原生書櫃僅在 AZW3 / KFX 格式支援自訂字型，舊版 MOBI 不支援；在 KOReader 裡則全部都能使用。
</details>

<details>
<summary>Kobo 裝完後，KOReader 看得到，但原生書櫃沒有出現？</summary>

請把 Kobo 完整關機再開機一次，原生書櫃就會重新建立字型索引。
</details>

<details>
<summary>Android（HyRead Gaze Pro XC）裝芫荽時跳出撞名提醒？</summary>

HyRead 系統內建就有芫荽。只要到外掛右上角 **設定** 切換為「KOReader 專用資料夾」，就不會與系統字型衝突。
</details>

<details>
<summary>注音字型的破音字怎麼沒有自動換音？</summary>

多數電子書本身沒有標記破音字，所以會統一顯示最常見讀音，這是正常現象。
</details>

<details>
<summary>以後新增字型需要怎麼更新？</summary>

直接更新外掛版本就會包含最新字型清單；如果不想更新外掛，也可以在 **設定 → 更新遠端字型清單** 貼上清單網址同步：

```text
https://raw.githubusercontent.com/aminztw/tcfontman.koplugin/main/fonts.json
```
</details>

## 🧩 相關外掛與 KOReader TW

| 專案 | 做什麼用 |
| --- | --- |
| **[KOReader TW](https://github.com/aminztw/koreader-tw)** | 繁中直排版 KOReader（已內建下列全部四款外掛與台灣直排標點、安裝腳本） |
| [kaijuan.koplugin](https://github.com/aminztw/kaijuan.koplugin) | 連 Wi-Fi 搜尋、逛書架與下載合法中文電子書（寶島書庫、維基文庫、古騰堡中文書庫、公開數位圖書館與私人 OPDS） |
| [pocketdictionary.koplugin](https://github.com/aminztw/pocketdictionary.koplugin) | 在 KOReader 直接下載教育部與多語離線辭典，支援繁簡互通與 Kobo／BOOX／HyRead 原生字典 |
| [bopomofo.koplugin](https://github.com/aminztw/bopomofo.koplugin) | 離線繁體中文注音輸入法 |

## 🙏 致謝與授權

- 感謝各開源字型作者與維護者：[`huthief`](https://github.com/huthief/BailuKai)、[`ButTaiwan`](https://github.com/ButTaiwan/iansui)、[`ayaka14732`](https://github.com/ayaka14732/FanWunMing)、[`justfont`](https://github.com/justfont/open-huninn-font)、[`tbdavid2019`](https://github.com/tbdavid2019/fonts-TW)、[`lxgw`](https://github.com/lxgw/LxgwNeoZhiSong)、[`Chenyu-otf`](https://github.com/Chenyu-otf/chenyuluoyan_thin) 以及 KOReader 社群。
- 下載流程與卡片設計參考自 [`ultimatejimmy/storefront.koplugin`](https://github.com/ultimatejimmy/storefront.koplugin) 與 [`justrals/KindleFetch`](https://github.com/justrals/KindleFetch)。
- 外掛程式碼採 [`MIT License`](LICENSE) 授權；各字型依其原始開源授權發行。版本紀錄見 [`CHANGELOG.md`](CHANGELOG.md)，技術架構與新增字型規範見 [`DEVELOPMENT.md`](DEVELOPMENT.md)。

---

<a id="english"></a>
## 🌐 English

**tcfontman.koplugin** is a KOReader font manager for downloading and organizing 15 free, open-source Traditional Chinese, Simplified-to-Traditional (S2T), and Bopomofo fonts directly over Wi-Fi on Kindle, Kobo, and Android e-readers.

- **Key features**: Checks free space before downloading from each author's official GitHub release, supports live tap-to-cancel progress and in-app font previews, shares the native Kindle/Kobo font folder by default to save space, and offers a KOReader-only folder option to avoid system font conflicts on Android.
- **Install**: Download **[tcfontman.koplugin.zip](https://github.com/aminztw/tcfontman.koplugin/releases/latest/download/tcfontman.koplugin.zip)**, extract `tcfontman.koplugin/` into KOReader's `plugins/` folder, restart, and open **Tools → More tools → 繁中字型管理** (pre-installed at **Tools → 繁中字型管理** in [KOReader TW](https://github.com/aminztw/koreader-tw)).
- **Links**: [Latest release](https://github.com/aminztw/tcfontman.koplugin/releases/latest) · [Changelog](CHANGELOG.md) · [Development](DEVELOPMENT.md) · [Font catalog (`fonts.json`)](fonts.json) · [MIT License](LICENSE)
