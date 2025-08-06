core:import("CoreMissionScriptElement")
ElementCheckpointReached = ElementCheckpointReached or class(CoreMissionScriptElement.MissionScriptElement)

function ElementCheckpointReached:init(...)
	ElementCheckpointReached.super.init(self, ...)
end

function ElementCheckpointReached:on_executed(instigator)
	if not self._values.enabled then
		return
	end
	if self._values.event_id ~= "none" and self._values.checkpoint > 0 then
		managers.timeline:checkpoint_reached(self._values.event_id, self._values.checkpoint)
	elseif Application:editor() then
		managers.editor:output_error("Can reach checkpoint " .. self._values.checkpoint .. " in event " .. self._values.event_id .. ".")
	end
	ElementCheckpointReached.super.on_executed(self, self._unit)
end
