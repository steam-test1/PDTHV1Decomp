BaseNetworkSession = BaseNetworkSession or class()
BaseNetworkSession.TIMEOUT_CHK_INTERVAL = 5
BaseNetworkSession.CONNECTION_TIMEOUT = 12

function BaseNetworkSession:init()
	local my_name = managers.network.account:username_id()
	self._local_peer = NetworkPeer:new(my_name, Network:self(), 1, false, false, false, Global.mask_set or "clowns")
	self._peers = {}
	self._server_peer = nil
	self._server_data = nil
	self._timeout_chk_t = 0
	self._alive_send_t = 0
	self._kicked_list = {}
	self._connection_established_results = {}
	self._soft_remove_peers = false
	Network:set_client_send_callback(callback(self, self, "clbk_network_send"))
end

function BaseNetworkSession:load(data)
	for peer_id, peer_data in pairs(data.peers) do
		self._peers[peer_id] = NetworkPeer:new()
		self._peers[peer_id]:load(peer_data)
	end
	if data.server_peer then
		self._server_peer = self._peers[data.server_peer]
	end
	self._local_peer:load(data.local_peer)
	self.update = self.update_skip_one
	self._kicked_list = data.kicked_list
	self._connection_established_results = data.connection_established_results
end

function BaseNetworkSession:save(data)
	if self._server_peer then
		data.server_peer = self._server_peer:id()
	end
	local peers = {}
	data.peers = peers
	for peer_id, peer in pairs(self._peers) do
		local peer_data = {}
		peers[peer_id] = peer_data
		peer:save(peer_data)
	end
	data.local_peer = {}
	self._local_peer:save(data.local_peer)
	data.kicked_list = self._kicked_list
	data.connection_established_results = self._connection_established_results
end

function BaseNetworkSession:server_peer()
	return self._server_peer
end

function BaseNetworkSession:peer(peer_id)
	local peer = self._peers[peer_id]
	if peer then
		return peer
	elseif peer_id == self._local_peer:id() then
		return self._local_peer
	end
end

function BaseNetworkSession:peers()
	return self._peers
end

function BaseNetworkSession:peer_by_ip(ip)
	for peer_id, peer in pairs(self._peers) do
		if peer:ip() == ip then
			return peer
		end
	end
	if self._local_peer:ip() == ip then
		return self._local_peer
	end
end

function BaseNetworkSession:peer_by_name(name)
	for peer_id, peer in pairs(self._peers) do
		if peer:name() == name then
			return peer
		end
	end
end

function BaseNetworkSession:local_peer()
	return self._local_peer
end

function BaseNetworkSession:is_kicked(peer_name)
	return self._kicked_list[peer_name]
end

function BaseNetworkSession:_add_peer(name, rpc, in_lobby, loading, synched, id, slot, mask_set)
	cat_print("multiplayer_base", " BaseNetworkSession:_add_peer", name)
	id = id or self:_get_free_client_id()
	name = name or "Player " .. tostring(id)
	Application:stack_dump()
	local peer = NetworkPeer:new(name, rpc, id, loading, synched, in_lobby, mask_set)
	if slot then
		peer:set_slot(slot)
	end
	if rpc and self._soft_remove_peers and self._soft_remove_peers[rpc:ip_at_index(0)] then
		self._soft_remove_peers[rpc:ip_at_index(0)] = nil
		if not next(self._soft_remove_peers) then
			self._soft_remove_peers = nil
		end
	end
	if SystemInfo:platform() == Idstring("WIN32") then
		Steam:set_played_with(peer:ip())
	end
	self._peers[id] = peer
	managers.network:game():on_peer_added(peer, id)
	if synched then
		managers.network:game():on_peer_sync_complete(peer, id)
	end
	if in_lobby then
		managers.network:game():on_peer_entered_lobby(peer, id)
	end
	if Network:is_server() and self._local_peer:in_lobby() then
		Network:add_client(rpc)
	end
	return id, peer
end

function BaseNetworkSession:_remove_peer(peer, peer_id, reason)
	if peer_id == 1 then
		self._server_peer = nil
	end
	self._connection_established_results[peer:name()] = nil
	if peer:rpc() then
		self:_soft_remove_peer(peer)
	else
		peer:destroy()
	end
	managers.network:game():on_peer_removed(peer, peer_id, reason)
	self._peers[peer_id] = nil
	cat_print("multiplayer_base", "[BaseNetworkSession:_remove_peer]", peer_id)
	Application:stack_dump()
end

function BaseNetworkSession:_soft_remove_peer(peer)
	self._soft_remove_peers = self._soft_remove_peers or {}
	self._soft_remove_peers[peer:rpc():ip_at_index(0)] = {
		peer = peer,
		expire_t = TimerManager:game():time() + 1.5
	}
end

function BaseNetworkSession:on_peer_left(peer, peer_id)
	cat_print("multiplayer_base", "[BaseNetworkSession:on_peer_left] Peer Left", peer_id, peer:name(), peer:ip())
	Application:stack_dump()
	self:_remove_peer(peer, peer_id, "left")
	if peer_id == 1 and self:is_client() then
		if self._cb_find_game then
			self:on_join_request_timed_out()
		else
			if self:_local_peer_in_lobby() then
				managers.network.matchmake:leave_game()
			else
				managers.network.matchmake:destroy_game()
			end
			managers.network.voice_chat:destroy_voice()
			if game_state_machine:current_state().on_server_left then
				game_state_machine:current_state():on_server_left()
			end
		end
	end
end

function BaseNetworkSession:on_peer_lost(peer, peer_id)
	cat_print("multiplayer_base", "[BaseNetworkSession:on_peer_lost] Peer Lost", peer_id, peer:name(), peer:ip())
	Application:stack_dump()
	self:_remove_peer(peer, peer_id, "lost")
	if peer_id == 1 and self:is_client() then
		if self._cb_find_game then
			self:on_join_request_timed_out()
		else
			if self:_local_peer_in_lobby() then
				managers.network.matchmake:leave_game()
			else
				managers.network.matchmake:destroy_game()
			end
			managers.network.voice_chat:destroy_voice()
			if game_state_machine:current_state().on_server_left then
				game_state_machine:current_state():on_server_left()
			end
		end
	end
	if peer_id ~= 1 and self:is_client() and self._server_peer then
		self._server_peer:send_queued_load("report_dead_connection", peer_id)
	end
end

function BaseNetworkSession:on_peer_kicked(peer, peer_id)
	if peer ~= self._local_peer then
		self._kicked_list[peer:name()] = true
		self:_remove_peer(peer, peer_id, "kicked")
	else
		print("IVE BEEN KICKED!")
		if self:_local_peer_in_lobby() then
			print("KICKED FROM LOBBY")
			managers.menu:on_leave_lobby()
			managers.menu:show_peer_kicked_dialog()
		else
			print("KICKED FROM INGAME")
			managers.network.matchmake:destroy_game()
			managers.network.voice_chat:destroy_voice()
			if game_state_machine:current_state().on_kicked then
				game_state_machine:current_state():on_kicked()
			end
		end
	end
end

function BaseNetworkSession:on_remove_dead_peer(peer, peer_id)
	if peer ~= self._local_peer then
		self:_remove_peer(peer, peer_id, "removed_dead")
	else
		print("IVE BEEN REMOVED DEAD!")
		Global.on_remove_dead_peer_message = "dialog_remove_dead_peer"
		if self:_local_peer_in_lobby() then
			print("REMOVED FROM LOBBY")
			managers.menu:on_leave_lobby()
			managers.menu:show_peer_kicked_dialog()
		else
			print("REMOVED FROM INGAME")
			managers.network.matchmake:destroy_game()
			managers.network.voice_chat:destroy_voice()
			if game_state_machine:current_state().on_kicked then
				game_state_machine:current_state():on_kicked()
			end
		end
	end
end

function BaseNetworkSession:_local_peer_in_lobby()
	return self._local_peer:in_lobby() and game_state_machine:current_state_name() ~= "ingame_lobby_menu"
end

function BaseNetworkSession:_resend_host_data()
	if self._server_data then
		local sess = managers.network:session()
		for k, v in pairs(self._server_data) do
			sess:send_to_host(v[1], unpack(v[2]))
		end
		self._server_data = nil
	end
end

function BaseNetworkSession:update_skip_one()
	self.update = nil
	local wall_time = TimerManager:wall():time()
	self._timeout_chk_t = wall_time + self.TIMEOUT_CHK_INTERVAL
	self._alive_send_t = 0
end

function BaseNetworkSession:update()
	local wall_time = TimerManager:wall():time()
	if wall_time > self._timeout_chk_t then
		for peer_id, peer in pairs(self._peers) do
			peer:chk_timeout(self.CONNECTION_TIMEOUT)
		end
		self._timeout_chk_t = wall_time + self.TIMEOUT_CHK_INTERVAL
	end
	if self._closing and self:is_ready_to_close() then
		self._closing = false
		managers.network:queue_stop_network()
	end
end

function BaseNetworkSession:end_update()
end

function BaseNetworkSession:send_to_peers(...)
	for peer_id, peer in pairs(self._peers) do
		peer:send(...)
	end
end

function BaseNetworkSession:send_to_peers_except(id, ...)
	for peer_id, peer in pairs(self._peers) do
		if peer_id ~= id then
			peer:send(...)
		end
	end
end

function BaseNetworkSession:send_to_peers_synched(...)
	for peer_id, peer in pairs(self._peers) do
		peer:send_queued_sync(...)
	end
end

function BaseNetworkSession:send_to_peers_synched_except(id, ...)
	for peer_id, peer in pairs(self._peers) do
		if peer_id ~= id then
			peer:send_queued_sync(...)
		end
	end
end

function BaseNetworkSession:send_to_peers_loaded(...)
	for peer_id, peer in pairs(self._peers) do
		peer:send_queued_load(...)
	end
end

function BaseNetworkSession:send_to_peers_loaded_except(id, ...)
	for peer_id, peer in pairs(self._peers) do
		if peer_id ~= id then
			peer:send_queued_load(...)
		end
	end
end

function BaseNetworkSession:send_to_peer(peer, ...)
	peer:send(...)
end

function BaseNetworkSession:_load_level(...)
	Network:set_multiplayer(true)
	managers.network:save()
	setup:load_level(...)
end

function BaseNetworkSession:_load_lobby(...)
	Network:set_multiplayer(true)
	managers.network:save()
	setup:load_lobby(...)
end

function BaseNetworkSession:debug_list_peers()
	for i, peer in pairs(self._peers) do
		cat_print("multiplayer_base", "Peer", i, peer:connection_info())
	end
end

function BaseNetworkSession:_get_free_client_id()
	local i = 2
	repeat
		if not self._peers[i] then
			return i
		end
		i = i + 1
	until i == 5
end

function BaseNetworkSession:clbk_network_send(target_rpc, post_send)
	local target_ip = target_rpc:ip_at_index(0)
	if post_send then
		if self._soft_remove_peers and self._soft_remove_peers[target_ip] then
			do
				local ok_to_delete = true
				local peer_remove_info = self._soft_remove_peers[target_ip]
				if not peer_remove_info.expire_t or peer_remove_info.expire_t > TimerManager:game():time() then
					local send_resume = Network:get_connection_send_status(target_rpc)
					if send_resume then
						for delivery_type, amount in pairs(send_resume) do
							if 0 < amount then
								ok_to_delete = false
								break
							end
						end
					end
				end
				if ok_to_delete then
					cat_print("multiplayer_base", "[BaseNetworkSession:clbk_network_send] soft-removed peer", peer_remove_info.peer:id(), target_ip)
					peer_remove_info.peer:destroy()
					self._soft_remove_peers[target_ip] = nil
					if not next(self._soft_remove_peers) then
						self._soft_remove_peers = false
					else
					end
				end
			end
		end
	else
		local peer = self:peer_by_ip(target_ip)
		if peer then
			peer:on_send()
		end
	end
end

function BaseNetworkSession:is_ready_to_close()
	if not self._is_ready_to_close_expire_t then
		self._is_ready_to_close_expire_t = TimerManager:game():time() + 8
	end
	if TimerManager:game():time() > self._is_ready_to_close_expire_t then
		return true
	end
	for peer_id, peer in pairs(self._peers) do
		if peer:rpc() then
			local send_resume = Network:get_connection_send_status(peer:rpc())
			if send_resume then
				for delivery_type, amount in pairs(send_resume) do
					if delivery_type ~= "unreliable" and 0 < amount then
						print("is_ready_to_close", delivery_type, amount)
						return false
					end
				end
			end
		end
	end
	return true
end

function BaseNetworkSession:closing()
	return self._closing
end

function BaseNetworkSession:prepare_to_close()
	print("prepare_to_close()")
	self._closing = true
	self._is_ready_to_close_expire_t = TimerManager:game():time() + 8
	Network:set_disconnected()
end

function BaseNetworkSession:set_peer_loading_state(peer, state)
	peer:set_loading(state)
end
