core:import("CoreMissionScriptElement")
ElementTravelLoad = ElementTravelLoad or class(CoreMissionScriptElement.MissionScriptElement)

function ElementTravelLoad:init(...)
	ElementTravelLoad.super.init(self, ...)
	self._id = self._values.ids
end

function ElementTravelLoad:on_executed(instigator)
	if not self._values.enabled then
		return
	end
	if Application:editor() then
		cat_debug("spam", "Here we should go to " .. self._id)
	elseif self._id ~= "none" then
		managers.travel:travel(self._id)
	end
	ElementTravelLoad.super.on_executed(self)
end
