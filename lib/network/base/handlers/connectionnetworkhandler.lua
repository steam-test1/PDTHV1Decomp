ConnectionNetworkHandler = ConnectionNetworkHandler or class(BaseNetworkHandler)

function ConnectionNetworkHandler:server_up(sender)
	if not self._verify_in_session() or Application:editor() then
		return
	end
	managers.network:session():on_server_up_received(sender)
end

function ConnectionNetworkHandler:request_host_discover_reply(sender)
	if not self._verify_in_server_session() then
		return
	end
	managers.network:on_discover_host_received(sender)
end

function ConnectionNetworkHandler:discover_host(sender)
	if not self._verify_in_server_session() or Application:editor() then
		return
	end
	managers.network:on_discover_host_received(sender)
end

function ConnectionNetworkHandler:discover_host_reply(sender_name, level_id, level_name, my_ip, state, difficulty, sender)
	if not self._verify_in_client_session() then
		return
	end
	if level_name == "" then
		level_name = tweak_data.levels:get_world_name_from_index(level_id)
		if not level_name then
			cat_print("multiplayer_base", "[ConnectionNetworkHandler:discover_host_reply] Ignoring host", sender_name, ". I do not have this level in my revision.")
			return
		end
	end
	managers.network:on_discover_host_reply(sender, sender_name, level_name, my_ip, state, difficulty)
end

function ConnectionNetworkHandler:request_join(peer_name, my_ip, mask_set, sender)
	if not self._verify_in_server_session() then
		return
	end
	managers.network:session():on_join_request_received(peer_name, my_ip, mask_set, sender)
end

function ConnectionNetworkHandler:join_request_reply(reply_id, my_peer_id, level_index, difficulty_index, state, mask_set, sender)
	print(" 1 ConnectionNetworkHandler:join_request_reply", my_peer_id)
	if not self._verify_in_client_session() then
		return
	end
	print(" 2 ConnectionNetworkHandler:join_request_reply")
	managers.network:session():on_join_request_reply(reply_id, my_peer_id, level_index, difficulty_index, state, mask_set, sender)
end

function ConnectionNetworkHandler:peer_handshake(name, peer_id, ip, in_lobby, loading, synched, character, slot, mask_set)
	print(" 1 ConnectionNetworkHandler:peer_handshake", name, peer_id, ip, in_lobby, loading, synched, character, slot, mask_set)
	if not self._verify_in_client_session() then
		return
	end
	print(" 2 ConnectionNetworkHandler:peer_handshake")
	managers.network:session():peer_handshake(name, peer_id, ip, in_lobby, loading, synched, character, slot, mask_set)
end

function ConnectionNetworkHandler:connection_established(name, sender)
	print("ConnectionNetworkHandler:connection_established", name)
	if not self._verify_in_client_session() then
		return
	end
	managers.network:session():on_connection_established(name, sender:ip_at_index(0))
end

function ConnectionNetworkHandler:confirmation_reply(clbk_id, sender)
	print("ConnectionNetworkHandler:confirmation_reply", self._verify_in_session())
	if not self._verify_in_session() then
		return
	end
	managers.network:session():on_confirmation_received(sender, clbk_id)
end

function ConnectionNetworkHandler:confirmation_request(clbk_id, sender)
	print("RECIEVED A confirmation_request.. replying")
	sender:confirmation_reply(clbk_id)
end

function ConnectionNetworkHandler:remove_dead_peer(peer_id, sender)
	print("[ConnectionNetworkHandler:remove_dead_peer]", peer_id, sender:ip_at_index(0))
	if not self._verify_sender(sender) then
		return
	end
	local peer = managers.network:session():peer(peer_id)
	if not peer then
		print("[ConnectionNetworkHandler:remove_dead_peer] unknown peer", peer_id)
		return
	end
	managers.network:session():on_remove_dead_peer(peer, peer_id)
end

function ConnectionNetworkHandler:kick_peer(peer_id, sender)
	if not self._verify_sender(sender) then
		return
	end
	local peer = managers.network:session():peer(peer_id)
	if not peer then
		print("[ConnectionNetworkHandler:kick_peer] unknown peer", peer_id)
		return
	end
	managers.network:session():on_peer_kicked(peer, peer_id)
end

function ConnectionNetworkHandler:set_loading_state(peer_id, state, sender)
	print("[ConnectionNetworkHandler:set_loading_state]", peer_id, state, sender:ip_at_index(0))
	print("[ConnectionNetworkHandler:set_loading_state]", peer_id, state, sender:ip_at_index(0))
	local sender_peer = self._verify_sender(sender)
	if not sender_peer then
		print("sender not verified")
		print("sender not verified")
		return
	end
	local loading_peer = managers.network:session():peer(peer_id)
	if not loading_peer then
		print("[ConnectionNetworkHandler:set_loading_state] loading peer does not exist", peer_id)
		return
	end
	managers.network:session():set_peer_loading_state(loading_peer, state)
end

function ConnectionNetworkHandler:set_character(character, sender)
	local peer = self._verify_sender(sender)
	if peer then
		peer:set_character(character)
	end
end

function ConnectionNetworkHandler:set_peer_synched(id, sender)
	if not self._verify_sender(sender) then
		return
	end
	managers.network:session():on_peer_synched(id)
end

function ConnectionNetworkHandler:set_dropin(char_name)
	if game_state_machine:current_state().set_dropin then
		game_state_machine:current_state():set_dropin(char_name)
	end
end

function ConnectionNetworkHandler:spawn_dead()
	local player = managers.player:player_unit()
	print("[ConnectionNetworkHandler:spawn_dead] Kill me")
	if not alive(player) then
		return
	end
	print("[ConnectionNetworkHandler:spawn_dead] Killing")
	player:base():set_enabled(false)
	game_state_machine:change_state_by_name("ingame_waiting_for_respawn")
	player:character_damage():set_invulnerable(true)
	player:base():_unregister()
	player:base():set_slot(player, 0)
end

function ConnectionNetworkHandler:ok_to_load_level(sender)
	print("ConnectionNetworkHandler:ok_to_load_level")
	if not self._verify_sender(sender) then
		return
	end
	managers.network:session():ok_to_load_level()
end

function ConnectionNetworkHandler:set_peer_left(peer_id, sender)
	if not self._verify_sender(sender) then
		return
	end
	local peer = managers.network:session():peer(peer_id)
	if not peer then
		print("[ConnectionNetworkHandler:set_peer_left] unknown peer", peer_id)
		return
	end
	managers.network:session():on_peer_left(peer, peer_id)
end

function ConnectionNetworkHandler:enter_ingame_lobby_menu(sender)
	if not self._verify_sender(sender) then
		return
	end
	game_state_machine:change_state_by_name("ingame_lobby_menu")
end

function ConnectionNetworkHandler:entered_lobby_confirmation(peer_id)
	managers.network:session():on_entered_lobby_confirmation(peer_id)
end

function ConnectionNetworkHandler:set_peer_entered_lobby(peer_id)
	if not self._verify_in_client_session() then
		return
	end
	local new_peer = managers.network:session():peer(peer_id)
	if not new_peer then
		print("[ConnectionNetworkHandler:set_peer_entered_lobby] unknown peer", peer_id)
		return
	end
	print("RECIEVED ENTERED LOBBY ABOUT", peer_id)
	new_peer:set_in_lobby(true)
end

function ConnectionNetworkHandler:lobby_sync_update_level_id(level_id_index)
	local level_id = tweak_data.levels:get_level_name_from_index(level_id_index)
	local lobby_menu = managers.menu:get_menu("lobby_menu")
	if lobby_menu and lobby_menu.renderer:is_open() then
		lobby_menu.renderer:sync_update_level_id(level_id)
	end
	local kit_menu = managers.menu:get_menu("kit_menu")
	if kit_menu and kit_menu.renderer:is_open() then
		kit_menu.renderer:sync_update_level_id(level_id)
	end
end

function ConnectionNetworkHandler:lobby_sync_update_difficulty(difficulty)
	local lobby_menu = managers.menu:get_menu("lobby_menu")
	if lobby_menu and lobby_menu.renderer:is_open() then
		lobby_menu.renderer:sync_update_difficulty(difficulty)
	end
	local kit_menu = managers.menu:get_menu("kit_menu")
	if kit_menu and kit_menu.renderer:is_open() then
		kit_menu.renderer:sync_update_difficulty(difficulty)
	end
end

function ConnectionNetworkHandler:request_lobby_slot(sender)
	local peer = self._verify_sender(sender)
	print("ConnectionNetworkHandler:request_lobby_slot", peer)
	if not peer then
		return
	end
	local slot = managers.network:game():on_peer_request_lobby_slot(peer)
	sender:request_lobby_slot_reply(slot)
end

function ConnectionNetworkHandler:request_lobby_slot_reply(slot)
	local lobby_menu = managers.menu:get_menu("lobby_menu")
	if lobby_menu and lobby_menu.renderer:is_open() then
		lobby_menu.renderer:on_request_lobby_slot_reply(slot)
	end
	local kit_menu = managers.menu:get_menu("kit_menu")
	if kit_menu and kit_menu.renderer:is_open() then
		kit_menu.renderer:on_request_lobby_slot_reply(slot)
	end
end

function ConnectionNetworkHandler:lobby_info(peer_id, slot, level, character, ass_progress, sha_progress, sup_progress, sender)
	print("ConnectionNetworkHandler:lobby_info", peer_id, slot, level)
	local peer = self._verify_sender(sender)
	print("  IS THIS AN OK PEER?", peer and peer:id())
	if peer then
		peer:set_slot(slot)
		local progress = {
			ass_progress,
			sha_progress,
			sup_progress
		}
		local lobby_menu = managers.menu:get_menu("lobby_menu")
		if lobby_menu and lobby_menu.renderer:is_open() then
			lobby_menu.renderer:_set_player_slot(slot, {
				name = peer:name(),
				peer_id = peer:id(),
				level = level,
				character = character,
				progress = progress
			})
		end
		local kit_menu = managers.menu:get_menu("kit_menu")
		if kit_menu and kit_menu.renderer:is_open() then
			kit_menu.renderer:_set_player_slot(slot, {
				name = peer:name(),
				peer_id = peer:id(),
				level = level,
				character = character,
				progress = progress
			})
		end
	end
end

function ConnectionNetworkHandler:sync_chat_message(message, sender)
	local peer = self._verify_sender(sender)
	if not peer then
		return
	end
	print("sync_chat_message peer", peer, peer:id())
	managers.menu:relay_chat_message(message, peer:id())
end

function ConnectionNetworkHandler:request_character(peer_id, character, sender)
	if not self._verify_sender(sender) then
		return
	end
	managers.network:game():on_peer_request_character(peer_id, character)
end

function ConnectionNetworkHandler:request_character_response(peer_id, character, sender)
	if not self._verify_sender(sender) then
		return
	end
	local peer = managers.network:session():peer(peer_id)
	if not peer then
		return
	end
	peer:set_character(character)
	if peer:slot() == 0 then
		print("DO NOT TRY TO CHANGE CHARACTER FOR PLAYER WITH SLOT 0")
		return
	end
	local lobby_menu = managers.menu:get_menu("lobby_menu")
	if lobby_menu and lobby_menu.renderer:is_open() then
		lobby_menu.renderer:set_character(peer:slot(), character)
	end
	local kit_menu = managers.menu:get_menu("kit_menu")
	if kit_menu and kit_menu.renderer:is_open() then
		kit_menu.renderer:set_character(peer:slot(), character)
	end
end

function ConnectionNetworkHandler:client_died(peer_id, sender)
	local peer = self._verify_sender(sender)
	if not peer or peer:id() ~= peer_id then
		return
	end
	if not self._verify_gamestate(self._gamestate_filter.any_ingame) then
		return
	end
	managers.groupai:state():on_player_criminal_death(peer_id)
end

function ConnectionNetworkHandler:begin_trade()
	if not self._verify_gamestate(self._gamestate_filter.waiting_for_respawn) then
		return
	end
	game_state_machine:current_state():begin_trade()
end

function ConnectionNetworkHandler:cancel_trade()
	if not self._verify_gamestate(self._gamestate_filter.waiting_for_respawn) then
		return
	end
	game_state_machine:current_state():cancel_trade()
end

function ConnectionNetworkHandler:finish_trade()
	if not self._verify_gamestate(self._gamestate_filter.waiting_for_respawn) then
		return
	end
	game_state_machine:current_state():finish_trade()
end

function ConnectionNetworkHandler:request_spawn_member(peer_id)
	if not self._verify_gamestate(self._gamestate_filter.any_ingame) then
		return
	end
	IngameWaitingForRespawnState.request_player_spawn(peer_id)
end

function ConnectionNetworkHandler:hostage_trade_dialog(i)
	if not self._verify_gamestate(self._gamestate_filter.any_ingame) then
		return
	end
	managers.trade:sync_hostage_trade_dialog(i)
end

function ConnectionNetworkHandler:warn_about_civilian_free(i)
	if not self._verify_gamestate(self._gamestate_filter.any_ingame) then
		return
	end
	managers.groupai:state():sync_warn_about_civilian_free(i)
end

function ConnectionNetworkHandler:keep_alive()
end

function ConnectionNetworkHandler:request_drop_in_pause(peer_id, nickname, state)
	if not self._verify_gamestate(self._gamestate_filter.any_ingame) then
		return
	end
	managers.network:game():on_drop_in_pause_request_received(peer_id, nickname, state)
end

function ConnectionNetworkHandler:drop_in_pause_confirmation(dropin_peer_id, sender)
	if not self._verify_gamestate(self._gamestate_filter.any_ingame) then
		return
	end
	local sender_peer = self._verify_sender(sender)
	if not sender_peer then
		return
	end
	managers.network:session():on_drop_in_pause_confirmation_received(dropin_peer_id, sender_peer)
end

function ConnectionNetworkHandler:confirmation_set_loading_received()
	if not self._verify_gamestate(self._gamestate_filter.lobby) then
		return
	end
	if not self._verify_in_client_session() then
		return
	end
	managers.network:session():on_confirmation_set_loading_received()
end

function ConnectionNetworkHandler:report_dead_connection(other_peer_id, sender)
	local sender_peer = self._verify_sender(sender)
	if not sender_peer then
		return
	end
	managers.network:session():on_dead_connection_reported(sender_peer:id(), other_peer_id)
end

function ConnectionNetworkHandler:sanity_check_network_status(sender)
	if not self._verify_in_server_session() then
		sender:sanity_check_network_status_reply(false)
		return
	end
	local sender_peer = self._verify_sender(sender)
	if not sender_peer then
		sender:sanity_check_network_status_reply(false)
		return
	end
	sender:sanity_check_network_status_reply(true)
end

function ConnectionNetworkHandler:sanity_check_network_status_reply(status, sender)
	if not self._verify_in_client_session() then
		return
	end
	local sender_peer = self._verify_sender(sender)
	if not sender_peer then
		return
	end
	local session = managers.network:session()
	if sender_peer ~= session:server_peer() then
		return
	end
	if not status then
		print("[ConnectionNetworkHandler:sanity_check_network_status_reply] negative status")
		managers.network:session():on_peer_lost(sender_peer, sender_peer:id())
	end
end
