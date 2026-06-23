-- volume-persist.lua (暴力硬锁版)
local path = mp.command_native({"expand-path", "~~/volume.txt"})

-- 从文件读取
local function read_volume()
    local file = io.open(path, "r")
    if file then
        local volume = tonumber(file:read("*all"))
        file:close()
        return volume
    end
    return nil
end

-- 写入文件
local function write_volume(volume)
    local file = io.open(path, "w")
    if file then
        file:write(tostring(volume))
        file:close()
    end
end

-- 强制应用音量
local function enforce()
    local saved = read_volume()
    if saved then
        mp.set_property_number("volume", saved)
    end
end

-- 【核心防御 1】：每隔 0.5 秒雷打不动地检查并保存当前音量
mp.add_periodic_timer(0.5, function()
    local current_vol = mp.get_property_number("volume")
    -- 只有当视频正常播放、且音量有效时才记录
    if current_vol and mp.get_property("core-idle") ~= "yes" then
        write_volume(current_vol)
    end
end)

-- 【核心防御 2】：换视频、重开视频时，在 0.05秒 和 0.2秒 连续强行覆盖
mp.register_event("file-loaded", function()
    mp.add_timeout(0.05, enforce)
    mp.add_timeout(0.2, enforce)
end)