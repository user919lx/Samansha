local log = require("utils/log")
local SourceModifierList = require("util/sourcemodifierlist")

local function oncurrent(self, current)
    if self.inst.replica and self.inst.replica.nikki_spark then
        self.inst.replica.nikki_spark:SetCurrent(current)
    end
end

local function onrate_scale(self, rate_scale)
    if self.inst.replica.nikki_spark then
        self.inst.replica.nikki_spark:SetRateScale(rate_scale)
    end
end

local function onmax(self, max)
    if self.inst.replica and self.inst.replica.nikki_spark then
        self.inst.replica.nikki_spark:SetMax(max)
    end
end

local NikkiSpark = Class(function(self, inst)
    self.inst = inst
    self.max = 100
    self.current = self.max

    -- 基础回复
    self.base_regen = 50 / 480

    -- 基础回复倍率 (加法)
    self.base_regen_mults = SourceModifierList(self.inst, 1, SourceModifierList.additive)

    -- 额外平向增减 (加法)
    self.flat_regen_mods = SourceModifierList(self.inst, 0, SourceModifierList.additive)

    self:UpdateRateScale()
    self.inst:StartUpdatingComponent(self)
end,
nil,
{
    current = oncurrent,
    rate_scale = onrate_scale,
    max = onmax
})

function NikkiSpark:DoDelta(delta)
    if not delta or delta == 0 then
        return self.current
    end
    self.current = math.clamp(self.current + delta, 0, self.max)
    return self.current
end

function NikkiSpark:SetPercent(per)
    local target = per * self.max
    local delta = target - self.current
    self:DoDelta(delta)
end

function NikkiSpark:GetCurrent()
    return self.current
end

function NikkiSpark:GetMax()
    return self.max
end

function NikkiSpark:IsFull()
    return self.current >= self.max
end

function NikkiSpark:SetBaseRegen(rate)
    self.base_regen = rate
    self:UpdateRateScale()
end

function NikkiSpark:GetCurrentRegenRate()
    -- 最终速率 = (自身基础速率 * 倍率加成) + 平向消耗/增减
    local base_rate = math.max(self.base_regen * self.base_regen_mults:Get(), 0)
    local flat_rate = self.flat_regen_mods:Get()
    return base_rate + flat_rate
end

function NikkiSpark:SetBaseRegenMult(source, mult, key)
    self.base_regen_mults:SetModifier(source or self.inst, mult, key)
    log.debug("[Component NikkiSpark] SetBaseRegenMult source:%s mult:%.4f key:%s", tostring(source), mult, tostring(key))
    self:UpdateRateScale()
end

function NikkiSpark:RemoveBaseRegenMult(source, key)
    self.base_regen_mults:RemoveModifier(source or self.inst, key)
    log.debug("[Component NikkiSpark] RemoveBaseRegenMult source:%s key:%s", tostring(source), tostring(key))
    self:UpdateRateScale()
end

function NikkiSpark:SetRegenMod(source, m, key)
    self.flat_regen_mods:SetModifier(source or self.inst, m, key)
    self:UpdateRateScale()
end

function NikkiSpark:RemoveRegenMod(source, key)
    self.flat_regen_mods:RemoveModifier(source or self.inst, key)
    self:UpdateRateScale()
end

function NikkiSpark:UpdateRateScale()
    local current_rate = self:GetCurrentRegenRate()
    -- 安全处理：防止由于外部将 base_regen 修改为 0 导致除零报错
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
    log.debug("[Component NikkiSpark] UpdateRateScale current_rate:%.4f base_regen:%.4f rate_mult:%.4f rate_scale:%s",
        current_rate, self.base_regen, rate_mult, tostring(self.rate_scale))
end

function NikkiSpark:GetRateScale()
    return self.rate_scale
end

function NikkiSpark:OnUpdate(dt)
    local current_regen_rate = self:GetCurrentRegenRate()
    local delta = current_regen_rate * dt
    self:DoDelta(delta)
end

function NikkiSpark:OnSave()
    local data = {
        current = self.current,
        base_regen = self.base_regen,
    }
    return data
end

function NikkiSpark:OnLoad(data)
    self.current = data.current or self.max
    if data.base_regen ~= nil then
        self.base_regen = data.base_regen
    end
end

return NikkiSpark
