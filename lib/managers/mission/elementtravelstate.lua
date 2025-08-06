core:import("CoreMissionScriptElement")
ElementTravelState = ElementTravelState or class(CoreMissionScriptElement.MissionScriptElement)

function ElementTravelState:init(...)
	ElementTravelState.super.init(self, ...)
	self._id = self._values.id
	self._action = self._values.action
	self._action_map = {}
	self._action_map.activate = {
		func = managers.travel.set_active,
		self_p = managers.travel,
		param = true
	}
	self._action_map.deactivate = {
		func = managers.travel.set_active,
		self_p = managers.travel,
		param = false
	}
	self._action_map.open = {
		func = managers.travel.set_open,
		self_p = managers.travel,
		param = true
	}
	self._action_map.close = {
		func = managers.travel.set_open,
		self_p = managers.travel,
		param = false
	}
	self._action_map.destroy = {
		func = managers.travel.destroy_connection,
		self_p = managers.travel,
		param = true
	}
end

function ElementTravelState:on_executed(instigator)
	if not self._values.enabled then
		return
	end
	local action = self._action_map[self._action]
	if action then
		action.func(action.self_p, self._id, action.param)
	end
	ElementTravelState.super.on_executed(self)
end
