local addon, ns = ...

local element_proto = {}

function element_proto:ADDON_LOADED(name)
    if name ~= addon then return end
    self:UnregisterEvent("ADDON_LOADED")
end

function element_proto:OnEvent(event, ...)
    -- call one of the event handlers
    self[event](self, ...)
end

local frame = Mixin(CreateFrame("Frame"), element_proto)
frame:RegisterEvent("ADDON_LOADED")
frame:SetScript("OnEvent", frame.OnEvent)

ns.Addon = frame
