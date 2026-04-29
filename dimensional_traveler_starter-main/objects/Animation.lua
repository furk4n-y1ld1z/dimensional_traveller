Animation = {}
Animation.__index = Animation

function Animation.create(imagePath, frameWidth, frameHeight, duration)
    local self = setmetatable({}, Animation)
    
    self.spriteSheet = love.graphics.newImage(imagePath)
    self.quads = {}
    self.frameWidth = frameWidth
    self.frameHeight = frameHeight
    self.duration = duration or 0.1
    self.currentTime = 0
    self.currentFrame = 1

    local sheetWidth = self.spriteSheet:getWidth()
    local sheetHeight = self.spriteSheet:getHeight()

    for x = 0, sheetWidth - frameWidth, frameWidth do
        table.insert(self.quads, love.graphics.newQuad(x, 0, frameWidth, frameHeight, sheetWidth, sheetHeight))
    end

    return self
end

function Animation:update(dt)
    if #self.quads > 1 then
        self.currentTime = self.currentTime + dt
        if self.currentTime >= self.duration then
            self.currentTime = self.currentTime - self.duration
            self.currentFrame = self.currentFrame + 1
            if self.currentFrame > #self.quads then
                self.currentFrame = 1 
            end
        end
    end
end

function Animation:draw(x, y, flipX)
    local scaleX = flipX and -1 or 1
    local offsetX = flipX and self.frameWidth or 0
    
    love.graphics.draw(self.spriteSheet, self.quads[self.currentFrame], x, y, 0, scaleX, 1, offsetX, 0)
end

return Animation