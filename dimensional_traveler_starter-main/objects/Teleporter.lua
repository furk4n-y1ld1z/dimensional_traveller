Teleporter = {}
Teleporter.__index = Teleporter

function Teleporter.create(x, y)
    local self = setmetatable({}, Teleporter)
    self.x = x
    self.y = y
    self.width = 32
    self.height = 48
    self.pulseTimer = 0
    return self
end

function Teleporter:update(dt)
    self.pulseTimer = self.pulseTimer + dt * 5
end

function Teleporter:draw()
    
    local alpha = (math.sin(self.pulseTimer) + 1) / 4 + 0.5
    
    love.graphics.setColor(0.2, 0.8, 1, alpha) 
    love.graphics.rectangle('fill', self.x, self.y, self.width, self.height)
    love.graphics.setColor(1, 1, 1)
end

return Teleporter