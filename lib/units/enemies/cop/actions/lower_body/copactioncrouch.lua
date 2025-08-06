CopActionCrouch = CopActionCrouch or class()

function CopActionCrouch:init(action_desc, common_data)
	self._ext_movement = common_data.ext_movement
	local enter_t
	local ext_anim = common_data.ext_anim
	self._ext_anim = ext_anim
	if ext_anim.move then
		local seg_rel_t = common_data.machine:segment_relative_time(Idstring("base"))
		local pose = ext_anim.pose
		local speed = ext_anim.run and "run" or "walk"
		local side = ext_anim.move_side
		if not (common_data.ext_movement._actions.walk._walk_anim_lengths[pose] and common_data.ext_movement._actions.walk._walk_anim_lengths[pose][speed]) or not common_data.ext_movement._actions.walk._walk_anim_lengths[pose][speed][side] then
			debug_pause("Boom...", common_data.unit, "pose", pose, "speed", speed, "side", side)
			return
		end
		local walk_anim_length = common_data.ext_movement._actions.walk._walk_anim_lengths[pose][speed][side]
		enter_t = seg_rel_t * walk_anim_length
	end
	local redir_result = common_data.ext_movement:play_redirect("crouch", enter_t)
	if redir_result then
		if Network:is_server() then
			common_data.ext_network:send("set_pose", 2)
		end
		self._ext_movement:enable_update()
		return true
	else
		cat_print("george", "[CopActionCrouch:init] failed in", common_data.machine:segment_state(Idstring("base")), common_data.unit)
	end
end

function CopActionCrouch:update(t)
	if self._ext_anim.base_need_upd then
		self._ext_movement:upd_m_head_pos()
	else
		self._expired = true
	end
end

function CopActionCrouch:expired()
	return self._expired
end

function CopActionCrouch:type()
	return "crouch"
end
