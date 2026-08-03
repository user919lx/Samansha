local NikkiSpark = Class(function(self, inst)
    self.inst = inst
    self.current = net_shortint(inst.GUID, "nikkispark_current")
    self.rate_scale = net_tinybyte(inst.GUID, "nikkispark_rate_scale")
    self.max = 200
end)

function NikkiSpark:SetCurrent(current)
    self.current:set(current)
end

function NikkiSpark:GetCurrent()
    if self.inst.components.nikki_spark ~= nil then
        return self.inst.components.nikki_spark.current
    else
        return self.current:value()
    end
end

function NikkiSpark:GetMax()
    if self.inst.components.nikki_spark ~= nil then
        return self.inst.components.nikki_spark.max
    else
        return self.max
    end
end

function NikkiSpark:SetRateScale(rate_scale)
    self.rate_scale:set(rate_scale)
end

function NikkiSpark:GetRateScale()
    if self.inst.components.nikki_spark ~= nil then
        return self.inst.components.nikki_spark:GetRateScale()
    else
        return self.rate_scale:value()
    end
end

return NikkiSpark
