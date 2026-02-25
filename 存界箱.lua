--仅供学习参考使用，禁止二改后发布！！！
local Script = {}
--属性定义
Script.propertys = {}

-- 需要开放给别的组件访问的函数需要配置
Script.openFnArgs = {}

-- 元件id
界面 = "7527692483962178196-23219"
物品栏克隆id = 界面.."_13"
物品栏附魔克隆id = 界面.."_14"
物品栏图标克隆id = 界面.."_15"
物品栏文本克隆id = 界面.."_16"
物品栏耐久条底板克隆id = 界面.."_17"
物品栏耐久条进度克隆id = 界面.."_18"
物品栏进度条底板 = 界面.."_19"
物品栏进度条蒙版 = 界面.."_21"
物品栏进度条文本 = 界面.."_22"

存界箱克隆id = 界面.."_27"
存界箱附魔克隆id = 界面.."_28"
存界箱图标克隆id = 界面.."_29"
存界箱文本克隆id = 界面.."_30"
存界箱耐久条底板克隆id = 界面.."_31"
存界箱耐久条进度克隆id = 界面.."_32"
存界箱进度条底板 = 界面.."_33"
存界箱进度条蒙版 = 界面.."_35"
存界箱进度条文本 = 界面.."_36"

-- 组件启动时调用
function Script:OnStart()
    V = V or {}
    self:AddTriggerEvent(TriggerEvent.GameAnyPlayerEnterGame, self.初始化)
    self:AddTriggerEvent(TriggerEvent.UIHide, self.界面关闭时)
    self:AddTriggerEvent(TriggerEvent.UIButtonTouchBegin, self.元件按下时)
    self:AddTriggerEvent(TriggerEvent.UIButtonTouchEnd, self.元件松开时)
    self:AddTriggerEvent(TriggerEvent.PlayerInputKeyDown, self.按键按下时)
    self:AddTriggerEvent(TriggerEvent.PlayerInputKeyUp, self.按键松开时)
    self:AddTriggerEvent(TriggerEvent.PlayerClickBlock, self.方块被点击)
    self:AddTriggerEvent(TriggerEvent.BlockDigBegin, self.方块被挖掘)
    self:AddTriggerEvent(TriggerEvent.BlockRemove, self.方块被破坏)
    self:AddTriggerEvent(TriggerEvent.PlayerUseItem	, self.道具使用时)
end

function Script:初始化(a)
    local uin = a.eventobjid
    V[uin] = V[uin] or {}
    
    -- 物品栏
    V[uin].物品栏克隆 = {}
    V[uin].物品栏哈希表 = {}
    
    -- 物品栏长按
    V[uin].物品栏长按等待 = false
    V[uin].物品栏移动数量 = nil
    V[uin].物品栏允许结束 = nil
    V[uin].物品栏长按 = nil
    
    -- 存界箱
    V[uin].存界箱克隆 = {}
    V[uin].存界箱哈希表 = {}
    
    -- 存界箱长按
    V[uin].存界箱长按等待 = false
    V[uin].存界箱移动数量 = nil
    V[uin].存界箱允许结束 = nil
    V[uin].存界箱长按 = nil
    
    V[uin].潜行 = false
    V[uin].数据编号 = 0
    
    V[uin].操作限频 = false
    
    V[uin].容量 = nil
    
    self:刷新物品栏(uin, nil)
    self:刷新存界箱(uin, nil)
end

function Script:刷新物品栏(uin, 物品栏id)
    local 物品栏克隆 = V[uin].物品栏克隆 or {}
    local 物品栏哈希表= V[uin].物品栏哈希表 or {}
    
    local 背包物品 = {}
    
    local function 刷新格子(编号)
        local 克隆id = 物品栏克隆[编号]
        local 格子数据 = 物品栏哈希表[克隆id]
        local x = 18.00 + ((编号 - 1) % 6) * 82.40
        local y = 0.00 + math.floor((编号 - 1) / 6) * 80.75
        CustomUI:SetPosition(uin, 界面, 克隆id, x, y)
        local 克隆序号 = string.match(克隆id, "#clone(%d+)") or ""
        local elementId = 物品栏图标克隆id.."#clone"..克隆序号
        if 格子数据.itemid ~= nil then
            CustomUI:SetTexture(uin, 界面, elementId, CustomUI:GetItemIcon(格子数据.itemid))
            CustomUI:ShowElement(uin, 界面, elementId)
        else
            CustomUI:HideElement(uin, 界面, elementId)
        end
        CustomUI:SetText(uin, 界面, 物品栏文本克隆id.."#clone"..克隆序号, (格子数据.num ~= nil and 格子数据.num ~= 1) and (tostring(格子数据.num)) or "")
        local info = 格子数据["info"]
        if info and info.durable and info.maxdurable and info.durable > 0 and info.maxdurable > 0 and info.durable ~= info.maxdurable then
            CustomUI:SetSize(uin, 界面, 物品栏耐久条进度克隆id.."#clone"..克隆序号, info.durable/info.maxdurable*67, 6)
            CustomUI:ShowElement(uin, 界面, 物品栏耐久条底板克隆id.."#clone"..克隆序号)
        else
            CustomUI:HideElement(uin, 界面, 物品栏耐久条底板克隆id.."#clone"..克隆序号)
        end
        if 格子数据["info"]["rune"] and 格子数据["info"]["rune"]["data"] then
            CustomUI:ShowElement(uin, 界面, 物品栏附魔克隆id.."#clone"..克隆序号)
        else
            CustomUI:HideElement(uin, 界面, 物品栏附魔克隆id.."#clone"..克隆序号)
        end
        CustomUI:ShowElement(uin, 界面, 克隆id)
    end
    
    if 物品栏id == nil then
        -- 存储栏
        for k ,v in ipairs(Backpack:DecodeGridInfo(Backpack:GetGridInfos(uin,BackpackBeginIndex.Inventory,BackpackBeginIndex.Inventory+29))) do
            table.insert(背包物品, {id = v.itemid, num = v.num, index = v.index, info = v.info})
        end
        -- 快捷栏
        for k ,v in ipairs(Backpack:DecodeGridInfo(Backpack:GetGridInfos(uin,BackpackBeginIndex.Shortcut,BackpackBeginIndex.Shortcut+7))) do
            table.insert(背包物品, {id = v.itemid, num = v.num, index = v.index, info = v.info})
        end
    else
        local 临时数据 = 物品栏哈希表[物品栏克隆[物品栏id]]
        local 数据 = (Backpack:DecodeGridInfo(Backpack:GetGridInfos(uin,临时数据.index, 临时数据.index)))[1]
        物品栏哈希表[物品栏克隆[物品栏id]] = {id = 物品栏id, itemid = 数据.itemid, num = 数据.num, index = 数据.index, info = 数据.info}
        刷新格子(物品栏id)
        V[uin].物品栏哈希表 = 物品栏哈希表
        return
    end
    
    local i = #物品栏克隆
    while i < 38 do
        i = i + 1
        local id = CustomUI:CloneElement(uin, 界面, 物品栏克隆id)
        if id ~= nil then
            table.insert(物品栏克隆, id)
            物品栏哈希表[id] = {id = i, itemid = nil, num = nil, index = 0}
        end
    end
    
    for k ,v in ipairs(物品栏克隆) do
        local 背包数据 = 背包物品[k] or {id = k, itemid = nil, num = nil, index = -1, info = {}}
        物品栏哈希表[v] = {id = k, itemid = 背包数据.id, num = 背包数据.num, index = 背包数据.index, info = 背包数据.info}
        刷新格子(k)
    end
    V[uin].物品栏克隆 = 物品栏克隆
    V[uin].物品栏哈希表 = 物品栏哈希表
end

function Script:刷新存界箱(uin, 格子编号, 物品数据)
    local 存界箱克隆 = V[uin].存界箱克隆 or {}
    local 存界箱哈希表 = V[uin].存界箱哈希表 or {}
    local 道具 = {}
    if 物品数据 ~= nil then
        道具 = 物品数据 or {}
    end
    
    local function 刷新格子(编号)
        if not 存界箱克隆[编号] then return end
        local 克隆id = 存界箱克隆[编号]
        local 数据 = 存界箱哈希表[克隆id] or {id = 编号, itemid = nil, num = nil, info = {}}
        local x = 18.00 + ((编号 - 1) % 6) * 82.40
        local y = 0.00 + math.floor((编号 - 1) / 6) * 80.75
        CustomUI:SetPosition(uin, 界面, 克隆id, x, y)
        local 克隆序号 = string.match(克隆id, "#clone(%d+)") or ""
        local elementId = 存界箱图标克隆id.."#clone"..克隆序号
        if 数据.itemid ~= nil then
            CustomUI:SetTexture(uin, 界面, elementId, CustomUI:GetItemIcon(数据.itemid))
            CustomUI:ShowElement(uin, 界面, elementId)
        else
            CustomUI:HideElement(uin, 界面, elementId)
        end
        CustomUI:SetText(uin, 界面, 存界箱文本克隆id.."#clone"..克隆序号, (数据.num ~= nil and 数据.num ~= 1) and tostring(数据.num) or "")
        local info = 数据.info or {}
        if info.durable and info.maxdurable and info.durable > 0 and info.maxdurable > 0 and info.durable ~= info.maxdurable then
            CustomUI:SetSize(uin, 界面, 存界箱耐久条进度克隆id.."#clone"..克隆序号, info.durable/info.maxdurable*67, 6)
            CustomUI:ShowElement(uin, 界面, 存界箱耐久条底板克隆id.."#clone"..克隆序号)
        else
            CustomUI:HideElement(uin, 界面, 存界箱耐久条底板克隆id.."#clone"..克隆序号)
        end
        if info.rune and info.rune.data then
            CustomUI:ShowElement(uin, 界面, 存界箱附魔克隆id.."#clone"..克隆序号)
        else
            CustomUI:HideElement(uin, 界面, 存界箱附魔克隆id.."#clone"..克隆序号)
        end
        CustomUI:ShowElement(uin, 界面, 克隆id)
    end
    
    if 格子编号 ~= nil then
        刷新格子(格子编号)
        return
    end
    
    local 当前容量 = V[uin].容量 or 30
    local 需要格子数 = math.max(当前容量, #道具)
    local 当前克隆数 = #存界箱克隆
    CustomUI:SetPosition(uin, 界面, "7527692483962178196-23219_37", 0, (math.floor((需要格子数 - 1) / 6) + 1) * 80.75)
    if 当前克隆数 < 需要格子数 then
        for i = 当前克隆数 + 1, 需要格子数 do
            local id = CustomUI:CloneElement(uin, 界面, 存界箱克隆id)
            if id then
                table.insert(存界箱克隆, id)
                存界箱哈希表[id] = {id = i, info = {}}
            end
        end
    end

    for i = 1, #存界箱克隆 do
        if 道具[i] then
            存界箱哈希表[存界箱克隆[i]] = {id = i, itemid = 道具[i].itemid, num = 道具[i].num, info = 道具[i].info or {}}
        end
        --if i % 12 == 0 then self:ThreadWait(0) end
        刷新格子(i)
    end
    
    for i = 需要格子数 + 1, #存界箱克隆 do
        CustomUI:HideElement(uin, 界面, 存界箱克隆[i])
    end
    
    
    V[uin].存界箱克隆 = 存界箱克隆
    V[uin].存界箱哈希表 = 存界箱哈希表
end

function Script:元件按下时(a)
    local uin, uiid = a.eventobjid, a.uielement
    
    -- 物品栏长按
    if V[uin]["物品栏哈希表"][uiid] then
        local 背包数据 = V[uin]["物品栏哈希表"][uiid]
        if 背包数据.itemid == nil then return end
        if V[uin].潜行 == false then
            if not V[uin].物品栏长按等待 then
                V[uin].物品栏长按等待 = true
                V[uin].物品栏允许结束 = true
                self:ThreadWait(0.3)
                if not V[uin].物品栏长按等待 then return end
                V[uin].物品栏长按 = true
                -- 长按逻辑
                local 背包实时道具 = (Backpack:DecodeGridInfo(Backpack:GetGridInfos(uin, 背包数据.index, 背包数据.index)))[1]
                local 背包itemid, 背包itemnum = 背包实时道具.itemid, 背包实时道具.num
                if 背包itemid ~= 背包数据.itemid or 背包itemnum ~= 背包数据.num then Script:刷新物品栏(uin, nil) return end
                local 编号 = 背包数据.id
                self:物品栏进度条显示(uin, 编号)
                local n, nmax, ntime = 0, 背包数据.num, 0
                while n < nmax and V[uin].物品栏长按等待 do
                    self:物品栏进度条刷新(uin, 编号, n, nmax)
                    self:ThreadWait(0.05)
                    ntime = ntime + 0.05
                    n = math.min(math.floor(ntime * nmax) + 1, nmax)
                   V[uin].物品栏移动数量 = n
                end
                if n == nmax then
                    self:物品栏进度条刷新(uin, 编号, nmax, nmax)
                    self:ThreadWait(0.05)
                    self:物品栏结束逻辑(uin, 编号)
                    return
                end
            end
        else
            self:物品栏移动到存界箱(uin, 背包数据.id, 背包数据.num)
        end
    
    -- 存界箱长按
    elseif V[uin]["存界箱哈希表"][uiid] then
        local 数据 = V[uin]["存界箱哈希表"][uiid] or {id = -1, info = {}}
        print(数据)
        if 数据.itemid == nil then return end
        if V[uin].潜行 == false then
            if not V[uin].存界箱长按等待 then
                V[uin].存界箱长按等待 = true
                V[uin].存界箱允许结束 = true
                self:ThreadWait(0.3)
                if not V[uin].存界箱长按等待 then return end
                local 编号 = 数据.id
                V[uin].存界箱长按 = true
                -- 长按逻辑
                self:存界箱进度条显示(uin, 编号)
                local n, nmax, ntime = 0, 数据.num, 0
                while V[uin]["存界箱哈希表"][uiid].itemid ~= nil and V[uin]["存界箱哈希表"][uiid].num ~= nil and n < nmax and V[uin].存界箱长按等待 do
                    self:存界箱进度条刷新(uin, 编号, n, nmax)
                    self:ThreadWait(0.05)
                    ntime = ntime + 0.05
                    n = math.min(math.floor(ntime * nmax) + 1, nmax)
                    V[uin].存界箱移动数量 = n
                end
                if n == nmax then
                    self:存界箱进度条刷新(uin, 编号, nmax, nmax)
                    self:ThreadWait(0.05)
                    self:存界箱结束逻辑(uin, 编号)
                    return
                end
            end
        else
            self:存界箱移动到物品栏(uin, 数据.id, 数据.num)
        end
        
    end
end

function Script:元件松开时(a)
    local uin, uiid = a.eventobjid, a.uielement
    
    -- 物品栏长按中断
    if V[uin]["物品栏哈希表"][uiid] then
        if V[uin].潜行 == true then return end
        V[uin].物品栏长按等待 = false
        if not V[uin].物品栏长按 then
            V[uin].物品栏移动数量 = 1
        end
        if V[uin].物品栏允许结束 then
            self:物品栏结束逻辑(uin, V[uin]["物品栏哈希表"][uiid].id)
        end
    
     -- 存界箱长按中断
    elseif V[uin]["存界箱哈希表"][uiid] then
        if V[uin].潜行 == true then return end
        V[uin].存界箱长按等待 = false
        if not V[uin].存界箱长按 then
            V[uin].存界箱移动数量 = 1
        end
        if V[uin].存界箱允许结束 then
            self:存界箱结束逻辑(uin, V[uin]["存界箱哈希表"][uiid].id)
        end
    -- 关闭界面
    elseif uiid == 界面.."_7" then
        Player:HideUIView(uin, 界面)
        
    end
end

function Script:物品栏结束逻辑(uin, 编号)
    self:物品栏移动到存界箱(uin, 编号, V[uin].物品栏移动数量)
    V[uin].物品栏移动数量 = 0
    V[uin].物品栏长按 = false
    V[uin].物品栏长按等待 = false
    V[uin].物品栏允许结束 = false
    CustomUI:HideElement(uin, 界面, 物品栏进度条底板)
end

function Script:存界箱结束逻辑(uin, 编号)
    self:存界箱移动到物品栏(uin, 编号, V[uin].存界箱移动数量)
    V[uin].存界箱移动数量 = 0
    V[uin].存界箱长按 = false
    V[uin].存界箱长按等待 = false
    V[uin].存界箱允许结束 = false
    CustomUI:HideElement(uin, 界面, 存界箱进度条底板)
end

function Script:物品栏进度条显示(uin, 编号)
    local x = 18.00 + ((编号 - 1) % 6) * 82.40
    local y = 0.00 + math.floor((编号 - 1) / 6) * 80.75
    local 每行数量 = 6
    local 当前列 = ((编号 - 1) % 每行数量) + 1
    
    if 编号 <= 每行数量 then
        y = y + 45
    else
        y = y - 13
    end
    
    if 当前列 == 1 then
        x = x + 30
    elseif 当前列 == 每行数量 then
        x = x - 30
    end
    
    local 数据 = V[uin]["物品栏哈希表"][V[uin]["物品栏克隆"][编号]]
    CustomUI:SetPosition(uin, 界面, 物品栏进度条底板, x, y)
    CustomUI:SmoothScaleTo(uin, 界面, 物品栏进度条蒙版, 0, 0, 10)
    CustomUI:SetText(uin, 界面, 物品栏进度条文本, "移动0个"..((Item:GetItemName(数据.itemid)) or "未知道具"))
    CustomUI:ShowElement(uin, 界面, 物品栏进度条底板)
end

function Script:物品栏进度条刷新(uin, 编号, 当前数量, 最大数量)
    local 数据 = V[uin]["物品栏哈希表"][V[uin]["物品栏克隆"][编号]]
    CustomUI:SmoothScaleTo(uin, 界面, 物品栏进度条蒙版, 0.05, 当前数量/最大数量*78, 10)
    CustomUI:SetText(uin, 界面, 物品栏进度条文本, "移动"..当前数量.."个"..((Item:GetItemName(数据.itemid)) or "未知道具"))
end

function Script:存界箱进度条显示(uin, 编号)
    local x = 18.00 + ((编号 - 1) % 6) * 82.40
    local y = 0.00 + math.floor((编号 - 1) / 6) * 80.75
    local 每行数量 = 6
    local 当前列 = ((编号 - 1) % 每行数量) + 1
    
    if 编号 <= 每行数量 then
        y = y + 45
    else
        y = y - 13
    end
    
    if 当前列 == 1 then
        x = x + 30
    elseif 当前列 == 每行数量 then
        x = x - 30
    end
    
    local 数据 = V[uin]["存界箱哈希表"][V[uin]["存界箱克隆"][编号]]
    CustomUI:SetPosition(uin, 界面, 存界箱进度条底板, x, y)
    CustomUI:SmoothScaleTo(uin, 界面, 存界箱进度条蒙版, 0, 0, 10)
    CustomUI:SetText(uin, 界面, 存界箱进度条文本, "移动0个"..((Item:GetItemName(数据.itemid)) or "未知道具"))
    CustomUI:ShowElement(uin, 界面, 存界箱进度条底板)
end

function Script:存界箱进度条刷新(uin, 编号, 当前数量, 最大数量)
    CustomUI:SmoothScaleTo(uin, 界面, 存界箱进度条蒙版, 0.05, 当前数量/最大数量*78, 10)
    local 数据 = V[uin]["存界箱哈希表"][V[uin]["存界箱克隆"][编号]]
    CustomUI:SetText(uin, 界面, 存界箱进度条文本, "移动"..当前数量.."个"..((Item:GetItemName(数据.itemid)) or "未知道具"))
end

function Script:物品栏移动到存界箱(uin, 物品栏编号, n)
    if n == nil or n == 0 or V[uin].操作限频 then return end
    V[uin].操作限频 = true
    local 数据 = V[uin]["物品栏哈希表"][V[uin]["物品栏克隆"][物品栏编号]]
    if not 数据 or not 数据.itemid or not 数据.num then
        self:刷新物品栏(uin, nil)
        V[uin].操作限频 = false
        return
    end
    local 存界箱克隆 = V[uin].存界箱克隆 or {}
    local 存界箱哈希表 = V[uin].存界箱哈希表 or {}
    
    local 背包实时道具 = (Backpack:DecodeGridInfo(Backpack:GetGridInfos(uin, 数据.index, 数据.index)))[1]
    local 背包itemid, 背包itemnum = 背包实时道具.itemid, 背包实时道具.num
    if 背包itemid ~= 数据.itemid or 背包itemnum ~= 数据.num or 背包itemnum < n then Script:刷新物品栏(uin, nil) V[uin].操作限频 = false return end
    
    if Backpack:RemoveGridItem(uin, 数据.index, n) then
        local 叠加数 = Item:GetAttr(数据.itemid, ItemAttr.Stackmax)
        local 道具 = 数据.itemid
        local 属性 = 数据.info
        local 放入量 = n
        
        for i ,z in ipairs(存界箱克隆) do
            if 放入量 > 0 then
                if 存界箱哈希表[z].itemid == nil or 存界箱哈希表[z].itemid == 道具 then
                    local 最多放入 = math.min(math.max((叠加数 - (存界箱哈希表[z].num or 0)), 0), 放入量)
                    if 最多放入 > 0 then
                        放入量 = 放入量 - 最多放入
                        V[uin]["存界箱哈希表"][z].num = (V[uin]["存界箱哈希表"][z].num or 0) + 最多放入
                        V[uin]["存界箱哈希表"][z].itemid = 道具
                        属性.num = V[uin]["存界箱哈希表"][z].num
                        V[uin]["存界箱哈希表"][z].info = 属性
                        if V[uin].数据编号 == 0 then return end
                        local 字符串数据 = Data.Array:GetValue("v752764860657628226023248", nil, V[uin].数据编号)
                        local 箱子数据 = json.decode(字符串数据)
                        箱子数据["item"][i] = {itemid = 道具, num = V[uin]["存界箱哈希表"][z].num, info = 属性}
                        Data.Array:SetValue("v752764860657628226023248", nil, json.encode(箱子数据), V[uin].数据编号)
                        local 玩家组 = V[json.encode(Data.Array:GetValue("v752724994341690024423206", nil, V[uin].数据编号))]
                        玩家组[uin] = nil
                        for player ,_ in pairs(玩家组) do
                            V[player]["存界箱哈希表"][z] = V[uin]["存界箱哈希表"][z]
                            self:刷新存界箱(player, 存界箱哈希表[z].id, nil)
                        end
                        玩家组[uin] = true
                        self:刷新存界箱(uin, 存界箱哈希表[z].id, nil)
                    end
                end
            else
                break
            end
        end
        
        if 放入量 > 0 then
            Backpack:SetGridItem(uin, 数据.index, 数据.itemid, ({Backpack:GetGridItemID(uin, 数据.index)})[2] + 放入量)
            放入量 = 0
        end
        self:刷新物品栏(uin, 物品栏编号)
        V[uin].操作限频 = false
    end
end

function Script:存界箱移动到物品栏(uin, 存界箱编号, n)
    if n == nil or n == 0 or V[uin].操作限频 then return end
    V[uin].操作限频 = true
    local 数据 = V[uin]["存界箱哈希表"][V[uin]["存界箱克隆"][存界箱编号]]
    if not 数据 or not 数据.itemid or not 数据.num then
        V[uin].操作限频 = false
        return
    end
    local 物品栏克隆 = V[uin].物品栏克隆 or {}
    local 物品栏哈希表 = V[uin].物品栏哈希表 or {}
    
    local 道具 = 数据.itemid
    local 属性 = 数据.info
    local 放入数量 = n
    local 叠加数 = Item:GetAttr(道具, ItemAttr.Stackmax)
    if Backpack:CalcSpaceNumForItem(uin, 道具) > 0 then
        for k ,v in ipairs(物品栏克隆) do
            if 放入数量 > 0 then
                local 背包 = 物品栏哈希表[v]
                if 背包.itemid == nil or 背包.itemid == 道具 then
                    local 最多放入 = math.min(math.max((叠加数 - (背包.num or 0)), 0), 放入数量)
                    if 最多放入 > 0 then
                        V[uin]["物品栏哈希表"][v].itemid = 道具
                        V[uin]["物品栏哈希表"][v].num = (V[uin]["物品栏哈希表"][v].num or 0) + 最多放入
                        放入数量 = 放入数量 - 最多放入
                        属性.itemid = 道具
                        属性.num = V[uin]["物品栏哈希表"][v].num
                        V[uin]["物品栏哈希表"][v].info = 属性
                        local 压缩 = V[uin]["物品栏哈希表"][v]
                        压缩.id = nil
                        Backpack:RemoveGridItem(uin, 背包.index)
                        Backpack:LoadGridInfos(uin, Backpack:EncodeTableGridInfo({压缩}))
                        self:刷新物品栏(uin, k)
                    end
                end
            else
                break
            end
        end
    end
    
    local 克隆id = V[uin]["存界箱克隆"][存界箱编号]
    local 数量 = V[uin]["存界箱哈希表"][克隆id].num
    V[uin]["存界箱哈希表"][克隆id].num = 数量 - n
    if V[uin]["存界箱哈希表"][克隆id].num == 0 then
        V[uin]["存界箱哈希表"][克隆id].itemid = nil
        V[uin]["存界箱哈希表"][克隆id].num = nil
        V[uin]["存界箱哈希表"][克隆id].info = {}
        if V[uin].数据编号 == 0 then return end
        local 字符串数据 = Data.Array:GetValue("v752764860657628226023248", nil, V[uin].数据编号)
        local 箱子数据 = json.decode(字符串数据)
        箱子数据[存界箱编号] = nil
        Data.Array:SetValue("v752764860657628226023248", nil, json.encode(箱子数据), V[uin].数据编号)
    else
        V[uin]["存界箱哈希表"][克隆id]["info"].num = 数量 - n
        if V[uin].数据编号 == 0 then return end
        local 字符串数据 = Data.Array:GetValue("v752764860657628226023248", nil, V[uin].数据编号)
        local 箱子数据 = json.decode(字符串数据)
        箱子数据[存界箱编号].item = {itemid = V[uin]["存界箱哈希表"][克隆id].itemid, num = V[uin]["存界箱哈希表"][V[uin]["存界箱克隆"][存界箱编号]].num, info = V[uin]["存界箱哈希表"][V[uin]["存界箱克隆"][存界箱编号]].info}
        Data.Array:SetValue("v752764860657628226023248", nil, json.encode(箱子数据), V[uin].数据编号)
    end
    
    if V[uin].数据编号 ~= 0 then
        local 玩家组 = V[json.encode(Data.Array:GetValue("v752724994341690024423206", nil, V[uin].数据编号))]
        玩家组[uin] = nil
        for player ,_ in pairs(玩家组) do
            V[player]["存界箱哈希表"][克隆id] = V[uin]["存界箱哈希表"][克隆id]
            self:刷新存界箱(player, 存界箱编号, nil)
        end
        玩家组[uin] = true
        self:刷新存界箱(uin, 存界箱编号, nil)
    end
    V[uin].操作限频 = false
end

function Script:按键按下时(a)
    local uin, k = a.eventobjid, a.vkey
    if k == KeyCode.Shift then
        V[uin].潜行 = true
    end
end

function Script:按键松开时(a)
    local uin, k = a.eventobjid, a.vkey
    if k == KeyCode.Shift then
        V[uin].潜行 = false
    end
end

function Script:方块被点击(a)
    local uin, id, x, y, z = a.eventobjid, a.blockid, a.x, a.y, a.z
    if id ~= "r0_7527646029595904660_23224" then return end
    
    local 位置组编号 = Data.Array:GetIndexByValue("v752724994341690024423206", nil, {x = x, y = y, z = z})
    if 位置组编号 == nil then
        Data.Array:InsertValue("v752724994341690024423206", nil, {x = x, y = y, z = z})
        Data.Array:InsertValue("v752764860657628226023248", nil, json.encode({item = {}, capacity = 30}))
        位置组编号 = Data.Array:GetIndexByValue("v752724994341690024423206", nil, {x = x, y = y, z = z})
    end
    local data = Data.Array:GetValue("v752764860657628226023248", nil, 位置组编号)
    if data == nil then return end
    data = json.decode(data)
    if Player:GetCurToolID(uin) == 11911 then
        local 最大容量 = 72
        if data.capacity >= 最大容量 then  Chat:SendSystemMsg("扩展失败，为避免UI出现BUG，最大容量："..最大容量.."，当前容量："..data.capacity, 0) return end
        Backpack:RemoveGridItem(uin, 999 + Player:GetShotcutIndex(uin), 1)
        data.capacity = data.capacity + 6
        Data.Array:SetValue("v752764860657628226023248", nil, json.encode(data), 位置组编号)
        V[uin].容量 = data.capacity
         Chat:SendSystemMsg("成功扩展了6个格子，当前容量："..data.capacity, 0)
    else
        V[json.encode({x = x, y = y, z = z})] = V[json.encode({x = x, y = y, z = z})] or {}
        V[json.encode({x = x, y = y, z = z})][uin] = true
        V[uin].数据编号 = 位置组编号
        self:刷新物品栏(uin, nil)
        V[uin].容量 = data.capacity
        self:刷新存界箱(uin, nil, data.item)
        Player:OpenUIView(uin, 界面)
    end
end

function Script:方块被挖掘(a)
    local uin, id, x, y, z = a.eventobjid, a.blockid, a.x, a.y, a.z
    if id ~= "r0_7527646029595904660_23224" then return end
    Player:HideUIView(uin, 界面)
end

function Script:界面关闭时(a)
    local uin = a.eventobjid
    if V[json.encode(Data.Array:GetValue("v752724994341690024423206", nil, V[uin].数据编号))] then
        V[json.encode(Data.Array:GetValue("v752724994341690024423206", nil, V[uin].数据编号))][uin] = nil
    end
    V[uin].容量 = nil
    V[uin].数据编号 = 0
    self:刷新存界箱(uin, nil, {})
end

function Script:方块被破坏(a)
    local id, x, y, z = a.blockid, a.x, a.y, a.z
    if id ~= "r0_7527646029595904660_23224" then return end
    local 位置组编号 = Data.Array:GetIndexByValue("v752724994341690024423206", nil, {x = x, y = y, z = z})
    V[json.encode(Data.Array:GetValue("v752724994341690024423206", nil, 位置组编号))] = nil
    if 位置组编号 ~= nil then
        local data = Data.Array:GetValue("v752764860657628226023248", nil, 位置组编号)
        Data.Array:RemoveByValue("v752724994341690024423206", nil, {x = x, y = y, z = z})
        Data.Array:RemoveByValue("v752764860657628226023248", nil, data)
        local objid = Item:CreateItemInstInWorld("r2_7527916234578430612_23443", {x = x, y = y, z = z})
        Item:SetStringCustomData(Actor:GetDropItemInstanceId(objid), "storage", data or "[]")
    end
end

function Script:道具使用时(a)
    local uin, id = a.eventobjid, a.itemid
    if id == "r2_7527916234578430612_23443" and id == Player:GetCurToolID(uin) then
        local index = 999 + Player:GetShotcutIndex(uin)
        local 道具实例id = Backpack:GetInstIdByGridIndex(uin, index)
        local data = Item:GetStringCustomData(道具实例id, "storage")

        local yaw = math.rad(Actor:GetFaceYaw(uin))
        local pitch = math.rad(Actor:GetFacePitch(uin))
        local xz = -math.cos(pitch)
        local 向量x, 向量y, 向量z = xz * math.sin(yaw), -math.sin(pitch), xz * math.cos(yaw)

        local Xuin, Yuin, Zuin = Actor:GetPosition(uin)
        local minN = World:GetRayLength(Xuin, Yuin + 1.5, Zuin, Xuin + 向量x * 10, Yuin + 1.5 + 向量y * 10, Zuin + 向量z * 10, 1) - 0.1
        local Dist = math.max(0, minN)
        Dist = Dist == 0 and math.huge or Dist
        local N = math.min(8, Dist)
        local finalX, finalY, finalZ = 
            math.floor(Xuin + N * 向量x + 0.5),
            math.floor(Yuin + 1.5 + N * 向量y + 0.5),
            math.floor(Zuin + N * 向量z + 0.5)

        if not Block:IsAirBlock(finalX, finalY, finalZ) then
            local step = 0.5
            local maxSteps = math.floor(N / step)
            for i = 1, maxSteps do
                local backDist = N - i * step
                if backDist < 0 then break end
                local testX = math.floor(Xuin + backDist * 向量x + 0.5)
                local testY = math.floor(Yuin + 1.5 + backDist * 向量y + 0.5)
                local testZ = math.floor(Zuin + backDist * 向量z + 0.5)
                if Block:IsAirBlock(testX, testY, testZ) then
                    finalX, finalY, finalZ = testX, testY, testZ
                    break
                end
            end
            if not Block:IsAirBlock(finalX, finalY, finalZ) then return end
        end

        Backpack:RemoveGridItem(uin, index)
        Data.Array:InsertValue("v752724994341690024423206", nil, {x = finalX, y = finalY, z = finalZ})
        Data.Array:InsertValue("v752764860657628226023248", nil, data or json.encode({item = {}, capacity = 30}))

        local yawDeg = (math.deg(yaw) + 360) % 360
        local faceDir = (yawDeg >= 315 or yawDeg < 45) and 3 or
               yawDeg >= 45 and yawDeg < 135 and 1 or
               yawDeg >= 135 and yawDeg < 225 and 4 or
               (yawDeg >= 225 and yawDeg < 315) and 0 or
               3
        Block:PlaceBlock("r0_7527646029595904660_23224", finalX, finalY, finalZ, faceDir)
    end
end

return Script
