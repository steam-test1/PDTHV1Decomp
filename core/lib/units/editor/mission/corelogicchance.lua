CoreLogicChanceUnitElement = CoreLogicChanceUnitElement or class(MissionElement)
LogicChanceUnitElement = LogicChanceUnitElement or class(CoreLogicChanceUnitElement)

function LogicChanceUnitElement:init(...)
	CoreLogicChanceUnitElement.init(self, ...)
end

function CoreLogicChanceUnitElement:init(unit)
	MissionElement.init(self, unit)
	self._hed.chance = 100
	table.insert(self._save_values, "chance")
end

function CoreLogicChanceUnitElement:_build_panel(panel, panel_sizer)
	self:_create_panel()
	panel = panel or self._panel
	panel_sizer = panel_sizer or self._panel_sizer
	local chance_params = {
		name = "Chance:",
		panel = panel,
		sizer = panel_sizer,
		value = self._hed.chance,
		floats = 0,
		tooltip = "Specifies chance that this element will call its on executed elements (in percent)",
		min = 0,
		max = 100,
		name_proportions = 1,
		ctrlr_proportions = 2
	}
	local chance = CoreEWS.number_controller(chance_params)
	chance:connect("EVT_COMMAND_TEXT_ENTER", callback(self, self, "set_element_data"), {ctrlr = chance, value = "chance"})
	chance:connect("EVT_KILL_FOCUS", callback(self, self, "set_element_data"), {ctrlr = chance, value = "chance"})
end
