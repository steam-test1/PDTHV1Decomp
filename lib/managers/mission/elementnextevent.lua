core:import("CoreMissionScriptElement")
ElementNextEvent = ElementNextEvent or class(CoreMissionScriptElement.MissionScriptElement)

function ElementNextEvent:init(...)
	ElementNextEvent.super.init(self, ...)
end

function ElementNextEvent:on_executed(instigator)
	if not self._values.enabled then
		return
	end
	if Global.running_simulation then
		local msg = "In the game we would have activated next event."
		managers.editor:output_info(msg)
		managers.mission:add_fading_debug_output(msg, Color(1, 0, 1, 0))
	else
		game_state_machine:change_state_by_name("victoryscreen")
	end
	ElementNextEvent.super.on_executed(self, self._unit)
end
