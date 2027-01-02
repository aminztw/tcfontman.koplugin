-- Offline unit tests for tcfontman.koplugin core modules (mirror, catalog, downloader)
local TMP_ROOT = string.format("/tmp/tcfontman_spec_%d", os.time())

local function writeFile(path, data)
    local fh = assert(io.open(path, "wb"))
    fh:write(data)
    fh:close()
end

local function readFile(path)
    local fh = io.open(path, "rb")
    if not fh then
        return nil
    end
    local data = fh:read("*a")
    fh:close()
    return data
end

-- Minimal JSON decoder for offline tests (handles objects, arrays, strings, numbers, bools, null)
local function makeJsonStub()
    local function decode(str)
        local pos = 1
        local len = #str
        local function skipWs()
            pos = str:match("^%s*()", pos)
        end
        local parseValue
        local function parseString()
            pos = pos + 1
            local out = {}
            while pos <= len do
                local c = str:sub(pos, pos)
                if c == '"' then
                    pos = pos + 1
                    return table.concat(out)
                elseif c == "\\" then
                    pos = pos + 1
                    local esc = str:sub(pos, pos)
                    pos = pos + 1
                    if esc == '"' or esc == "\\" or esc == "/" then
                        table.insert(out, esc)
                    elseif esc == "n" then
                        table.insert(out, "\n")
                    elseif esc == "r" then
                        table.insert(out, "\r")
                    elseif esc == "t" then
                        table.insert(out, "\t")
                    elseif esc == "u" then
                        local hex = str:sub(pos, pos + 3)
                        pos = pos + 4
                        local cp = tonumber(hex, 16) or 0
                        if cp < 0x80 then
                            table.insert(out, string.char(cp))
                        elseif cp < 0x800 then
                            table.insert(out, string.char(0xC0 + math.floor(cp / 64), 0x80 + (cp % 64)))
                        else
                            table.insert(
                                out,
                                string.char(
                                    0xE0 + math.floor(cp / 4096),
                                    0x80 + (math.floor(cp / 64) % 64),
                                    0x80 + (cp % 64)
                                )
                            )
                        end
                    end
                else
                    table.insert(out, c)
                    pos = pos + 1
                end
            end
            error("unterminated string")
        end
        local function parseNumber()
            local num_str, next_pos = str:match("^(%-?%d+%.?%d*[eE]?[%+%-]?%d*)()", pos)
            pos = next_pos
            return tonumber(num_str)
        end
        local function parseArray()
            pos = pos + 1
            local arr = {}
            skipWs()
            if str:sub(pos, pos) == "]" then
                pos = pos + 1
                return arr
            end
            while true do
                skipWs()
                table.insert(arr, parseValue())
                skipWs()
                local ch = str:sub(pos, pos)
                pos = pos + 1
                if ch == "]" then
                    return arr
                elseif ch ~= "," then
                    error("expected ',' or ']'")
                end
            end
        end
        local function parseObject()
            pos = pos + 1
            local obj = {}
            skipWs()
            if str:sub(pos, pos) == "}" then
                pos = pos + 1
                return obj
            end
            while true do
                skipWs()
                local key = parseString()
                skipWs()
                if str:sub(pos, pos) ~= ":" then
                    error("expected ':'")
                end
                pos = pos + 1
                skipWs()
                obj[key] = parseValue()
                skipWs()
                local ch = str:sub(pos, pos)
                pos = pos + 1
                if ch == "}" then
                    return obj
                elseif ch ~= "," then
                    error("expected ',' or '}'")
                end
            end
        end
        parseValue = function()
            skipWs()
            local c = str:sub(pos, pos)
            if c == '"' then
                return parseString()
            elseif c == "{" then
                return parseObject()
            elseif c == "[" then
                return parseArray()
            elseif c == "t" then
                pos = pos + 4
                return true
            elseif c == "f" then
                pos = pos + 5
                return false
            elseif c == "n" then
                pos = pos + 4
                return nil
            else
                return parseNumber()
            end
        end
        return parseValue()
    end
    return {
        decode = decode,
        encode = function()
            return "{}"
        end,
    }
end

-- Install lightweight KOReader runtime stubs before loading modules
local mock_https_handler = nil
local mock_http_handler = nil
local mock_sha256_value = string.rep("a", 64)

local function installStubs()
    package.loaded["json"] = makeJsonStub()
    package.loaded["logger"] = { dbg = function() end, info = function() end, warn = function() end, err = function() end }
    package.loaded["libs/libkoreader-lfs"] = {
        attributes = function(path, field)
            local fh = io.open(path, "rb")
            if fh then
                local sz = fh:seek("end") or 0
                fh:close()
                if field == "mode" then
                    return "file"
                end
                return { mode = "file", size = sz }
            end
            local ok = os.execute('test -d "' .. tostring(path) .. '"')
            if ok == 0 or ok == true then
                if field == "mode" then
                    return "directory"
                end
                return { mode = "directory", size = 0 }
            end
            return nil
        end,
        dir = function()
            return function()
                return nil
            end
        end,
    }
    package.loaded["util"] = {
        fileExists = function(path)
            local fh = io.open(path, "rb")
            if fh then
                fh:close()
                return true
            end
            return false
        end,
        makePath = function(dir)
            os.execute('mkdir -p "' .. tostring(dir) .. '"')
            return true
        end,
    }
    package.loaded["ffi/sha2"] = {
        sha256 = function()
            return function(chunk)
                if chunk == nil then
                    return mock_sha256_value
                end
            end
        end,
    }
    package.loaded["socketutil"] = {
        USER_AGENT = "tcfontman-test",
        TIMEOUT_CODE = "timeout",
        SINK_TIMEOUT_CODE = "sink_timeout",
        SSL_HANDSHAKE_CODE = "ssl_handshake",
        set_timeout = function() end,
        reset_timeout = function() end,
        file_sink = function(fh)
            return function(chunk)
                if chunk then
                    fh:write(chunk)
                end
                return 1
            end
        end,
    }
    package.loaded["socket.http"] = {
        request = function(opts)
            if mock_http_handler then
                return mock_http_handler(opts)
            end
            return nil, "offline", nil, "offline"
        end,
    }
    package.loaded["ssl.https"] = {
        request = function(opts)
            if mock_https_handler then
                return mock_https_handler(opts)
            end
            return nil, "offline", nil, "offline"
        end,
    }
end

describe("tcfontman.koplugin core", function()
    local Mirror
    local Catalog
    local Downloader

    before_each(function()
        os.execute('rm -rf "' .. TMP_ROOT .. '" && mkdir -p "' .. TMP_ROOT .. '"')
        mock_https_handler = nil
        mock_http_handler = nil
        mock_sha256_value = string.rep("a", 64)
        _G.G_reader_settings = nil
        installStubs()
        Mirror = dofile("mirror.lua")
        Catalog = dofile("catalog.lua")
        Downloader = dofile("downloader.lua")
    end)

    after_each(function()
        os.execute('rm -rf "' .. TMP_ROOT .. '"')
        _G.G_reader_settings = nil
    end)

    it("normalizes mirror prefixes, checks GitHub allowlist, and enforces SHA-256 for mirroring", function()
        assert.equals("https://gh.example.org/", Mirror.normalizePrefix("  https://gh.example.org  "))
        assert.equals("https://gh.example.org/proxy/", Mirror.normalizePrefix("https://gh.example.org/proxy"))
        assert.is_nil(Mirror.normalizePrefix("http://insecure.example.org/"))
        assert.is_nil(Mirror.normalizePrefix("https://gh.example.org/?q=1"))
        assert.is_nil(Mirror.normalizePrefix("https://gh.example.org/ bad"))

        assert.is_true(Mirror.isMirrorable("https://github.com/ButTaiwan/iansui/releases/download/v1/f.zip"))
        assert.is_true(Mirror.isMirrorable("https://raw.githubusercontent.com/a/b/main/f.ttf"))
        assert.is_false(Mirror.isMirrorable("https://evil.example.com/font.ttf"))
        assert.is_false(Mirror.isMirrorable("http://github.com/a/b.ttf"))

        assert.is_false(Mirror.isRetryable(404))
        assert.is_false(Mirror.isRetryable(403))
        assert.is_true(Mirror.isRetryable(502))
        assert.is_true(Mirror.isRetryable(0))

        local url = "https://github.com/ButTaiwan/iansui/releases/download/v1/f.ttf"
        local valid_sha = string.rep("b", 64)

        -- Without valid SHA-256, mirror candidate is NOT added
        local c_nohash = Mirror.buildCandidates(url, { mirror_prefix = "https://mirror.example/" })
        assert.equals(1, #c_nohash)
        assert.is_false(c_nohash[1].is_mirror)

        -- With valid SHA-256, mirror candidate is appended as fallback (or first when mirror_always=true)
        local c_fb = Mirror.buildCandidates(url, {
            mirror_prefix = "https://mirror.example/",
            expected_sha256 = valid_sha,
            mirror_always = false,
        })
        assert.equals(2, #c_fb)
        assert.is_false(c_fb[1].is_mirror)
        assert.is_true(c_fb[2].is_mirror)

        local c_pri = Mirror.buildCandidates(url, {
            mirror_prefix = "https://mirror.example/",
            expected_sha256 = valid_sha,
            mirror_always = true,
        })
        assert.equals(2, #c_pri)
        assert.is_true(c_pri[1].is_mirror)
        assert.is_false(c_pri[2].is_mirror)
    end)

    it("loads and validates bundled fonts.json and rejects unsafe or TTC/OTC catalogs", function()
        local cat = Catalog.new(".", TMP_ROOT .. "/state")
        local data, source, err = cat:loadCatalog()
        assert.is_nil(err)
        assert.equals("bundled", source)
        assert.is_not_nil(data)
        assert(#data.fonts > 0)

        local bad_ttc = TMP_ROOT .. "/bad_ttc.json"
        writeFile(bad_ttc, '{"fonts":[{"id":"x","name":"X","version":"1","format":"ttc","url":"https://a/b","target_filename":"x.ttc"}]}')
        local d1, e1 = cat:loadCatalogFromPath(bad_ttc)
        assert.is_nil(d1)
        assert.matches("TTC/OTC", e1)

        local bad_path = TMP_ROOT .. "/bad_path.json"
        writeFile(bad_path, '{"fonts":[{"id":"x","name":"X","version":"1","format":"ttf","url":"https://a/b","target_filename":"../evil.ttf"}]}')
        local d2, e2 = cat:loadCatalogFromPath(bad_path)
        assert.is_nil(d2)
        assert.matches("不安全", e2)
    end)

    it("validates safe paths, atomic writes, font magic headers, SHA-256, and /proc/meminfo", function()
        assert.is_true(Downloader.isSafeFilename("Iansui-Regular.ttf"))
        assert.is_false(Downloader.isSafeFilename("../evil.ttf"))
        assert.is_false(Downloader.isSafeFilename("a/b.ttf"))
        assert.is_false(Downloader.isSafeFilename(".."))

        assert.is_true(Downloader.isSafeRelPath("fonts/Iansui-Regular.ttf"))
        assert.is_false(Downloader.isSafeRelPath("/etc/passwd"))
        assert.is_false(Downloader.isSafeRelPath("fonts/../../evil.ttf"))
        assert.is_false(Downloader.isSafeRelPath("C:\\evil.ttf"))

        local target = TMP_ROOT .. "/font.ttf"
        local ok_w, err_w = Downloader.writeFileAtomic(target, "\0\1\0\0" .. string.rep("x", 16))
        assert.is_true(ok_w, err_w)
        assert.equals(20, #readFile(target))

        local ok_magic = Downloader.isValidFontBinary(target)
        assert.is_true(ok_magic)

        local bad_font = TMP_ROOT .. "/bad.ttf"
        writeFile(bad_font, "<html>error</html>")
        local ok_bad = Downloader.isValidFontBinary(bad_font)
        assert.is_false(ok_bad)

        -- SHA-256 and size verification
        local v_ok, v_sz, v_sha = Downloader.verifyFile(target, 20, string.rep("a", 64))
        assert.is_true(v_ok)
        assert.equals(20, v_sz)
        assert.equals(string.rep("a", 64), v_sha)

        local v_fail, v_err = Downloader.verifyFile(target, 20, string.rep("f", 64))
        assert.is_false(v_fail)
        assert.matches("SHA%-256", v_err)

        local v_sz_fail, v_sz_err = Downloader.verifyFile(target, 999, string.rep("a", 64))
        assert.is_false(v_sz_fail)
        assert.matches("大小不符", v_sz_err)

        local mem_path = TMP_ROOT .. "/meminfo"
        writeFile(mem_path, "MemTotal:       512000 kB\nMemFree:        100000 kB\nMemAvailable:   250000 kB\n")
        local mem = Downloader.getMemoryInfo(mem_path)
        assert.equals(512000, mem.total_kb)
        assert.equals(250000, mem.available_kb)
    end)

    it("blocks HTTPS to HTTP redirect downgrade in LuaSec fallback", function()
        Downloader.hasCurl = function()
            return false
        end
        Downloader.hasGnuWget = function()
            return false
        end
        mock_https_handler = function()
            return 1, 302, { location = "http://downgraded.example.com/font.ttf" }, "HTTP/1.1 302 Found"
        end
        local dest = TMP_ROOT .. "/dl.tmp"
        local ok, err = Downloader.downloadToFile("https://github.com/org/repo/font.ttf", dest, {})
        assert.is_false(ok)
        assert.matches("HTTPS 降級轉址", err)
    end)

    it("enforces HTTPS URLs and valid 64-hex SHA-256 on every entry in bundled fonts.json", function()
        local cat = Catalog.new(".", TMP_ROOT .. "/state_sec")
        local data, _, err = cat:loadCatalog()
        assert.is_nil(err)
        local checked = 0
        for _, font in ipairs(data.fonts) do
            local entries = {}
            if type(font.variants) == "table" and next(font.variants) ~= nil then
                for _, v in pairs(font.variants) do
                    table.insert(entries, v)
                end
            else
                table.insert(entries, font)
            end
            if type(font.fallback_pack) == "table" then
                table.insert(entries, font.fallback_pack)
            end
            for _, entry in ipairs(entries) do
                checked = checked + 1
                assert.matches("^https://", entry.url, "non-HTTPS url in fonts.json: " .. tostring(font.id))
                assert.is_true(
                    Mirror.isValidSha256(entry.sha256),
                    "missing or invalid SHA-256 in fonts.json: " .. tostring(font.id)
                )
            end
        end
        assert.is_true(checked >= 15)
        assert.equals(18, #data.fonts)
        local UI = dofile("ui.lua")
        local found_genryu = nil
        local found_bailu = nil
        for _, font in ipairs(data.fonts) do
            if font.id == "genryu_min2_tw_medium" then
                found_genryu = font
            elseif font.id == "bailukai_medium" then
                found_bailu = font
            end
        end
        assert.is_not_nil(found_genryu)
        assert.equals("otf", found_genryu.format)
        assert.is_not_nil(UI.getFontSummary(found_genryu))
        assert.is_not_nil(UI.getFontBadge(found_genryu))
        assert.is_not_nil(UI.getFontRelationText(found_genryu))
        assert.is_not_nil(UI.getFontLineage(found_genryu))
        assert.is_not_nil(found_bailu)
        assert.equals("S2T_T", found_bailu.default_variant)
        assert.equals("S2T_T", cat:getVariantKeys(found_bailu)[1])
    end)

    it("detects Kindle/Kobo/Android platform profiles and formats progress states cleanly", function()
        local Progress = dofile("progress.lua")
        assert.equals("512 KB", Progress.formatBytes(512 * 1024))
        assert.equals("2.5 MB", Progress.formatBytes(2.5 * 1024 * 1024))
        assert.matches("校驗 SHA%-256", Progress.formatProgressText("下載中", 0, 100, "verifying"))
        assert.matches("解壓字型", Progress.formatProgressText("下載中", 0, 100, "extracting"))
        assert.matches("寫入目標字型目錄", Progress.formatProgressText("下載中", 0, 100, "installing"))
        assert.matches("50%%", Progress.formatProgressText("下載字型\n點此取消", 500 * 1024, 1000 * 1024, "downloading"))
        assert.matches("鏡像下載中", Progress.formatProgressText("下載字型", 1024 * 1024, 2 * 1024 * 1024, "mirror"))

        local phase_file = TMP_ROOT .. "/phase.txt"
        writeFile(phase_file, "  verifying \n")
        assert.equals("verifying", Progress.readPhase(phase_file))

        package.loaded["datastorage"] = { getDataDir = function() return TMP_ROOT .. "/data" end }
        package.loaded["fontlist"] = { fontdir = TMP_ROOT .. "/fonts", getFontList = function() return {} end }
        package.loaded["ffi/util"] = { realpath = function(p) return p end }
        package.loaded["device"] = {
            isKindle = function() return false end,
            isKobo = function() return true end,
            isAndroid = function() return false end,
        }
        local Platform = dofile("platform.lua")
        local info = Platform.detect()
        assert.equals("kobo", info.id)
        assert.equals("/mnt/onboard/fonts", info.shared_dir)
        assert.is_true(info.shared_supported)
    end)

    it("keeps B&W buttons untouched and enables Kaleido-3 palette only on color screens", function()
        local UI = dofile("ui.lua")
        local ok_ffi, ffi = pcall(require, "ffi")
        local cdata_colors = {}
        if ok_ffi then
            pcall(ffi.cdef, "typedef struct { uint32_t v; } tf_test_rgb32;")
            pcall(ffi.metatype, "tf_test_rgb32", {
                __eq = function(a, b)
                    -- Mirror KOReader Blitbuffer ColorRGB32_mt.__eq crash on nil
                    local bv = b.v
                    return a.v == bv
                end,
            })
        end
        local function makeColor(hex)
            if ok_ffi then
                if not cdata_colors[hex] then
                    local num = tonumber((hex:gsub("^#", "")), 16) or 0
                    cdata_colors[hex] = ffi.new("tf_test_rgb32", num)
                end
                return cdata_colors[hex]
            end
            return "COLOR:" .. tostring(hex)
        end

        local store = {}
        _G.G_reader_settings = {
            readSetting = function(_, k) return store[k] end,
            saveSetting = function(_, k, v) store[k] = v end,
        }

        local function makeThemeDeps(is_color)
            local bb = {
                COLOR_BLACK = 0,
                COLOR_WHITE = 1,
                COLOR_DARK_GRAY = 2,
                COLOR_LIGHT_GRAY = 3,
                colorFromString = function(hex) return makeColor(hex) end,
            }
            return {
                Blitbuffer = bb,
                Device = { screen = { isColorEnabled = function() return is_color end } },
                sc = function(v) return v end,
                getFace = function() return {} end,
                TextWidget = { new = function(_, o) o.getSize = function() return { w = 40, h = 20 } end return o end },
                Button = {
                    new = function(_, o)
                        o.frame = { color = o.background or o.border_color }
                        return o
                    end,
                },
            }
        end

        local bw_deps = makeThemeDeps(false)
        assert.is_false(UI.getTheme(bw_deps).is_color)
        assert.is_nil(UI.getCategoryColor(bw_deps, { id = "bpmf_zihikai_std", category = "注音字型" }))

        local c_deps = makeThemeDeps(true)
        local c_theme = UI.getTheme(c_deps)
        assert.is_true(c_theme.is_color)
        assert.equals(c_deps.Blitbuffer.COLOR_BLACK, c_theme.text)
        assert.equals(makeColor("#A85224"), c_theme.brand)
        assert.equals(makeColor("#F6DEC9"), c_theme.primary_bg)
        assert.equals(makeColor("#C0392B"), UI.getCategoryColor(c_deps, { id = "bpmf_zihikai_std", category = "注音字型" }))
        assert.equals(makeColor("#1A5FA8"), UI.getCategoryColor(c_deps, { id = "fanwun_ming_medium", category = "明體" }))

        store[UI.SETTING_COLOR_UI] = "bw"
        assert.is_false(UI.getTheme(c_deps).is_color)
        assert.is_nil(UI.getCategoryColor(c_deps, { id = "fanwun_ming_medium", category = "明體" }))
        store[UI.SETTING_COLOR_UI] = nil
    end)

    it("uses single appbar.menu overflow button and anchored menu on HomeView", function()
        local UI = dofile("ui.lua")
        local created_icons = {}
        local created_buttons = {}
        local last_dialog = nil

        local function mkWidget(kind)
            return {
                extend = function(self, o)
                    o = o or {}
                    setmetatable(o, { __index = self })
                    return o
                end,
                new = function(self, o)
                    o = o or {}
                    setmetatable(o, { __index = self })
                    o._kind = kind
                    if kind == "IconWidget" and o.icon then
                        table.insert(created_icons, o.icon)
                    elseif kind == "Button" then
                        table.insert(created_buttons, o)
                        o.frame = { color = o.background or o.border_color }
                    elseif kind == "ButtonDialog" then
                        last_dialog = o
                        local by_id = {}
                        for _, row in ipairs(o.buttons or {}) do
                            for _, entry in ipairs(row) do
                                by_id[entry.id] = {
                                    text = entry.text,
                                    text_font_size = entry.text_font_size,
                                    label_widget = { free = function() end },
                                    label_container = { dimen = { w = 260 } },
                                }
                            end
                        end
                        o.buttontable = {
                            getButtonById = function(_, id) return by_id[id] end,
                        }
                    end
                    o.getSize = o.getSize or function()
                        return { w = o.width or 100, h = o.height or 40 }
                    end
                    return o
                end,
            }
        end

        local deps = {
            Blitbuffer = { COLOR_BLACK = 0, COLOR_WHITE = 1, COLOR_DARK_GRAY = 2, COLOR_LIGHT_GRAY = 3 },
            Device = { screen = { getWidth = function() return 1072 end, getHeight = function() return 1448 end } },
            Geom = mkWidget("Geom"),
            GestureRange = mkWidget("GestureRange"),
            FocusManager = mkWidget("FocusManager"),
            InputContainer = mkWidget("InputContainer"),
            Button = mkWidget("Button"),
            ButtonDialog = mkWidget("ButtonDialog"),
            IconWidget = mkWidget("IconWidget"),
            TextWidget = mkWidget("TextWidget"),
            TextBoxWidget = mkWidget("TextBoxWidget"),
            VerticalGroup = mkWidget("VerticalGroup"),
            HorizontalGroup = mkWidget("HorizontalGroup"),
            VerticalSpan = mkWidget("VerticalSpan"),
            HorizontalSpan = mkWidget("HorizontalSpan"),
            LineWidget = mkWidget("LineWidget"),
            LeftContainer = mkWidget("LeftContainer"),
            RightContainer = mkWidget("RightContainer"),
            CenterContainer = mkWidget("CenterContainer"),
            BottomContainer = mkWidget("BottomContainer"),
            OverlapGroup = mkWidget("OverlapGroup"),
            FrameContainer = mkWidget("FrameContainer"),
            UIManager = { show = function() end, close = function() end, setDirty = function() end },
            sc = function(v) return v end,
            getFace = function() return {} end,
        }

        local FontCard = UI._buildFontCardClass(deps)
        local HomeView = UI._buildHomeViewClass(deps, FontCard)
        local stub_plugin = {
            catalog = {
                loadCatalog = function() return { fonts = {} }, nil, nil end,
                loadInstalled = function() return {} end,
                getFontStatus = function() return "not_installed", nil end,
                getVariantKeys = function() return {} end,
                resolveFontTarget = function() return { download_size = 1024 } end,
            },
            getInstallMode = function() return "koreader" end,
            getTargetDir = function() return "/tmp" end,
            platform_info = { label = "Kindle" },
            openBeginnerGuide = function() end,
        }
        local view = HomeView:new{ plugin = stub_plugin }
        view:init()
        local found_menu_btn = false
        for _, b in ipairs(created_buttons) do
            if b.icon == "appbar.menu" then
                found_menu_btn = true
                assert.equals(0, b.bordersize)
            end
        end
        assert.is_true(found_menu_btn)

        view:openOverflowMenu()
        assert.is_not_nil(last_dialog)
        assert.equals(4, #last_dialog.buttons)
        assert.equals("guide", last_dialog.buttons[1][1].id)
        assert.equals("settings", last_dialog.buttons[2][1].id)
        assert.equals("check_update", last_dialog.buttons[3][1].id)
        assert.equals("exit", last_dialog.buttons[4][1].id)
        table.sort(created_icons)
        assert.equals("appbar.settings,appbar.tools,close,info", table.concat(created_icons, ","))
    end)

    it("renders rounded B&W primary CTAs and filter chips without invertRect preselect", function()
        local UI = dofile("ui.lua")
        local created_buttons = {}

        local function mkWidget(kind)
            return {
                extend = function(self, o)
                    o = o or {}
                    setmetatable(o, { __index = self })
                    return o
                end,
                new = function(self, o)
                    o = o or {}
                    setmetatable(o, { __index = self })
                    o._kind = kind
                    if kind == "Button" then
                        o.frame = { color = o.background or o.border_color }
                        o.label_widget = { fgcolor = 0 }
                        table.insert(created_buttons, o)
                    end
                    o.getSize = o.getSize or function()
                        return { w = o.width or 100, h = o.height or 40 }
                    end
                    if kind == "InputContainer" and type(o.init) == "function" and not o._skip_auto_init then
                        o:init()
                    end
                    return o
                end,
            }
        end

        local bb = {
            COLOR_BLACK = 0,
            COLOR_WHITE = 1,
            COLOR_DARK_GRAY = 2,
            COLOR_LIGHT_GRAY = 3,
        }
        local deps = {
            Blitbuffer = bb,
            Device = { screen = { getWidth = function() return 1072 end, getHeight = function() return 1448 end } },
            Geom = mkWidget("Geom"),
            GestureRange = mkWidget("GestureRange"),
            FocusManager = mkWidget("FocusManager"),
            InputContainer = mkWidget("InputContainer"),
            Button = mkWidget("Button"),
            ButtonDialog = mkWidget("ButtonDialog"),
            IconWidget = mkWidget("IconWidget"),
            TextWidget = mkWidget("TextWidget"),
            TextBoxWidget = mkWidget("TextBoxWidget"),
            VerticalGroup = mkWidget("VerticalGroup"),
            HorizontalGroup = mkWidget("HorizontalGroup"),
            VerticalSpan = mkWidget("VerticalSpan"),
            HorizontalSpan = mkWidget("HorizontalSpan"),
            LineWidget = mkWidget("LineWidget"),
            LeftContainer = mkWidget("LeftContainer"),
            RightContainer = mkWidget("RightContainer"),
            CenterContainer = mkWidget("CenterContainer"),
            BottomContainer = mkWidget("BottomContainer"),
            OverlapGroup = mkWidget("OverlapGroup"),
            FrameContainer = mkWidget("FrameContainer"),
            UIManager = { show = function() end, close = function() end, setDirty = function() end },
            sc = function(v) return v end,
            getFace = function() return {} end,
        }

        local FontCard = UI._buildFontCardClass(deps)
        local HomeView = UI._buildHomeViewClass(deps, FontCard)
        local sample_font = {
            id = "iansui",
            name = "芫荽",
            category = "楷書",
            supports_s2t = false,
            recommended = false,
            variants = { default = { download_size = 4600000 } },
        }
        local stub_plugin = {
            catalog = {
                loadCatalog = function() return { fonts = { sample_font } }, nil, nil end,
                loadInstalled = function() return {} end,
                getFontStatus = function() return "not_installed", nil end,
                getVariantKeys = function() return { "default" } end,
                resolveFontTarget = function() return { download_size = 4600000 } end,
            },
            getInstallMode = function() return "koreader" end,
            getTargetDir = function() return "/tmp" end,
            platform_info = { label = "Kindle" },
            openBeginnerGuide = function() end,
        }
        local view = HomeView:new{ plugin = stub_plugin, _skip_auto_init = true }
        view:init()

        local found_all_chip = false
        local found_unselected_chip = false
        local found_install_cta = false
        for _, b in ipairs(created_buttons) do
            assert.is_false(b.preselect == true)
            if b.text == "全部" then
                found_all_chip = true
                assert.equals(bb.COLOR_LIGHT_GRAY, b.background)
                assert.equals(bb.COLOR_BLACK, b.frame.color)
                assert.equals(2, b.bordersize)
            elseif b.text == "★精選" then
                found_unselected_chip = true
                assert.equals(bb.COLOR_WHITE, b.background)
                assert.equals(bb.COLOR_DARK_GRAY, b.frame.color)
                assert.equals(1, b.bordersize)
            elseif b.text == "安裝" then
                found_install_cta = true
                assert.equals(bb.COLOR_LIGHT_GRAY, b.background)
                assert.equals(bb.COLOR_BLACK, b.frame.color)
                assert.equals(bb.COLOR_BLACK, b.label_widget.fgcolor)
                assert.equals(2, b.bordersize)
            end
        end
        assert.is_true(found_all_chip)
        assert.is_true(found_unselected_chip)
        assert.is_true(found_install_cta)
    end)

    it("validates fallback_pack security rules in Catalog", function()
        local function checkWithPack(url, sha, fname)
            local json_str = string.format(
                '{"schema_version":1,"fonts":[{"id":"test_cns","name":"Test CNS","version":"1.0",'
                    .. '"format":"ttf","url":"https://github.com/org/repo/releases/download/v1/Main.ttf",'
                    .. '"sha256":"%s","target_filename":"Main.ttf",'
                    .. '"fallback_pack":{"id":"test_extb","label":"Ext-B","url":"%s",'
                    .. '"sha256":"%s","target_filename":"%s"}}]}',
                string.rep("a", 64),
                url,
                sha,
                fname
            )
            local cat = Catalog.new(".", TMP_ROOT .. "/state_fb")
            local tmp_json = TMP_ROOT .. "/fb_test.json"
            writeFile(tmp_json, json_str)
            return cat:loadCatalogFromPath(tmp_json)
        end

        local valid_url = "https://github.com/org/repo/releases/download/v1/ExtB.ttf"
        local valid_sha = string.rep("b", 64)
        assert.is_not_nil((checkWithPack(valid_url, valid_sha, "ExtB.ttf")))

        local d1, e1 = checkWithPack("http://github.com/org/repo/ExtB.ttf", valid_sha, "ExtB.ttf")
        assert.is_nil(d1)
        assert.matches("HTTPS", e1)

        local d2, e2 = checkWithPack(valid_url, "not_a_sha", "ExtB.ttf")
        assert.is_nil(d2)
        assert.matches("sha256", e2)

        local d3, e3 = checkWithPack(valid_url, valid_sha, "../escape.ttf")
        assert.is_nil(d3)
        assert.matches("不安全", e3)

        local d4, e4 = checkWithPack(valid_url, valid_sha, "ExtB.ttc")
        assert.is_nil(d4)
        assert.matches("TTC", e4)
    end)

    it("provides CNS 11643 metadata, decluttered HomeView header, page jump, and card-based SettingsView", function()
        local UI = dofile("ui.lua")
        local sung = { id = "cns_tw_sung", name = "全字庫正宋體（TW-Sung）" }
        local kai = { id = "cns_tw_kai", name = "全字庫正楷體（TW-Kai）" }
        assert.matches("Ext%-B", UI.getFontSummary(sung))
        assert.matches("Ext%-B", UI.getFontSummary(kai))
        assert.matches("官方", UI.getFontBadge(sung))
        assert.matches("官方", UI.getFontBadge(kai))
        assert.matches("CNS 11643", UI.getFontRelationText(sung))
        assert.matches("CNS 11643", UI.getFontRelationText(kai))
        assert.matches("CNS 11643", UI.getFontLineage(sung))
        assert.matches("CNS 11643", UI.getFontLineage(kai))

        local guide_text = UI.buildBeginnerGuideText({ label = "Kindle" })
        assert.matches("OGDL%-TW%-1%.0", guide_text)
        assert.matches("全字庫", guide_text)

        local created_texts = {}
        local created_buttons = {}
        local last_dialog = nil
        local function mkWidget(name)
            return {
                new = function(self, o)
                    o = o or {}
                    setmetatable(o, { __index = self })
                    o._name = name
                    if type(o.text) == "string" then
                        table.insert(created_texts, o.text)
                    end
                    o.getSize = o.getSize or function() return { w = 100, h = 40 } end
                    if name == "InputContainer" and type(o.init) == "function" then
                        o:init()
                    end
                    return o
                end,
                extend = function(self, o)
                    o = o or {}
                    setmetatable(o, { __index = self })
                    return o
                end,
            }
        end
        local deps = {
            Blitbuffer = { COLOR_BLACK = 0, COLOR_WHITE = 1, COLOR_DARK_GRAY = 2, COLOR_LIGHT_GRAY = 3 },
            Device = {
                screen = {
                    getWidth = function() return 1072 end,
                    getHeight = function() return 1448 end,
                    isColorEnabled = function() return true end,
                },
            },
            Geom = { new = function(_, o) return o end },
            GestureRange = { new = function(_, o) return o end },
            FocusManager = mkWidget("FocusManager"),
            InputContainer = mkWidget("InputContainer"),
            Button = {
                new = function(_, o)
                    o = o or {}
                    table.insert(created_buttons, o)
                    function o:getSize() return { w = 80, h = 40 } end
                    return o
                end,
            },
            ButtonDialog = {
                new = function(_, o)
                    last_dialog = o
                    return o
                end,
            },
            TextWidget = mkWidget("TextWidget"),
            TextBoxWidget = mkWidget("TextBoxWidget"),
            VerticalGroup = mkWidget("VerticalGroup"),
            HorizontalGroup = mkWidget("HorizontalGroup"),
            VerticalSpan = mkWidget("VerticalSpan"),
            HorizontalSpan = mkWidget("HorizontalSpan"),
            LineWidget = mkWidget("LineWidget"),
            LeftContainer = mkWidget("LeftContainer"),
            RightContainer = mkWidget("RightContainer"),
            CenterContainer = mkWidget("CenterContainer"),
            BottomContainer = mkWidget("BottomContainer"),
            OverlapGroup = mkWidget("OverlapGroup"),
            FrameContainer = mkWidget("FrameContainer"),
            UIManager = { show = function() end, close = function() end, setDirty = function() end },
            sc = function(v) return v end,
            getFace = function() return {} end,
        }

        local fake_fonts = {}
        for i = 1, 18 do
            table.insert(fake_fonts, {
                id = (i == 1) and "cns_tw_sung" or ("f" .. i),
                name = "字型 " .. i,
                category = "宋體",
                fallback_pack = (i == 1) and { label = "Ext-B", download_size = 1024 } or nil,
            })
        end
        local stub_plugin = {
            catalog = {
                loadCatalog = function() return { fonts = fake_fonts }, nil, nil end,
                loadInstalled = function() return {} end,
                getFontStatus = function() return "installed", nil end,
                getVariantKeys = function() return {} end,
                resolveFontTarget = function() return { download_size = 1024 } end,
            },
            getFallbackPackStatus = function(_, font)
                if font and font.id == "cns_tw_sung" then
                    return { pack = font.fallback_pack, exists = true, active = true }
                end
                return nil
            end,
            getInstallMode = function() return "koreader" end,
            getTargetDir = function() return "/tmp" end,
            getMirrorSummaryLabel = function() return "未啟用" end,
            getCatalogSourceLabel = function() return "內建清單" end,
            platform_info = { label = "Android 閱讀器" },
            openBeginnerGuide = function() end,
        }

        local FontCard = UI._buildFontCardClass(deps)
        local HomeView = UI._buildHomeViewClass(deps, FontCard)
        local home = HomeView:new{ plugin = stub_plugin }
        home:init()

        -- Main header should NOT show redundant Android mode summary subtitle
        local all_text = table.concat(created_texts, "\n")
        assert.is_nil(all_text:find("Android 閱讀器 · 僅供 KOReader 使用", 1, true))
        -- Active Ext-B badge should appear on FontCard
        assert.matches("✓Ext%-B", all_text)

        -- Quick page jump appears when total_pages > 2
        local jump_btn = nil
        for _, b in ipairs(created_buttons) do
            if type(b.text) == "string" and b.text:find("▾", 1, true) then
                jump_btn = b
                break
            end
        end
        assert.is_not_nil(jump_btn)
        jump_btn.callback()
        assert.is_not_nil(last_dialog)
        assert.matches("快速跳頁", last_dialog.title)

        -- Full-screen card-based SettingsView
        created_texts = {}
        created_buttons = {}
        local fake_gs = {}
        local prev_gs = _G.G_reader_settings
        _G.G_reader_settings = {
            readSetting = function(_, k) return fake_gs[k] end,
            saveSetting = function(_, k, v) fake_gs[k] = v end,
        }
        local changed_hits = 0
        local SettingsView = UI._buildSettingsViewClass(deps)
        local sv = SettingsView:new{
            plugin = stub_plugin,
            on_changed = function() changed_hits = changed_hits + 1 end,
        }
        sv:init()
        local settings_text = table.concat(created_texts, "\n")
        assert.matches("安裝與外觀", settings_text)
        assert.matches("Android 閱讀器 · 僅供 KOReader 使用", settings_text)
        assert.matches("下載與清單來源", settings_text)
        assert.matches("診斷與授權", settings_text)

        local bw_btn = nil
        for _, b in ipairs(created_buttons) do
            if b.text == "僅黑白" then
                bw_btn = b
                break
            end
        end
        assert.is_not_nil(bw_btn)
        bw_btn.callback()
        assert.equals("bw", fake_gs[UI.SETTING_COLOR_UI])
        assert.equals(1, changed_hits)
        _G.G_reader_settings = prev_gs
    end)
end)
