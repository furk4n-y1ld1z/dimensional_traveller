BossArena = {}

local function checkCollision(a, b)
    return a.x < b.x + b.width and a.x + a.width > b.x and
           a.y < b.y + b.height and a.y + a.height > b.y
end

function BossArena:enter(levelNum, pHealth, pLives, pScore)
    if self.isPaused then
        self.isPaused = false 
        if self.levelNum == 1 and gMusic and gMusic.boss1 then gMusic.boss1:play() end
        if self.levelNum == 2 and gMusic and gMusic.boss2 then gMusic.boss2:play() end
        return 
    end

    self.levelNum = levelNum or 1
    self.player = Player.create(20, VIRTUAL_HEIGHT - 50)
    self.player.healthLevel = pHealth
    self.player.lives = pLives
    self.player.score = pScore

    self.bullets = {}
    self.platforms = {} 

    if self.levelNum == 1 then
        self.boss = Boss.create(VIRTUAL_WIDTH - 60, VIRTUAL_HEIGHT - 50, 1)
        if gMusic and gMusic.boss1 then gMusic.boss1:play() end
        
    elseif self.levelNum == 2 then
        
        self.waterX = VIRTUAL_WIDTH - 80 
        
        
        self.boss = Boss.create(self.waterX + 20, VIRTUAL_HEIGHT - 100, 2)
        if gMusic and gMusic.boss2 then gMusic.boss2:play() end
        
        table.insert(self.platforms, Platform.create(120, VIRTUAL_HEIGHT - 50, 40, 10, 'none'))
        table.insert(self.platforms, Platform.create(40, VIRTUAL_HEIGHT - 90, 40, 10, 'none'))
        table.insert(self.platforms, Platform.create(120, VIRTUAL_HEIGHT - 130, 40, 10, 'none'))
    end
end

function BossArena:update(dt)
    self.player:update(dt, self.platforms)
    
    local rightBound = VIRTUAL_WIDTH - self.player.width
    if self.levelNum == 2 then
        
        rightBound = self.waterX - self.player.width
    end
    self.player.x = math.max(0, math.min(self.player.x, rightBound))

    if love.keyboard.isDown('space') and self.player.fireTimer >= self.player.fireRate then
        local spawnX = self.player.x + (self.player.width / 2)
        local spawnY = self.player.y + (self.player.height / 3)

        if self.player.direction == 1 then
            spawnX = self.player.x + self.player.width 
        else
            spawnX = self.player.x 
        end
        table.insert(self.bullets, Bullet.create(spawnX, spawnY, self.player.direction, true, 350))
        if gSounds and gSounds.shoot then gSounds.shoot:clone():play() end
        self.player.fireTimer = 0 
    end

    for i = #self.bullets, 1, -1 do
        local bullet = self.bullets[i]
        bullet:update(dt)
        
        if not bullet.dead then
            if bullet.isPlayer then
                if self.boss and not self.boss.dead and checkCollision(bullet, self.boss) then
                    self.boss:takeDamage()
                    if gSounds and gSounds.enemyHit then
                        gSounds.enemyHit:clone():play()
                    end
                    if self.boss.dead then self.player.score = self.player.score + 100 end
                    bullet.dead = true
                end
            else
                if not self.player.dead and checkCollision(bullet, self.player) then
                    self.player:takeDamage()
                    if gSounds and gSounds.hurt then
                            gSounds.hurt:clone():play()
                        end
                    self.player.score = math.max(0, self.player.score - 5)
                    bullet.dead = true
                end
            end
        end

        if bullet.dead then table.remove(self.bullets, i) end
    end

    
    if self.boss then
        self.boss:update(dt, self.player, self.bullets)
        
        
        if self.boss.health <= 0 then
            local currentLevel = self.levelNum
            
            local currentScore = self.player.score
            local currentHealth = self.player.healthLevel
            local currentLives = self.player.lives
            
            self.boss = nil 
            
            if currentLevel == 1 then
                _G.nextLevelToLoad = 2
                
                _G.savedPlayerScore = currentScore
                _G.savedPlayerHealth = currentHealth
                _G.savedPlayerLives = currentLives
                
                Gamestate.switch(Play, 2, currentHealth, currentLives, currentScore)
            else
                _G.finalPlayerScore = currentScore 
                Gamestate.switch(Win)
            end
        end
    end
end

function BossArena:draw()
    love.graphics.clear(0.05, 0.05, 0.1) 
    
    if self.levelNum == 1 then
        love.graphics.setColor(0.2, 0.2, 0.25)
        love.graphics.rectangle('fill', 0, VIRTUAL_HEIGHT - 18, VIRTUAL_WIDTH, 18)
    elseif self.levelNum == 2 then
        
        love.graphics.setColor(0.3, 0.2, 0.15)
        love.graphics.rectangle('fill', 0, VIRTUAL_HEIGHT - 18, self.waterX, 18)
        
        love.graphics.setColor(0.1, 0.5, 0.8)
        love.graphics.rectangle('fill', self.waterX, VIRTUAL_HEIGHT - 18, VIRTUAL_WIDTH - self.waterX, 18)
    end
    love.graphics.setColor(1, 1, 1)

    
    for _, plat in ipairs(self.platforms) do
        plat:draw()
    end

    self.player:draw()
    if self.boss then self.boss:draw() end
    for _, bullet in ipairs(self.bullets) do bullet:draw() end

    
    if gFonts and gFonts.small then love.graphics.setFont(gFonts.small) end
    love.graphics.print('Health: ' .. self.player.healthLevel, 8, 8)
    love.graphics.print('Lives: ' .. self.player.lives, 8, 22)
    love.graphics.print('Score: ' .. self.player.score, 8, 36)
end

function BossArena:leave()
    if gMusic then
        if gMusic.boss1 then gMusic.boss1:stop() end 
        if gMusic.boss2 then gMusic.boss2:stop() end 
    end
end

function BossArena:keypressed(key)
    if key == 'p' then
        self.isPaused = true 
        
        Gamestate.switch(Pause, BossArena) 
    elseif key == 'escape' then
        Gamestate.switch(Menu)
    end
end

return BossArena