local luv = require"luv"
local lgi = require"lgi"
local GLib = lgi.GLib
local Glds = lgi.Glds

local Methods = Glds.SourceFuncs()

function Methods:prepare()
	if not luv.loop_alive() then return false, -1 end
	luv.update_time()
	local timeout = luv.backend_timeout()
	return timeout == 0, timeout
end

function Methods:check()
	if not luv.loop_alive() then return false end
	luv.update_time()
	if luv.backend_timeout() == 0 then
		return true
	end
	return GLib.Source.query_unix_fd(self.base, self.tag) == GLib.IOCondition.IN
end

function Methods:dispatch()
	luv.run"nowait"
	return true
end

local Source = Glds.Source(
	Methods,
	luv.backend_fd()
)

return {
	Source = Source;
	Methods = Methods;
}
