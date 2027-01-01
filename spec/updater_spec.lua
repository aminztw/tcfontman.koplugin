describe("TCFontMan Updater", function()
    local Updater = dofile("updater.lua")

    local function minimalJsonDecode(str)
        local t = {}
        local ver = str:match('"version"%s*:%s*"([^"]+)"')
        local tag = str:match('"tag"%s*:%s*"([^"]+)"')
        local url = str:match('"zip_url"%s*:%s*"([^"]+)"')
        local sha = str:match('"zip_sha256"%s*:%s*"([^"]+)"')
        local sz = str:match('"zip_size_bytes"%s*:%s*(%d+)')
        local zh = str:match('"zh_TW"%s*:%s*"([^"]+)"')
        t.version = ver
        t.tag = tag
        t.zip_url = url
        t.zip_sha256 = sha
        t.zip_size_bytes = sz and tonumber(sz) or nil
        if zh then
            t.release_notes_i18n = { zh_TW = zh }
        end
        return t
    end

    it("compares semantic versions accurately", function()
        assert.equals(-1, Updater.compareVersions("1.2.6", "1.2.7"))
        assert.equals(0, Updater.compareVersions("v1.2.6", "1.2.6"))
        assert.equals(-1, Updater.compareVersions("1.2.0", "1.10.0"))
        assert.equals(1, Updater.compareVersions("2.0.0", "1.9.9"))
    end)

    it("validates SHA-256 and HTTPS URL in parseManifest", function()
        local sha = string.rep("a", 64)
        local raw = string.format(
            '\239\187\191{"version":"1.3.0","tag":"v1.3.0","zip_url":"https://example.test/tc.zip","zip_sha256":"%s","zip_size_bytes":2048,"release_notes_i18n":{"zh_TW":"新版發布"}}',
            sha:upper()
        )
        local info, err = Updater.parseManifest(raw, { json_decode = minimalJsonDecode })
        assert.is_nil(err)
        assert.equals("1.3.0", info.version)
        assert.equals(sha, info.zip_sha256)
        assert.is_true(info.zip_url_safe)
        assert.equals("新版發布", info.notes)

        local insecure = Updater.parseManifest(
            '{"version":"1.3.0","zip_url":"http://example.test/tc.zip","zip_sha256":"' .. sha .. '"}',
            { json_decode = minimalJsonDecode }
        )
        assert.is_false(insecure.zip_url_safe)

        local bad_sha = Updater.parseManifest(
            '{"version":"1.3.0","zip_url":"https://example.test/tc.zip","zip_sha256":"nope"}',
            { json_decode = minimalJsonDecode }
        )
        assert.is_nil(bad_sha.zip_sha256)
    end)

    it("installs atomically, rejects bad checksum/syntax, and rolls back on swap failure", function()
        local ok_lfs, lfs = pcall(require, "lfs")
        if not ok_lfs then
            return
        end
        local tmp_root = "/tmp/tcfontman_ota_test_" .. tostring(os.time())
        local plugin_dir = tmp_root .. "/tcfontman.koplugin"
        local zip_src = tmp_root .. "/src/tcfontman.koplugin"
        os.execute(string.format("rm -rf %q && mkdir -p %q %q", tmp_root, plugin_dir, zip_src))

        local function writeFile(path, content)
            local f = assert(io.open(path, "wb"))
            f:write(content)
            f:close()
        end

        local function buildZip(target_zip, bad_lua)
            for _, f in ipairs({ "platform.lua", "catalog.lua", "mirror.lua", "progress.lua", "downloader.lua", "ui.lua", "updater.lua" }) do
                writeFile(zip_src .. "/" .. f, "return {}\n")
            end
            writeFile(zip_src .. "/_meta.lua", 'return { version = "1.3.0" }\n')
            writeFile(zip_src .. "/main.lua", bad_lua and "local x = (\n" or "return {}\n")
            writeFile(zip_src .. "/fonts.json", '{"fonts":[]}\n')
            os.remove(target_zip)
            local ok = os.execute(string.format("cd %q && zip -q -r %q tcfontman.koplugin", tmp_root .. "/src", target_zip))
            assert.is_true(ok == 0 or ok == true)
        end

        local function copyFile(src, dst)
            local sf = assert(io.open(src, "rb"))
            local data = sf:read("*a")
            sf:close()
            writeFile(dst, data)
            return true
        end

        writeFile(plugin_dir .. "/_meta.lua", 'return { version = "1.2.6" }\n')
        local good_zip = tmp_root .. "/good.zip"
        buildZip(good_zip, false)
        local good_sha = assert(Updater.sha256File(good_zip))

        -- Bad checksum rejected
        local ok1, err1 = Updater.installUpdate({
            version = "1.3.0",
            tag = "v1.3.0",
            zip_url = "https://example.test/tc.zip",
            zip_sha256 = string.rep("0", 64),
        }, {
            plugin_dir = plugin_dir,
            lfs = lfs,
            download_fn = function(_, dst) return copyFile(good_zip, dst) end,
        })
        assert.is_false(ok1)
        assert.equals("checksum_mismatch", err1)

        -- Bad Lua syntax rejected
        local bad_zip = tmp_root .. "/bad.zip"
        buildZip(bad_zip, true)
        local bad_sha = assert(Updater.sha256File(bad_zip))
        local ok2, err2 = Updater.installUpdate({
            version = "1.3.0",
            tag = "v1.3.0",
            zip_url = "https://example.test/tc.zip",
            zip_sha256 = bad_sha,
        }, {
            plugin_dir = plugin_dir,
            lfs = lfs,
            download_fn = function(_, dst) return copyFile(bad_zip, dst) end,
        })
        assert.is_false(ok2)
        assert.matches("lua_syntax_error", tostring(err2))

        -- Swap failure rolls back
        local calls = 0
        local ok3, err3 = Updater.installUpdate({
            version = "1.3.0",
            tag = "v1.3.0",
            zip_url = "https://example.test/tc.zip",
            zip_sha256 = good_sha,
        }, {
            plugin_dir = plugin_dir,
            lfs = lfs,
            download_fn = function(_, dst) return copyFile(good_zip, dst) end,
            rename_fn = function(src, dst)
                calls = calls + 1
                if calls == 2 then
                    return nil, "mock_fail"
                end
                return os.rename(src, dst)
            end,
        })
        assert.is_false(ok3)
        assert.matches("swap_failed", tostring(err3))
        assert.matches("1.2.6", io.open(plugin_dir .. "/_meta.lua", "rb"):read("*a"))

        -- Success replaces _meta.lua atomically
        local ok4, res4 = Updater.installUpdate({
            version = "1.3.0",
            tag = "v1.3.0",
            zip_url = "https://example.test/tc.zip",
            zip_sha256 = good_sha,
        }, {
            plugin_dir = plugin_dir,
            lfs = lfs,
            download_fn = function(_, dst) return copyFile(good_zip, dst) end,
        })
        assert.is_true(ok4)
        assert.equals("1.3.0", res4.version)
        assert.matches("1.3.0", io.open(plugin_dir .. "/_meta.lua", "rb"):read("*a"))

        -- Read-only system dir blocked
        local can_sys, sys_err = Updater.canSelfUpdate({ plugin_dir = "/system/koreader/plugins/tcfontman.koplugin" })
        assert.is_false(can_sys)
        assert.equals("read_only_system_dir", sys_err)

        os.execute(string.format("rm -rf %q", tmp_root))
    end)
end)
