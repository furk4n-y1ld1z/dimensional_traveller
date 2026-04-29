local Camera = {}
Camera.__index = Camera

setmetatable(Camera, {
    __call = function(_, x, y)
        local self = setmetatable({}, Camera)
        self.x = x or 0
        self.y = y or 0
        return self
    end
})

function Camera:lookAt(x, y)
    self.x = x
    self.y = y
end

function Camera:attach()
    love.graphics.push()
    
    local cx = VIRTUAL_WIDTH / 2
    local cy = VIRTUAL_HEIGHT / 2
    
    love.graphics.translate(cx - self.x, cy - self.y)
end

function Camera:detach()
    love.graphics.pop()
end

return Camera