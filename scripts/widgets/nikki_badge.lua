local Badge = require "widgets/badge"
local UIAnim = require "widgets/uianim"

local NikkiBadge = Class(Badge, function(self, owner)
    -- 参数：(anim, owner, [1]tint, [2]iconbuild, [3]circular_meter, [4]use_clear_bg, [5]dont_update_while_paused, [6]bonustint)
    -- "manabadge" 仅用于占位初始化创建 selfanim 同官方做法，防止图层顺序错误
    Badge._ctor(self, "manabadge", owner, nil, nil, nil, true, true)
    self.owner = owner
    self.current_attr = nil -- 直接记录属性名：mana 或 spark

    self.rate_scale_arrow = self.underNumber:AddChild(UIAnim())
    self.rate_scale_arrow:GetAnimState():SetBank("sanity_arrow")
    self.rate_scale_arrow:GetAnimState():SetBuild("sanity_arrow")
    self.rate_scale_arrow:GetAnimState():PlayAnimation("neutral")
    self.rate_scale_arrow:GetAnimState():AnimateWhilePaused(false)
    self.rate_scale_arrow:SetClickable(false)
    self.arrowdir = "neutral"
end)

-- 这里的 attr 参数由 Panel 直接传入 ("mana" 或 "spark")
function NikkiBadge:SetState(attr)
    self.current_attr = attr

    if attr then
        local anim_name = attr .. "badge"
        self.anim:GetAnimState():SetBank(anim_name)
        self.anim:GetAnimState():SetBuild(anim_name)
        self.anim:GetAnimState():PlayAnimation("anim")
        self:Open()
    else
        self:Close()
    end
end

function NikkiBadge:Open()
    self:Show()
    self:StartUpdating()
end

function NikkiBadge:Close()
    self:Hide()
    self:StopUpdating()
end

local REGEN_RATE_SCALE_ANIM =
{
    [RATE_SCALE.INCREASE_HIGH] = "arrow_loop_increase_most",
    [RATE_SCALE.INCREASE_MED]  = "arrow_loop_increase_more",
    [RATE_SCALE.INCREASE_LOW]  = "arrow_loop_increase",
}

local DECREASE_RATE_SCALE_ANIM =
{
    [RATE_SCALE.DECREASE_HIGH] = "arrow_loop_decrease_most",
    [RATE_SCALE.DECREASE_MED]  = "arrow_loop_decrease_more",
    [RATE_SCALE.DECREASE_LOW]  = "arrow_loop_decrease",
}

function NikkiBadge:OnUpdate(dt)
    local anim = "neutral"

    local replica = self.current_attr and self.owner.replica["nikki_" .. self.current_attr]

    if replica ~= nil then
        local current = replica:GetCurrent()
        local max = replica:GetMax()
        local rate_scale = replica.GetRateScale and replica:GetRateScale()
        if REGEN_RATE_SCALE_ANIM[rate_scale] then
            if current < max then
                anim = REGEN_RATE_SCALE_ANIM[rate_scale]
            end
        elseif DECREASE_RATE_SCALE_ANIM[rate_scale] then
            if current > 0 then
                anim = DECREASE_RATE_SCALE_ANIM[rate_scale]
            end
        end
        if self.arrowdir ~= anim then
            print(string.format("NikkiBadge:OnUpdate: arrowdir changed from %s to %s", self.arrowdir, anim))
            self.arrowdir = anim
            self.rate_scale_arrow:GetAnimState():PlayAnimation(anim, true)
        end
        local percent = (current / max) or 1
        self:SetPercent(percent, max)
    end
end

return NikkiBadge
