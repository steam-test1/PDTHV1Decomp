TravelLoadElement = TravelLoadElement or class(MissionElement)

function TravelLoadElement:init(unit)
	TravelLoadElement.super.init(self, unit)
	self._hed.ids = "none"
	table.insert(self._save_values, "ids")
end

function TravelLoadElement:_build_panel(panel, panel_sizer)
	self:_create_panel()
	panel = panel or self._panel
	panel_sizer = panel_sizer or self._panel_sizer
	local selection_params = {
		name = "Travel:",
		panel = panel,
		sizer = panel_sizer,
		options = managers.travel:editor_data(),
		value = self._hed.ids,
		default = "none",
		tooltip = "Select a destination from the combobox",
		name_proportions = 1,
		ctrlr_proportions = 2,
		sorted = true
	}
	local selection = CoreEWS.combobox(selection_params)
	selection:connect("EVT_COMMAND_COMBOBOX_SELECTED", callback(self, self, "set_element_data"), {ctrlr = selection, value = "ids"})
end
