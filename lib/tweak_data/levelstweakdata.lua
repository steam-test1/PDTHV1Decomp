LevelsTweakData = LevelsTweakData or class()

function LevelsTweakData:init()
	self.sony_tutorial1 = {}
	self.sony_tutorial1.name_id = "debug_sony_level1"
	self.sony_tutorial1.description_id = "debug_sony_level1_description"
	self.sony_tutorial1.briefing_id = "debug_sony_level1_description"
	self.sony_tutorial1.ticker_id = "debug_sony_level1_ticker"
	self.sony_tutorial1.world_name = "sonybootcamp"
	self.sony_tutorial1.music = "bank"
	self.sony_tutorial1.package = "packages/level_debug"
	self.sony_tutorial2 = {}
	self.sony_tutorial2.name_id = "debug_sony_level2"
	self.sony_tutorial2.description_id = "debug_sony_level2_description"
	self.sony_tutorial2.briefing_id = "debug_sony_level2_description"
	self.sony_tutorial2.ticker_id = "debug_sony_level2_ticker"
	self.sony_tutorial2.world_name = "sony_bootcamp_arena"
	self.sony_tutorial2.music = "bank"
	self.sony_tutorial2.package = "packages/level_debug"
	self.wfv = {}
	self.wfv.name_id = "debug_alley_wfv"
	self.wfv.world_name = "alleys"
	self.wfv.briefing_id = "debug_alley_wfv_briefing"
	self.wfv.ticker_id = "debug_alley_wfv_ticker"
	self.wfv.loading_image = "guis/textures/level_wfv"
	self.wfv.movie = "movies/level_wfv"
	self.wfv.equipment = {"drill"}
	self.wfv.package = "packages/level_wfv"
	self.bank = {}
	self.bank.name_id = "debug_bank"
	self.bank.description_id = "debug_bank_description"
	self.bank.briefing_id = "debug_bank_briefing"
	self.bank.ticker_id = "debug_bank_ticker"
	self.bank.loading_image = "guis/textures/level_bank"
	self.bank.movie = "movies/level_bank"
	self.bank.world_name = "bank"
	self.bank.intro_event = "Play_1wb_ban_01x_any"
	self.bank.intro_cues = {
		"intro_bank01",
		"intro_bank02",
		"intro_bank03",
		"intro_bank04"
	}
	self.bank.intro_text_id = "intro_bank"
	self.bank.music = "bank"
	self.bank.package = "packages/level_bank"
	self.bank.megaphone_pos = Vector3(-6202, 32, 88)
	self.bank.cube = "cube_apply_bank"
	self.bank_trial = {}
	self.bank_trial.name_id = "debug_bank"
	self.bank_trial.description_id = "debug_bank_description"
	self.bank_trial.briefing_id = "debug_bank_briefing"
	self.bank_trial.ticker_id = "debug_bank_ticker"
	self.bank_trial.loading_image = "guis/textures/level_bank"
	self.bank_trial.movie = "movies/level_bank"
	self.bank_trial.world_name = "bank_trial"
	self.bank_trial.intro_event = "Play_1wb_ban_01x_any"
	self.bank_trial.intro_cues = {
		"intro_bank01",
		"intro_bank02",
		"intro_bank03",
		"intro_bank04"
	}
	self.bank_trial.intro_text_id = "intro_bank"
	self.bank_trial.music = "bank"
	self.bank_trial.package = "packages/level_bank"
	self.bank_trial.megaphone_pos = Vector3(-6202, 32, 88)
	self.bank_trial.cube = "cube_apply_bank"
	self.heat_street = {}
	self.heat_street.name_id = "debug_street"
	self.heat_street.description_id = "debug_street_description"
	self.heat_street.ticker_id = "debug_heat_street_ticker"
	self.heat_street.world_name = "street"
	self.heat_street.intro_event = "str_blackscreen"
	self.heat_street.intro_cues = {
		"intro_street01",
		"intro_street02",
		"intro_street03",
		"intro_street04",
		"intro_street05"
	}
	self.heat_street.intro_text_id = "intro_street"
	self.heat_street.music = "str"
	self.heat_street.briefing_id = "debug_street_briefing"
	self.heat_street.loading_image = "guis/textures/level_street"
	self.heat_street.movie = "movies/level_street"
	self.heat_street.package = "packages/level_street"
	self.heat_street.cube = "cube_apply_street"
	self.bridge = {}
	self.bridge.name_id = "debug_bridge"
	self.bridge.world_name = "bridge"
	self.bridge.intro_event = "bri_blackscreen"
	self.bridge.intro_cues = {
		"intro_bridge01",
		"intro_bridge02"
	}
	self.bridge.intro_text_id = "intro_bridge"
	self.bridge.briefing_id = "debug_bridge_briefing"
	self.bridge.ticker_id = "debug_bridge_ticker"
	self.bridge.loading_image = "guis/textures/level_bridge"
	self.bridge.movie = "movies/level_bridge"
	self.bridge.package = "packages/level_bridge"
	self.bridge.equipment = {"saw"}
	self.bridge.music = "bri"
	self.bridge.flashlights_on = true
	self.bridge.player_raincoats_on = true
	self.bridge.environment_effects = {
		"rain",
		"raindrop_screen",
		"lightning"
	}
	self.bridge.cube = "cube_apply_bridge"
	self.apartment = {}
	self.apartment.name_id = "debug_apartment"
	self.apartment.world_name = SystemInfo:platform() == Idstring("PS3") and "apartment" or "apartment"
	self.apartment.briefing_id = "debug_apartment_briefing"
	self.apartment.ticker_id = "debug_apartment_ticker"
	self.apartment.loading_image = "guis/textures/level_apartment"
	self.apartment.movie = "movies/level_apartment"
	self.apartment.equipment = {"saw"}
	self.apartment.intro_event = "Play_apa_rbx_00x_any"
	self.apartment.intro_cues = {
		"intro_apartment01",
		"intro_apartment02",
		"intro_apartment03",
		"intro_apartment04"
	}
	self.apartment.intro_text_id = "intro_apartment"
	self.apartment.music = "apa"
	self.apartment.package = "packages/level_apartment"
	self.apartment.megaphone_pos = Vector3(-444, -1502, 206)
	self.apartment.cube = "cube_apply_apartment"
	self.diamond_heist = {}
	self.diamond_heist.name_id = "debug_diamond_heist"
	self.diamond_heist.world_name = "diamondheist"
	self.diamond_heist.intro_event = "dim_blackscreen"
	self.diamond_heist.intro_cues = {
		"intro_diamondheist01",
		"intro_diamondheist02",
		"intro_diamondheist03"
	}
	self.diamond_heist.intro_text_id = "intro_diamondheist"
	self.diamond_heist.music = "dia"
	self.diamond_heist.briefing_id = "debug_diamond_heist_briefing"
	self.diamond_heist.ticker_id = "debug_diamond_heist_ticker"
	self.diamond_heist.loading_image = "guis/textures/level_diamond_heist"
	self.diamond_heist.movie = "movies/level_diamond_heist"
	self.diamond_heist.package = "packages/level_diamond_heist"
	self.diamond_heist.player_catsuits_on = true
	self.diamond_heist.cube = "cube_apply_diamond"
	self.slaughter_house = {}
	self.slaughter_house.name_id = "debug_slaughter_house"
	self.slaughter_house.world_name = "slaughterhouse"
	self.slaughter_house.intro_event = "slh_blackscreen"
	self.slaughter_house.intro_cues = {
		"intro_slaughterhouse01",
		"intro_slaughterhouse03",
		"intro_slaughterhouse05"
	}
	self.slaughter_house.intro_text_id = "intro_slaughterhouse"
	self.slaughter_house.briefing_id = "debug_slaughter_house_briefing"
	self.slaughter_house.ticker_id = "debug_slaughter_house_ticker"
	self.slaughter_house.loading_image = "guis/textures/level_early_birds"
	self.slaughter_house.movie = "movies/level_slaughter_house"
	self.slaughter_house.package = "packages/level_slaughterhouse"
	self.slaughter_house.equipment = {"drill"}
	self.slaughter_house.music = "sla"
	self.slaughter_house.player_catsuits_on = true
	self.slaughter_house.cube = "cube_apply_slaughter"
	self.departing = {}
	self.departing.name_id = "debug_departing"
	self.departing.world_name = "diamond2"
	self.departing.briefing_id = "debug_departing_briefing"
	self.departing.ticker_id = "debug_departing_ticker"
	self.departing.loading_image = "guis/textures/level_departing"
	self.departing.movie = "movies/level_departing"
	self.departing.package = "packages/level_departing"
	self.alaska = {}
	self.alaska.name_id = "debug_alaska"
	self.alaska.world_name = "warehouse"
	self.alaska.briefing_id = "debug_alaska_briefing"
	self.alaska.ticker_id = "debug_alaska_ticker"
	self.alaska.loading_image = "guis/textures/level_alaska"
	self.alaska.movie = "movies/level_alaska"
	self.alaska.package = "packages/level_alaska"
	self.yacht = {}
	self.yacht.name_id = "debug_yacht"
	self.yacht.world_name = "yacht_mod"
	self.yacht.briefing_id = "debug_yacht_briefing"
	self.yacht.ticker_id = "debug_yacht_ticker"
	self.yacht.loading_image = "guis/textures/level_yacht"
	self.yacht.movie = "movies/level_yacht"
	self.yacht.package = "packages/level_yacht"
	self._level_index = {
		"wfv",
		"bank",
		"heat_street",
		"bridge",
		"apartment",
		"slaughter_house",
		"departing",
		"alaska",
		"diamond_heist",
		"bank_trial",
		"yacht",
		"sony_tutorial1",
		"sony_tutorial2"
	}
end

function LevelsTweakData:get_level_index()
	return self._level_index
end

function LevelsTweakData:get_world_name_from_index(index)
	if not self._level_index[index] then
		return
	end
	return self[self._level_index[index]].world_name
end

function LevelsTweakData:get_level_name_from_index(index)
	return self._level_index[index]
end

function LevelsTweakData:get_index_from_world_name(world_name)
	for index, entry_name in ipairs(self._level_index) do
		if world_name == self[entry_name].world_name then
			return index
		end
	end
end

function LevelsTweakData:get_index_from_level_id(level_id)
	for index, entry_name in ipairs(self._level_index) do
		if entry_name == level_id then
			return index
		end
	end
end

function LevelsTweakData:get_level_name_from_world_name(world_name)
	for _, entry_name in ipairs(self._level_index) do
		if world_name == self[entry_name].world_name then
			return entry_name
		end
	end
end

function LevelsTweakData:get_localized_level_name_from_world_name(world_name)
	for _, entry_name in ipairs(self._level_index) do
		if world_name == self[entry_name].world_name then
			return managers.localization:text(self[entry_name].name_id)
		end
	end
end

function LevelsTweakData:get_localized_level_name_from_level_id(level_id)
	for _, entry_name in ipairs(self._level_index) do
		if level_id == entry_name then
			return managers.localization:text(self[entry_name].name_id)
		end
	end
end

function LevelsTweakData:get_music_event(stage)
	local level_data = Global.level_data.level_id and tweak_data.levels[Global.level_data.level_id]
	local music_id = level_data and level_data.music or "default"
	return tweak_data.music[music_id][stage]
end
