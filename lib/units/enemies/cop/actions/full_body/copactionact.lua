CopActionAct = CopActionAct or class()
CopActionAct._act_redirects = {
	"surprised",
	"hands_up",
	"hands_back",
	"tied",
	"react",
	"drop",
	"panic",
	"idle",
	"halt",
	"stand",
	"crouch",
	"revive",
	"untie",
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
	"so_check_door_left",
	"so_check_door_right",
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
	"arrest",
	"stop",
	"harassed_kicked_from_behind",
	"move_jump_big_object1",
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
	"so_enter_ejectionchair",
	"so_wait_chopper",
	"so_escort_fuckoff",
	"so_cloaker_wallrun",
	"so_slide_under_low_obj",
	"so_crim_slap_sup_guard",
	"so_sup_guard_slapped",
	"so_climb_1floor_through_window",
	"so_stand_thug_idle",
	"so_sit_thug_idle1",
	"so_sit_thug_idle2",
	"so_snorting_thug_idle",
	"so_zipline",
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
	"sit_in_chopper_loop",
	"so_escort_suitcase_spawn_hurt",
	"so_escort_get_up_hesitant",
	"fall_to_death",
	"so_climb_into_chopper_scared",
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
CopActionAct._civilian_actions = {
	"stand_typing1",
	"lean_fwd_high",
	"lean_fwd_low1",
	"lean_fwd_low2",
	"lean_right_high",
	"lean_left_high",
	"sit_typing1",
	"sit_typing2",
	"sit_arms_crossed",
	"sit_idle",
	"sit_in_sofa1",
	"sit_in_sofa2",
	"sit_smoke_fwd1",
	"sit_smoke_fwd2",
	"sit_armes_on_table1",
	"sit_armes_on_table2",
	"sit_feets_on_table",
	"stand_typing1",
	"stand_typing2",
	"stand_talk1",
	"stand_talk2",
	"stand_talk3",
	"stand_talk_smoke",
	"stand_arms_crossed1",
	"stand_arms_crossed2",
	"stand_arms_behind",
	"stand_idle1",
	"stand_idle2",
	"stand_idle3",
	"stand_idle4",
	"stand_idle5",
	"stand_idle6",
	"stand_idle_basic1",
	"stand_idle_basic2",
	"stand_write",
	"stand_interact_screen",
	"so_debug_tpose",
	"so_walk_talking_phone_loop",
	"so_wait_for_phone",
	"so_answer_phone",
	"so_fall_over_railing",
	"so_car_sit_come_here_enter",
	"female_stand_idle1",
	"female_stand_idle2",
	"female_stand_idle3",
	"female_stand_idle4",
	"female_stand_idle5",
	"female_stand_idle6",
	"female_lean_fwd",
	"on_ground_hurt",
	"hiding_behind_car",
	"reviving_with_cpr",
	"revived_by_cpr",
	"take_care_wounded",
	"taken_cared",
	"sitting_in_suburban",
	"sitting_in_citroen",
	"Phone_booth",
	"stand_thug_idle",
	"sit_thug_idle1",
	"sit_thug_idle2",
	"sit_in_chopper_loop",
	"snorting_thug_idle",
	"so_climb_into_chopper",
	"so_enter_ejectionchair",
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
	"so_escort_fuckoff_loop",
	"female_dance",
	"male_dance",
	"male_dance_loop",
	"so_hiding_b1_idle",
	"so_hiding_b1_react",
	"so_hiding_b2_idle",
	"so_hiding_b2_react",
	"so_climb_into_chopper_scared",
	"pose01_c45_and_beretta",
	"pose02_c45",
	"pose03_c45_and_beretta",
	"pose04_c45_and_beretta",
	"pose05_c45_and_beretta",
	"pose06_revolver",
	"pose07_m4",
	"pose08_m4",
	"pose09_shotgun",
	"pose10_shotgun",
	"pose11_pistol_briefcase",
	"pose12_pistol_briefcase",
	"pose13_victim1",
	"pose14_victim2",
	"pose14_hostage2",
	"pose13_hostage1",
	"pose15_2sneek1",
	"pose15_2sneek2",
	"pose16_point",
	"pose17_point",
	"pose18_pistol_briefcase",
	"pose19_hostage3",
	"pose19_victim3",
	"pose20_hack_box",
	"pose21_plant_trip",
	"pose22_wait_melee",
	"pose23_wait_corner",
	"pose24_guard_sit",
	"pose25_pistol_whip",
	"pose26_m4supportedbycar",
	"pose27_m4sitaim",
	"pose28_m4reloadpose",
	"pose29_m4aimpose",
	"pose30_hk21shooting",
	"pose31_hk21scoutpose",
	"pose32_m4_deadcop",
	"pose33_m4_fallingcop",
	"pose34_pistol_host_pose",
	"pose35_pistol_ntl_pose",
	"pose36_rifle_host_pose",
	"pose37_rifle_cbt_pose",
	"pose38_mp5_ntl_pose",
	"pose39_shotgun_ntl_pose",
	"pose40_shield_ntl_pose",
	"pose41_pistol_host3_pose",
	"pose42_pistol_pose",
	"pose43_pistol_pose",
	"pose44_pistol_pose",
	"pose45_pistol_a_rifle_pose",
	"so_prisonvan1_to_pnc",
	"so_prisonvan2_6_to_pnc",
	"so_prisonvan3_4_5_to_pnc",
	"so_escort_hurt_opens_door",
	"so_escort_before_door_enter",
	"spawn_behind_wall_jump_over",
	"so_repel_16m",
	"shoot_from_chopper_enter",
	"shoot_from_chopper_exit",
	"thug_boxer",
	"thug_boxer_coach"
}
local mvec3_set_z = mvector3.set_z
local mvec3_set = mvector3.set
local mvec3_sub = mvector3.subtract
local mvec3_norm = mvector3.normalize
local tmp_vec1 = Vector3()

function CopActionAct:init(action_desc, common_data)
	self._common_data = common_data
	self._ext_base = common_data.ext_base
	self._ext_movement = common_data.ext_movement
	self._ext_anim = common_data.ext_anim
	self._body_part = action_desc.body_part
	self._unit = common_data.unit
	self._skipped_frames = 0
	self._machine = common_data.machine
	self._look_vec = mvector3.copy(common_data.fwd)
	self._ik_update = callback(self, self, "_ik_update_func")
	if Network:is_client() and action_desc.start_rot then
		self._ext_movement:set_rotation(action_desc.start_rot)
		self._ext_movement:set_position(action_desc.start_pos)
		self.update = self._upd_wait_one_frame
	end
	self._attention = common_data.attention
	self._m_head_pos = self._ext_movement:m_head_pos()
	if self._attention then
		local shoot_from_pos = self._m_head_pos
		local target_pos
		if self._attention.unit then
			self._m_attention_head_pos = self._attention.unit:movement():m_head_pos()
			target_pos = self._m_attention_head_pos
		else
			target_pos = self._attention.pos
		end
		local target_vec = target_pos - shoot_from_pos
		local duration = math.lerp(0.35, 1, target_vec:angle(common_data.fwd) / 180)
		self._look_trans = {
			start_t = TimerManager:game():time(),
			duration = duration,
			start_vec = mvector3.copy(common_data.fwd)
		}
	end
	local redir_name, state_name, redir_res
	if type(action_desc.variant) == "number" then
		state_name = self._machine:index_to_state_name(action_desc.variant)
		redir_res = self._ext_movement:play_state_idstr(state_name, action_desc.start_anim_time)
	else
		redir_name = action_desc.variant
		redir_res = self._ext_movement:play_redirect(redir_name, action_desc.start_anim_time)
	end
	if redir_res then
		local action_data = {}
		local variant = redir_name or state_name
		self._variant = redir_name
		self._body_part = action_desc.body_part
		self:_create_blocks_table(action_desc.blocks)
		self._descriptor = action_desc
		self._last_vel_z = 0
		if action_desc.clamp_to_graph then
			if self.update == self._upd_wait_one_frame then
				self._followup_update = self._clamping_update
			else
				self.update = self._clamping_update
			end
		else
			self._unit:set_driving("animation")
			self._changed_driving = true
		end
		self._ext_movement:set_root_blend(false)
		self._ext_movement:spawn_wanted_items()
		if self._ext_anim.ik_type then
			self:_update_ik_type()
		end
		if Network:is_server() then
			local action_index = self:_get_act_index(variant)
			if action_index then
				if action_desc.align_sync then
					local yaw = mrotation.yaw(common_data.rot)
					if yaw < 0 then
						yaw = 360 + yaw
					end
					local sync_yaw = 1 + math.ceil(yaw * 254 / 360)
					common_data.ext_network:send("action_act_start_align", action_index, self._blocks.heavy_hurt and true or false, sync_yaw, mvector3.copy(common_data.pos))
				else
					common_data.ext_network:send("action_act_start", action_index, self._blocks.heavy_hurt and true or false)
				end
			else
				print("[CopActionAct:init] redirect", variant, "not found")
			end
		end
		self._ext_movement:enable_update()
		return true
	else
		print("[CopActionAct:init] redirect", redir_name, "failed in", self._machine:segment_state(Idstring("base")), common_data.unit)
		Application:stack_dump()
		return
	end
end

function CopActionAct:on_exit()
	if self._changed_driving then
		self._unit:set_driving("script")
		self._changed_driving = nil
	end
	self._ext_movement:drop_held_items()
	if Network:is_client() then
		self._ext_movement:set_m_host_stop_pos(self._ext_movement:m_pos())
	elseif not self._expired then
		self._common_data.ext_network:send("action_act_end")
	end
end

function CopActionAct:_ik_update_func(t)
	self:_update_ik_type()
	if not self._attention then
		return
	end
	if self._ik_type then
		local look_from_pos = self._m_head_pos
		local target_vec = self._look_vec
		if self._attention.unit then
			mvec3_set(target_vec, self._m_attention_head_pos)
			mvec3_sub(target_vec, look_from_pos)
		else
			mvec3_set(target_vec, self._attention.pos)
			mvec3_sub(target_vec, look_from_pos)
		end
		mvec3_set(tmp_vec1, target_vec)
		mvec3_set_z(tmp_vec1, 0)
		mvec3_norm(tmp_vec1)
		local fwd_dot = mvector3.dot(self._common_data.fwd, tmp_vec1)
		if fwd_dot < 0.5 then
			if self._modifier_on then
				self._modifier_on = nil
				self._machine:allow_modifier(self._modifier_name)
			end
		elseif not self._modifier_on then
			self._modifier_on = true
			self._machine:force_modifier(self._modifier_name)
		end
		if self._look_trans then
			local look_trans = self._look_trans
			local prog = (t - look_trans.start_t) / look_trans.duration
			if 1 < prog then
				self._look_trans = nil
			else
				local end_vec = look_trans.end_vec or target_vec
				local prog_smooth = math.bezier({
					0,
					0,
					1,
					1
				}, prog)
				mvector3.lerp(target_vec, look_trans.start_vec, end_vec, prog_smooth)
			end
		end
		if self._modifier_on then
			self._modifier:set_target_z(target_vec)
		end
	end
end

function CopActionAct:on_attention(attention)
	if self._ext_anim.ik_type then
		self:_update_ik_type()
		self._m_attention_head_pos = nil
		if attention then
			local shoot_from_pos = self._m_head_pos
			local new_look_vec
			if attention then
				local target_pos
				if attention.unit then
					self._m_attention_head_pos = attention.unit:movement():m_head_pos()
					new_look_vec = self._m_attention_head_pos - shoot_from_pos
				else
					new_look_vec = attention.pos - shoot_from_pos
					self._m_attention_head_pos = nil
				end
			end
			if not self._look_vec then
				self._look_vec = mvector3.copy(self._common_data.fwd)
			end
			local old_look_vec = self._look_vec
			local duration = math.lerp(0.35, 1, new_look_vec:angle(old_look_vec) / 180)
			self._look_trans = {
				start_t = TimerManager:game():time(),
				duration = duration,
				start_vec = mvector3.copy(old_look_vec)
			}
		end
	end
	self._attention = attention
	self._ext_movement:enable_update()
end

function CopActionAct:_update_ik_type()
	local new_ik_type = self._ext_anim.ik_type
	if self._ik_type ~= new_ik_type then
		if self._modifier_on then
			self._modifier_on = nil
			self._machine:allow_modifier(self._modifier_name)
		end
		if new_ik_type == "head" then
			self._ik_type = new_ik_type
			self._modifier_name = Idstring("look_head")
			self._modifier = self._machine:get_modifier(self._modifier_name)
		elseif new_ik_type == "upper_body" then
			self._ik_type = new_ik_type
			self._modifier_name = Idstring("look_upper_body")
			self._modifier = self._machine:get_modifier(self._modifier_name)
		else
			self._ik_type = nil
		end
	end
end

function CopActionAct:_upd_wait_one_frame()
	self.update = self._followup_update
	if not self._ext_anim.act then
		self._expired = true
	end
end

function CopActionAct:_clamping_update(t)
	if self._ext_anim.act then
		local dt = TimerManager:game():delta_time()
		self._last_pos = CopActionHurt._get_pos_clamped_to_graph(self)
		CopActionWalk._set_new_pos(self, dt)
		local new_rot = self._unit:get_animation_delta_rotation()
		new_rot = self._common_data.rot * new_rot
		mrotation.set_yaw_pitch_roll(new_rot, new_rot:yaw(), 0, 0)
		self._ext_movement:set_rotation(new_rot)
	else
		self._expired = true
	end
	if self._ik_update then
		self._ik_update(t)
	end
end

function CopActionAct:update(t)
	if not self._ext_anim.act then
		self._expired = true
	end
	local vis_state = self._ext_base:lod_stage()
	vis_state = vis_state or 4
	if vis_state == 1 then
	elseif vis_state > self._skipped_frames then
		self._skipped_frames = self._skipped_frames + 1
		return
	else
		self._skipped_frames = 1
	end
	if self._ik_update then
		self._ik_update(t)
	end
	self._ext_movement:set_m_rot(self._unit:rotation())
	self._ext_movement:set_m_pos(self._unit:position())
end

function CopActionAct:type()
	return "act"
end

function CopActionAct:expired()
	return self._expired
end

function CopActionAct:save(save_data)
	for k, v in pairs(self._descriptor) do
		save_data[k] = v
	end
	save_data.blocks = save_data.blocks or {
		act = -1,
		walk = -1,
		action = -1
	}
	save_data.start_anim_time = self._machine:segment_real_time(Idstring("base"))
	if save_data.variant then
		local state_name = self._machine:segment_state(Idstring("base"))
		local state_index = self._machine:state_name_to_index(state_name)
		save_data.variant = state_index
	end
end

function CopActionAct:need_upd()
	return self._attention and self._ik_update
end

function CopActionAct:chk_block(action_type, t)
	local unblock_t = self._blocks[action_type]
	return unblock_t and (unblock_t == -1 or t < unblock_t)
end

function CopActionAct:_create_blocks_table(block_desc)
	local blocks = self._blocks or {}
	if block_desc then
		local t = TimerManager:game():time()
		for action_type, block_duration in pairs(block_desc) do
			blocks[action_type] = block_duration == -1 and -1 or t + block_duration
		end
	end
	self._blocks = blocks
end

function CopActionAct:_get_act_index(anim_name)
	for action_index, action_name in ipairs(self._act_redirects) do
		if action_name == anim_name then
			return action_index
		end
	end
	for action_index, action_name in ipairs(self._civilian_actions) do
		if action_name == anim_name then
			return #self._act_redirects + action_index
		end
	end
	debug_pause("[CopActionAct:_get_act_index] animation", anim_name, "not found on look-up table.")
end

function CopActionAct:_get_act_name_from_index(index)
	if index > #self._act_redirects then
		return self._civilian_actions[index - #self._act_redirects]
	else
		return self._act_redirects[index]
	end
end

CopActionAct._apply_freefall = CopActionWalk._apply_freefall
