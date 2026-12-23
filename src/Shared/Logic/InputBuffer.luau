--!strict
-- Buffer de entrada con ventana fija (0.15s) para encadenar M1, Dash, Block y Skills (puro para Lune).
local InputBuffer = {}

InputBuffer.BUFFER_WINDOW = 0.15

export type BufferedEntry = {
	action: string,
	payload: any,
	expiresAt: number,
}

export type Buffer = {
	pending: BufferedEntry?,
}

local function isFinite(value: number): boolean
	return typeof(value) == "number" and value == value and math.abs(value) < 1e9
end

function InputBuffer.new(): Buffer
	return { pending = nil }
end

function InputBuffer.push(buf: Buffer, action: string, payload: any, now: number): boolean
	if typeof(buf) ~= "table" or typeof(action) ~= "string" or #action == 0 then
		return false
	end
	if not isFinite(now) then
		return false
	end
	buf.pending = {
		action = action,
		payload = payload,
		expiresAt = now + InputBuffer.BUFFER_WINDOW,
	}
	return true
end

function InputBuffer.peek(buf: Buffer, now: number): BufferedEntry?
	if typeof(buf) ~= "table" or not isFinite(now) then
		return nil
	end
	local entry = buf.pending
	if not entry then
		return nil
	end
	if now > entry.expiresAt then
		buf.pending = nil
		return nil
	end
	return entry
end

function InputBuffer.consume(buf: Buffer, now: number): BufferedEntry?
	local entry = InputBuffer.peek(buf, now)
	if entry then
		buf.pending = nil
	end
	return entry
end

function InputBuffer.clear(buf: Buffer): ()
	if typeof(buf) == "table" then
		buf.pending = nil
	end
end

return table.freeze(InputBuffer)
