local M = {}

---Tell whether a monitor other than the target is active
---@param target string
---@return boolean
function M.has_other(target)
    for _, mon in ipairs(hl.get_monitors()) do
        -- FALLBACK is a virtual monitor that Hyprland adds when no other is left
        if mon.name ~= target and mon.name ~= "FALLBACK" then
            return true
        end
    end
    return false
end

---@param target string
---@return boolean ok
function M.disable(target)
    if not M.has_other(target) then
        return false
    end
    hl.monitor({ output = target, disabled = true })
    return true
end

---@param target string
function M.enable(target)
    hl.monitor({ output = target, disabled = false })
end

return M
