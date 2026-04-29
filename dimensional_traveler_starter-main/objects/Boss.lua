Boss = {}
Boss.__index = Boss

function Boss.create(x, y, levelType)
    local self = setmetatable({}, Boss)
    self.x = x
    self.y = y
    self.startX = x
    
    
    self.levelType = levelType or 1 
    self.animations = {} 
    
    -- LEVEL SPECIFIC SETUP
    if self.levelType == 1 then
        self.width = 16
        self.height = 32
        self.facing = 1
        self.jumpcounter = 1

        self.maxHealth = 10
        self.speed = 70
        self.fireRate = 2.1 
        self.jumpForce = -300
        
        self.spriteWidth = 32
        self.spriteHeight = 32
        
        self.animations.normal = Animation.create('assets/sprites/boss1_normal.png', 32, 32, 0.1)
        self.animations.angry = Animation.create('assets/sprites/boss1_angry.png', 32, 32, 0.1)
        
    elseif self.levelType == 2 then
        self.width = 32       
        self.height = 32       
        self.maxHealth = 20    
        self.speed = 50        
        self.fireRate = 1.5    
        self.jumpForce = -450  
        
        self.spriteWidth = 32
        self.spriteHeight = 32
         
        self.animations.normal = Animation.create('assets/sprites/boss2_head.png', 32, 32, 0.1)
        self.animations.angry = Animation.create('assets/sprites/boss2_head_angry.png', 32, 32, 0.1)
        self.animations.body = Animation.create('assets/sprites/boss2_body.png', 32, 32, 1)
    end
    
    self.currentAnim = 'normal'
    
    self.health = self.maxHealth
    self.phase = 1
    self.dead = false
    self.direction = 1 
    self.fireTimer = 0
    self.dy = 0
    self.gravity = 600
    self.isGrounded = false
    
    
    return self
end

function Boss:update(dt, player, bullets)
    if self.dead then return end

    self:checkPhase()
    self:movePattern(dt)
    self:handleJump(player)

    if self.levelType == 1 then
        self.facing = (player.x < self.x) and -1 or 1
        self.dy = self.dy + self.gravity * dt
        self.y = self.y + self.dy * dt

        local floorY = VIRTUAL_HEIGHT - 18 
        if self.y + self.height >= floorY then
            self.y = floorY - self.height
            self.dy = 0
            self.isGrounded = true
            
            if self.jumpcounter == 0 then
                if gSounds and gSounds.land then
                    gSounds.land:clone():play()
                end
                self.jumpcounter = 1
            end
        end
    end

    self.fireTimer = self.fireTimer + dt
    if self.fireTimer >= self.fireRate then
        if self.phase == 1 then
            self:fireSingle(bullets, player)
        else
            self:fireSpread(bullets, player)
        end
        self.fireTimer = 0
    end

    if self.phase == 1 then
        self.currentAnim = 'normal'
    else
        self.currentAnim = 'angry'
    end

    
    if self.animations and self.animations[self.currentAnim] then
        self.animations[self.currentAnim]:update(dt)
    end

end

function Boss:checkPhase()
    if self.health <= (self.maxHealth / 2) and self.phase == 1 then
        self.phase = 2
        
        
        if self.levelType == 1 then
            self.fireRate = 1.3 
            self.speed = 100     
        elseif self.levelType == 2 then
            self.fireRate = 0.9 
            self.speed = 90     
        end
    end
end

function Boss:movePattern(dt)
    if self.levelType == 1 then
        
        self.x = self.x + self.speed * self.direction * dt
        
        local leftBound = 0
        local rightBound = VIRTUAL_WIDTH - self.width
        
        if self.x <= leftBound then
            self.x = leftBound
            self.direction = 1
        elseif self.x >= rightBound then
            self.x = rightBound
            self.direction = -1
        end
        
    elseif self.levelType == 2 then
        self.y = self.y + self.speed * self.direction * dt
        
        
        if self.y <= 20 then
            self.y = 20
            self.direction = 1
        elseif self.y >= VIRTUAL_HEIGHT - 60 then
            self.y = VIRTUAL_HEIGHT - 60
            self.direction = -1
        end
    end
end

function Boss:handleJump(player)
    if self.levelType ~= 1 then return end

    if self.isGrounded and math.abs(player.x - self.x) < 50 then
        self.dy = self.jumpForce
        
        
        if gSounds and gSounds.jump then
            gSounds.jump:clone():play()
        end
        
        self.jumpcounter = 0
        self.isGrounded = false
    end
end

function Boss:fireSingle(bullets, player)
    local dir = player.x < self.x and -1 or 1
    local spawnX = self.x + (self.width / 2)
    local spawnY
    if self.levelType == 1 then
        spawnY = self.y + (self.height / 3) 
    elseif self.levelType == 2 then
        spawnY = self.y + (self.height / 2)
    end
    
    table.insert(bullets, Bullet.create(spawnX, spawnY, dir,false, 350))
end

function Boss:fireSpread(bullets, player)
    local dir = player.x < self.x and -1 or 1
    local spawnX = self.x + (self.width / 2)
    local spawnY
    if self.levelType == 1 then
        spawnY = self.y + (self.height / 3) 
    elseif self.levelType == 2 then
        spawnY = self.y + (self.height / 2)
    end
    
    table.insert(bullets, Bullet.create(spawnX, spawnY - 15, dir,false, 350))
    table.insert(bullets, Bullet.create(spawnX, spawnY, dir,false, 350))
    table.insert(bullets, Bullet.create(spawnX, spawnY + 15, dir,false, 350))
end

function Boss:takeDamage()
    self.health = self.health - 1
    if self.health <= 0 then
        self.dead = true
    end
end

function Boss:draw()
    if self.dead then return end

    love.graphics.push() 
    
    if self.facing == -1 and self.levelType == 1 then
        love.graphics.translate(self.x + (self.width / 2), 0)
        love.graphics.scale(-1, 1)
        love.graphics.translate(-(self.x + (self.width / 2)), 0)
    end

    
    if self.levelType == 2 then
        local waterLevel = VIRTUAL_HEIGHT - 18
        local segmentHeight = 32 
        local segments = math.floor((waterLevel - self.y - self.height) / segmentHeight)
        
        if self.animations.body then
            
            for i = 1, segments + 1 do
                local segY = self.y + self.height + (i - 1) * segmentHeight
                
                self.animations.body:draw(self.x, segY)
            end
        end
    end

    if self.animations and self.animations[self.currentAnim] then
        
        local drawX = self.x - ((self.spriteWidth - self.width) / 2)
        
        
        local drawY = self.y + self.height - self.spriteHeight 
        
        
        
        self.animations[self.currentAnim]:draw(drawX, drawY)
        
    else
        
        if self.levelType == 1 then
            if self.phase == 1 then love.graphics.setColor(0.7, 0.2, 0.9)
            else love.graphics.setColor(0.9, 0.1, 0.1) end
        elseif self.levelType == 2 then
            if self.phase == 1 then love.graphics.setColor(0.1, 0.8, 0.9)
            else love.graphics.setColor(0.9, 0.5, 0.1) end
        end
        love.graphics.rectangle('fill', self.x, self.y, self.width, self.height)
        love.graphics.setColor(1, 1, 1)
    end
    
    love.graphics.pop()
end

return Boss