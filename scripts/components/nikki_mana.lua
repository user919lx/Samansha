local log = require("utils/log")
local SourceModifierList = require("util/sourcemodifierlist")

local function oncurrent(self, current)
    if self.inst.replica and self.inst.replica.nikki_mana then
        self.inst.replica.nikki_mana:SetCurrent(current)
    end
end

local function onrate_scale(self, rate_scale)
    if self.inst.replica and self.inst.replica.nikki_mana then
        self.inst.replica.nikki_mana:SetRateScale(rate_scale)
    end
end

local function onmax(self, max)
    if self.inst.replica and self.inst.replica.nikki_mana then
        self.inst.replica.nikki_mana:SetMax(max)
    end
end

local NikkiMana = Class(function(self, inst)
    self.inst = inst

    self.max = 100
    self.current = self.max

    self.base_regen = 50/480
    self.base_regen_mults = SourceModifierList(self.inst, 1, SourceModifierList.additive)
    self.flat_regen_mods = SourceModifierList(self.inst, 0, SourceModifierList.additive)
    self.hit_mods = SourceModifierList(self.inst, 0, SourceModifierList.additive)

    self:UpdateRateScale()
    self.inst:StartUpdatingComponent(self)

    self.inst:ListenForEvent("onhitother", function(owner, data)
        self:OnHitOther(data)
    end)
end,
nil,
{
    current = oncurrent,
    rate_scale = onrate_scale,
    max = onmax,
})

-- ====================================================
-- 数据存取（存档与读档）
-- ====================================================

function NikkiMana:OnSave()
    return {
        current = self.current,
        base_regen = self.base_regen,
    }
end

function NikkiMana:OnLoad(data)
    if data then
        self.current = data.current or self.max
        if data.base_regen ~= nil then
            self.base_regen = data.base_regen
        end
    end
end

-- ====================================================
-- 核心数值操作
-- ====================================================

--- 数值变更（带钳制）
function NikkiMana:DoDelta(delta)
    if not delta or delta == 0 then
        return self.current
    end
    self.current = math.clamp(self.current + delta, 0, self.max)
    return self.current
end

--- 获取当前法力值
function NikkiMana:GetCurrent()
    return self.current
end

--- 获取法力上限
function NikkiMana:GetMax()
    return self.max
end

--- 设置法力上限（自动按比例调整当前值）
function NikkiMana:SetMax(max)
    local percent = self:GetPercent()
    self.max = max
    self.current = math.clamp(percent * self.max, 0, self.max)
end

--- 按百分比设置法力值
function NikkiMana:SetPercent(per)
    local target = per * self.max
    local delta = target - self.current
    self:DoDelta(delta)
end

--- 获取当前法力百分比
function NikkiMana:GetPercent()
    local max = self:GetMax()
    if max <= 0 then return 0 end
    return self.current / max
end

-- ====================================================
-- 自然回复系统（Passive Regen）
-- ====================================================

function NikkiMana:SetBaseRegen(rate)
    self.base_regen = rate
    self:UpdateRateScale()
end

--- 设置自然回复倍率修饰 (ModifierAdapter 接入点)
function NikkiMana:SetBaseRegenMult(source, mult, key)
    self.base_regen_mults:SetModifier(source or self.inst, mult, key)
    log.debug("[Component NikkiMana] SetBaseRegenMult source:%s mult:%.4f key:%s", tostring(source), mult, tostring(key))
    self:UpdateRateScale()
end

function NikkiMana:RemoveBaseRegenMult(source, key)
    self.base_regen_mults:RemoveModifier(source or self.inst, key)
    log.debug("[Component NikkiMana] RemoveBaseRegenMult source:%s key:%s", tostring(source), tostring(key))
    self:UpdateRateScale()
end

--- 设置平向回复增减/消耗 (ResourceAdapter 接入点)
function NikkiMana:SetRegenMod(source, m, key)
    self.flat_regen_mods:SetModifier(source or self.inst, m, key)
    self:UpdateRateScale()
end

function NikkiMana:RemoveRegenMod(source, key)
    self.flat_regen_mods:RemoveModifier(source or self.inst, key)
    self:UpdateRateScale()
end

--- 获取当前每秒自然回复量：(基础回复 × 倍率) + 平向增减
function NikkiMana:GetCurrentRegenRate()
    local base_rate = math.max(self.base_regen * self.base_regen_mults:Get(), 0)
    local flat_rate = self.flat_regen_mods:Get()
    return base_rate + flat_rate
end

-- ====================================================
-- On-Hit 回复系统
-- ====================================================

--- 设置击中回复倍率修饰
function NikkiMana:SetHitMod(source, m, key)
    self.hit_mods:SetModifier(source or self.inst, m, key)
end

--- 移除击中回复倍率修饰
function NikkiMana:RemoveHitMod(source, key)
    self.hit_mods:RemoveModifier(source or self.inst, key)
end

--- 获取当前击中回复倍率（叠加值）
function NikkiMana:GetHitRegen()
    return self.hit_mods:Get()
end

--- 击中事件处理：按实际伤害值 × 倍率回复法力
function NikkiMana:OnHitOther(data)
    if not data then
        return
    end

    local damageresolved = data.damageresolved or data.damage or 0
    if damageresolved <= 0 then
        return
    end

    local percent = self:GetHitRegen()
    if percent and percent > 0 then
        local amount = percent * damageresolved
        self:DoDelta(amount)
    end
end

-- ====================================================
-- 更新与同步（定时驱动）
-- ====================================================

--- 计算并更新回复速率缩放等级（用于 UI 特效反馈）
function NikkiMana:UpdateRateScale()
    local current_rate = self:GetCurrentRegenRate()

    local rate_mult = 0
    if self.base_regen > 0 then
        rate_mult = current_rate / self.base_regen
    end

    self.rate_scale =
        (rate_mult >= 6 and RATE_SCALE.INCREASE_HIGH) or
        (rate_mult >= 3 and RATE_SCALE.INCREASE_MED) or
        (rate_mult > 0 and RATE_SCALE.INCREASE_LOW) or
        (rate_mult < -6 and RATE_SCALE.DECREASE_HIGH) or
        (rate_mult < -3 and RATE_SCALE.DECREASE_MED) or
        (rate_mult < 0 and RATE_SCALE.DECREASE_LOW) or
        RATE_SCALE.NEUTRAL

    log.debug("[Component NikkiMana] UpdateRateScale current_rate:%.4f base_regen:%.4f rate_mult:%.4f rate_scale:%s",
        current_rate, self.base_regen, rate_mult, tostring(self.rate_scale))
end

--- 获取当前回复速率缩放等级
function NikkiMana:GetRateScale()
    return self.rate_scale
end

--- 定时更新：每秒根据回复速率恢复法力
function NikkiMana:OnUpdate(dt)
    local current_regen_rate = self:GetCurrentRegenRate()
    self:DoDelta(current_regen_rate * dt)
end

return NikkiMana
