local cqueuesAvailable, cqueues = pcall(require, "cqueues")

local GLibLink = {}

GLibLink.Hearts = require"GLibLink.Hearts"
if cqueuesAvailable then
	GLibLink.Lines = require"GLibLink.Lines"
end

return GLibLink
