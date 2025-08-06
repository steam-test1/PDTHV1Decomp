CheckpointReachedUnitElement = CheckpointReachedUnitElement or class(MissionElement)

function CheckpointReachedUnitElement:init(unit)
	MissionElement.init(self, unit)
	self._hed.event_id = "none"
	self._hed.checkpoint = 0
	table.insert(self._save_values, "event_id")
	table.insert(self._save_values, "checkpoint")
end

function CheckpointReachedUnitElement:_build_panel(panel, panel_sizer)
	self:_create_panel()
	panel = panel or self._panel
	panel_sizer = panel_sizer or self._panel_sizer
	local events_params = {
		name = "Event ID:",
		panel = panel,
		sizer = panel_sizer,
		default = "none",
		options = managers.timeline:event_ids(),
		value = self._hed.event_id,
		tooltip = "Select an event id from the combobox",
		name_proportions = 1,
		ctrlr_proportions = 2,
		sorted = true
	}
	local events = CoreEWS.combobox(events_params)
	events:connect("EVT_COMMAND_COMBOBOX_SELECTED", callback(self, self, "set_element_data"), {ctrlr = events, value = "event_id"})
	local checkpoint_index_params = {
		name = "Checkpoint:",
		panel = panel,
		sizer = panel_sizer,
		value = self._hed.checkpoint,
		floats = 0,
		tooltip = "Specifies which checkpoint is reached in the event",
		min = 0,
		name_proportions = 1,
		ctrlr_proportions = 2,
		sorted = false
	}
	local checkpoint_index = CoreEWS.number_controller(checkpoint_index_params)
	checkpoint_index:connect("EVT_COMMAND_TEXT_ENTER", callback(self, self, "set_element_data"), {ctrlr = checkpoint_index, value = "checkpoint"})
	checkpoint_index:connect("EVT_KILL_FOCUS", callback(self, self, "set_element_data"), {ctrlr = checkpoint_index, value = "checkpoint"})
	local help = {}
	help.text = "Select an event id and set the checkpoint to reach with this element"
	help.panel = panel
	help.sizer = panel_sizer
	self:add_help_text(help)
end
