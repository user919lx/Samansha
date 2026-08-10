local function oncurrent(self, current)
    if self.inst.replica and self.inst.replica.nikki_spark then
        self.inst.replica.nikki_spark:SetCurrent(current)
    else
        print("[Component NikkiSpark Replica] Warning: replica NikkiSpark is nil, cannot update current.")
    end
end
local function onrate_scale(self, rate_scale)
    print("[Component NikkiSpark Replica] onrate_scale changed:", rate_scale)
    if self.inst.replica.nikki_spark then
        self.inst.replica.nikki_spark:SetRateScale(rate_scale)
        print("[Component NikkiSpark Replica] Updating replica NikkiSpark rate_scale to:", rate_scale)
    else
        print("[Component NikkiSpark Replica] Warning: replica NikkiSpark is nil, cannot update rate_scale.")
    end
end
local function onmax(self, max)
    if self.inst.replica and self.inst.replica.nikki_spark then
        self.inst.replica.nikki_spark:SetMax(max)
    else
        print("[Component NikkiSpark Replica] Warning: replica NikkiSpark is nil, cannot update max.")
    end
end
local SourceModifierList = require("util/sourcemodifierlist")
local BASE_REGEN = 50 / 480
local NikkiSpark = Class(function(self, inst)
        self.inst = inst
        self.max = 100
        self.current = self.max
        -- 回复速率修改器列表(加法)
        self.regen_mods = SourceModifierList(self.inst, 0, SourceModifierList.additive)
        self:SetRegenMod(self.inst, BASE_REGEN, "base_regen")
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

-- 设置当前值
function NikkiSpark:SetPercent(per)
    local target = per * self.max
    local delta = target - self.current
    self:DoDelta(delta)
end

-- 获取当前值
function NikkiSpark:GetCurrent()
    return self.current
end

function NikkiSpark:GetMax()
    return self.max
end

function NikkiSpark:IsFull()
    return self.current >= self.max
end

-- 获取当前回复速率
function NikkiSpark:GetCurrentRegenRate()
    return self.regen_mods:Get()
end

-- 设置回复速率 (彻底对齐 Mana)
function NikkiSpark:SetRegenMod(source, m, key)
    print(string.format("[Component NikkiSpark] SetRegenMod m:%.4f key:%s", tostring(m), tostring(key)))
    self.regen_mods:SetModifier(source or self.inst, m, key)
    self:UpdateRateScale()
end

-- 移除回复速率 (彻底对齐 Mana)
function NikkiSpark:RemoveRegenMod(source, key)
    print(string.format("[Component NikkiSpark] RemoveRegenMod key:%s", tostring(key)))
    self.regen_mods:RemoveModifier(source or self.inst, key)
    self:UpdateRateScale()
end

function NikkiSpark:UpdateRateScale()
    local current_rate = self:GetCurrentRegenRate()
    -- 依据基础回复速率计算倍率
    local rate_mult = current_rate / BASE_REGEN
    self.rate_scale =
        (rate_mult >= 20 and RATE_SCALE.INCREASE_HIGH) or
        (rate_mult >= 10 and RATE_SCALE.INCREASE_MED) or
        (rate_mult > 0 and RATE_SCALE.INCREASE_LOW) or
        (rate_mult < -20 and RATE_SCALE.DECREASE_HIGH) or
        (rate_mult < -10 and RATE_SCALE.DECREASE_MED) or
        (rate_mult < 0 and RATE_SCALE.DECREASE_LOW) or
        RATE_SCALE.NEUTRAL
    print(string.format(
    "[Component NikkiSpark] UpdateRateScale current_rate:%.4f BASE_REGEN:%.4f rate_mult:%.4f rate_scale:%s", current_rate,
        BASE_REGEN, rate_mult, tostring(self.rate_scale)))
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
    }
    return data
end

function NikkiSpark:OnLoad(data)
    self.current = data.current or self.max
end

return NikkiSpark
