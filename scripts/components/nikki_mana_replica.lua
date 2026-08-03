local NikkiMana = Class(function(self, inst)
    self.inst = inst
    
    -- 像 Spark 一样，直接在实体上挂载专属的网络变量
    -- 考虑到法力值可能超过 255，这里使用 net_shortint (最大 65535) 比 net_byte 更安全
    self.current = net_shortint(inst.GUID, "nikkimana_current")
    self.rate_scale = net_tinybyte(inst.GUID, "nikkimana_rate_scale")
    
    self.max = 100
end)

function NikkiMana:SetCurrent(current)
    -- 由于 net_shortint 只能存整数，如果你的 delta 包含小数，这里最好向下取整或四舍五入
    self.current:set(math.floor(current + 0.5))
end

function NikkiMana:GetCurrent()
    if self.inst.components.nikki_mana ~= nil then
        return self.inst.components.nikki_mana.current
    else
        return self.current:value()
    end
end

function NikkiMana:GetMax()
    if self.inst.components.nikki_mana ~= nil then
        return self.inst.components.nikki_mana.max
    else
        return self.max
    end
end

function NikkiMana:SetRateScale(rate_scale)
    self.rate_scale:set(rate_scale)
end

function NikkiMana:GetRateScale()
    if self.inst.components.nikki_mana ~= nil then
        return self.inst.components.nikki_mana:GetRateScale()
    else
        -- 获取客机端同步的速率状态
        return self.rate_scale:value()
    end
end

return NikkiMana