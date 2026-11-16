local M = {}

---@param r number
function M.zoom(r)
    local factor = hl.get_config("cursor.zoom_factor")
    local new_factor = math.max(factor * r, 1)  -- Clamp the zoom factor to a minimum of 1 (no zoom)
    -- Hyprland does not support a zoom factor larger than 10
    if new_factor > 10 then
        return
    end
    hl.config({ cursor = { zoom_factor = new_factor } })
end

return M
