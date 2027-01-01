-- Zero-dependency LuaJIT unit test runner for tcfontman.koplugin
package.path = "spec/?.lua;?.lua;" .. package.path

local passed = 0
local failed = 0
local failures = {}
local suite_stack = {}

local function makeAssert()
    local a = {}
    setmetatable(a, {
        __call = function(__, cond, msg)
            if not cond then
                error(msg or "assertion failed", 2)
            end
            return cond
        end,
    })
    function a.is_true(v, msg)
        if v ~= true then
            error(msg or ("expected true, got " .. tostring(v)), 2)
        end
    end
    function a.is_false(v, msg)
        if v ~= false then
            error(msg or ("expected false, got " .. tostring(v)), 2)
        end
    end
    function a.is_nil(v, msg)
        if v ~= nil then
            error(msg or ("expected nil, got " .. tostring(v)), 2)
        end
    end
    function a.is_not_nil(v, msg)
        if v == nil then
            error(msg or "expected non-nil value", 2)
        end
    end
    function a.equals(expected, actual, msg)
        if expected ~= actual then
            error(msg or string.format("expected %q, got %q", tostring(expected), tostring(actual)), 2)
        end
    end
    function a.matches(pattern, str, msg)
        if type(str) ~= "string" or not str:find(pattern) then
            error(msg or string.format("expected %q to match %q", tostring(str), tostring(pattern)), 2)
        end
    end
    return a
end

_G.assert = makeAssert()

function _G.describe(name, fn)
    table.insert(suite_stack, { name = name, before_each = {}, after_each = {} })
    fn()
    table.remove(suite_stack)
end

function _G.before_each(fn)
    local s = suite_stack[#suite_stack]
    if s then
        table.insert(s.before_each, fn)
    end
end

function _G.after_each(fn)
    local s = suite_stack[#suite_stack]
    if s then
        table.insert(s.after_each, fn)
    end
end

function _G.it(name, fn)
    local parts = {}
    for __, s in ipairs(suite_stack) do
        table.insert(parts, s.name)
    end
    table.insert(parts, name)
    local full_name = table.concat(parts, " > ")

    local function runHooks(kind)
        for __, s in ipairs(suite_stack) do
            for __, hook in ipairs(s[kind]) do
                hook()
            end
        end
    end

    local ok, err = xpcall(function()
        runHooks("before_each")
        local test_ok, test_err = xpcall(fn, debug.traceback)
        runHooks("after_each")
        if not test_ok then
            error(test_err, 0)
        end
    end, debug.traceback)

    if ok then
        passed = passed + 1
        io.write("  ✓ " .. full_name .. "\n")
    else
        failed = failed + 1
        table.insert(failures, { name = full_name, err = err })
        io.write("  ✗ " .. full_name .. "\n")
    end
end

local spec_files = {
    "spec/tcfontman_spec.lua",
    "spec/updater_spec.lua",
}

for __, file in ipairs(spec_files) do
    io.write("\n[" .. file .. "]\n")
    local chunk, load_err = loadfile(file)
    if not chunk then
        failed = failed + 1
        table.insert(failures, { name = file, err = load_err })
        io.write("  ✗ LOAD ERROR: " .. tostring(load_err) .. "\n")
    else
        local ok, run_err = xpcall(chunk, debug.traceback)
        if not ok then
            failed = failed + 1
            table.insert(failures, { name = file, err = run_err })
            io.write("  ✗ RUNTIME ERROR: " .. tostring(run_err) .. "\n")
        end
    end
end

io.write(string.format("\n結果：%d 通過，%d 失敗\n", passed, failed))
if failed > 0 then
    io.write("\n失敗詳情：\n")
    for __, f in ipairs(failures) do
        io.write("\n--- " .. f.name .. " ---\n" .. tostring(f.err) .. "\n")
    end
    os.exit(1)
end
