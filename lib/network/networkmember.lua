NetworkMember = NetworkMember or class()

function NetworkMember:init(peer)
	self._peer = peer
end

function NetworkMember:delete()
	if managers.criminals then
		managers.criminals:remove_character_by_peer_id(self._peer:id())
	end
	if alive(self._unit) then
		if self._unit:id() ~= -1 then
			Network:detach_unit(self._unit)
		end
		if self._unit:base() and self._unit:base().set_slot then
			self._unit:base():set_slot(self._unit, 0)
		else
			self._unit:set_slot(0)
		end
	end
	self._unit = nil
	if self._assigned_name then
		managers.groupai:state():demark_one_teamAI_for_removal(self._assigned_name)
		self._assigned_name = nil
	end
	managers.player:remove_crew_bonus(self._peer:id())
end

function NetworkMember:load(data)
	self._peer = managers.network:session():peer(data.id)
end

function NetworkMember:save()
	local data = {}
	data.id = self._peer:id()
	return data
end

function NetworkMember:peer()
	return self._peer
end

function NetworkMember:unit()
	return self._unit
end

function NetworkMember:assign_character_name()
	local character_name = managers.criminals:character_name_by_unit(self._unit)
	if not character_name then
		character_name = managers.criminals:get_free_character_name()
		character_name = character_name or managers.groupai:state():mark_one_teamAI_for_removal()
	end
	self._assigned_name = character_name
	return character_name
end

function NetworkMember:spawn_unit(spawn_point_id, is_drop_in, spawn_as)
	if self._unit then
		return
	end
	if not self._peer:synched() then
		return
	end
	local peer_id = self._peer:id()
	local pos_rot
	if is_drop_in then
		local spawn_on
		if Global.local_member and alive(Global.local_member:unit()) then
			spawn_on = Global.local_member:unit()
		end
		if not spawn_on then
			local u_key, u_data = next(managers.groupai:state():all_criminals())
			if u_data and alive(u_data.unit) then
				spawn_on = u_data.unit
			end
		end
		if spawn_on then
			local pos = spawn_on:position()
			local rot = spawn_on:rotation()
			pos_rot = {pos, rot}
		else
			local spawn_point = managers.network:game():get_next_spawn_point() or managers.network:spawn_point(1)
			pos_rot = spawn_point.pos_rot
		end
	else
		pos_rot = managers.network:spawn_point(spawn_point_id).pos_rot
	end
	local character_name, trade_entry
	if self._assigned_name then
		print("[NetworkMember:spawn_unit] Member assigned as", self._assigned_name)
		trade_entry = managers.groupai:state():remove_one_teamAI(self._assigned_name, true)
		character_name = self._assigned_name
		self._assigned_name = nil
	else
		character_name = managers.criminals:character_name_by_peer_id(peer_id)
		if not character_name then
			if spawn_as and not managers.criminals:is_taken(spawn_as) then
				character_name = spawn_as
			else
				character_name = managers.criminals:get_free_character_name()
			end
			if not character_name then
				cat_error("multiplayer_base", "[NetworkMember:spawn_unit] failed to find available character name for peer", peer_id)
				return
			end
		end
	end
	local unit_name_suffix = ""
	local lvl_tweak_data = Global.level_data and Global.level_data.level_id and tweak_data.levels[Global.level_data.level_id]
	if lvl_tweak_data then
		if lvl_tweak_data.player_raincoats_on then
			unit_name_suffix = "_raincoat"
		elseif lvl_tweak_data.player_catsuits_on then
			unit_name_suffix = "_cat_suit"
		end
	end
	local unit_name = Idstring("units/multiplayer/mp_fps_mover/mp_fps_mover" .. unit_name_suffix)
	local unit
	if self == Global.local_member then
		unit = World:spawn_unit(unit_name, pos_rot[1], pos_rot[2])
	else
		unit = Network:spawn_unit_on_client(self._peer:rpc(), unit_name, pos_rot[1], pos_rot[2])
	end
	self:set_unit(unit, character_name)
	managers.network:session():send_to_peers_synched("set_unit", unit, character_name, peer_id)
	if trade_entry then
		print("[NetworkMember:spawn_unit] Join as dead player")
		self._peer:send_queued_sync("spawn_dead")
	end
	return unit
end

function NetworkMember:set_unit(unit, character_name)
	local is_new_unit = unit and (not self._unit or self._unit:key() ~= unit:key())
	self._unit = unit
	if is_new_unit and self == Global.local_member then
		managers.player:spawned_player(1, unit)
	end
	if unit then
		if not managers.criminals:character_name_by_peer_id(self._peer:id()) then
			managers.criminals:add_character(character_name, unit, self._peer:id(), false)
		else
			managers.criminals:set_unit(character_name, unit)
		end
	end
	if is_new_unit then
		unit:movement():set_character_anim_variables()
		if self ~= Global.local_member then
			managers.player:update_crew_bonus_enabled(self._peer:id(), unit:movement():current_state_name())
		end
	end
end

function NetworkMember:sync_lobby_data(peer)
	local peer_id = managers.network:session():local_peer():id()
	local slot = managers.network:session():local_peer():slot()
	local level = managers.experience:current_level()
	local character = managers.network:session():local_peer():character()
	local progress = managers.upgrades:progress()
	cat_print("multiplayer_base", "NetworkMember:sync_lobby_data to", peer:id(), " : ", peer_id, slot, level)
	peer:send_queued_load("lobby_info", peer_id, slot, level, character, progress[1], progress[2], progress[3])
	if Network:is_server() then
		local level_id_index = tweak_data.levels:get_index_from_level_id(Global.game_settings.level_id)
		peer:send_queued_load("lobby_sync_update_level_id", level_id_index)
		local difficulty = Global.game_settings.difficulty
		peer:send_queued_load("lobby_sync_update_difficulty", difficulty)
	end
end

function NetworkMember:sync_data(peer)
	managers.player:update_crew_bonus_to_peer(peer)
	managers.player:update_kit_to_peer(peer)
	managers.player:update_equipment_possession_to_peer(peer)
	if self._unit then
	end
end
