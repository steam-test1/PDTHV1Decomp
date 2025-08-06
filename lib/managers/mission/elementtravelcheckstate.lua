core:import("CoreMissionScriptElement")
ElementTravelCheckState = ElementTravelCheckState or class(CoreMissionScriptElement.MissionScriptElement)

function ElementTravelCheckState:init(...)
	ElementTravelCheckState.super.init(self, ...)
	self._id = self._values.id
	self._state = self._values.state
end

function ElementTravelCheckState:on_executed(instigator)
	if not self._values.enabled then
		return
	end
	local data = managers.travel:data()
	local func = managers.travel[self._state]
	if func and func(managers.travel, self._id) then
		ElementTravelCheckState.super.on_executed(self)
	end
end
