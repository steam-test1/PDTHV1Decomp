NetworkPacketQueue = NetworkPacketQueue or class()

function NetworkPacketQueue:init()
	self._queue = {}
	self._sending = false
	self._id = 1
	self._send_id = 1
	self._paused = nil
	self._peer_paused = nil
	self._cb_id = nil
end

function NetworkPacketQueue:save()
	return {
		self._id,
		self._send_id,
		self._paused,
		self._peer_paused
	}
end

function NetworkPacketQueue:load(data)
	self._id = data[1]
	self._send_id = data[2]
	self._paused = data[3]
	self._peer_paused = data[4]
end

function NetworkPacketQueue:id()
	return self._id
end

function NetworkPacketQueue:send_id()
	return self._send_id
end

function NetworkPacketQueue:sending()
	return self._sending
end

function NetworkPacketQueue:id_ok()
	if self._id == 32 then
		self._id = 1
	else
		self._id = self._id + 1
	end
end

function NetworkPacketQueue:get_host_data()
	local data = {}
	for k, v in pairs(self._queue) do
		if v[3] then
			table.insert(data, v)
		end
	end
	return data
end

function NetworkPacketQueue:pause()
	self._peer_paused = true
end

function NetworkPacketQueue:unpause()
	self._peer_paused = nil
	self._paused = nil
end

function NetworkPacketQueue:add(func, data, host, arb)
	table.insert(self._queue, {
		func,
		data,
		host,
		arb
	})
end

function NetworkPacketQueue:send(rpc, forwarded, id)
	if #self._queue > 0 and not self._sending and not self._paused then
		self._sending = true
		if not self._cb_id then
			self._cb_id = managers.network:add_network_callback(callback(self, self, "cb_send_batch_ok"), callback(self, self, "cb_send_batch_fail"))
		else
			managers.network:edit_network_callback(self._cb_id, callback(self, self, "cb_send_batch_ok"), callback(self, self, "cb_send_batch_fail"))
		end
		if self._queue[1][4] then
			rpc:message_arb_req_ack(self._send_id, managers.network:session():id(), self._cb_id, self._queue[1][4])
		else
			rpc:message_req_ack(self._send_id, managers.network:session():id(), self._cb_id)
		end
		local func = rpc[self._queue[1][1]]
		func(rpc, unpack(self._queue[1][2]))
	end
end

function NetworkPacketQueue:cb_send_batch_ok()
	table.remove(self._queue, 1)
	if self._send_id == 32 then
		self._send_id = 1
	else
		self._send_id = self._send_id + 1
	end
	self._cb_id = nil
	self._sending = false
end

function NetworkPacketQueue:cb_send_batch_fail()
	self._sending = false
	if self._peer_paused then
		self._paused = true
		managers.network:queue_edit_network_callback(self._cb_id, callback(self, self, "cb_send_batch_ok"), callback(self, self, "cb_send_batch_fail"))
	else
		cat_print("multiplayer_base", "Packet batch " .. self._send_id .. " send fail")
	end
end
