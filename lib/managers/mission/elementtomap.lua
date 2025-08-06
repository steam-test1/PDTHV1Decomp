core:import("CoreMissionScriptElement")
ElementToMap = ElementToMap or class(CoreMissionScriptElement.MissionScriptElement)

function ElementToMap:init(...)
	ElementToMap.super.init(self, ...)
end

function ElementToMap:on_executed(instigator)
	if not self._values.enabled then
		return
	end
	if Global.running_simulation then
		local msg = "In the game we would have exited to map."
		managers.editor:output_info(msg)
		managers.mission:add_fading_debug_output(msg, Color(1, 0, 1, 0))
	else
		setup:load_roaming_map()
	end
	ElementToMap.super.on_executed(self, instigator)
end
