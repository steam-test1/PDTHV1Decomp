core:module("CoreElementLogicChance")
core:import("CoreMissionScriptElement")
ElementLogicChance = ElementLogicChance or class(CoreMissionScriptElement.MissionScriptElement)

function ElementLogicChance:init(...)
	ElementLogicChance.super.init(self, ...)
end

function ElementLogicChance:client_on_executed(...)
end

function ElementLogicChance:on_executed(instigator)
	if not self._values.enabled then
		return
	end
	local roll = math.random(100)
	print("ElementLogicChance rolled", roll, "chance is", self._values.chance)
	if roll > self._values.chance then
		print(" not gonna happen")
		return
	end
	print(" its gonna happen")
	ElementLogicChance.super.on_executed(self, instigator)
end
