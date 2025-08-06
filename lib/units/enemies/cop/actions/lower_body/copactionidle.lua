CopActionIdle = CopActionIdle or class()

function CopActionIdle:init(action_desc, common_data)
	self._common_data = common_data
	self._ext_movement = common_data.ext_movement
	self._ext_anim = common_data.ext_anim
	self._body_part = action_desc.body_part
	self._machine = common_data.machine
	self._modifier_name = Idstring("look_upper_body")
	self._modifier = self._machine:get_modifier(self._modifier_name)
	self._look_vec = mvector3.copy(common_data.fwd)
	if Network:is_client() then
		self._turn_allowed = true
		self._start_fwd = common_data.rot:y()
	end
	self._attention = common_data.attention
	if self._attention then
		local shoot_from_pos = self._ext_movement:m_head_pos()
		local target_pos
		if self._attention.unit then
			target_pos = self._attention.unit:movement():m_head_pos()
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
		self._ext_movement:enable_update()
	end
	local res
	if self._body_part == 3 then
		if self._ext_anim.upper_body_active and not self._ext_anim.upper_body_empty then
			res = self._ext_movement:play_redirect("up_idle")
		end
	elseif action_desc.anim then
		local state_name = self._machine:index_to_state_name(action_desc.anim)
		local redir_res = self._ext_movement:play_state_idstr(state_name)
		if not redir_res then
			print("[CopActionIdle:init] state", state_name, "failed in", self._machine:segment_state(Idstring("base")), common_data.unit)
		end
	elseif not self._ext_anim.idle then
		res = self._ext_movement:play_redirect("idle")
		self._ext_movement:enable_update()
	end
	if res == false then
		print("[CopActionIdle:init] idle failed in", self._machine:segment_state(Idstring("base")), self._machine:segment_state(Idstring("upper_body")))
		Application:stack_dump()
	end
	CopActionAct._create_blocks_table(self, action_desc.blocks)
	return true
end

function CopActionIdle:on_exit()
	if self._modifier_on then
		self._modifier_on = nil
		self._machine:allow_modifier(self._modifier_name)
	end
end

function CopActionIdle:update(t)
	if self._attention then
		local look_from_pos = self._ext_movement:m_head_pos()
		local target_vec = self._look_vec
		if self._attention.unit then
			mvector3.set(target_vec, self._attention.unit:movement():m_head_pos())
			mvector3.subtract(target_vec, look_from_pos)
		else
			mvector3.set(target_vec, self._attention.pos)
			mvector3.subtract(target_vec, look_from_pos)
		end
		if self._look_trans then
			local look_trans = self._look_trans
			local prog = (t - look_trans.start_t) / look_trans.duration
			if 1 < prog then
				self._look_trans = nil
			else
				local prog_smooth = math.bezier({
					0,
					0,
					1,
					1
				}, prog)
				mvector3.lerp(target_vec, look_trans.start_vec, target_vec, prog_smooth)
			end
		end
		if not self._modifier_on then
			self._modifier_on = true
			self._machine:force_modifier(self._modifier_name)
		end
		self._modifier:set_target_z(target_vec)
		if self._turn_allowed then
			local active_actions = self._common_data.active_actions
			local queued_actions = self._common_data.queued_actions
			if not active_actions[1] and not active_actions[2] and (not queued_actions or not queued_actions[1] and not queued_actions[2]) and not self._ext_movement:chk_action_forbidden("walk") then
				local spin = target_vec:to_polar_with_reference(self._common_data.fwd, math.UP).spin
				if math.abs(spin) > 70 then
					self._rot_offset = -spin
					local new_action_data = {
						type = "turn",
						body_part = 2,
						angle = spin
					}
					self._ext_movement:action_request(new_action_data)
				end
			end
		end
	elseif self._rot_offset then
		local new_action_data = {
			type = "turn",
			body_part = 2,
			angle = self._start_fwd:to_polar_with_reference(self._common_data.fwd, math.UP).spin
		}
		self._ext_movement:action_request(new_action_data)
		self._rot_offset = nil
	end
	if self._ext_anim.base_need_upd then
		self._ext_movement:upd_m_head_pos()
	end
end

function CopActionIdle:type()
	return "idle"
end

function CopActionIdle:on_attention(attention)
	if attention then
		local shoot_from_pos = self._ext_movement:m_head_pos()
		local new_look_vec
		if attention then
			local target_pos
			if attention.unit then
				new_look_vec = attention.unit:movement():m_head_pos() - shoot_from_pos
			else
				new_look_vec = attention.pos - shoot_from_pos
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
	else
		self._modifier_on = nil
		self._machine:allow_modifier(self._modifier_name)
	end
	self._attention = attention
	self._ext_movement:enable_update()
end

function CopActionIdle:need_upd()
	return self._attention and (self._attention.unit or self._look_trans and true) or false
end

function CopActionIdle:save(save_data)
	if self._body_part == 1 then
		save_data.is_save = true
		save_data.type = "idle"
		save_data.body_part = 1
		local state_name = self._machine:segment_state(Idstring("base"))
		local state_index = self._machine:state_name_to_index(state_name)
		save_data.anim = state_index
	end
end
