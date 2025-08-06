CopActionTurn = CopActionTurn or class()

function CopActionTurn:init(action_desc, common_data)
	self._common_data = common_data
	self._ext_movement = common_data.ext_movement
	self._ext_anim = common_data.ext_anim
	self._ext_base = common_data.ext_base
	self._body_part = action_desc.body_part
	self._machine = common_data.machine
	self._modifier_name = Idstring("look_upper_body")
	self._modifier = self._machine:get_modifier(self._modifier_name)
	self._look_vec = mvector3.copy(common_data.fwd)
	local angle = action_desc.angle
	local dir_str = 0 < angle and "l" or "r"
	local redir_name = "turn_" .. dir_str
	local redir_res = self._ext_movement:play_redirect(redir_name)
	if redir_res then
		local duration
		local abs_angle = math.abs(angle)
		if 135 < abs_angle then
			self._machine:set_parameter(redir_res, "angle135", 1)
			duration = 0.7
		elseif 90 < abs_angle then
			local lerp = (abs_angle - 90) / 45
			self._machine:set_parameter(redir_res, "angle135", lerp)
			self._machine:set_parameter(redir_res, "angle90", 1 - lerp)
			duration = math.lerp(0.7, 0.5, lerp)
		elseif 45 < abs_angle then
			local lerp = (abs_angle - 45) / 45
			self._machine:set_parameter(redir_res, "angle90", lerp)
			self._machine:set_parameter(redir_res, "angle45", 1 - lerp)
			duration = math.lerp(0.5, 0.4, lerp)
		else
			self._machine:set_parameter(redir_res, "angle45", 1)
			duration = 0.4
		end
		local vis_state = self._ext_base:lod_stage() or 4
		if 1 < vis_state then
			duration = duration / 2
			self._machine:set_speed(redir_res, 2)
		end
		self._body_part = action_desc.body_part
		self._start_t = TimerManager:game():time()
		self._angle = angle
		self._exp_t = self._start_t + duration
		self._duration = duration
		self._start_yaw = common_data.rot:yaw()
		self._ext_movement:set_root_blend(false)
		self._ext_movement:enable_update()
		CopActionAct._create_blocks_table(self, action_desc.blocks)
		return true
	else
		cat_print("george", "[CopActionTurn:init] ", redir_name, " redirect failed in", self._machine:segment_state(Idstring("base")))
		return
	end
end

function CopActionTurn:on_exit()
	self._ext_movement:set_root_blend(true)
end

function CopActionTurn:update(t)
	local vis_state = self._ext_base:lod_stage() or 4
	if vis_state == 4 then
		t = self._exp_t + 1
	end
	local yaw_adj
	if t > self._exp_t then
		yaw_adj = self._angle
		self._expired = true
	else
		local prog = (t - self._start_t) / self._duration
		yaw_adj = self._angle * prog
	end
	local new_yaw = self._start_yaw + yaw_adj
	local new_rot = Rotation(new_yaw)
	self._ext_movement:set_rotation(new_rot)
end

function CopActionTurn:type()
	return "turn"
end

function CopActionTurn:expired()
	return self._expired
end

function CopActionTurn:need_upd()
	return true
end
