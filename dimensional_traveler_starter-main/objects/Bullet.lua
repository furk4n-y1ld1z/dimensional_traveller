Bullet = {}
Bullet.__index = Bullet

function Bullet.create(x, y, dir, isPlayer, maxDistance) 
    local self = setmetatable({}, Bullet)
    self.x = x
    self.y = y
    self.startX = x 
    self.direction = dir or 1
    self.speed = 150 
    self.width = 4
    self.height = 4
    self.dead = false
    self.maxDistance = maxDistance or 150
    
    self.isPlayer = isPlayer 
    
    return self
end

function Bullet:update(dt)
    self.x = self.x + self.speed * self.direction * dt
    if math.abs(self.x - self.startX) > self.maxDistance then
        self.dead = true
    end
end

function Bullet:draw()
    if self.dead then return end
    
    
    if self.isPlayer then
        love.graphics.setColor(0.2, 0.6, 1) 
    else
        love.graphics.setColor(1, 0.2, 0.2) 
    end
    
    love.graphics.rectangle('fill', self.x, self.y, self.width, self.height)
    love.graphics.setColor(1, 1, 1) 
end

return Bullet