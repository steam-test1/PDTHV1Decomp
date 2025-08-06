HostNetworkSession = HostNetworkSession or class(BaseNetworkSession)
HostNetworkSession._DEAD_CONNECTION_REPORT_PROCESS_DELAY = 5

function HostNetworkSession:on_join_request_received(peer_name, my_ip, client_mask_set, sender)
	if SystemInfo:platform() == Idstring("PS3") and managers.network.matchmake:check_peer_join_request_remove(peer_name) then
		print("this CLIENT has left us from PSN, ignore his request", peer_name)
		return
	end
	print("[HostNetworkSession:on_join_request_received]", peer_name, client_mask_set)
	if not managers.network:game() or not Network:is_server() then
		sender:join_request_reply(0, 0, 1, 1, 0, "")
		return
	end
	print("[HostNetworkSession:on_join_request_received] managers.network.matchmake:server_state_name()", SystemInfo:platform() == Idstring("PS3") and managers.network.matchmake:server_state_name())
	if managers.network.matchmake:server_state_name() ~= "in_lobby" then
		sender:join_request_reply(3, 0, 1, 1, 0, "")
		return
	end
	local ident = SystemInfo:platform() == Idstring("WIN32") and sender:ip_at_index(0) or peer_name
	if self._kicked_list[ident] then
		print("YOU ARE IN MY KICKED LIST", peer_name)
		sender:join_request_reply(2, 0, 1, 1, 0, "")
		return
	end
	if self._delayed_replies and self._delayed_replies[peer_name] then
		print("there is already a reply queued")
		return
	end
	local new_peer_id, new_peer
	local old_peer = self:_chk_peer_already_in(sender)
	if old_peer then
		if not managers.network.DROPIN_ENABLED then
			sender:join_request_reply(0, 0, 1, 1, 0, "")
			return
		end
		print("re-join", old_peer:connection_info(), old_peer:id(), inspect(self._peers))
		new_peer = old_peer
		new_peer_id = old_peer:id()
		managers.network:game():unspawn_member_unit(new_peer_id)
		new_peer:on_lost()
		local delay = 1
		local request_desc = {
			peer_name = peer_name,
			sender = sender,
			character = new_peer:character(),
			slot = new_peer:slot(),
			t = TimerManager:wall():time() + delay
		}
		self._delayed_replies = self._delayed_replies or {}
		self._delayed_replies[peer_name] = request_desc
		return
	end
	if 3 <= table.size(self._peers) then
		print("server is full")
		return
	end
	if not new_peer_id then
		if SystemInfo:platform() == Idstring("PS3") then
		end
		local in_lobby = self._local_peer:in_lobby()
		new_peer_id, new_peer = self:_add_peer(peer_name, sender, false, false, nil, nil, nil, client_mask_set)
		if in_lobby then
			new_peer:set_entering_lobby(true)
		end
		new_peer:set_ip_verified(true)
		if not new_peer_id then
			sender:join_request_reply(0, 0, 1, 1, 0, "")
			return
		end
	end
	self._local_peer:set_ip(my_ip)
	local state = self._local_peer:in_lobby() and 1 or 2
	local level_index = tweak_data.levels:get_index_from_level_id(Global.game_settings.level_id)
	local difficulty_index = tweak_data:difficulty_to_index(Global.game_settings.difficulty)
	local loading = state == 2 and true
	sender:join_request_reply(1, new_peer_id, level_index, difficulty_index, state, self._local_peer:mask_set())
	sender:set_loading_state(self._local_peer:id(), self._local_peer:loading())
	sender:set_character(self._local_peer:character())
	self:_introduce_new_peer_to_old_peers(sender, new_peer_id, loading, peer_name, new_peer:character(), new_peer:slot(), client_mask_set)
end

function HostNetworkSession:clbk_send_delayed_join_reply(request_desc)
	print("HostNetworkSession:clbk_send_delayed_join_reply", request_desc and inspect(request_desc))
	local peer_name = request_desc.peer_name
	if not self._delayed_replies or not self._delayed_replies[peer_name] then
		print("delayed reply is invalid")
		return
	end
	self._delayed_replies[peer_name] = nil
	local sender = request_desc.sender
	print("peer_name", peer_name)
	if not managers.network:game() or not Network:is_server() then
		sender:join_request_reply(0, 0, 1, 1, 0, "")
		return
	end
	local old_peer = self:_chk_peer_already_in(sender)
	if not old_peer then
		print("peer was lost during the delay")
		return
	end
	local old_peer_id = old_peer:id()
	local state = self._local_peer:in_lobby() and 1 or 2
	local level_index = tweak_data.levels:get_index_from_level_id(Global.game_settings.level_id)
	local difficulty_index = tweak_data:difficulty_to_index(Global.game_settings.difficulty)
	sender:join_request_reply(1, old_peer_id, level_index, difficulty_index, state, self._local_peer:mask_set())
	local state = self._local_peer:in_lobby() and 1 or 2
	local loading = state == 2 and true
	self:_introduce_new_peer_to_old_peers(sender, old_peer_id, loading, peer_name, request_desc.character, request_desc.slot, old_peer:mask_set())
end

function HostNetworkSession:_introduce_new_peer_to_old_peers(new_peer_rpc, new_peer_id, loading, peer_name, character, slot, mask_set)
	local new_peer_ip = new_peer_rpc:ip_at_index(0)
	for pid, peer in pairs(self._peers) do
		print("SHOULD INTRODUCE", pid, peer, pid ~= new_peer_id and (peer:synched() or peer:in_lobby()), peer:entering_lobby())
		if pid ~= new_peer_id and (peer:synched() or peer:in_lobby() or peer:entering_lobby()) then
			print("[HostNetworkSession:_introduce_new_peer_to_old_peers] introducing", new_peer_id, "to", pid)
			peer:send("peer_handshake", peer_name, new_peer_id, new_peer_ip, false, loading, false, character, slot, mask_set)
		elseif pid ~= new_peer_id then
			print("peer:synched(), peer:in_lobby(), peer:entering_lobby()", peer:synched(), peer:in_lobby(), peer:entering_lobby())
		end
	end
end

function HostNetworkSession:send_to_host(...)
end

function HostNetworkSession:send_to_host(...)
	cat_error("multiplayer_base", "[HostNetworkSession:send_to_host] This is dumb. call the function directly instead of sending it...")
	Application:stack_dump()
	self._local_peer:send_queued_sync(...)
end

function HostNetworkSession:is_host()
	return true
end

function HostNetworkSession:is_client()
	return false
end

function HostNetworkSession:load_level(...)
	managers.network.matchmake:set_server_state("loading")
	for _, peer in pairs(self._peers) do
		peer:set_synched(false)
	end
	self:send_to_peers("set_loading_state", self._local_peer:id(), true)
	self:_load_level(...)
end

function HostNetworkSession:load_lobby(...)
	managers.network.matchmake:set_server_state("loading")
	self:send_to_peers("set_loading_state", self._local_peer:id(), true)
	self:_load_lobby(...)
end

function HostNetworkSession:broadcast_server_up()
	print("HostNetworkSession:broadcast_server_up()")
	Network:broadcast(NetworkManager.DEFAULT_PORT):server_up()
end

function HostNetworkSession:on_server_up_received()
end

function HostNetworkSession:load(data)
	HostNetworkSession.super.load(self, data)
end

function HostNetworkSession:on_entered_lobby_confirmation(peer_id)
	print("HostNetworkSession:on_entered_lobby_confirmation", peer_id)
	local peer = self._peers[peer_id]
	peer:set_in_lobby(true)
	peer:set_confirmation_callback(callback(self, self, "confirmation_clbk_new_peer_init_ordered_sender", peer:id()), 2)
	peer:send("confirmation_request", 2)
end

function HostNetworkSession:confirmation_clbk_new_peer_init_ordered_sender(peer_id)
	print("confirmation_clbk_new_peer_init_ordered_sender", peer_id)
	local peer = self._peers[peer_id]
	if not peer then
		return
	end
	for _, old_peer in pairs(self._peers) do
		if old_peer ~= peer then
			print("[HostNetworkSession:on_entered_lobby_confirmation] introducing", peer:id(), "to", old_peer:id())
			print("SEND THIS", old_peer:connection_info())
			peer:send("peer_handshake", old_peer:connection_info())
		end
	end
	peer:set_confirmation_callback(callback(self, self, "confirmation_clbk_lobby_handshakes_received", peer), 4)
	peer:send("confirmation_request", 4)
end

function HostNetworkSession:confirmation_clbk_lobby_handshakes_received(peer)
	print("HostNetworkSession:confirmation_clbk_lobby_handshakes_received", peer, peer:id(), peer:name())
	local peer_id = peer:id()
	managers.network:session():send_to_peers_except(peer_id, "set_peer_entered_lobby", peer_id)
	if NetworkManager.DROPIN_ENABLED then
		for other_peer_id, other_peer in pairs(self._peers) do
			if other_peer_id ~= peer:id() and not other_peer:synched() then
				print("[HostNetworkSession:confirmation_clbk_lobby_handshakes_received] request_drop_in_pause", peer:id(), other_peer_id)
				peer:set_expecting_drop_in_pause_confirmation(other_peer_id, "asked")
				peer:send_after_loaded("request_drop_in_pause", other_peer_id, other_peer:name(), true)
			end
		end
	end
end

function HostNetworkSession:on_peer_save_received(event_data)
	local peer = self:peer_by_ip(event_data.ip_address)
	if peer then
		cat_print("multiplayer_base", "on_peer_save_received", peer, peer:id())
		peer:set_synched(true)
		peer:send("set_peer_synched", 1)
		for _, old_peer in pairs(self._peers) do
			if old_peer ~= peer then
				peer:send_queued_load("peer_handshake", old_peer:connection_info())
			end
		end
		print("sending confirmation_request", peer:id())
		peer:set_confirmation_callback(callback(self, self, "confirmation_clbk_handshakes_received", peer), 3)
		peer:send("confirmation_request", 3)
	else
		Application:error("[NetworkManager:cb_net_save_received] A nonregistered peer confirmed save packet.")
	end
end

function HostNetworkSession:set_game_started(state)
	self._game_started = state
end

function HostNetworkSession:confirmation_clbk_handshakes_received(peer)
	cat_print("multiplayer_base", "confirmation_clbk_handshakes_received", peer, peer:id())
	peer:set_ready_synced(true)
	self:send_to_peers_except(peer:id(), "set_peer_synched", peer:id())
	managers.network:game():on_peer_sync_complete(peer, peer:id())
	if self._game_started then
		local char_name = managers.network:game():assign_character_name(peer:id())
		if char_name then
			peer:send_queued_sync("set_dropin", char_name)
			if peer:waiting_for_player_ready() then
				managers.network:game():spawn_dropin_player(peer:id())
			end
		else
			Application:error("Could not assign a character to dropin player, peer", peer:id(), char_name)
		end
	end
	if NetworkManager.DROPIN_ENABLED then
		for other_peer_id, other_peer in pairs(self._peers) do
			print("[HostNetworkSession:confirmation_clbk_handshakes_received] sending unpause to ", other_peer_id, peer:id())
			other_peer:send_after_loaded("request_drop_in_pause", peer:id(), peer:name(), false)
		end
		managers.network:game():on_drop_in_pause_request_received(peer:id(), peer:name(), false)
	end
	managers.network:game():_check_start_game_intro()
end

function HostNetworkSession:_chk_peer_already_in(rpc)
	local old_peer = self:peer_by_ip(rpc:ip_at_index(0))
	return old_peer
end

function HostNetworkSession:start_ok_to_load_level_reminder()
	for peer_id, peer in pairs(self._peers) do
		peer:on_ok_load_level_sent()
	end
	self._send_load_level_reminder = Application:time() + 1
	self._send_load_level_reminder_counter = 6
end

function HostNetworkSession:update()
	HostNetworkSession.super.update(self)
	self:process_dead_con_reports()
	if self._delayed_replies then
		local t = TimerManager:wall():time()
		for peer_name, request_desc in pairs(self._delayed_replies) do
			if t > request_desc.t then
				self:clbk_send_delayed_join_reply(request_desc)
			end
		end
	end
	if self._kick_peer then
		Network:set_timeout(self._kick_peer:rpc(), 1)
		managers.network:session():on_peer_kicked(self._kick_peer, self._kick_peer:id())
		self._kick_peer = nil
	elseif self._queue_kick_peer then
		self._kick_peer = self._queue_kick_peer
		self._queue_kick_peer = nil
	end
	if self._remove_dead_peer then
		Network:set_timeout(self._remove_dead_peer:rpc(), 1)
		managers.network:session():on_remove_dead_peer(self._remove_dead_peer, self._remove_dead_peer:id())
		self._remove_dead_peer = nil
	elseif self._queue_remove_dead_peer then
		self._remove_dead_peer = self._queue_remove_dead_peer
		self._queue_remove_dead_peer = nil
	end
	if self._send_load_level_reminder and self._send_load_level_reminder < Application:time() then
		print("send reminder to load")
		local reminded = false
		for _, peer in pairs(self._peers) do
			print("reminder to peer?", peer:id(), not peer:loading())
			if not peer:loading() and not peer:loaded() then
				print("SEND REMINDER TO PEER", peer:id())
				reminded = true
				peer:send("ok_to_load_level")
			end
		end
		self._send_load_level_reminder_counter = self._send_load_level_reminder_counter - 1
		if not reminded then
			print("Didn't have to remind anyone")
			self._send_load_level_reminder = nil
		elseif self._send_load_level_reminder_counter > 0 then
			print("REMIND SOON AGAIN")
			self._send_load_level_reminder = Application:time() + 1
		else
			print("NO MORE REMINDERS")
			self._send_load_level_reminder = nil
		end
	end
end

function HostNetworkSession:set_kick_peer(peer)
	self._queue_kick_peer = peer
	local ident = SystemInfo:platform() == Idstring("WIN32") and peer:ip() or peer:name()
	self._kicked_list[ident] = true
end

function HostNetworkSession:set_remove_dead_peer(peer)
	self:send_to_peers("remove_dead_peer", peer:id())
	self._queue_remove_dead_peer = peer
end

function HostNetworkSession:set_peer_loading_state(peer, state)
	print("[HostNetworkSession:set_peer_loading_state]", peer:id(), state)
	if state then
		peer:send("confirmation_set_loading_received")
	end
	HostNetworkSession.super.set_peer_loading_state(self, peer, state)
	if not state and NetworkManager.DROPIN_ENABLED then
		peer:set_expecting_pause_sequence(true)
		local dropin_pause_ok = self:chk_initiate_dropin_pause(peer)
		if dropin_pause_ok then
			managers.network:game():on_drop_in_pause_request_received(peer:id(), peer:name(), true)
			self:chk_drop_in_peer(peer, peer:id())
		else
			print(" setting set_expecting_pause_sequence", peer:id())
		end
	end
end

function HostNetworkSession:on_drop_in_pause_confirmation_received(dropin_peer_id, sender_peer)
	print("[HostNetworkSession:on_drop_in_pause_confirmation_received]", dropin_peer_id, sender_peer:id())
	local is_expecting = sender_peer:is_expecting_pause_confirmation(dropin_peer_id)
	sender_peer:set_expecting_drop_in_pause_confirmation(dropin_peer_id, "paused")
	local dropin_peer = self._peers[dropin_peer_id]
	if dropin_peer and dropin_peer:expecting_dropin() then
		self:chk_drop_in_peer(dropin_peer, dropin_peer_id)
	else
		sender_peer:send_after_loaded("request_drop_in_pause", dropin_peer_id, dropin_peer:name(), false)
		if dropin_peer then
			self:chk_initiate_dropin_pause(dropin_peer)
		end
	end
end

function HostNetworkSession:chk_initiate_dropin_pause(dropin_peer)
	if not dropin_peer:expecting_pause_sequence() then
		return
	end
	print("[HostNetworkSession:chk_initiate_drop_in_pause]", dropin_peer:id())
	for peer_id, peer in pairs(self._peers) do
		local is_expecting = peer:is_expecting_pause_confirmation(dropin_peer:id())
		if is_expecting then
			print(" peer", peer_id, "is still to confirm", is_expecting)
			return
		end
	end
	for other_peer_id, other_peer in pairs(self._peers) do
		if other_peer_id ~= dropin_peer:id() then
			print(" peer", other_peer_id, "is asked to pause")
			other_peer:send_after_loaded("request_drop_in_pause", dropin_peer:id(), dropin_peer:name(), true)
			other_peer:set_expecting_drop_in_pause_confirmation(dropin_peer:id(), "asked")
		end
	end
	dropin_peer:set_expecting_pause_sequence(nil)
	dropin_peer:set_expecting_dropin(true)
	return true
end

function HostNetworkSession:chk_drop_in_peer(dropin_peer, dropin_peer_id)
	if not dropin_peer:expecting_dropin() then
		return
	end
	print("[HostNetworkSession:chk_drop_in_peer]", dropin_peer_id)
	for peer_id, peer in pairs(self._peers) do
		if dropin_peer_id ~= peer_id then
			local is_expecting = peer:is_expecting_pause_confirmation(dropin_peer_id)
			if is_expecting ~= "paused" then
				print("peer", peer_id, "is expected to confirm")
				return
			end
		end
	end
	dropin_peer:set_expecting_dropin(nil)
	dropin_peer:on_sync_start()
	dropin_peer:chk_enable_queue()
	Network:drop_in(dropin_peer:rpc())
	return true
end

function HostNetworkSession:_remove_peer(peer, peer_id, reason)
	HostNetworkSession.super._remove_peer(self, peer, peer_id, reason)
	if self._dead_con_reports then
		local i = #self._dead_con_reports
		while 0 < i do
			local dead_con_report = self._dead_con_reports[i]
			if dead_con_report.reporter == peer or dead_con_report.reported == peer then
				table.remove(self._dead_con_reports, i)
			end
			i = i - 1
		end
		if #self._dead_con_reports == 0 then
			self._dead_con_reports = nil
		end
	end
	if NetworkManager.DROPIN_ENABLED then
		for other_peer_id, other_peer in pairs(self._peers) do
			local is_expecting = other_peer:is_expecting_pause_confirmation(peer_id)
			if is_expecting then
				other_peer:send_after_loaded("request_drop_in_pause", peer_id, peer:name(), false)
				managers.network:game():on_drop_in_pause_request_received(peer_id, peer:name(), false)
			end
		end
		for other_peer_id, other_peer in pairs(self._peers) do
			self:chk_drop_in_peer(other_peer, other_peer_id)
			self:chk_initiate_dropin_pause(other_peer)
		end
	end
end

function HostNetworkSession:on_confirmation_received(sender_rpc, clbk_id)
	local peer = self:peer_by_ip(sender_rpc:ip_at_index(0))
	if peer then
		local clbk = peer:confirmation_callback(clbk_id)
		print("BaseNetworkSession:on_confirmation_received", peer:id(), clbk_id, clbk)
		if clbk then
			peer:set_confirmation_callback(nil, clbk_id)
			clbk()
		else
			cat_error("multiplayer_base", "[BaseNetworkSession:on_confirmation_received] Peer", peer:id(), "has not been asked for confirmation.")
		end
	else
		cat_error("multiplayer_base", "[BaseNetworkSession:on_confirmation_received] RPC", sender_rpc:ip_at_index(0), "is not a known peer.")
	end
end

function HostNetworkSession:on_dead_connection_reported(reporter_peer_id, other_peer_id)
	print("[HostNetworkSession:on_dead_connection_reported]", reporter_peer_id, other_peer_id)
	if not self._peers[reporter_peer_id] or not self._peers[other_peer_id] then
		return
	end
	self._dead_con_reports = self._dead_con_reports or {}
	local entry = {
		process_t = TimerManager:wall():time() + self._DEAD_CONNECTION_REPORT_PROCESS_DELAY,
		reporter = self._peers[reporter_peer_id],
		reported = self._peers[other_peer_id]
	}
	table.insert(self._dead_con_reports, entry)
end

function HostNetworkSession:process_dead_con_reports()
	if self._dead_con_reports then
		local t = TimerManager:wall():time()
		local first_dead_con_report = self._dead_con_reports[1]
		if t > first_dead_con_report.process_t then
			if #self._dead_con_reports == 1 then
				self._dead_con_reports = nil
			else
				table.remove(self._dead_con_reports, 1)
			end
			local kick_peer
			local reporter_peer = first_dead_con_report.reporter
			local reported_peer = first_dead_con_report.reported
			if reporter_peer:creation_t() > reported_peer:creation_t() then
				kick_peer = reporter_peer
			else
				kick_peer = reported_peer
			end
			self:set_remove_dead_peer(kick_peer)
		end
	end
end
