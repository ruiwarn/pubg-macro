-- Soldier76 G HUB v2.6.3 · G6 按下 500ms 后立即切换 · Lua 5.1 兼容
-- 单独调枪只改 GunData 中该枪的 ballistic；切换声音由 scopeFeedback 控制。
UserConfig = {
    -- 【1】当前枪号：必须与你游戏里实际拿的枪一致，不会自动识别
    -- 注意填 GunData 里的枪号（如 15=M16A4、2=M416、7=Beryl），不是左边的鼠标按键号
    currentGun = 15,
    -- 枪号和枪名以 GunData 为准；currentGun 和快捷键目标需指向存在的枪号。

    -- 快捷切枪：先松开左键，按住 Alt 再按 DPI＋/DPI－/G9/G5；格式为 [鼠标按键号] = 枪号。
    -- 按钮编号暂按 DPI＋=8、DPI－=7、G9=9、G5=5；若本机不同，修改左边的编号。
    -- 在 G HUB 中取消这些按钮的原分配，避免切枪时同时触发原操作。
    gunSwitch = {
        [8] = 7,  -- 按键8(DPI＋) -> 7号枪：Beryl M762
        [7] = 2,  -- 按键7(DPI－) -> 2号枪：M416（M4）
        [9] = 6,  -- 按键9(G9)   -> 6号枪：AUG
        [5] = 15, -- 按键5(G5)   -> 15号枪：M16A4
        [4] = 22, -- 按键4(G4)   -> 22号枪：Mini-14
    },
    -- 当前枪名和序号显示在 G HUB 脚本编辑器下方的输出栏。

    -- 【2】整体下压力：影响基础镜和 4x；这是脚本倍率，不是游戏灵敏度
    -- 弹着点整体上爬：增大，例如 1.00 -> 1.05；整体下沉：减小到 0.95
    -- 每次 0.05，接近合适后每次 0.01；不要同时改 DPI/游戏灵敏度/配件。
    sensitivity = 3.3,

    -- 【3】只在“基础镜已调好，4x 仍不合适”时调：仅影响 G6 开启的 4x
    -- 上爬增大，例如 3.9 -> 4.0；下沉减小到 3.8；与 sensitivity 相乘。
    scope4x = 5.4,

    -- 【4】基础镜系数：红点/全息先保持 1.0，主要通过 sensitivity 调力度
    -- 与 sensitivity 相乘；G6 开启 4x 时由 scope4x 替代，不再额外相乘。
    scope = 1.0,

    -- 【5】高低提示音：Windows“切换键”需开启；高音/Scroll Lock 亮=4x，低音/灭=基础镜
    -- false 恢复无反馈；true 会使用 Scroll Lock 状态，不要将它绑定为游戏操作。
    scopeFeedback = false,

    -- 【6】G6 计时：按下后到达此毫秒数就立即切换，不等松开。
    -- G HUB 无法轮询 G6 状态，所以提前松开也会在 500ms 时切换；切换前松开左键。
    scopeHoldMs = 500,

    -- ---------------- 不常改 ----------------
    scopeToggleButton = 0, -- G6 狙击键按下到达门槛：基础镜 <-> 4x，原来是6,关闭4倍模式改成0
    allowFallback = false, -- 保持 false；枪号错误时不下拉
    power = 5,            -- 仅枪号不存在且 allowFallback=true 时生效，正常调参不用它
}

-- ============================================================
-- 2026-09-13 核对 kiccer/Soldier76 master: 1b5a2bc630361b7954fbc7805c1ac94e587e4a94
-- 12 把逐发曲线源自 2020-11-07 的上游表；不是 2026 游戏版本实测数据。
-- 部分射击间隔按官方补丁公布 RPM 更新；依据详见 DATA_AUDIT.md。
-- 先按右键，再按左键：按逐发累计曲线平滑输出整数位移。
-- 单个 PUBG 配置：G6 狙击键切换基础倍镜 / 4x，切回配置恢复基础倍镜。
-- 切换前先松开左键；G HUB 同步事件循环不能在开火循环内处理 G6 事件。
-- G6 在本机原配置中已取消分配；请保持取消分配，避免同时触发原生 DPI Shift。
-- ============================================================


-- ballistic 每项为 {本段结束点序号, 本段每点力度}，力度仍乘公共 sensitivity 和倍镜系数。
-- 调单把枪只需改、增加或删除该枪的分段；结束点须为递增整数（最多 1000），力度须为非负数，可用小数。
-- 例如 {4,18},{10,24} 表示第 5～10 点均用 24。
-- 整把枪可直接新增或删除；[枪号] 须唯一，可以不连续，删除后无需重排编号。
-- timeOrigin=1 将 {1,0} 作为开火时的零锚点；省略或填 0 保留旧估算曲线的起始时序。
-- 复制条目时保留 timeOrigin；时序跟随枪的数据，与枪号无关。
-- singleFire=true 启用单发枪按住左键自动连点，省略或 false 保持全自动纯压枪。
GunData = {
    [1]  = { name = "AKM",       interval = 99,  timeOrigin = 1, ballistic = { {1,0},{2,42},{5,25},{10,32},{15,40},{20,40},{25,40},{30,40},{35,40},{40,40} } },
    [2]  = { name = "M416",      interval = 85,  timeOrigin = 1, ballistic = { {1,0},{2,35},{4,30},{6,30},{10,30},{15,35},{20,35},{25,35},{30,35},{35,35},{40,35} } },
    [3]  = { name = "QBZ",       interval = 92,  timeOrigin = 1, ballistic = { {1,0},{2,34},{5,18},{10,22},{15,32},{20,34},{25,36},{30,36},{35,36},{40,36} } },
    [4]  = { name = "G36C",      interval = 86,  timeOrigin = 1, ballistic = { {1,0},{2,40},{5,16},{10,26},{15,30},{20,34},{25,36},{30,36},{35,36},{40,36} } },
    [5]  = { name = "SCAR-L",    interval = 60000/650, timeOrigin = 1, ballistic = { {1,0},{2,30},{5,20},{10,24},{15,28},{20,32},{25,32},{30,32},{35,32},{40,32} } },
    [6]  = { name = "AUG",       interval = 60000/720, timeOrigin = 1,  ballistic = { {1,0},{2,55},{3,20},{5,20},{10,35},{15,40},{20,50},{25,40},{30,45},{35,50},{40,50} }  },
--    [7]  = { name = "Beryl M762",interval = 60000/700,  timeOrigin = 1, ballistic = { {1,0},{2,50},{3,38},{5,40},{10,40},{15,45},{20,50},{25,55},{30,55},{35,55},{40,55} }  },  --补偿加斜向
--    [7]  = { name = "Beryl M762",interval = 60000/700,  timeOrigin = 1, ballistic = { {1,0},{2,50},{3,38},{5,40},{10,45},{15,55},{20,55},{25,60},{30,60},{35,60},{40,65} }  },  -- 制退器加半截
    [7]  = { name = "Beryl M762",interval = 60000/700,  timeOrigin = 1, ballistic = { {1,0},{2,50},{3,38},{5,40},{10,40},{15,45},{20,50},{25,55},{30,55},{35,55},{40,55} }  },   -- 补偿加半截
    [8]  = { name = "DP-28",     interval = 100, timeOrigin = 1, ballistic = { {1,0},{2,30},{5,20},{10,30},{15,30},{20,30},{25,30},{30,30},{35,30},{40,30},{45,30},{47,30} } },
    [9]  = { name = "UMP45",     interval = 94,  timeOrigin = 1, ballistic = { {1,0},{5,18},{10,30},{15,30},{20,32},{25,32},{30,32},{35,32} } },
    [10] = { name = "Vector",    interval = 55,  timeOrigin = 1, ballistic = { {1,0},{2,13},{6,20},{10,20},{13,24},{15,28},{20,32},{25,34},{30,34},{33,34} } },
    [11] = { name = "Micro UZI", interval = 46,  timeOrigin = 1, ballistic = { {1,0},{2,13},{6,12},{10,12},{15,20},{20,30},{25,30},{30,30},{35,30} } },
    [12] = { name = "Tommy Gun", interval = 84,  timeOrigin = 1, ballistic = { {1,0},{3,20},{6,21},{8,24},{10,30},{15,40},{20,45},{25,45},{30,45},{35,45},{40,45},{45,45},{50,45} } },
    -- 以下力度曲线仍是旧版估算，不能当成上游实测；间隔另有部分官方依据。
    [13] = { name = "FAMAS",     interval = 60000/900, ballistic = { {1,0},{5,20},{10,26},{15,26},{20,26},{25,26},{30,26},{35,26},{40,26} } },
    [14] = { name = "K2",        interval = 60000/700,burstShots = 3, ballistic = { {1,0},{5,22},{10,28},{15,28},{20,28},{25,28},{30,28},{35,28},{40,28} } },
    [15] = { name = "M16A4",       interval = 79,  timeOrigin = 1, singleFire = true, ballistic = { {1,0},{5,25},{10,30},{15,40},{20,35},{25,30},{30,35},{35,35},{40,35} } },
    [16] = { name = "Groza",     interval = 86,  ballistic = { {1,0},{2,40},{5,26},{10,42},{15,42},{20,42},{25,42},{30,42},{35,42},{40,42} } },
    [17] = { name = "ACE32",     interval = 60000/680, ballistic = { {1,0},{2,38},{5,24},{10,40},{15,40},{20,40},{25,40},{30,40},{35,40},{40,40} } },
    [18] = { name = "MP5K",      interval = 60,  ballistic = { {1,0},{6,14},{11,28},{16,28},{21,28},{26,28},{31,28},{36,28},{40,28} } },
    [19] = { name = "P90",       interval = 60000/1000, ballistic = { {1,0},{6,16},{11,30},{16,30},{21,30},{26,30},{31,30},{36,30},{40,30} } },
    [20] = { name = "M249", interval = 60000/800, timeOrigin = 1, ballistic = { {1,0},{2,35},{5,22},{10,28},{15,30},{20,25},{30,25},{40,25},{60,25},{80,25},{100,25},{120,25},{150,25} } },
    [21] = { name = "RPD",  interval = 60000/750, timeOrigin = 1, ballistic = { {1,0},{2,35},{5,30},{10,40},{15,50},{20,30},{30,30},{40,30},{60,40},{80,30},{100,30} } },
    [22] = { name = "Mini-14", interval = 110, timeOrigin = 1, singleFire = true, ballistic = { {1,0},{2,3},{3,4},{5,15},{10,10},{15,10},{20,10},{25,10},{30,10} } },
}

-- 时间与输出限制集中定义，避免分散的魔数。
local TICK_MS = 16             -- 全自动压枪采样周期（ms）
local SINGLE_POLL_MS = 8       -- 单发连点轮询粒度（ms）
local CLICK_RELEASE_MS = 15    -- 反向脉冲抬起时长（ms，对齐系统时钟粒度供游戏识别复位）
local CLICK_SETTLE_MS = 22     -- 虚拟按下后左键状态稳定窗（ms，跳过驱动同步期）
local CLICK_CLEANUP_MS = 10    -- 收尾释放左键后的排空等待时长（ms）
local ECHO_GUARD_MS = 45       -- 连点结束后屏蔽合成左键回声的冷却窗（ms）
local MIN_SINGLE_INTERVAL_MS = CLICK_RELEASE_MS + CLICK_SETTLE_MS + SINGLE_POLL_MS -- 单发最小合法间隔（45ms）
local MAX_STALL_MS = 250       -- 长暂停后停止本轮，避免把积压位移一次性打出去（ms）
local MAX_STEP = 127           -- 单次位移保守分块上限（px）；每块都重新检查按键
local MAX_TICK_MOVE = 2048     -- 单拍待输出位移异常熔断上限（px）
local FALLBACK_LIMIT_MS = 10000 -- 兜底恒定力模式单轮最长持续时间（ms）
local ScopeBase = UserConfig.scope -- 基础镜原始倍率备份
local profileActive = true         -- 当前 G HUB 配置是否处于激活态
local scope4xEnabled = false       -- 当前是否开启 4x 倍率
local virtualLeftDown = false      -- 脚本是否持有未释放的虚拟左键按下态
local primaryEventsMuted = false   -- 连点期间是否已临时屏蔽主按键事件上报
local lastVirtualPressAt = 0       -- 最近一次虚拟左键按下的时间戳（ms）
local lastAutoClickEnd = nil       -- 最近一次连点收尾时间戳（ms，nil 表示尚无记录）

local function LogCurrentGun()
    local gun = GunData[UserConfig.currentGun]
    if gun then
        local mode = gun.singleFire and "（单发连点）" or ""
        OutputLogMessage("当前枪械：[%s] %s%s\n", tostring(UserConfig.currentGun), gun.name, mode)
    else
        OutputLogMessage("当前枪号 %s 不存在，请检查 currentGun\n", tostring(UserConfig.currentGun))
    end
end

local function IsFiniteNonnegative(value)
    return type(value) == "number" and value == value
        and value >= 0 and value < math.huge
end

local function ApplyScope()
    if scope4xEnabled then
        UserConfig.scope = UserConfig.scope4x
    else
        UserConfig.scope = ScopeBase
    end
end

-- 等待模拟按键的真实状态，只发送一次，避免重复按键将状态又切回去。
local function SetScopeMode(enabled)
    if UserConfig.scopeFeedback then
        if IsKeyLockOn("scrolllock") ~= enabled then
            PressAndReleaseKey("scrolllock")
            local attempts = 0
            while IsKeyLockOn("scrolllock") ~= enabled and attempts < 10 do
                Sleep(10)
                attempts = attempts + 1
            end
        end
        local actual = IsKeyLockOn("scrolllock")
        if actual ~= enabled then
            OutputLogMessage("Scroll Lock 未确认切换，倍率跟随实际锁定状态\n")
        end
        enabled = actual
    end
    scope4xEnabled = enabled
    ApplyScope()
end

local function FinishAutoClick(holdFinalPulse)
    if virtualLeftDown then
        -- 打满整匣正常收尾时补足末发按压时长，避免最后一发过短被游戏吞掉。
        if holdFinalPulse and profileActive and IsMouseButtonPressed(3) then
            local heldMs = GetRunningTime() - lastVirtualPressAt
            if heldMs >= 0 and heldMs < CLICK_RELEASE_MS then
                Sleep(CLICK_RELEASE_MS - heldMs)
            end
        end
        ReleaseMouseButton(1)
        virtualLeftDown = false
        Sleep(CLICK_CLEANUP_MS)
    elseif primaryEventsMuted then
        ReleaseMouseButton(1)
    end
    if primaryEventsMuted then
        primaryEventsMuted = false
        EnablePrimaryMouseButtonEvents(profileActive)
        lastAutoClickEnd = GetRunningTime()
    end
end

local function CanKeepFiring(now, singleFire, buttonReadyAt)
    if not profileActive or not IsMouseButtonPressed(3) then
        return false
    end
    -- 虚拟按下后的驱动同步窗内，系统左键状态可能短暂滞后，仅由右键与配置状态把关。
    if singleFire and now < buttonReadyAt then
        return true
    end
    return IsMouseButtonPressed(1)
end

-- 每轮只计算一次前缀和；timeOrigin=1 跳过上游的零起点，不跳过位移。
-- 前缀和直接给出累计目标，因此跨过一个或多个逐发边界都不会漏算/多算。
local function BuildBallistic(gun)
    if type(gun) ~= "table" or not IsFiniteNonnegative(gun.interval)
        or gun.interval == 0 or type(gun.ballistic) ~= "table"
        or #gun.ballistic == 0 then
        return nil
    end
    if gun.singleFire ~= nil and type(gun.singleFire) ~= "boolean" then
        return nil
    end
    if gun.singleFire and gun.interval < MIN_SINGLE_INTERVAL_MS then
        return nil
    end
    local prefix = { [0] = 0 }
    local count = 0
    -- ipairs 会静默忽略空洞后面的条目；先确认确实是连续数组。
    local segments = 0
    for key in pairs(gun.ballistic) do
        if type(key) ~= "number" or key ~= math.floor(key) or key < 1
            or key > #gun.ballistic then return nil end
        segments = segments + 1
    end
    if segments ~= #gun.ballistic then return nil end
    for _, segment in ipairs(gun.ballistic) do
        if type(segment) ~= "table" then return nil end
        local last, amount = segment[1], segment[2]
        if not IsFiniteNonnegative(last) or last ~= math.floor(last)
            or last <= count or last > 1000 or not IsFiniteNonnegative(amount) then
            return nil
        end
        for shot = count + 1, last do
            prefix[shot] = prefix[shot - 1] + amount
            if not IsFiniteNonnegative(prefix[shot]) then return nil end
        end
        count = last
    end
    local origin = gun.timeOrigin or 0
    if origin ~= 0 and origin ~= 1 then return nil end
    if origin == 1 and (count < 2 or prefix[1] ~= 0) then return nil end
    if gun.burstShots ~= nil then
        if not IsFiniteNonnegative(gun.burstShots)
            or gun.burstShots ~= math.floor(gun.burstShots)
            or gun.burstShots <= origin or gun.burstShots > count then return nil end
        count = gun.burstShots
    end
    return prefix, count, origin
end

local function Main()
    if not profileActive then return end
    -- 保留用户验证过的状态编号：1=左键，3=右键，2=中键。
    local waited = 0
    while not IsMouseButtonPressed(1) and waited < 50 do
        Sleep(10)
        waited = waited + 10
    end
    if not IsMouseButtonPressed(1) or not IsMouseButtonPressed(3) then return end

    -- 若用户直接改变 Scroll Lock，下一轮跟随真实状态，避免提示与倍率脱节。
    if UserConfig.scopeFeedback then
        local actual = IsKeyLockOn("scrolllock")
        if actual ~= scope4xEnabled then
            scope4xEnabled = actual
            ApplyScope()
        end
    end
    local scale = UserConfig.scope
    if not IsFiniteNonnegative(scale) or not IsFiniteNonnegative(UserConfig.sensitivity) then
        OutputLogMessage("配置无效：检查 scope / sensitivity\n")
        return
    end
    scale = scale * UserConfig.sensitivity
    if not IsFiniteNonnegative(scale) or scale == 0 then return end

    local gun = GunData[UserConfig.currentGun]
    local prefix, count, origin
    local duration = FALLBACK_LIMIT_MS
    if gun then
        prefix, count, origin = BuildBallistic(gun)
        if not prefix or not IsFiniteNonnegative(prefix[count] * scale) then
            OutputLogMessage("弹道配置无效，本轮取消\n")
            return
        end
        duration = (count - origin) * gun.interval
        if not IsFiniteNonnegative(duration) then
            OutputLogMessage("弹道时长无效，本轮取消\n")
            return
        end
    elseif UserConfig.allowFallback ~= true then
        OutputLogMessage("枪号不存在，请检查 currentGun；恒定力需显式开启 allowFallback\n")
        return
    elseif not IsFiniteNonnegative(UserConfig.power)
        or not IsFiniteNonnegative(UserConfig.power * scale * duration / TICK_MS) then
        OutputLogMessage("兜底力度无效，本轮取消\n")
        return
    end

    local singleFire = gun ~= nil and gun.singleFire == true
    local totalVirtualShots = singleFire and math.max(0, count - 1) or 0
    local virtualShotsSent = 0
    local buttonReadyAt = 0
    local completedMag = false

    local startTime = GetRunningTime()
    local lastTime = startTime
    local lastShotAt = startTime
    local sent = 0
    while CanKeepFiring(GetRunningTime(), singleFire, buttonReadyAt) do
        -- 连发中途直接改锁定状态时停止；松开左键后以新倍率重新开始。
        if UserConfig.scopeFeedback and IsKeyLockOn("scrolllock") ~= scope4xEnabled then break end
        local now = GetRunningTime()
        if now < lastTime or now - lastTime > MAX_STALL_MS then
            OutputLogMessage("计时异常或长暂停，本轮停止；松开左键后重新开始\n")
            break
        end
        lastTime = now

        -- 单发连点以前一发实际按下时刻锚定下一发间隔，避免休眠漂移后追赶导致间隔低于 75ms 射速上限而吞弹卡壳。
        if singleFire and virtualShotsSent < totalVirtualShots then
            local targetPressAt = lastShotAt + gun.interval
            if now >= targetPressAt - CLICK_RELEASE_MS then
                if not IsMouseButtonPressed(1) then break end
                if not primaryEventsMuted then
                    primaryEventsMuted = true
                    EnablePrimaryMouseButtonEvents(false)
                end
                ReleaseMouseButton(1)
                virtualLeftDown = false
                local releaseWait = math.max(CLICK_RELEASE_MS, math.ceil(targetPressAt - GetRunningTime()))
                Sleep(releaseWait)
                if not profileActive or not IsMouseButtonPressed(3) then break end
                local pressTime = GetRunningTime()
                if pressTime < lastTime or pressTime - lastTime > MAX_STALL_MS then
                    OutputLogMessage("计时异常或长暂停，本轮停止；松开左键后重新开始\n")
                    break
                end
                PressMouseButton(1)
                virtualLeftDown = true
                lastVirtualPressAt = pressTime
                lastShotAt = pressTime
                lastTime = pressTime
                virtualShotsSent = virtualShotsSent + 1
                buttonReadyAt = pressTime + CLICK_SETTLE_MS
                now = pressTime
            end
        end

        local elapsed = math.min(now - startTime, duration)
        local target
        local shotProgress = 0
        local complete = 0
        if singleFire then
            complete = math.min(origin + virtualShotsSent, count)
            target = prefix[complete]
            if complete < count then
                shotProgress = math.min(math.max(0, now - lastShotAt) / gun.interval, 1)
                target = target + (prefix[complete + 1] - prefix[complete]) * shotProgress
            end
            target = target * scale
        elseif prefix then
            local curveTime = elapsed + origin * gun.interval
            complete = math.min(math.floor(curveTime / gun.interval), count)
            target = prefix[complete]
            if complete < count then
                local fraction = (curveTime - complete * gun.interval) / gun.interval
                target = target + (prefix[complete + 1] - prefix[complete]) * fraction
            end
            target = target * scale
        else
            target = elapsed / TICK_MS * UserConfig.power * scale
        end

        -- 输出累计目标的整数部分，余量由累计目标隐式保留，不会逐 tick 丢失。
        -- 极小容差仅消除二进制浮点表示导致的整数边界误差。
        local pending = math.floor(target + 1e-9) - sent
        if pending > MAX_TICK_MOVE then
            OutputLogMessage("单次待输出位移过大，请检查力度配置\n")
            break
        end
        local aborted = false
        while pending > 0 do
            if not CanKeepFiring(GetRunningTime(), singleFire, buttonReadyAt) then
                aborted = true
                break
            end
            local step = math.min(pending, MAX_STEP)
            MoveMouseRelative(0, step)
            sent = sent + step
            pending = pending - step
        end
        if aborted then break end
        -- 弹道表用尽后停止，不再无限重复最后一发；松开后下一轮重新计时。
        if singleFire then
            if virtualShotsSent >= totalVirtualShots and (complete >= count or shotProgress >= 1) then
                completedMag = true
                break
            end
        elseif elapsed >= duration then
            break
        end

        local sleepMs = TICK_MS
        if singleFire then
            sleepMs = SINGLE_POLL_MS
            if virtualShotsSent < totalVirtualShots then
                local nextReleaseAt = lastShotAt + gun.interval - CLICK_RELEASE_MS
                local remainNext = nextReleaseAt - GetRunningTime()
                if remainNext < sleepMs then sleepMs = remainNext end
            end
            sleepMs = math.max(1, math.ceil(sleepMs))
        end
        Sleep(sleepMs)
    end
    FinishAutoClick(completedMag)
end

function OnEvent(event, arg, family)
    -- 配置生命周期先处理，不能被开火判断或按键映射跳过。
    if event == "PROFILE_ACTIVATED" or event == "PROFILE_DEACTIVATED" then
        profileActive = event == "PROFILE_ACTIVATED"
        FinishAutoClick(false)
        if profileActive then lastAutoClickEnd = nil end
        SetScopeMode(false)
        EnablePrimaryMouseButtonEvents(profileActive)
        if profileActive then LogCurrentGun() end
        return
    end
    if not profileActive then return end
    if event ~= "MOUSE_BUTTON_PRESSED" and event ~= "MOUSE_BUTTON_RELEASED" then return end
    if family ~= nil and family ~= "mouse" then return end

    -- 保留本机验证过的事件 2<->3 映射，且只对鼠标事件生效。
    if arg == 2 then arg = 3 elseif arg == 3 then arg = 2 end
    if event == "MOUSE_BUTTON_PRESSED" and IsModifierPressed("alt") then
        local gunKey = UserConfig.gunSwitch[arg]
        if gunKey ~= nil then
            if GunData[gunKey] then
                UserConfig.currentGun = gunKey
                LogCurrentGun()
            else
                OutputLogMessage("切枪失败：枪号 %s 不存在，仍使用当前枪械\n", tostring(gunKey))
            end
            return
        end
    end
    if arg == UserConfig.scopeToggleButton and type(arg) == "number" and arg >= 4 then
        if event ~= "MOUSE_BUTTON_PRESSED" then return end
        local limit = UserConfig.scopeHoldMs
        if not IsFiniteNonnegative(limit) then return end
        Sleep(math.floor(limit))
        local enabled = scope4xEnabled
        if UserConfig.scopeFeedback then enabled = IsKeyLockOn("scrolllock") end
        SetScopeMode(not enabled)
        return
    end
    if event == "MOUSE_BUTTON_PRESSED" and arg == 1 then
        local now = GetRunningTime()
        if lastAutoClickEnd ~= nil and now >= lastAutoClickEnd
            and now - lastAutoClickEnd < ECHO_GUARD_MS then
            return
        end
        Main()
    end
    -- 不自动按 Tab，不释放脚本未按下的 Ctrl/Shift/Alt。
end

SetScopeMode(false)
LogCurrentGun()
EnablePrimaryMouseButtonEvents(true)
