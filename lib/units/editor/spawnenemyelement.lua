SpawnEnemyUnitElement = SpawnEnemyUnitElement or class(MissionElement)

function SpawnEnemyUnitElement:init(unit)
	SpawnEnemyUnitElement.super.init(self, unit)
	self._enemies = {}
	self._options = {
		"units/characters/enemies/swat/swat",
		"units/characters/enemies/swat2/swat2",
		"units/characters/enemies/swat3/swat3",
		"units/characters/enemies/cop/cop",
		"units/characters/enemies/cop2/cop2",
		"units/characters/enemies/cop3/cop3",
		"units/characters/enemies/security/security_guard_01",
		"units/characters/enemies/security/security_guard_02",
		"units/characters/enemies/tank/tank",
		"units/characters/enemies/shield/shield",
		"units/characters/enemies/spooc/spooc",
		"units/characters/enemies/sniper/sniper",
		"units/characters/enemies/taser/taser",
		"units/characters/enemies/gangster1/gangster1",
		"units/characters/enemies/gangster2/gangster2",
		"units/characters/enemies/gangster3/gangster3",
		"units/characters/enemies/gangster4/gangster4",
		"units/characters/enemies/gangster5/gangster5",
		"units/characters/enemies/gangster6/gangster6",
		"units/characters/enemies/dealer/dealer",
		"units/characters/enemies/fbi1/fbi1",
		"units/characters/enemies/fbi2/fbi2",
		"units/characters/enemies/fbi3/fbi3",
		"units/characters/enemies/swat_kevlar1/swat_kevlar1",
		"units/characters/enemies/swat_kevlar2/swat_kevlar2",
		"units/characters/enemies/murky_water1/murky_water1",
		"units/characters/enemies/murky_water2/murky_water2",
		"units/characters/enemies/security/patrol_guard"
	}
	self._hed.enemy = "units/characters/enemies/swat/swat"
	self._hed.force_pickup = "none"
	self._hed.spawn_action = "none"
	self._hed.participate_to_group_ai = true
	self._hed.interval = 5
	self._hed.amount = 0
	self._hed.accessibility = "any"
	table.insert(self._save_values, "enemy")
	table.insert(self._save_values, "force_pickup")
	table.insert(self._save_values, "spawn_action")
	table.insert(self._save_values, "participate_to_group_ai")
	table.insert(self._save_values, "interval")
	table.insert(self._save_values, "amount")
	table.insert(self._save_values, "accessibility")
end

function SpawnEnemyUnitElement:test_element()
	if self._hed.enemy ~= "none" then
		local enemy = safe_spawn_unit(Idstring(self._hed.enemy), self._unit:position(), self._unit:rotation())
		table.insert(self._enemies, enemy)
		ElementSpawnEnemyDummy.produce_test(self._hed, enemy)
	end
end

function SpawnEnemyUnitElement:stop_test_element()
	for _, enemy in ipairs(self._enemies) do
		enemy:set_slot(0)
	end
	self._enemies = {}
end

function SpawnEnemyUnitElement:_build_panel(panel, panel_sizer)
	self:_create_panel()
	panel = panel or self._panel
	panel_sizer = panel_sizer or self._panel_sizer
	local enemies_params = {
		name = "Enemy:",
		panel = panel,
		sizer = panel_sizer,
		options = self._options,
		value = self._hed.enemy,
		tooltip = "Select an enemy from the combobox",
		name_proportions = 1,
		ctrlr_proportions = 2,
		sorted = true
	}
	local enemies = CoreEWS.combobox(enemies_params)
	enemies:connect("EVT_COMMAND_COMBOBOX_SELECTED", callback(self, self, "set_element_data"), {ctrlr = enemies, value = "enemy"})
	local participate_to_group_ai = EWS:CheckBox(panel, "Participate to group ai", "")
	participate_to_group_ai:set_value(self._hed.participate_to_group_ai)
	participate_to_group_ai:connect("EVT_COMMAND_CHECKBOX_CLICKED", callback(self, self, "set_element_data"), {
		ctrlr = participate_to_group_ai,
		value = "participate_to_group_ai"
	})
	panel_sizer:add(participate_to_group_ai, 0, 0, "EXPAND")
	local spawn_action_params = {
		name = "Spawn action:",
		panel = panel,
		sizer = panel_sizer,
		options = clone(ElementSpawnEnemyDummy._spawn_actions),
		value = self._hed.spawn_action,
		default = "none",
		tooltip = "Select a action that the unit should start with.",
		name_proportions = 1,
		ctrlr_proportions = 2,
		sorted = true
	}
	local spawn_action = CoreEWS.combobox(spawn_action_params)
	spawn_action:connect("EVT_COMMAND_COMBOBOX_SELECTED", callback(self, self, "set_element_data"), {
		ctrlr = spawn_action,
		value = "spawn_action"
	})
	local interval_params = {
		name = "Interval:",
		panel = panel,
		sizer = panel_sizer,
		value = self._hed.interval,
		floats = 2,
		tooltip = "Used to specify how often this spawn can be used. 0 means no interval",
		min = 0,
		name_proportions = 1,
		ctrlr_proportions = 2
	}
	local interval = CoreEWS.number_controller(interval_params)
	interval:connect("EVT_COMMAND_TEXT_ENTER", callback(self, self, "set_element_data"), {ctrlr = interval, value = "interval"})
	interval:connect("EVT_KILL_FOCUS", callback(self, self, "set_element_data"), {ctrlr = interval, value = "interval"})
	local amount_params = {
		name = "Amount:",
		panel = panel,
		sizer = panel_sizer,
		value = self._hed.amount,
		floats = 0,
		tooltip = "Used to specify how many enemies can be spawned. 0 means no limit",
		min = 0,
		name_proportions = 1,
		ctrlr_proportions = 2
	}
	local amount = CoreEWS.number_controller(amount_params)
	amount:connect("EVT_COMMAND_TEXT_ENTER", callback(self, self, "set_element_data"), {ctrlr = amount, value = "amount"})
	amount:connect("EVT_KILL_FOCUS", callback(self, self, "set_element_data"), {ctrlr = amount, value = "amount"})
	local accessibility_params = {
		name = "Accessibility:",
		panel = panel,
		sizer = panel_sizer,
		options = {
			"any",
			"walk",
			"acrobatic"
		},
		value = self._hed.accessibility,
		tooltip = "Only units with this movement type will be spawned from this element.",
		name_proportions = 1,
		ctrlr_proportions = 2,
		sorted = true
	}
	local accessibility = CoreEWS.combobox(accessibility_params)
	accessibility:connect("EVT_COMMAND_COMBOBOX_SELECTED", callback(self, self, "set_element_data"), {
		ctrlr = accessibility,
		value = "accessibility"
	})
	local pickups = {}
	for name, _ in pairs(tweak_data.pickups) do
		table.insert(pickups, name)
	end
	local pickup_params = {
		name = "Force Pickup:",
		panel = panel,
		sizer = panel_sizer,
		options = pickups,
		value = self._hed.force_pickup,
		default = "none",
		tooltip = "Select a pickup to be forced spawned when characters from this element dies.",
		name_proportions = 1,
		ctrlr_proportions = 2,
		sorted = true
	}
	local force_pickup = CoreEWS.combobox(pickup_params)
	force_pickup:connect("EVT_COMMAND_COMBOBOX_SELECTED", callback(self, self, "set_element_data"), {
		ctrlr = force_pickup,
		value = "force_pickup"
	})
end

function SpawnEnemyUnitElement:add_to_mission_package()
end
