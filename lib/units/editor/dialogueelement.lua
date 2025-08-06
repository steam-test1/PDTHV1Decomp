DialogueUnitElement = DialogueUnitElement or class(MissionElement)

function DialogueUnitElement:init(unit)
	DialogueUnitElement.super.init(self, unit)
	self._hed.dialogue = "none"
	table.insert(self._save_values, "dialogue")
end

function DialogueUnitElement:test_element()
	if self._hed.dialogue == "none" then
		return
	end
	managers.dialog:quit_dialog()
	managers.dialog:queue_dialog(self._hed.dialogue, {
		case = "russian",
		on_unit = self._unit
	})
	managers.editor:set_wanted_mute(false)
	managers.editor:set_listener_enabled(true)
end

function DialogueUnitElement:stop_test_element()
	managers.dialog:quit_dialog()
	managers.editor:set_wanted_mute(true)
	managers.editor:set_listener_enabled(false)
end

function DialogueUnitElement:_build_panel(panel, panel_sizer)
	self:_create_panel()
	panel = panel or self._panel
	panel_sizer = panel_sizer or self._panel_sizer
	local dialogue_params = {
		name = "Dialogue:",
		panel = panel,
		sizer = panel_sizer,
		options = managers.dialog:conversation_names(),
		value = self._hed.dialogue,
		default = "none",
		tooltip = "Select a dialogue from the combobox",
		name_proportions = 1,
		ctrlr_proportions = 2,
		sorted = true
	}
	local dialogue = CoreEWS.combobox(dialogue_params)
	dialogue:connect("EVT_COMMAND_COMBOBOX_SELECTED", callback(self, self, "set_element_data"), {ctrlr = dialogue, value = "dialogue"})
end
