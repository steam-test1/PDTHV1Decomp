NetworkPeer = NetworkPeer or class()
NetworkPeer.PRE_HANDSHAKE_CHK_TIME = 8

function NetworkPeer:init(name, rpc, id, loading, synced, in_lobby, mask_set)
	self._name = name or "NAMELESS PEER ID:" .. tostring(id)
	self._rpc = rpc
	self._id = id
	self._mask_set = mask_set
	if self._rpc then
		Network:set_connection_persistent(rpc, true)
		self._ip = self._rpc:ip_at_index(0)
		Network:set_throttling_disabled(self._rpc, true)
	end
	self._slot = 0
	self._in_lobby = in_lobby
	self._loading = loading
	self._synced = synced
	self._waiting_for_player_ready = false
	self._ip_verified = SystemInfo:platform() ~= Idstring("PS3")
	self:chk_enable_queue()
	self._character = "random"
	self._overwriteable_msgs = deep_clone(managers.network.OVERWRITEABLE_MSGS)
	self._overwriteable_queue = {}
	self:_chk_flush_msg_queue()
	if in_lobby then
		self._default_timeout_check_reset = TimerManager:wall():time() + NetworkPeer.PRE_HANDSHAKE_CHK_TIME
	end
	self.chk_timeout = self.pre_handshake_chk_timeout
	self._creation_t = TimerManager:wall():time()
	if self._rpc and not self._loading and managers.network.voice_chat.on_member_added then
		managers.network.voice_chat:on_member_added(self)
	end
end

function NetworkPeer:set_rpc(rpc)
	self._rpc = rpc
	if self._rpc then
		Network:set_connection_persistent(rpc, true)
		self._ip = self._rpc:ip_at_index(0)
		Network:set_throttling_disabled(self._rpc, true)
		self:_chk_flush_msg_queue()
		if managers.network.voice_chat.on_member_added then
			managers.network.voice_chat:on_member_added(self)
		end
	end
end

function NetworkPeer:load(data)
	self._name = data.name
	self._rpc = data.rpc
	self._id = data.id
	if self._rpc then
		self._ip = self._rpc:ip_at_index(0)
	end
	print("LOAD IP", self._ip, "self._rpc ip", self._rpc and self._rpc:ip_at_index(0))
	self._synced = data.synched
	self._character = data.character
	self._slot = data.slot
	self._ip_verified = data.ip_verified
	self._creation_t = data.creation_t
	self._mask_set = data.mask_set
	self:_chk_flush_msg_queue()
	if self._rpc and not self._loading and managers.network.voice_chat.on_member_added then
		managers.network.voice_chat:on_member_added(self)
	end
end

function NetworkPeer:save(data)
	data.name = self._name
	data.rpc = self._rpc
	data.id = self._id
	print("SAVE IP", data.ip, "self._rpc ip", self._rpc and self._rpc:ip_at_index(0))
	data.synched = self._synced
	data.slot = self._slot
	data.character = self._character
	data.ip_verified = self._ip_verified
	data.creation_t = self._creation_t
	data.mask_set = self._mask_set
end

function NetworkPeer:name()
	return self._name
end

function NetworkPeer:ip()
	return self._ip
end

function NetworkPeer:id()
	return self._id
end

function NetworkPeer:rpc()
	return self._rpc
end

function NetworkPeer:connection_info()
	return self._name, self._id, self._ip, self._in_lobby, self._loading, self._synced, self._character, self._slot, self._mask_set
end

function NetworkPeer:synched()
	return self._synced
end

function NetworkPeer:loading()
	return self._loading
end

function NetworkPeer:loaded()
	return self._loaded
end

function NetworkPeer:in_lobby()
	return self._in_lobby
end

function NetworkPeer:slot()
	return self._slot
end

function NetworkPeer:character()
	return self._character
end

function NetworkPeer:set_mask_set(mask_set)
	self._mask_set = mask_set
end

function NetworkPeer:mask_set()
	return self._mask_set
end

function NetworkPeer:waiting_for_player_ready()
	return self._waiting_for_player_ready
end

function NetworkPeer:ip_verified()
	return self._ip_verified
end

function NetworkPeer:set_ip_verified(state)
	cat_print("multiplayer_base", "NetworkPeer:set_ip_verified", state, self._name, self._id)
	self._ip_verified = state
	self:_chk_flush_msg_queue()
end

function NetworkPeer:set_loading(state)
	if self._loading and not state then
		self._loaded = true
	end
	cat_print("multiplayer_base", "NetworkPeer:set_loading", state, self._id)
	self._loading = state
	managers.network:game():on_peer_loading(self, state)
	self:_chk_flush_msg_queue()
	if state then
		self._default_timeout_check_reset = nil
		self._waiting_to_start_loading = nil
		if managers.network.voice_chat.on_member_removed then
			managers.network.voice_chat:on_member_removed(self)
		end
	else
		self:_flush_send_after_loaded()
		if self._rpc and managers.network.voice_chat.on_member_added then
			managers.network.voice_chat:on_member_added(self)
		end
	end
end

function NetworkPeer:set_synched(state)
	cat_print("multiplayer_base", "NetworkPeer:set_synched", state)
	if state and self.chk_timeout == self.pre_handshake_chk_timeout then
		self._default_timeout_check_reset = TimerManager:wall():time() + NetworkPeer.PRE_HANDSHAKE_CHK_TIME
	end
	self._synced = state
	if state then
		self._syncing = false
	end
	self:_chk_flush_msg_queue()
end

function NetworkPeer:set_ready_synced(state)
	self._ready_synced = state
end

function NetworkPeer:ready_synced()
	return self._ready_synced
end

function NetworkPeer:on_sync_start()
	self._syncing = true
end

function NetworkPeer:set_entering_lobby(state)
	self._entering_lobby = state
end

function NetworkPeer:entering_lobby()
	return self._entering_lobby
end

function NetworkPeer:set_in_lobby(state)
	cat_print("multiplayer_base", "NetworkPeer:set_in_lobby", state, self._id)
	self._in_lobby = state
	if state and self.chk_timeout == self.pre_handshake_chk_timeout then
		self._entering_lobby = false
		self._default_timeout_check_reset = TimerManager:wall():time() + NetworkPeer.PRE_HANDSHAKE_CHK_TIME
	end
	self:_chk_flush_msg_queue()
	managers.network:game():on_peer_entered_lobby(self, state)
end

function NetworkPeer:set_in_lobby_soft(state)
	self._in_lobby = state
end

function NetworkPeer:set_synched_soft(state)
	self._synced = state
	self:_chk_flush_msg_queue()
end

function NetworkPeer:set_slot(slot)
	self._slot = slot
end

function NetworkPeer:set_character(character)
	self._character = character
end

function NetworkPeer:set_waiting_for_player_ready(state)
	cat_print("multiplayer_base", "NetworkPeer:waiting_for_player_ready", state, self._id)
	self._waiting_for_player_ready = state
end

function NetworkPeer:set_statistics(total_kills, total_specials_kills, total_head_shots, accuracy, downs)
	self._statistics = {
		total_kills = total_kills,
		total_specials_kills = total_specials_kills,
		total_head_shots = total_head_shots,
		accuracy = accuracy,
		downs = downs
	}
end

function NetworkPeer:statistics()
	return self._statistics
end

function NetworkPeer:has_statistics()
	return self._statistics and true or false
end

function NetworkPeer:send(func_name, ...)
	if self._initial_queue then
		print("[NetworkPeer:send] queued", func_name)
		table.insert(self._initial_queue, {
			func_name,
			...
		})
	else
		local rpc = self._rpc
		rpc[func_name](rpc, ...)
	end
end

function NetworkPeer:_send_queued(func_name, ...)
	local overwrite_data = self._overwriteable_msgs[func_name]
	if overwrite_data then
		overwrite_data.clbk(overwrite_data, self._overwriteable_queue, func_name, ...)
		return
	end
	if self._msg_queue then
		self:_push_to_queue(func_name, ...)
	else
		self:send(func_name, ...)
	end
end

function NetworkPeer:send_queued_load(...)
	self:_send_queued(...)
end

function NetworkPeer:send_queued_sync(...)
	if self._synced or self._syncing then
		self:_send_queued(...)
	end
end

function NetworkPeer:send_after_loaded(...)
	if self._loading then
		local msg = {
			...
		}
		self._msg_queue_send_after_loaded = self._msg_queue_send_after_loaded or {}
		table.insert(self._msg_queue_send_after_loaded, msg)
	else
		self:send(...)
	end
end

function NetworkPeer:_flush_send_after_loaded()
	if self._msg_queue_send_after_loaded then
		for _, msg in ipairs(self._msg_queue_send_after_loaded) do
			self:send(unpack(msg))
		end
	end
	self._msg_queue_send_after_loaded = nil
end

function NetworkPeer:_chk_flush_msg_queue()
	if not self._loading and (self._synced or self._in_lobby) and self._ip_verified then
		self:_flush_queue()
	end
	if self._initial_queue and self._rpc then
		self:_flush_init_queue()
	end
end

function NetworkPeer:_chk_msg_queue_sync()
	if self._synced then
		self:_flush_queue()
	end
end

function NetworkPeer:chk_enable_queue()
	if not (not self._loading and self._ip_verified) or not self._synced and not self._in_lobby then
		self._msg_queue = self._msg_queue or {}
	end
	if not self._ip_verified then
		self._initial_queue = self._initial_queue or {}
	end
end

function NetworkPeer:_push_to_queue(...)
	table.insert(self._msg_queue, {
		...
	})
end

function NetworkPeer:_flush_queue()
	local msg_queue = self._msg_queue
	self._msg_queue = nil
	self:_flush_any_queue(msg_queue)
end

function NetworkPeer:_flush_any_queue(queue)
	if not queue then
		return
	end
	local ok
	for i, msg in ipairs(queue) do
		ok = true
		for _, param in ipairs(msg) do
			local param_type = type_name(param)
			if param_type == "Unit" then
				if not alive(param) or param:id() == -1 then
					ok = nil
					break
				end
			elseif param_type == "Body" and not alive(param) then
				ok = nil
				break
			end
		end
		if ok then
			self:send(unpack(msg))
		end
	end
end

function NetworkPeer:_flush_init_queue()
	local init_queue = self._initial_queue
	self._initial_queue = nil
	print("[NetworkPeer:_flush_init_queue]", self._initial_queue and #self._initial_queue)
	self:_flush_any_queue(init_queue)
end

function NetworkPeer:chk_timeout(timeout)
	if self._rpc then
		if not self._loading then
			local silent_time = Network:receive_silent_time(self._rpc)
			if timeout < silent_time or self._waiting_to_start_loading then
				print("PINGED OUT", silent_time, timeout)
				self:_ping_timedout()
			end
		end
	else
		self:_ping_timedout()
	end
end

function NetworkPeer:pre_handshake_chk_timeout()
	local wall_t = TimerManager:wall():time()
	if self._default_timeout_check_reset and wall_t > self._default_timeout_check_reset then
		self._default_timeout_check_reset = nil
		self.chk_timeout = nil
	end
end

function NetworkPeer:on_lost()
	self._in_lobby = false
	self._loading = false
	self._synced = false
	self._waiting_for_player_ready = false
	self._msg_queue = nil
end

function NetworkPeer:_ping_timedout()
	managers.network:session():on_peer_lost(self, self._id)
end

function NetworkPeer:set_ip(my_ip)
	self._ip = my_ip
end

function NetworkPeer:set_id(my_id)
	self._id = my_id
end

function NetworkPeer:set_name(name)
	self._name = name
end

function NetworkPeer:destroy()
	print("!! NetworkPeer:destroy()", self:id())
	if self._rpc then
		Network:reset_connection(self._rpc)
		if managers.network.voice_chat.on_member_removed then
			managers.network.voice_chat:on_member_removed(self)
		end
	end
end

function NetworkPeer:set_confirmation_callback(clbk_object, id)
	print("NetworkPeer:set_confirmation_callback", self._id)
	self._confirmation_clbk = self._confirmation_clbk or {}
	self._confirmation_clbk[id] = clbk_object
end

function NetworkPeer:confirmation_callback(id)
	return self._confirmation_clbk[id]
end

function NetworkPeer:on_send()
	local overwriteable_queue = self._overwriteable_queue
	if not (not self._loading and self._synced) or not next(overwriteable_queue) then
		return
	end
	for msg_name, data in pairs(self._overwriteable_msgs) do
		data.clbk(data)
	end
	for msg_name, rpc_params in pairs(overwriteable_queue) do
		self:send(unpack(rpc_params))
		overwriteable_queue[msg_name] = nil
	end
end

function NetworkPeer:set_expecting_drop_in_pause_confirmation(dropin_peer_id, state)
	if state then
		self._expected_dropin_pause_confirmations = self._expected_dropin_pause_confirmations or {}
		self._expected_dropin_pause_confirmations[dropin_peer_id] = state
	else
		self._expected_dropin_pause_confirmations[dropin_peer_id] = nil
		if not next(self._expected_dropin_pause_confirmations) then
			self._expected_dropin_pause_confirmations = nil
		end
	end
end

function NetworkPeer:is_expecting_pause_confirmation(dropin_peer_id)
	return self._expected_dropin_pause_confirmations and self._expected_dropin_pause_confirmations[dropin_peer_id]
end

function NetworkPeer:set_expecting_pause_sequence(state)
	self._expecting_pause_sequence = state
end

function NetworkPeer:expecting_pause_sequence()
	return self._expecting_pause_sequence
end

function NetworkPeer:set_expecting_dropin(state)
	self._expecting_dropin = state
end

function NetworkPeer:expecting_dropin()
	return self._expecting_dropin
end

function NetworkPeer:on_ok_load_level_sent()
	print("[NetworkPeer:on_ok_load_level_sent]", self._id)
	self.chk_timeout = self.pre_handshake_chk_timeout
	self._default_timeout_check_reset = TimerManager:wall():time() + 20
	self._waiting_to_start_loading = true
end

function NetworkPeer:creation_t()
	return self._creation_t
end
