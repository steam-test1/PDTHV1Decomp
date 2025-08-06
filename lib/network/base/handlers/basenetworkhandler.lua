BaseNetworkHandler = BaseNetworkHandler or class()
BaseNetworkHandler._gamestate_filter = {
	any_ingame = {
		ingame_standard = true,
		ingame_mask_off = true,
		ingame_clean = true,
		ingame_bleed_out = true,
		ingame_fatal = true,
		ingame_arrested = true,
		ingame_electrified = true,
		ingame_incapacitated = true,
		ingame_waiting_for_players = true,
		ingame_waiting_for_respawn = true
	},
	any_ingame_playing = {
		ingame_standard = true,
		ingame_mask_off = true,
		ingame_clean = true,
		ingame_bleed_out = true,
		ingame_fatal = true,
		ingame_arrested = true,
		ingame_electrified = true,
		ingame_incapacitated = true,
		ingame_waiting_for_respawn = true
	},
	downed = {
		ingame_bleed_out = true,
		ingame_fatal = true,
		ingame_incapacitated = true
	},
	need_revive = {
		ingame_bleed_out = true,
		ingame_fatal = true,
		ingame_arrested = true,
		ingame_incapacitated = true
	},
	arrested = {ingame_arrested = true},
	game_over = {gameoverscreen = true},
	any_end_game = {gameoverscreen = true, victoryscreen = true},
	waiting_for_players = {ingame_waiting_for_players = true},
	waiting_for_respawn = {ingame_waiting_for_respawn = true},
	menu = {menu_main = true},
	player_slot = {
		menu_main = true,
		ingame_waiting_for_players = true,
		ingame_lobby_menu = true
	},
	lobby = {menu_main = true, ingame_lobby_menu = true}
}

function BaseNetworkHandler._verify_in_session()
	local session = managers.network:session()
	if not session then
		print("[BaseNetworkHandler._verify_in_session] Discarding message")
		Application:stack_dump()
	end
	return session
end

function BaseNetworkHandler._verify_in_server_session()
	local session = managers.network:session()
	session = session and session:is_host()
	if not session then
		print("[BaseNetworkHandler._verify_in_server_session] Discarding message")
		Application:stack_dump()
	end
	return session
end

function BaseNetworkHandler._verify_in_client_session()
	local session = managers.network:session()
	session = session and session:is_client()
	if not session then
		print("[BaseNetworkHandler._verify_in_client_session] Discarding message")
		Application:stack_dump()
	end
	return session
end

function BaseNetworkHandler._verify_sender(rpc)
	local session = managers.network:session()
	local peer
	if session then
		peer = session:peer_by_ip(rpc:ip_at_index(0))
		if peer then
			return peer
		end
	end
	print("[BaseNetworkHandler._verify_sender] Discarding message", session, peer)
	Application:stack_dump()
end

function BaseNetworkHandler._verify_character_and_sender(unit, rpc)
	return BaseNetworkHandler._verify_sender(rpc) and BaseNetworkHandler._verify_character(unit)
end

function BaseNetworkHandler._verify_character(unit)
	return alive(unit) and not unit:character_damage():dead()
end

function BaseNetworkHandler._verify_gamestate(acceptable_gamestates)
	local correct_state = acceptable_gamestates[game_state_machine:last_queued_state_name()]
	if correct_state then
		return true
	end
	print("[BaseNetworkHandler._verify_gamestate] Discarding message. current state:", game_state_machine:last_queued_state_name(), "acceptable:", inspect(acceptable_gamestates))
	Application:stack_dump()
end
