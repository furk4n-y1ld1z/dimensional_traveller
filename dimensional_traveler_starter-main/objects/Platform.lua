Platform = {}
Platform.__index = Platform

function Platform.create(x, y, width, height, moveType, moveDistance, speed)
    local self = setmetatable({}, Platform)
    self.x = x
    self.y = y
    self.startX = x
    self.startY = y
    self.width = width
    self.height = height

    
    self.moveType = moveType or 'none'
    self.moveDistance = moveDistance or 0
    self.speed = speed or 50
    self.direction = 1

    
    self.dx = 0
    self.dy = 0

    return self
end

function Platform:update(dt)
    self.dx = 0
    self.dy = 0

    if self.moveType == 'horizontal' then
        local moveAmt = self.speed * self.direction * dt
        self.x = self.x + moveAmt
        self.dx = moveAmt 

        if self.x > self.startX + self.moveDistance then
            self.x = self.startX + self.moveDistance
            self.direction = -1
        elseif self.x < self.startX then
            self.x = self.startX
            self.direction = 1
        end
        
    elseif self.moveType == 'vertical' then
        local moveAmt = self.speed * self.direction * dt
        self.y = self.y + moveAmt
        self.dy = moveAmt

        
        if self.y > self.startY + self.moveDistance then
            self.y = self.startY + self.moveDistance
            self.direction = -1
        elseif self.y < self.startY then
            self.y = self.startY
            self.direction = 1
        end
    end
end

function Platform:draw()
    
    love.graphics.setColor(0.4, 0.4, 0.4) 
    love.graphics.rectangle('fill', self.x, self.y, self.width, self.height)
    love.graphics.setColor(1, 1, 1)
end

return Platform