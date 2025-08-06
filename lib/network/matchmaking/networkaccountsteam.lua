require("lib/network/matchmaking/NetworkAccount")
NetworkAccountSTEAM = NetworkAccountSTEAM or class(NetworkAccount)
NetworkAccountSTEAM.lb_diffs = {
	easy = "Easy",
	normal = "Normal",
	hard = "Hard",
	overkill = "Overkill"
}
NetworkAccountSTEAM.lb_levels = {
	bank = "First World Bank",
	heat_street = "Heat Street",
	bridge = "Green Bridge",
	apartment = "Panic Room",
	slaughter_house = "Slaughterhouse",
	diamond_heist = "Diamond Heist"
}

function NetworkAccountSTEAM:init()
	NetworkAccount.init(self)
	Steam:init()
	Steam:request_listener(NetworkAccountSTEAM._on_join_request, NetworkAccountSTEAM._on_server_request)
	Steam:error_listener(NetworkAccountSTEAM._on_disconnected, NetworkAccountSTEAM._on_ipc_fail, NetworkAccountSTEAM._on_connect_fail)
	Steam:overlay_listener(NetworkAccountSTEAM._on_open_overlay, NetworkAccountSTEAM._on_close_overlay)
	Steam:sa_handler():stats_store_callback(NetworkAccountSTEAM._on_stats_stored)
	Steam:sa_handler():init()
	print("[NetworkAccountSTEAM:init] Initializing LightFX...")
	self._has_alienware = LightFX:initialize()
	self._has_alienware = self._has_alienware and LightFX:has_lamps()
	if self._has_alienware then
		Global.mask_set = "alienware"
		LightFX:set_lamps(0, 255, 0, 255)
	end
	print("[NetworkAccountSTEAM:init] Initializing LightFX done")
	Steam:http_request("http://steamcommunity.com/gid/103582791432508229/memberslistxml/?xml=1", NetworkAccountSTEAM._on_dev_group_recieved)
	Steam:lb_handler():register_storage_done_callback(NetworkAccountSTEAM._on_leaderboard_stored)
	Steam:lb_handler():register_mappings_done_callback(NetworkAccountSTEAM._on_leaderboard_mapped)
end

function NetworkAccountSTEAM._on_dev_group_recieved(success, page)
	if success and string.find(page, "<steamID64>" .. Steam:userid() .. "</steamID64>") then
		managers.network.account._is_developer = true
		Global.mask_set = "developer"
	end
end

function NetworkAccountSTEAM:is_developer()
	return self._is_developer
end

function NetworkAccountSTEAM:has_alienware()
	return self._has_alienware
end

function NetworkAccountSTEAM._on_open_overlay()
	print("[NetworkAccountSTEAM:_on_open_overlay]")
	game_state_machine:_set_controller_enabled(false)
end

function NetworkAccountSTEAM._on_close_overlay()
	print("[NetworkAccountSTEAM:_on_close_overlay]")
	game_state_machine:_set_controller_enabled(true)
end

function NetworkAccountSTEAM:achievements_fetched()
	self._achievements_fetched = true
	self:_check_for_unawarded_achievements()
end

function NetworkAccountSTEAM:challenges_loaded()
	self._challenges_loaded = true
	self:_check_for_unawarded_achievements()
end

function NetworkAccountSTEAM:_check_for_unawarded_achievements()
	if not self._achievements_fetched or not self._challenges_loaded then
		return
	end
	print("[NetworkAccountSTEAM:_check_for_unawarded_achievements]")
	for _, challenge in ipairs(managers.challenges:get_completed()) do
		local achievement = managers.challenges:get_awarded_achievment(challenge.id)
		if achievement and not managers.achievment:get_info(achievement).awarded then
			print("[NetworkAccountSTEAM:_check_for_unawarded_achievements] Awarded unawarded achievements.")
			managers.achievment:award(achievement)
		end
	end
end

function NetworkAccountSTEAM._on_leaderboard_stored(status)
	print("[NetworkAccountSTEAM:_on_leaderboard_stored] Leaderboard stored, ", status, ".")
end

function NetworkAccountSTEAM._on_leaderboard_mapped()
	print("[NetworkAccountSTEAM:_on_leaderboard_stored] Leaderboard mapped.")
	Steam:lb_handler():request_storage()
end

function NetworkAccountSTEAM._on_stats_stored(status)
	print("[NetworkAccountSTEAM:_on_stats_stored] Statistics stored, ", status, ". Publishing leaderboard score to Steam!")
	local leaderboard_to_publish = managers.network.account._leaderboard_to_publish
	if not leaderboard_to_publish then
		return
	end
	local diff_id = leaderboard_to_publish[1]
	local lvl_id = leaderboard_to_publish[2]
	local diff_name = NetworkAccountSTEAM.lb_diffs[diff_id]
	local lvl_name = NetworkAccountSTEAM.lb_levels[lvl_id]
	Steam:lb_handler():register_mappings({
		[lvl_name .. ": " .. diff_name] = diff_id .. "_" .. lvl_id .. "_time"
	})
	managers.network.account._leaderboard_to_publish = nil
end

function NetworkAccountSTEAM:publish_statistics(stats)
	local handler = Steam:sa_handler()
	print("[NetworkAccountSTEAM:publish_statistics] Publishing statistics to Steam!")
	if not handler:initialized() then
		print("[NetworkAccountSTEAM:publish_statistics] Error, SA handler not initialized! Not sending stats.")
		return
	end
	if not managers.statistics:is_dropin() then
		self._leaderboard_to_publish = {
			Global.game_settings.difficulty,
			Global.level_data.level_id
		}
	end
	local err = false
	for key, stat in pairs(stats) do
		local res
		if stat.type == "int" then
			local val = handler:get_stat(key)
			if stat.method == "lowest" then
				if val > stat.value then
					res = handler:set_stat(key, stat.value)
				else
					res = true
				end
			elseif stat.method == "highest" then
				if val < stat.value then
					res = handler:set_stat(key, stat.value)
				else
					res = true
				end
			elseif stat.method == "set" then
				res = handler:set_stat(key, stat.value)
			elseif stat.value > 0 then
				res = handler:set_stat(key, val + stat.value)
			else
				res = true
			end
		elseif stat.type == "float" then
			if stat.value > 0 then
				local val = handler:get_stat_float(key)
				res = handler:set_stat_float(key, val + stat.value)
			else
				res = true
			end
		elseif stat.type == "avgrate" then
			res = handler:set_stat_float(key, stat.value, stat.hours)
		end
		if not res then
			Application:error("[NetworkAccountSTEAM:publish_statistics] Error, could not set stat " .. key)
			err = true
		end
	end
	handler:store_data()
end

function NetworkAccountSTEAM._on_disconnected(lobby_id, friend_id)
	print("[NetworkAccountSTEAM._on_disconnected]", lobby_id, friend_id)
	if Application:production_build() then
		Application:warn("Disconnected from Steam!! Please wait", 12)
	end
end

function NetworkAccountSTEAM._on_ipc_fail(lobby_id, friend_id)
	print("[NetworkAccountSTEAM._on_ipc_fail]")
end

function NetworkAccountSTEAM._on_join_request(lobby_id, friend_id)
	print("[NetworkAccountSTEAM._on_join_request]")
	if managers.network:session() and (managers.network:session():_local_peer_in_lobby() or managers.network:game()) then
		managers.menu:show_cant_join_from_game_dialog()
	else
		Global.game_settings.single_player = false
		managers.network.matchmake:join_server_with_check(lobby_id)
	end
end

function NetworkAccountSTEAM._on_server_request(ip, pw)
	print("[NetworkAccountSTEAM._on_server_request]")
end

function NetworkAccountSTEAM._on_connect_fail(ip, pw)
	print("[NetworkAccountSTEAM._on_connect_fail]")
end

function NetworkAccountSTEAM:signin_state()
	if self:local_signin_state() == true then
		return "signed in"
	end
	return "not signed in"
end

function NetworkAccountSTEAM:local_signin_state()
	return Steam:logged_on()
end

function NetworkAccountSTEAM:username_id()
	return Steam:username()
end

function NetworkAccountSTEAM:player_id()
	return Steam:userid()
end

function NetworkAccountSTEAM:is_connected()
	return true
end

function NetworkAccountSTEAM:lan_connection()
	return true
end
