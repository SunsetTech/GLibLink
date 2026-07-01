local lgi = require"lgi"
local GLib = lgi.require"GLib"
local Glds = lgi.require"Glds"

local Registry = setmetatable(
	{}, {
		__mode = "k";
	}
)

local Methods = Glds.SourceFuncs()

function Methods:prepare()
	local Controller = Registry[self]
	if Controller:empty() then return false, -1 end
	local Timeout = Controller:timeout()
	if Timeout == nil then
		Timeout = -1
	end
	return Timeout == 0, Timeout
end

function Methods:check()
	local Controller = Registry[self]
	if Controller:empty() then return false end
	if Controller:timeout() == 0 then
		return true
	end
	return GLib.Source.query_unix_fd(self.base, self.tag) == GLib.IOCondition.IN
end

function Methods:dispatch()
	local Controller = Registry[self]
	local Success, ErrorMessage, _, ErrorObject = Controller:step()
	if not Success then
		print(ErrorObject, ErrorMessage)
		if type(ErrorObject) == "thread" then
			print(debug.traceback(ErrorObject))
		end
	end
	local Finished = Controller:empty()
	return not Finished
end

local function New(Controller)
	local Source = Glds.Source(
		Methods,
		Controller:pollfd()
	)
	Registry[Source] = Controller
	return Source
end

return {
	New = New;
	Methods = Methods;
	Prepare = Glds.main_context_prepare;
	Query = Glds.main_context_query;
	Check = Glds.main_context_check;
}
