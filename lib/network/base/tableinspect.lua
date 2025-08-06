function tableinspect(t, name)
	if type(t) ~= "table" then
		cat_print("debug", "Value is not a table, its a", type(t), "(", t, ")")
		
		return
	end
	name = name or ""
	cat_print("debug", "TableInspect : " .. tostring(t) .. " (" .. name .. ")")
	local ignores = {}
	table.insert(ignores, t)
	local values = tableinspect_child(t, 4, 4, ignores)
	cat_print("debug", "Number of values:", values)
end

function tableinspect_child(t, spaces, inc, ignores)
	local s = ""
	for i = 1, spaces - 1 do
		if math.mod(spaces - i, inc) == 0 then
			s = s .. "|"
		else
			s = s .. "-"
		end
	end
	s = s .. ">"
	local values = 0
	for k, v in pairs(t) do
		if type(v) ~= "table" then
			cat_print("debug", s .. "[" .. tostring(k) .. "] " .. tostring(v), "(Type:", type(v) .. ")")
			values = values + 1
		end
	end
	for k, v in pairs(t) do
		if type(v) == "table" then
			local found = false
			for xx, yy in pairs(ignores) do
				if yy == v then
					found = true
				end
			end
			if found == true then
				cat_print("debug", s .. "[" .. tostring(k) .. "] " .. tostring(v) .. ": | Already parsed..")
			else
				table.insert(ignores, v)
				cat_print("debug", s .. "[" .. tostring(k) .. "] " .. tostring(v) .. ":")
				values = values + tableinspect_child(v, spaces + inc, inc, ignores)
			end
			values = values + 1
		end
	end
	return values
end
