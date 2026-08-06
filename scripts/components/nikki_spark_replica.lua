local NikkiSpark = Class(function(self, inst)
    self.inst = inst
    self._current = net_shortint(inst.GUID, "nikkispark_current")
    self._rate_scale = net_tinybyte(inst.GUID, "nikkispark_rate_scale")
    self._max = net_shortint(inst.GUID, "nikkispark_max")
    self._default_max = 100
end)

function NikkiSpark:SetCurrent(current)
    self._current:set(current)
end

function NikkiSpark:SetMax(max)
    self._max:set(max)
end

function NikkiSpark:GetCurrent()
    if self.inst.components.nikki_spark ~= nil then
        return self.inst.components.nikki_spark:GetCurrent()
    else
        return self._current:value()
    end
end

function NikkiSpark:GetMax()
    if self.inst.components.nikki_spark ~= nil then
        return self.inst.components.nikki_spark:GetMax()
    else
        local max = self._max:value()
        return max > 0 and max or self._default_max
    end
end

function NikkiSpark:SetRateScale(rate_scale)
    self._rate_scale:set(rate_scale)
end

function NikkiSpark:GetRateScale()
    if self.inst.components.nikki_spark ~= nil then
        return self.inst.components.nikki_spark:GetRateScale()
    else
        return self._rate_scale:value()
    end
end

function NikkiSpark:GetPercent()
    local current = self:GetCurrent()
    local max = self:GetMax()
    if max <= 0 then
        return 0
    end
    return math.clamp(current / max, 0, 1)
end

return NikkiSpark
