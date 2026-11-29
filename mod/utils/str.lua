local str = {}

function str.trim(s)
	return (s:gsub('^%s*(.-)%s*$', '%1'))
end

function str.rtrim(s)
	return (s:gsub('^(.-)%s*$', '%1'))
end

function str.ucfirst(s)
    return (s:gsub('^%l', string.upper))
end

function str.with(s, prefix, suffix)
	if prefix and not s:find('^' .. prefix) then
		s = prefix .. s
	end
	
	if suffix and not s:find(suffix .. '$') then
		s = s .. suffix
	end

	return s
end

function str.without(s, prefix, suffix)
	if prefix then
		s = s:gsub('^' .. prefix, '')
	end

	if suffix then
		s = s:gsub(suffix .. '$', '')
	end

	return s
end

function str.isempty(s)
	return s == nil or s == ''
end

function str.nonempty(...)
	for i = 1, select('#', ...) do
		local s = select(i, ...)
		if s ~= nil and s ~= '' then
			return s
		end
	end

	return nil
end

-- Upper case for ASCII and Cyrillic in UTF-8 (string.upper only handles ASCII)
function str.upper(s)
	s = s:upper()

	if not s:find('[\208\209]') then
		return s
	end

	s = s:gsub('\208([\176-\191])', function(c) return '\208' .. string.char(c:byte() - 32) end) -- а-п
	s = s:gsub('\209([\128-\143])', function(c) return '\208' .. string.char(c:byte() + 32) end) -- р-я
	s = s:gsub('\209([\144-\159])', function(c) return '\208' .. string.char(c:byte() - 16) end) -- ѐ-џ (ё)
	return s
end

-- Number of characters in UTF-8 string
function str.ulen(s)
	local _, count = s:gsub('[^\128-\191]', '')
	return count
end

-- Substring by characters in UTF-8 string
function str.usub(s, first, last)
	local result = {}
	local index = 0

	for char in s:gmatch('[^\128-\191][\128-\191]*') do
		index = index + 1

		if index >= first and (not last or index <= last) then
			table.insert(result, char)
		end
	end

	return table.concat(result)
end

function str.limit(s, limit)
	return str.ulen(s) > limit and str.rtrim(str.usub(s, 1, limit)) or s
end

function str.ellipsis(s, limit, ending)
	if not ending then
		ending = '...'
	end

	if str.ulen(s) - ending:len() <= limit then
		return s
	end

	return str.rtrim(str.usub(s, 1, limit)) .. ending
end

--function str.padnul(s, len)
--	return s .. string.rep('\0', len - s:len())
--end

--function str.stripnul(s)
--	return (string.gsub(s, '\0.+$', ''))
--end

return str