local SourceModifierList = require("util/sourcemodifierlist")

local function oncurrent(self, current)
    if self.inst.replica and self.inst.replica.nikki_mana then
        self.inst.replica.nikki_mana:SetCurrent(current)
    else
        print("[Component NikkiMana Replica] Warning: replica NikkiMana is nil, cannot update current.")
    end
end

local function onrate_scale(self, rate_scale)
    if self.inst.replica and self.inst.replica.nikki_mana then
        self.inst.replica.nikki_mana:SetRateScale(rate_scale)
    else
        print("[Component NikkiMana Replica] Warning: replica NikkiMana is nil, cannot update rate_scale.")
    end
end

local function onmax(self, max)
    if self.inst.replica and self.inst.replica.nikki_mana then
        self.inst.replica.nikki_mana:SetMax(max)
    else
        print("[Component NikkiMana Replica] Warning: replica NikkiMana is nil, cannot update max.")
    end
end


local NikkiMana = Class(function(self, inst)
        self.inst = inst
        self.max = 100
        self.current = self.max
        self.base_regen_rate = 50/480
        self.regen_mods = SourceModifierList(self.inst, 1, SourceModifierList.additive)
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
        max = onmax
    }
)

-- ====================================================
--                  数据存取
-- ====================================================

function NikkiMana:OnSave()
    return {
        current = self.current,
    }
end

function NikkiMana:OnLoad(data)
    if data then
        self.current = data.current or self.max
    end
end

-- ====================================================
--                  核心数值操作
-- ====================================================
function NikkiMana:DoDelta(delta)
    if not delta or delta == 0 then
        return self.current
    end
    self.current = math.clamp(self.current + delta, 0, self.max)
    return self.current
end

function NikkiMana:GetCurrent()
    return self.current
end

function NikkiMana:GetMax()
    return self.max
end

function NikkiMana:SetPercent(per)
    local target = per * self.max
    local delta = target - self.current
    self:DoDelta(delta)
end

-- ====================================================
--              持续回复 (Passive Regen)
-- ====================================================
function NikkiMana:SetRegenMod(source, m, key)
    self.regen_mods:SetModifier(source or self.inst, m, key)
    self:UpdateRateScale()
end

-- 移除回复速率倍率
function NikkiMana:RemoveRegenMod(source, key)
    self.regen_mods:RemoveModifier(source or self.inst, key)
    self:UpdateRateScale()
end

-- 获取当前每秒回复量
function NikkiMana:GetCurrentRegenRate()
    return self.base_regen_rate * self.regen_mods:Get()
end

-- ====================================================
--              击中回复 (On-Hit Regen)
-- ====================================================

function NikkiMana:SetHitMod(source, m, key)
    self.hit_mods:SetModifier(source or self.inst, m, key)
end

function NikkiMana:RemoveHitMod(source, key)
    self.hit_mods:RemoveModifier(source or self.inst, key)
end

function NikkiMana:GetHitRegen()
    return self.hit_mods:Get()
end

-- 击中回能执行方法 (由原生 onhitother 事件自动驱动)
function NikkiMana:OnHitOther(data)
    if not data then return end
    local damageresolved = data.damageresolved or data.damage or 0
    if damageresolved > 0 then
        local percent = self:GetHitRegen()
        if percent and percent > 0 then
            local amount = percent * damageresolved
            self:DoDelta(amount)
            print(string.format("[NikkiMana]: Recovered %.2f mana (%.2f%%) from dealing %.2f damage.", amount, percent * 100, damageresolved))
        end
    end
end
-- ====================================================
--                  更新与同步
-- ====================================================
function NikkiMana:UpdateRateScale()
    local current_rate = self:GetCurrentRegenRate()
    local base_rate = self.base_regen_rate
    -- 避免除以0错误
    local rate_mult = (base_rate ~= 0) and (current_rate / base_rate) or 0
    print(string.format("[NikkiMana]: UpdateRateScale - base_rate=%.4f, current_rate=%.4f, rate_mult=%.4f", base_rate, current_rate,
        rate_mult))

    self.rate_scale =
        (rate_mult >= 20 and RATE_SCALE.INCREASE_HIGH) or
        (rate_mult >= 10 and RATE_SCALE.INCREASE_MED) or
        (rate_mult > 0 and RATE_SCALE.INCREASE_LOW) or
        (rate_mult < -20 and RATE_SCALE.DECREASE_HIGH) or
        (rate_mult < -10 and RATE_SCALE.DECREASE_MED) or
        (rate_mult < 0 and RATE_SCALE.DECREASE_LOW) or
        RATE_SCALE.NEUTRAL
end

function NikkiMana:GetRateScale()
    return self.rate_scale
end

function NikkiMana:OnUpdate(dt)
    local current_regen_rate = self:GetCurrentRegenRate()
    self:DoDelta(current_regen_rate * dt)
end

return NikkiMana
