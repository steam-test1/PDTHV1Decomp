local ids_lod = Idstring("lod")
local ids_lod1 = Idstring("lod1")
local ids_ik_aim = Idstring("ik_aim")
HuskCivilianBase = HuskCivilianBase or class(HuskCopBase)

function HuskCivilianBase:post_init()
	self._ext_movement = self._unit:movement()
	self:set_anim_lod(1)
	self._lod_stage = 1
	self._allow_invisible = true
	local spawn_state = self._spawn_state or "civilian/idle/group_1/blend_1/1"
	self._ext_movement:play_state(spawn_state)
	self._ext_movement:post_init()
	managers.enemy:register_civilian(self._unit)
end

function HuskCivilianBase:default_weapon_name()
end

function HuskCivilianBase:set_visibility_state(stage)
	local state = stage and true
	if not state and not self._allow_invisible then
		state = true
		stage = 1
	end
	if self._visibility_state ~= state then
		local unit = self._unit
		unit:set_visible(state)
		unit:set_animatable_enabled(ids_lod, state)
		unit:set_animatable_enabled(ids_ik_aim, state)
		self._visibility_state = state
	end
	if state then
		self:set_anim_lod(stage)
		if stage == 1 then
			self._unit:set_animatable_enabled(ids_lod1, true)
		elseif self._lod_stage == 1 then
			self._unit:set_animatable_enabled(ids_lod1, false)
		end
	end
	self._lod_stage = stage
	self:chk_freeze_anims()
end
