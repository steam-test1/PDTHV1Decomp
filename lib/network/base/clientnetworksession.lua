ClientNetworkSession = ClientNetworkSession or class(BaseNetworkSession)
ClientNetworkSession.KEEP_ALIVE_INTERVAL = 1
ClientNetworkSession.HOST_SANITY_CHECK_INTERVAL = 5

function ClientNetworkSession:request_join_host(host_rpc, result_cb)
	self._cb_find_game = result_cb
	local host_name
	host_name = managers.network.matchmake:game_owner_name()
	local id, peer = self:_add_peer(host_name, host_rpc, nil, nil, nil, 1, nil)
	self._server_peer = peer
	self._server_peer:set_ip_verified(true)
	Network:set_multiplayer(true)
	Network:set_client(host_rpc)
	peer:send("request_join", self._local_peer:name(), host_rpc:ip_at_index(0), self._local_peer:mask_set())
end

function ClientNetworkSession:on_join_request_reply(reply, my_peer_id, level_index, difficulty_index, state_index, mask_set, sender)
	if not self._server_peer or not self._cb_find_game then
		return
	end
	if sender:ip_at_index(0) ~= self._server_peer:ip() then
		return
	end
	local cb = self._cb_find_game
	self._cb_find_game = nil
	if reply == 1 then
		self._host_sanity_send_t = TimerManager:wall():time() + self.HOST_SANITY_CHECK_INTERVAL
		Global.game_settings.level_id = tweak_data.levels:get_level_name_from_index(level_index)
		Global.game_settings.difficulty = tweak_data:index_to_difficulty(difficulty_index)
		self._server_peer:set_mask_set(mask_set)
		self._local_peer:set_id(my_peer_id)
		self._server_peer:set_id(1)
		self._server_peer:set_in_lobby_soft(state_index == 1)
		self._server_peer:set_synched_soft(state_index ~= 1)
		if SystemInfo:platform() == Idstring("PS3") then
		end
		cb(state_index == 1 and "JOINED_LOBBY" or "JOINED_GAME", level_index, difficulty_index, state_index)
	elseif reply == 2 then
		self:_remove_peer(self._server_peer, 1)
		cb("KICKED")
	elseif reply == 0 then
		self:_remove_peer(self._server_peer, 1)
		cb("FAILED_CONNECT")
	elseif reply == 3 then
		self:_remove_peer(self._server_peer, 1)
		cb("GAME_STARTED")
	end
end

function ClientNetworkSession:on_join_request_timed_out()
	local cb = self._cb_find_game
	self._cb_find_game = nil
	cb("TIMED_OUT")
end

function ClientNetworkSession:on_join_request_cancelled()
	local cb = self._cb_find_game
	self._cb_find_game = nil
	self:_remove_peer(self._server_peer, 1)
	cb("CANCELLED")
end

function ClientNetworkSession:discover_hosts()
	self._discovered_hosts = {}
	Network:broadcast(NetworkManager.DEFAULT_PORT):discover_host()
end

function ClientNetworkSession:on_host_discovered(new_host, new_host_name, level_name, my_ip, state, difficulty)
	if self._discovered_hosts then
		local new_host_data = {
			rpc = new_host,
			host_name = new_host_name,
			level_name = level_name,
			my_ip = my_ip,
			state = state,
			difficulty = difficulty
		}
		local already_known
		for i_host, host_data in ipairs(self._discovered_hosts) do
			if host_data.host_name == new_host_name and host_data.rpc:ip_at_index(0) == new_host:ip_at_index(0) then
				self._discovered_hosts[i_host] = new_host_data
				already_known = true
				break
			end
		end
		if not already_known then
			table.insert(self._discovered_hosts, new_host_data)
		end
	end
end

function ClientNetworkSession:on_server_up_received(host_rpc)
	if self._discovered_hosts then
		host_rpc:request_host_discover_reply()
	end
end

function ClientNetworkSession:discovered_hosts()
	return self._discovered_hosts
end

function ClientNetworkSession:send_to_host(...)
	if self._server_peer then
		self._server_peer:send(...)
	else
		print("HAD NO SERVER PEER, VERY BAD")
	end
end

function ClientNetworkSession:is_host()
	return false
end

function ClientNetworkSession:is_client()
	return true
end

function ClientNetworkSession:load_level(...)
	self:_load_level(...)
end

function ClientNetworkSession:load_lobby(...)
	self:send_to_peers("set_loading_state", self._local_peer:id(), true)
	self:_load_lobby(...)
end

function ClientNetworkSession:peer_handshake(name, peer_id, ip, in_lobby, loading, synched, character, slot, mask_set)
	print("ClientNetworkSession:peer_handshake", name, peer_id, ip, in_lobby, loading, synched, character, slot, mask_set)
	if self._peers[peer_id] then
		print("ALREADY HAD PEER returns here")
		return
	end
	local rpc
	if SystemInfo:platform() == Idstring("PS3") then
		rpc = false
	else
		rpc = Network:handshake(ip)
	end
	local id, peer = self:_add_peer(name, rpc, in_lobby, loading, synched, peer_id, slot, mask_set)
	peer:set_character(character)
	cat_print("multiplayer_base", "[ClientNetworkSession:peer_handshake]", name, ip, loading, synched, id, inspect(peer))
	if self._connection_established_results[name] then
		self:on_connection_established(name, self._connection_established_results[name])
	end
	self:check_connection_established(name)
	if managers.trade then
		managers.trade:handshake_complete(peer_id)
	end
end

function ClientNetworkSession:check_connection_established(name)
	if SystemInfo:platform() ~= Idstring("PS3") then
		return
	end
	local connection_info = managers.network.matchmake:get_connection_info(name)
	local peer = self:peer_by_name(name)
	if peer and peer:ip_verified() and (not connection_info or not connection_info.dead) then
		peer:send("connection_established", self._local_peer:name())
		return
	end
	if not connection_info then
		print("-- no connection info yet")
		return
	end
	if not peer then
		print("-- no peer yet")
		return
	end
	if connection_info.dead then
		if peer:id() ~= 1 then
			print("[ClientNetworkSession:check_connection_established] reporting dead connection to", peer:id())
			if self._server_peer then
				self._server_peer:send_queued_load("report_dead_connection", peer:id())
			end
		end
		return
	end
	print("[ClientNetworkSession:check_connection_established]", "in check_connection_established::set new rpc, tell other we have a connection", name)
	peer:set_rpc(Network:handshake(connection_info.external_ip, connection_info.port))
	peer:send("connection_established", self._local_peer:name())
end

function ClientNetworkSession:on_connection_established(name, ip)
	if SystemInfo:platform() ~= Idstring("PS3") then
		return
	end
	local peer = self:peer_by_name(name)
	if peer then
		print("[ClientNetworkSession:on_connection_established]", name, "sender ip", ip, "peer:ip()", peer:ip())
		if ip ~= peer:ip() or not peer:rpc() then
			peer:set_rpc(Network:handshake(ip))
			Network:set_connection_persistent(peer:rpc(), true)
		end
		peer:set_ip_verified(true)
		return
	end
	print("[ClientNetworkSession:on_connection_established]", name, "didn't exist, store it", ip)
	self._connection_established_results[name] = ip
end

function ClientNetworkSession:on_peer_synched(peer_id)
	local peer = self._peers[peer_id]
	if not peer then
		cat_error("multiplayer_base", "[ClientNetworkSession:on_peer_synched] Unknown Peer:", peer_id)
		return
	end
	peer:set_loading(false)
	peer:set_synched(true)
	managers.network:game():on_peer_sync_complete(peer, peer_id)
end

function ClientNetworkSession:ok_to_load_level()
	if self._recieved_ok_to_load_level then
		print("Allready recieved ok to load level, returns")
		return
	end
	self._recieved_ok_to_load_level = true
	self:send_to_host("set_loading_state", self._local_peer:id(), true)
end

function ClientNetworkSession:on_confirmation_set_loading_received()
	print("[ClientNetworkSession:on_confirmation_set_loading_received] I WILL LOAD LEVEL NOW")
	if managers.menu:active_menu() then
		managers.menu:close_menu()
	end
	managers.system_menu:force_close_all()
	local level_id = Global.game_settings.level_id
	local level_name = level_id and tweak_data.levels[level_id].world_name
	managers.network:session():load_level(level_name, nil, nil, nil, level_id)
end

function ClientNetworkSession:update()
	ClientNetworkSession.super.update(self)
	if not self._closing then
		local wall_time = TimerManager:wall():time()
		if wall_time > self._alive_send_t then
			for peer_id, peer in pairs(self._peers) do
				if peer_id ~= 1 and not peer:loading() and peer:rpc() then
					peer:send("keep_alive")
				end
			end
			self._alive_send_t = wall_time + self.KEEP_ALIVE_INTERVAL
		end
		if self._server_peer and self._host_sanity_send_t and wall_time > self._host_sanity_send_t then
			self._server_peer:send("sanity_check_network_status")
			self._host_sanity_send_t = wall_time + self.HOST_SANITY_CHECK_INTERVAL
		end
	end
end

function ClientNetworkSession:_soft_remove_peer(peer)
	ClientNetworkSession.super._soft_remove_peer(self, peer)
	if peer:id() == 1 then
		Network:set_disconnected()
	end
end
