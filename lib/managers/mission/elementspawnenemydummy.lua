core:import("CoreMissionScriptElement")
ElementSpawnEnemyDummy = ElementSpawnEnemyDummy or class(CoreMissionScriptElement.MissionScriptElement)
ElementSpawnEnemyDummy._unit_destroy_clbk_key = "ElementSpawnEnemyDummy"
ElementSpawnEnemyDummy._spawn_actions = {
	"cop_car_exit_to_rifle_combat_front_l",
	"cop_car_exit_to_rifle_combat_front_r",
	"repel_through_wndw_short",
	"repel_through_wndw_long",
	"repel_strairwell",
	"repel_vert",
	"repel_wall",
	"repel_wall_building1",
	"repel_wall_building2",
	"so_repel_bridge_high",
	"so_repel_bridge_mid",
	"so_repel_bridge_low",
	"corner_l_jump",
	"plant_on_window",
	"move_corner_r_cover",
	"kick_fwd",
	"run_jumpdown",
	"run_jumpdown_r",
	"run_jumpdown_l",
	"jumpover_run_fwd",
	"move_std_corner_run_l",
	"move_std_corner_run_r",
	"move_crh_corner_walk_l",
	"move_std_corner_walk_l",
	"move_climbover_std",
	"so_climbover_std",
	"so_climbover1_5m_drop1_5m",
	"so_climbover1_5m_drop3m",
	"move_jump_down_far",
	"move_jump_down_far2",
	"move_jump_down_far3",
	"move_jump_down_far4",
	"move_jump_down_far5",
	"so_jump_down_far",
	"so_jump_down_far2",
	"so_jump_down_far3",
	"so_jump_down_far4",
	"so_jump_down_far5",
	"so_check_door_left",
	"so_check_door_right",
	"move_jump_big_object1",
	"move_ladder_climbover_std",
	"cover_crh_move_fwd_cover_crh",
	"command_advance_l",
	"command_stop_l",
	"command_takecover_l",
	"command_advance_r",
	"command_stop_r",
	"command_takecover_r",
	"civ_face_scan",
	"stand_talk1",
	"spawn_civ_hrt_crawl",
	"spawn_swatbus_var1",
	"spawn_swatbus_var2",
	"spawn_jump_outoff_heli",
	"so_debug_tpose",
	"so_ntl_open_gate",
	"so_cbt_force_door",
	"so_melee_stock_hit",
	"so_hos_wave_at_chopper",
	"so_hos_jumpdown",
	"so_get_up_on_desk",
	"so_guard_open_door",
	"so_jump_big_object",
	"so_jump_over_desk",
	"so_jump_staircase",
	"so_jump_staircase2",
	"so_jump_railing_4_7m",
	"so_railing_slide",
	"so_cover_crh_left_loop",
	"so_cover_std_left_loop",
	"so_cover_std_right_loop",
	"so_dodge_left",
	"so_dodge_right",
	"so_ledge_looking",
	"so_tumbup_behind",
	"so_knock_on_door",
	"so_unarmed_lean_right_loop",
	"so_unarmed_arms_crossed_loop",
	"so_apartment_sit_idle",
	"so_apartment_point",
	"so_apartment_checkbag",
	"so_apartment_checkbag_short",
	"so_look_peek_right",
	"so_look_peek_left",
	"so_look_heavy_right",
	"so_look_heavy_left",
	"so_point_direction_right",
	"so_try_kick_door",
	"so_aim_rifle_loop",
	"so_decend_catwalk",
	"so_descend_scaffold",
	"so_look_crh_at_floor",
	"so_pissing",
	"so_look_peek_into_window",
	"so_react_on_explosion_var1",
	"so_react_on_explosion_var2",
	"so_react_on_explosion_var3",
	"so_react_on_explosion_var4",
	"so_move_under_low_obj_right",
	"so_move_under_low_obj_left",
	"so_run_fwd_low",
	"so_run_fwd",
	"so_point_direction_fwd",
	"so_point_edge_down",
	"so_thug_idle_standing",
	"so_thug_idle_wall",
	"so_thug_idle_lean_bwd",
	"so_thug_idle_lean_fwd",
	"so_thug_idle_lean_left",
	"so_thug_idle_sitting",
	"so_walk_talking_phone_loop",
	"so_wait_for_phone",
	"so_answer_phone",
	"so_fall_over_railing",
	"so_car_sit_come_here_enter",
	"so_jump_through_hole",
	"so_jump_through_hole_var2",
	"so_jump_through_hole_var3",
	"so_climb_through_window",
	"so_container_jumpdown",
	"so_container_jumpdown2",
	"so_container_jumpup",
	"so_hood_slide",
	"so_crh_to_std",
	"so_jump_gap_3m",
	"so_roll_under_low_obj",
	"so_jump_over_car_front",
	"so_jump_over_car_back",
	"so_crawl_under_low_obj",
	"so_climb_up_4m",
	"so_climb_down_4m",
	"so_climb_into_chopper",
	"so_climb_into_chopper_scared",
	"so_wait_chopper",
	"so_escort_fuckoff",
	"spawn_hrt_escort_guy",
	"so_enter_ejectionchair",
	"so_climb_1floor_through_window",
	"so_cloaker_wallrun",
	"so_slide_under_low_obj",
	"so_crim_slap_sup_guard",
	"so_sup_guard_slapped",
	"so_stand_thug_idle",
	"so_sit_thug_idle1",
	"so_sit_thug_idle2",
	"so_snorting_thug_idle",
	"so_zipline",
	"so_jump_through_var1",
	"so_jump_through_var2",
	"so_diamondglobe_jump_1",
	"so_diamondglobe_jump_2",
	"so_thug_sit_stair1",
	"so_thug_sit_stair2",
	"so_thug_sit_stair1_exit",
	"so_thug_sit_stair2_exit",
	"spawn_climb_window_right",
	"spawn_climb_window_left",
	"spawn_climb_roof",
	"so_dealer_stair1",
	"so_escort_suitcase_spawn_hurt",
	"sit_in_chopper_loop",
	"so_escort_fuckoff_loop",
	"so_slide_under_var2",
	"so_jump_over_1_5m",
	"so_diagonal_over_object_right",
	"so_diagonal_over_object_left",
	"so_repel_10m",
	"so_hiding_b1_idle",
	"so_hiding_b1_react",
	"so_hiding_b2_idle",
	"so_hiding_b2_react",
	"spawn_prisonvan_var1",
	"spawn_prisonvan_var2",
	"spawn_prisonvan_var3",
	"spawn_prisonvan_var4",
	"spawn_prisonvan_var5",
	"spawn_prisonvan_var6",
	"spawn_prisonvan_var7",
	"spawn_prisonvan_var8",
	"spawn_prisonvan_var9",
	"spawn_prisonvan_var10",
	"so_husk_hiding1",
	"so_husk_hiding2",
	"so_husk_hiding3",
	"so_husk_hiding4",
	"so_search_walk_fwd",
	"so_search_walk_turn_left",
	"so_search_walk_stop_walk",
	"so_search_stop_look_behind",
	"so_search_walk_stop_look_around",
	"so_husk_wait_chopper_wave",
	"so_husk_wait_chopper",
	"spawn_hurt_out_of_suburban",
	"so_plant_bomb_low",
	"so_search_check_camera",
	"so_repel_33m",
	"so_search_check_booth",
	"so_climb_into_chopper_scared",
	"so_jump_up_elevator_hatch",
	"so_prisonvan1_to_pnc",
	"so_prisonvan2_6_to_pnc",
	"so_prisonvan3_4_5_to_pnc",
	"so_escort_hurt_opens_door",
	"so_escort_before_door_enter",
	"spawn_behind_wall_jump_over",
	"so_repel_16m",
	"shoot_from_chopper_enter",
	"shoot_from_chopper_exit",
	"so_wallrun_jump",
	"so_climb_1_5m",
	"so_jumpdown_1_5m_var1",
	"so_jumpdown_1_5m_var2",
	"so_climb_2m_fast",
	"repel_vert_skylight",
	"repel_vert_skylight2",
	"spawn_jumpdown_and_jump_var1",
	"spawn_jumpdown_and_jump_var2",
	"male_dance_loop",
	"jump_up_3_25m_var1",
	"jump_up_3_75m_var1",
	"jump_up_3_75m_var2",
	"jump_down_3_75m_var1",
	"jump_down_3_75m_var2",
	"jump_up_0_5m_var1",
	"jump_up_1m_down_1_5m_var1",
	"jump_up_1m_down_1_5m_var2",
	"jump_up_1m_down_1_5m_var3",
	"jump_up_1m_down_1_5m_var4",
	"jump_up_2_5m_down_1m_var1",
	"jump_up_1_5m_down_1m_var1",
	"jump_up_1_5m_down_1m_var2",
	"jump_up_1m_down_2m_var1",
	"jump_over_1m_var1",
	"jump_over_1m_var2",
	"jump_over_1_5m_var1",
	"jump_over_1_5m_var2",
	"jump_over_1_5m_var3",
	"jump_over_2_5m_var1",
	"jump_over_2_5m_var2",
	"jump_over_2_5m_var3",
	"jump_forward_4m_var1",
	"jump_forward_4m_var2",
	"jump_down_0_5m_var1",
	"jump_down_0_5m_var2",
	"jump_down_1m_var1",
	"jump_down_2_0m_var1",
	"jump_down_3_5m_var1",
	"jump_down_3_5m_var2",
	"jump_down_2_5m_var1",
	"jump_down_5_5m_var1",
	"jump_down_5_5m_var2",
	"so_jump_railing_through_wndw_3_5m",
	"so_roof_through_wndw_4_75m_var1",
	"so_roof_through_wndw_4m_var1"
}
ElementSpawnEnemyDummy._spawn_stance_types = {
	"neutral",
	"hostile",
	"combat"
}

function ElementSpawnEnemyDummy:init(...)
	ElementSpawnEnemyDummy.super.init(self, ...)
	self._enemy_name = self._values.enemy and Idstring(self._values.enemy) or Idstring("units/characters/enemies/swat/swat")
	self._units = {}
	self._events = {}
end

function ElementSpawnEnemyDummy:enemy_name()
	return self._enemy_name
end

function ElementSpawnEnemyDummy:units()
	return self._units
end

function ElementSpawnEnemyDummy:produce(params)
	local units_spawned = {}
	if params then
		for i, data in ipairs(params) do
			local unit = safe_spawn_unit(data.name, self._values.position, self._values.rotation)
			unit:base():add_destroy_listener(self._unit_destroy_clbk_key, callback(self, self, "clbk_unit_destroyed"))
			managers.groupai:state():assign_enemy_to_group_ai(unit)
			unit:unit_data().mission_element = self
			local spawn_ai = self:_create_spawn_AI_parametric(data.stance, data.objective, self._values)
			unit:brain():set_spawn_ai(spawn_ai)
			table.insert(self._units, unit)
			table.insert(units_spawned, unit)
			self:event("spawn", unit)
			if self._values.force_pickup and self._values.force_pickup ~= "none" then
				unit:character_damage():set_pickup(self._values.force_pickup)
			end
		end
	else
		local unit = safe_spawn_unit(self._enemy_name, self._values.position, self._values.rotation)
		unit:base():add_destroy_listener(self._unit_destroy_clbk_key, callback(self, self, "clbk_unit_destroyed"))
		unit:unit_data().mission_element = self
		local objective
		local action = self:_create_action_data(self._values)
		if action.type == "act" then
			objective = {
				type = "act",
				action = action,
				stance = "cbt"
			}
		end
		local spawn_ai = {init_state = "idle", objective = objective}
		unit:brain():set_spawn_ai(spawn_ai)
		if self._values.participate_to_group_ai ~= false then
			managers.groupai:state():assign_enemy_to_group_ai(unit)
		end
		table.insert(self._units, unit)
		table.insert(units_spawned, unit)
		self:event("spawn", unit)
		if self._values.force_pickup and self._values.force_pickup ~= "none" then
			unit:character_damage():set_pickup(self._values.force_pickup)
		end
	end
	return units_spawned
end

function ElementSpawnEnemyDummy.produce_test(data, unit)
	local action_desc = ElementSpawnEnemyDummy._create_action_data(nil, data)
	unit:movement():action_request(action_desc)
	unit:movement():set_position(unit:position())
end

function ElementSpawnEnemyDummy:clbk_unit_destroyed(unit)
	local u_key = unit:key()
	for i, owned_unit in ipairs(self._units) do
		if owned_unit:key() == u_key then
			table.remove(self._units, i)
		end
	end
end

function ElementSpawnEnemyDummy:event(name, unit)
	if self._events[name] then
		for _, callback in ipairs(self._events[name]) do
			callback(unit)
		end
	end
end

function ElementSpawnEnemyDummy:add_event_callback(name, callback)
	self._events[name] = self._events[name] or {}
	table.insert(self._events[name], callback)
end

function ElementSpawnEnemyDummy:on_executed(instigator)
	if not self._values.enabled then
		return
	end
	if not managers.groupai:state():is_AI_enabled() and not Application:editor() then
		return
	end
	local units = self:produce()
	ElementSpawnEnemyDummy.super.on_executed(self, units[1])
end

function ElementSpawnEnemyDummy:_create_spawn_AI_parametric(stance, objective, spawn_properties)
	local entry_action = self:_create_action_data(spawn_properties)
	if entry_action.type == "act" then
		local followup_objective = objective
		objective = {
			type = "act",
			action = entry_action,
			followup_objective = followup_objective
		}
	end
	return {
		init_state = "idle",
		stance = stance,
		objective = objective,
		params = {scan = true}
	}
end

function ElementSpawnEnemyDummy:_create_action_data(spawn_properties)
	local action_name = spawn_properties.spawn_action or spawn_properties.state
	if not action_name or action_name == "none" then
		return {type = "idle", body_part = 1}
	else
		return {
			type = "act",
			variant = action_name,
			body_part = 1,
			blocks = {
				action = -1,
				walk = -1,
				hurt = -1,
				heavy_hurt = -1
			},
			align_sync = true
		}
	end
end

function ElementSpawnEnemyDummy:unspawn_all_units()
	for _, unit in ipairs(self._units) do
		if alive(unit) then
			unit:brain():set_active(false)
			unit:base():set_slot(unit, 0)
		end
	end
end

function ElementSpawnEnemyDummy:execute_on_all_units(func)
	for _, unit in ipairs(self._units) do
		if alive(unit) then
			func(unit)
		end
	end
end
