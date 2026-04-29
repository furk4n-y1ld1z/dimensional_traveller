Enemy = {}
Enemy.__index = Enemy

function Enemy.create(x, y)
    local self = setmetatable({}, Enemy)
    self.x = x
    self.y = y
    
    
    self.startX = x 
    self.direction = 1 
    
    self.width = 16
    self.height = 32
    self.fireTimer = 0
    self.fireRate = 1
    self.speed = 40
    
    self.health = 3 
    self.dead = false
    
    self.animations = {
        run = Animation.create('assets/sprites/enemy_run.png', 32, 32, 0.15),
        
        
        shoot = Animation.create('assets/sprites/enemy_shoot.png', 32, 32, 1) 
    }
    
    self.currentAnim = 'run' 
    return self
end


function Enemy:update(dt, player, bullets, platforms)
    if self.dead then return end

    if self:canSeePlayer(player) then
        self.currentAnim = 'shoot'
        self.direction = player.x < self.x and -1 or 1
        
        self.fireTimer = self.fireTimer + dt
        if self.fireTimer >= self.fireRate then
            local spawnX = self.x + (self.width / 2)
            local spawnY = self.y + (self.height - self.height * 2/3)
            table.insert(bullets, Bullet.create(spawnX, spawnY, self.direction, false))
            self.fireTimer = 0
        end
    else
        self.currentAnim = 'run'
        self.fireTimer = 0
        
        local nextX = self.x + self.speed * self.direction * dt
        local onPlatform = false

        if platforms then
            for _, plat in ipairs(platforms) do
                
                if self.x + self.width > plat.x and self.x < plat.x + plat.width then
                    
                    if math.abs((self.y + self.height) - plat.y) < 5 then
                        onPlatform = true
                        
                        if nextX <= plat.x or nextX + self.width >= plat.x + plat.width then
                            self.direction = self.direction * -1
                            nextX = self.x 
                        end
                    end
                end
            end
        end

        if not onPlatform then
            if nextX <= self.startX - 100 then
                nextX = self.startX - 100
                self.direction = 1
            elseif nextX >= self.startX + 100 then
                nextX = self.startX + 100
                self.direction = -1
            end
        end
        self.x = nextX
    end

    if self.animations and self.animations[self.currentAnim] then
        self.animations[self.currentAnim]:update(dt)
    end
end

function Enemy:takeDamage()
    self.health = self.health - 1
    
    
    if gSounds and gSounds.enemyHit then 
        gSounds.enemyHit:play() 
    end
    
    if self.health <= 0 then
        self.dead = true
    end
end

function Enemy:canSeePlayer(player)
    local dx = player.x - self.x
    local dy = player.y - self.y
    local distance = math.sqrt(dx * dx + dy * dy)
    
    
    return distance < 150
end

function Enemy:draw()
    if self.dead then return end

    love.graphics.push() 
    
    if self.direction == -1 then
        love.graphics.translate(self.x + (self.width / 2), 0)
        love.graphics.scale(-1, 1)
        love.graphics.translate(-(self.x + (self.width / 2)), 0)
    end

    
    if self.animations and self.animations[self.currentAnim] then
        self.animations[self.currentAnim]:draw(self.x, self.y)
    else
        love.graphics.setColor(0.8, 0.2, 0.2)
        love.graphics.rectangle('fill', self.x, self.y, self.width, self.height)
        love.graphics.setColor(1, 1, 1)
    end
    
    love.graphics.pop()
end

return Enemy