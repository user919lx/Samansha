local NikkiMana = Class(function(self, inst)
    self.inst = inst

    -- 像 Spark 一样，直接在实体上挂载专属的网络变量
    -- 考虑到法力值可能超过 255，这里使用 net_shortint (最大 65535) 比 net_byte 更安全
    self._current = net_shortint(inst.GUID, "nikkimana_current")
    self._rate_scale = net_tinybyte(inst.GUID, "nikkimana_rate_scale")
    self._max = net_shortint(inst.GUID, "nikkimana_max")
    self._default_max = 100
end)

function NikkiMana:SetCurrent(current)
    -- 由于 net_shortint 只能存整数，如果你的 delta 包含小数，这里最好向下取整或四舍五入
    self._current:set(math.floor(current + 0.5))
end

function NikkiMana:SetMax(max)
    self._max:set(math.floor(max + 0.5))
end

function NikkiMana:GetCurrent()
    if self.inst.components.nikki_mana ~= nil then
        return self.inst.components.nikki_mana:GetCurrent()
    else
        return self._current:value()
    end
end

function NikkiMana:GetMax()
    if self.inst.components.nikki_mana ~= nil then
        return self.inst.components.nikki_mana:GetMax()
    else
        local max = self._max:value()
        return max > 0 and max or self._default_max
    end
end

function NikkiMana:SetRateScale(rate_scale)
    self._rate_scale:set(rate_scale)
end

function NikkiMana:GetRateScale()
    if self.inst.components.nikki_mana ~= nil then
        return self.inst.components.nikki_mana:GetRateScale()
    else
        -- 获取客机端同步的速率状态
        return self._rate_scale:value()
    end
end

function NikkiMana:GetPercent()
    local current = self:GetCurrent()
    local max = self:GetMax()
    if max <= 0 then
        return 0
    end
    return math.clamp(current / max, 0, 1)
end

return NikkiMana
