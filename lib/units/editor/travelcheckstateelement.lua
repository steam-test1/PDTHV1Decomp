TravelCheckStateElement = TravelCheckStateElement or class(MissionElement)

function TravelCheckStateElement:init(unit)
	TravelStateElement.super.init(self, unit)
	self._hed.id = "none"
	self._hed.state = "none"
	table.insert(self._save_values, "id")
	table.insert(self._save_values, "state")
end

function TravelCheckStateElement:_build_panel(panel, panel_sizer)
	self:_create_panel()
	panel = panel or self._panel
	panel_sizer = panel_sizer or self._panel_sizer
	local selection_params_connection = {
		name = "Connection:",
		panel = panel,
		sizer = panel_sizer,
		options = managers.travel:editor_data(),
		value = self._hed.id,
		default = "none",
		tooltip = "Select a connection from the combobox",
		name_proportions = 1,
		ctrlr_proportions = 2,
		sorted = true
	}
	local selection_params_actions = {
		name = "State:",
		panel = panel,
		sizer = panel_sizer,
		options = {
			"active",
			"inactive",
			"open",
			"closed",
			"intact",
			"destroyed"
		},
		value = self._hed.state,
		default = "none",
		tooltip = "Select a state from the combobox",
		name_proportions = 1,
		ctrlr_proportions = 2,
		sorted = true
	}
	local selection_connection = CoreEWS.combobox(selection_params_connection)
	selection_connection:connect("EVT_COMMAND_COMBOBOX_SELECTED", callback(self, self, "set_element_data"), {ctrlr = selection_connection, value = "id"})
	local selection_action = CoreEWS.combobox(selection_params_actions)
	selection_action:connect("EVT_COMMAND_COMBOBOX_SELECTED", callback(self, self, "set_element_data"), {ctrlr = selection_action, value = "state"})
end
