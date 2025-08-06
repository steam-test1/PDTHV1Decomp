CoreUnitSequenceTriggerUnitElement = CoreUnitSequenceTriggerUnitElement or class(MissionElement)
UnitSequenceTriggerUnitElement = UnitSequenceTriggerUnitElement or class(CoreUnitSequenceTriggerUnitElement)

function UnitSequenceTriggerUnitElement:init(...)
	CoreUnitSequenceTriggerUnitElement.init(self, ...)
end

function CoreUnitSequenceTriggerUnitElement:init(unit)
	MissionElement.init(self, unit)
	self._hed.trigger_times = 1
	self._hed.unit_id = 0
	self._hed.sequence = "none"
	table.insert(self._save_values, "unit_id")
	table.insert(self._save_values, "sequence")
	self._sequence_unit = nil
end

function CoreUnitSequenceTriggerUnitElement:layer_finished()
	MissionElement.layer_finished(self)
	self._sequence_unit = managers.worlddefinition:get_unit_on_load(self._hed.unit_id, callback(self, self, "load_unit"))
end

function CoreUnitSequenceTriggerUnitElement:load_unit(unit)
	self._sequence_unit = unit
end

function CoreUnitSequenceTriggerUnitElement:clear_values()
	self._sequence_unit = nil
	self._hed.unit_id = 0
	self._hed.sequence = "none"
	self:append_sequences()
end

function CoreUnitSequenceTriggerUnitElement:append_sequences()
	if not self._sequence_params then
		return
	end
	local sequences = alive(self._sequence_unit) and managers.sequence:get_sequence_list(self._sequence_unit:name()) or {}
	CoreEws.update_combobox_options(self._sequence_params, sequences)
	CoreEws.change_combobox_value(self._sequence_params, self._hed.sequence)
	self._unit_id:set_value(self._hed.unit_id)
end

function CoreUnitSequenceTriggerUnitElement:update_selected()
	if alive(self._sequence_unit) then
		local params = {
			from_unit = self._sequence_unit,
			to_unit = self._unit,
			r = 0,
			g = 0,
			b = 1
		}
		self:_draw_link(params)
		Application:draw(self._sequence_unit, 0, 0, 1)
	elseif self._hed.unit_id ~= 0 then
		self:clear_values()
	end
end

function CoreUnitSequenceTriggerUnitElement:update_unselected()
	if not alive(self._sequence_unit) and self._hed.unit_id ~= 0 then
		self:clear_values()
	end
end

function CoreUnitSequenceTriggerUnitElement:draw_links_unselected(...)
	CoreUnitSequenceTriggerUnitElement.super.draw_links_unselected(self, ...)
	if alive(self._sequence_unit) then
		local params = {
			from_unit = self._sequence_unit,
			to_unit = self._unit,
			r = 0,
			g = 0,
			b = 0.5
		}
		self:_draw_link(params)
		Application:draw(self._sequence_unit, 0, 0, 0.5)
	end
end

function CoreUnitSequenceTriggerUnitElement:update_editing()
	local ray = managers.editor:unit_by_raycast({
		sample = true,
		mask = managers.slot:get_mask("all"),
		ray_type = "body editor"
	})
	if ray and ray.unit then
		local sequences = managers.sequence:get_sequence_list(ray.unit:name())
		if 0 < #sequences then
			Application:draw(ray.unit, 0, 1, 0)
		end
	end
end

function CoreUnitSequenceTriggerUnitElement:select_unit()
	local ray = managers.editor:unit_by_raycast({
		sample = true,
		mask = managers.slot:get_mask("all"),
		ray_type = "body editor"
	})
	if ray and ray.unit then
		local unit = ray.unit
		local sequences = managers.sequence:get_sequence_list(unit:name())
		if 0 < #sequences then
			if alive(self._sequence_unit) and self._sequence_unit:name() ~= unit:name() then
				self._hed.sequence = "none"
			end
			self._sequence_unit = unit
			self._hed.unit_id = self._sequence_unit:unit_data().unit_id
			self:append_sequences()
		end
	end
end

function CoreUnitSequenceTriggerUnitElement:add_triggers(vc)
	vc:add_trigger(Idstring("lmb"), callback(self, self, "select_unit"))
end

function CoreUnitSequenceTriggerUnitElement:_build_panel(panel, panel_sizer)
	self:_create_panel()
	panel = panel or self._panel
	panel_sizer = panel_sizer or self._panel_sizer
	self._unit_id = EWS:StaticText(panel, "0", 0, "")
	panel_sizer:add(self._unit_id, 0, 0, "EXPAND")
	self._sequence_params = {
		name = "Sequence:",
		panel = panel,
		sizer = panel_sizer,
		options = {},
		default = "none",
		value = self._hed.sequence,
		tooltip = "Select a sequence from the combobox",
		name_proportions = 1,
		ctrlr_proportions = 2,
		sorted = true
	}
	local sequence = CoreEws.combobox(self._sequence_params)
	sequence:connect("EVT_COMMAND_COMBOBOX_SELECTED", callback(self, self, "set_element_data"), {ctrlr = sequence, value = "sequence"})
	self:append_sequences()
end
