---@param keys string[]
---@param dispatcher any
---@param opts? HL.BindOptions
local function bind(keys, dispatcher, opts)
    return hl.bind(table.concat(keys, " + "), dispatcher, opts)
end

return bind
