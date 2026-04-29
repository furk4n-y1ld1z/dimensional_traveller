Player = {}
Player.__index = Player

function Player.create(x, y)
    local self = setmetatable({}, Player)
    self.x = x
    self.y = y
    self.width = 16
    self.height = 32

    self.fireTimer = 0
    self.fireRate = 0.50 
    
    self.maxHealth = 500
    self.healthLevel = self.maxHealth
    self.lives = 3
    self.score = 0
    self.startX = x
    self.startY = y
    
    self.direction = 1
    self.isCrouching = false
    self.currentHitboxHeight = self.height
    self.isGrounded = false
    
    self.dx = 0
    self.dy = 0
    self.gravity = 600
    self.jumpForce = -300
    self.jumpcounter = 1

    self.currentState = 'idle'
    self.direction = 1
    self.flipX = false
    
    self.animations = {
        
        idle = Animation.create('assets/sprites/player_idle.png', 32, 32,1),
        run = Animation.create('assets/sprites/player_run.png', 32, 32, 0.1),
        jump = Animation.create('assets/sprites/player_run.png', 32, 32, 0.1),
        crouch = Animation.create('assets/sprites/player_crouch.png', 32, 32, 1)
    
    }

    return self
end

function Player:update(dt, platforms)
    if self.dead then return end
    local speed = 90

    self.fireTimer = self.fireTimer + dt
    
    self.dx = 0
    if not self.isCrouching then

        if love.keyboard.isDown('left') or love.keyboard.isDown('a') then
            self.dx = -speed
            self.direction = -1
        elseif love.keyboard.isDown('right') or love.keyboard.isDown('d') then
            self.dx = speed
            self.direction = 1
        end
    end
    
    self.x = self.x + self.dx * dt

    self.x = math.max(0, self.x)

    
    if love.keyboard.isDown('down') then
        if not self.isCrouching then
            self.isCrouching = true
            self.height = 16
            self.y = self.y + 16 
        end
    
    else
        if self.isCrouching then
            self.isCrouching = false
            self.y = self.y - 16 
            self.height = 32
        end
    end

    if (love.keyboard.isDown('up') or love.keyboard.isDown('w')) and self.isGrounded then
        gSounds.jump:clone():play()
        self.jumpcounter = 0
        self.dy = self.jumpForce
        self.isGrounded = false
    end

    if self.isGrounded and self.jumpcounter == 0 then
        gSounds.land:clone():play()
        self.jumpcounter = 1
    end

    
    self.dy = self.dy + self.gravity * dt
    self.y = self.y + self.dy * dt

    
    local floorY = VIRTUAL_HEIGHT - 18 
    if self.y + self.height >= floorY then
        self.y = floorY - self.height 
        self.dy = 0
        self.isGrounded = true
    end

    if self.dy > 0 then 
        for _, plat in ipairs(platforms or {}) do
            
            if self.x + self.width > plat.x and self.x < plat.x + plat.width then
                
                local previousBottom = (self.y - self.dy * dt) + self.height
                if previousBottom <= plat.y and self.y + self.height >= plat.y then
                    
                    self.y = plat.y - self.height
                    self.dy = 0
                    self.isGrounded = true
                    
                    
                    self.x = self.x + plat.dx
                    self.y = self.y + plat.dy
                end
            end
        end
    end

    if self.isCrouching then
        self.currentState = 'crouch'
    elseif not self.isGrounded then
        self.currentState = 'jump'
    elseif self.dx ~= 0 then
        self.currentState = 'run'
    else
        self.currentState = 'idle'
    end

    if self.direction == -1 then
        self.flipX = true
    elseif self.direction == 1 then
        self.flipX = false
    end

    self.animations[self.currentState]:update(dt)
end

function Player:takeDamage()
    self.healthLevel = self.healthLevel - 1
    
    if self.healthLevel <= 0 then
        self.lives = self.lives - 1
        
        if self.lives > 0 then
            self.x, self.y = self.startX, self.startY
            
            self.healthLevel = self.maxHealth 
        else
            Gamestate.switch(GameOver, self.score)
        end
    end
end

function Player:draw()
    if self.dead then return end
    
    
    local currentAnim = 'idle'
    
    if self.isCrouching then
        currentAnim = 'crouch'
    elseif not self.isGrounded then
        currentAnim = 'jump'
    elseif love.keyboard.isDown('left') or love.keyboard.isDown('right') then
        currentAnim = 'run'
    end

    
    local drawY = self.y + self.height - 32
    
   love.graphics.push() 
    
    if self.direction == -1 then
        
        love.graphics.translate(self.x + (self.width / 2), 0)
        love.graphics.scale(-1, 1)
        love.graphics.translate(-(self.x + (self.width / 2)), 0)
    end

    
    if self.animations and self.animations[currentAnim] then
        self.animations[currentAnim]:draw(self.x, drawY)
    else
        love.graphics.setColor(0.2, 0.8, 0.2)
        love.graphics.rectangle('fill', self.x, self.y, self.width, self.height)
        love.graphics.setColor(1, 1, 1)
    end
    
    love.graphics.pop()
end

return Player