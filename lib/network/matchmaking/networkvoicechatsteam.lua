NetworkVoiceChatSTEAM = NetworkVoiceChatSTEAM or class()

function NetworkVoiceChatSTEAM:init()
	self.handler = Steam:voip_handler()
	self._enabled = false
end

function NetworkVoiceChatSTEAM:set_volume(volume)
	self.handler:set_out_volume(volume)
end

function NetworkVoiceChatSTEAM:open()
	if not self._enabled then
		self.handler:open()
		self._enabled = true
	end
end

function NetworkVoiceChatSTEAM:destroy_voice(disconnected)
	if self._enabled then
		self.handler:close()
		self._enabled = false
	end
end

function NetworkVoiceChatSTEAM:_load_globals()
	if Global.steam and Global.steam.voip then
		self.handler = Global.steam.voip.handler
		Global.steam.voip = nil
	end
end

function NetworkVoiceChatSTEAM:_save_globals()
	if not Global.steam then
		Global.steam = {}
	end
	Global.steam.voip = {}
	Global.steam.voip.handler = self.handler
end

function NetworkVoiceChatSTEAM:update()
	self.handler:update()
end

function NetworkVoiceChatSTEAM:on_member_added(peer)
	if peer:rpc() and peer:rpc():ip_at_index(0) ~= Network:self():ip_at_index(0) then
		self.handler:add_receiver(peer:id(), peer:rpc())
	end
end

function NetworkVoiceChatSTEAM:on_member_removed(peer)
	self.handler:remove_receiver(peer:id())
end
