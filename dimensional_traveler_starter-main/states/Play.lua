local Camera = require 'lib.hump.camera'

Play = {}

local function checkCollision(a, b)
    
    return a.x < b.x + b.width and
           a.x + a.width > b.x and
           a.y < b.y + b.height and
           a.y + a.height > b.y
end

function Play:enter(previousState, levelNum)

    if self.isPaused then
        self.isPaused = false 
        
        if self.inBossArea then
            if self.levelNum == 1 and gMusic and gMusic.boss1 then gMusic.boss1:play() end
            if self.levelNum == 2 and gMusic and gMusic.boss2 then gMusic.boss2:play() end
        else
            
            if self.levelNum == 1 and gMusic and gMusic.level1 then gMusic.level1:play() end
            if self.levelNum == 2 and gMusic and gMusic.level2 then gMusic.level2:play() end
        end
        
        return 
    end

    self.levelNum = _G.nextLevelToLoad or 1 
    
    _G.nextLevelToLoad = nil

    self.inBossArea = false
    
    self.player = Player.create(40, VIRTUAL_HEIGHT - 50)
    
    if _G.savedPlayerScore then 
        self.player.score = _G.savedPlayerScore 
        _G.savedPlayerScore = nil 
    end

    if _G.savedPlayerHealth then
        self.player.healthLevel = _G.savedPlayerHealth
        _G.savedPlayerHealth = nil
    end

    if _G.savedPlayerLives then
        self.player.lives = _G.savedPlayerLives
        _G.savedPlayerLives = nil
    end

    self.bullets = {}
    self.enemies = {}
    self.platforms = {}

    -- ==========================================
    -- LEVEL DESIGN LOGIC
    -- ==========================================
    if self.levelNum == 1 then
        self.levelWidth = 1500 
        if gMusic and gMusic.level1 then gMusic.level1:play() end
        self.bg1 = love.graphics.newImage('assets/sprites/bg_layer1.png') 
        self.bg2 = love.graphics.newImage('assets/sprites/bg_layer2.png') 
        self.bg3 = love.graphics.newImage('assets/sprites/bg_layer3.png') 

        table.insert(self.platforms, Platform.create(250, 100, 80, 16, 'none'))
        
        table.insert(self.platforms, Platform.create(700, 120, 60, 16, 'horizontal', 150, 40))

        table.insert(self.enemies, Enemy.create(270, 68))

        table.insert(self.enemies, Enemy.create(400, VIRTUAL_HEIGHT - 50))
        table.insert(self.enemies, Enemy.create(800, VIRTUAL_HEIGHT - 50))
        table.insert(self.enemies, Enemy.create(1100, VIRTUAL_HEIGHT - 50))

        table.insert(self.platforms, Platform.create(250, 100, 80, 16, 'none'))
        table.insert(self.enemies, Enemy.create(270, 68))

        table.insert(self.platforms, Platform.create(850, 60, 60, 16, 'none'))
        table.insert(self.enemies, Enemy.create(860, 28))
        
        self.teleporter = Teleporter.create(1400, VIRTUAL_HEIGHT - 66)

    elseif self.levelNum == 2 then
        self.levelWidth = 2000 
        if gMusic and gMusic.level2 then gMusic.level2:play() end

        self.bg1 = love.graphics.newImage('assets/sprites/bg_layer1_dark.png') 
        self.bg2 = love.graphics.newImage('assets/sprites/bg_layer2_dark.png') 
        self.bg3 = love.graphics.newImage('assets/sprites/bg_layer3_dark.png') 

        table.insert(self.enemies, Enemy.create(500, VIRTUAL_HEIGHT - 50))
        table.insert(self.enemies, Enemy.create(900, VIRTUAL_HEIGHT - 50))
        table.insert(self.enemies, Enemy.create(1400, VIRTUAL_HEIGHT - 50))
        table.insert(self.enemies, Enemy.create(1700, VIRTUAL_HEIGHT - 50))

        table.insert(self.platforms, Platform.create(700, 110, 40, 16, 'none'))
        table.insert(self.enemies, Enemy.create(705, 78))

        table.insert(self.platforms, Platform.create(800, 80, 40, 16, 'none'))
        table.insert(self.enemies, Enemy.create(805, 48))

        table.insert(self.platforms, Platform.create(900, 110, 40, 16, 'none'))
        table.insert(self.enemies, Enemy.create(905, 78))
        
        self.teleporter = Teleporter.create(1900, VIRTUAL_HEIGHT - 66)
    end
    -- ==========================================

    if HighScore and HighScore.loadScores then
        self.highScores = HighScore.loadScores()
    end

    self.camera = Camera(self.player.x, VIRTUAL_HEIGHT / 2)
end

function Play:keypressed(key)
    if key == 'p' then
        self.isPaused = true 
        Gamestate.switch(Pause,Play)
    elseif key == 'escape' then
        Gamestate.switch(Menu)
    end
end

function Play:update(dt)
    
    self.player:update(dt, self.platforms)

    if love.keyboard.isDown('space') and self.player.fireTimer >= self.player.fireRate then
        local spawnX = self.player.x + (self.player.width / 2)
        local spawnY = self.player.y + (self.player.height / 3)

        if self.player.direction == 1 then
            spawnX = self.player.x + self.player.width 
        else
            spawnX = self.player.x 
        end
        
        table.insert(self.bullets, Bullet.create(spawnX, spawnY, self.player.direction, true))
        
        if gSounds and gSounds.shoot then 
            gSounds.shoot:clone():play() 
        end
        
        self.player.fireTimer = 0 
    end

    
    local camLeftBound = VIRTUAL_WIDTH / 2
    local camRightBound = self.levelWidth - (VIRTUAL_WIDTH / 2)
    local camX = math.max(camLeftBound, math.min(self.player.x, camRightBound))
    self.camera:lookAt(camX, VIRTUAL_HEIGHT / 2)

    for i = #self.bullets, 1, -1 do
        local bullet = self.bullets[i]
        bullet:update(dt)
        
        if not bullet.dead then
            if bullet.isPlayer then
                
                for _, enemy in ipairs(self.enemies) do
                    if not enemy.dead and checkCollision(bullet, enemy) then
                        enemy:takeDamage()

                        if gSounds and gSounds.enemyHit then
                        gSounds.enemyHit:clone():play()
                        end
                        
                        
                        if enemy.dead then
                            self.player.score = self.player.score + 10
                        end
                        
                        bullet.dead = true
                        break 
                    end
                end
                
                
                if not bullet.dead and self.boss and not self.boss.dead then
                    if checkCollision(bullet, self.boss) then
                        self.boss:takeDamage()
                        
                        
                        if self.boss.dead then
                            self.player.score = self.player.score + 100
                        end
                        
                        bullet.dead = true
                    end
                end
            else
                
                if not self.player.dead and checkCollision(bullet, self.player) then
                    if self.player.takeDamage then
                        self.player:takeDamage()
                        if gSounds and gSounds.hurt then
                            gSounds.hurt:clone():play()
                        end
                        
                        self.player.score = math.max(0, self.player.score - 5)
                    end
                    bullet.dead = true
                end
            end
        end

        if bullet.dead then
            table.remove(self.bullets, i)
        end
    end

    for _, plat in ipairs(self.platforms) do
        plat:update(dt)
    end

    for _, enemy in ipairs(self.enemies) do
        
        enemy:update(dt, self.player, self.bullets, self.platforms)
    end

    if self.teleporter then
        self.teleporter:update(dt)
        
        if checkCollision(self.player, self.teleporter) then
            
            Gamestate.switch(BossArena, self.levelNum, self.player.healthLevel, self.player.lives, self.player.score)
        end
    end    
end


function Play:draw()
    love.graphics.clear(0.1, 0.12, 0.18)

    love.graphics.setColor(1, 1, 1) 

    local scrollX = self.camera.x - (VIRTUAL_WIDTH / 2)

    local function drawLayer(bgImage, speed)
        if not bgImage then return end
        
        local scale = VIRTUAL_HEIGHT / bgImage:getHeight()
        
        local scaledWidth = bgImage:getWidth() * scale
        
        local shift = (scrollX * speed) % scaledWidth
        
        local tilesNeeded = math.ceil(VIRTUAL_WIDTH / scaledWidth) + 1
        
        for i = 0, tilesNeeded do
            love.graphics.draw(bgImage, -shift + (i * scaledWidth), 0, 0, scale, scale)
        end
    end

    drawLayer(self.bg1, 0.1)
    drawLayer(self.bg2, 0.5)
    drawLayer(self.bg3, 0.8)

    self.camera:attach()

    love.graphics.setColor(0.15, 0.2, 0.15) 
    
    love.graphics.rectangle('fill', 0, VIRTUAL_HEIGHT - 18, self.levelWidth, 18)
    
    love.graphics.setColor(1, 1, 1) 
    -- ==========================================

    for _, enemy in ipairs(self.enemies) do
        enemy:draw()
    end

    for _, plat in ipairs(self.platforms) do
        plat:draw()
    end

    if self.teleporter then
        self.teleporter:draw()
    end

    self.player:draw()

    for _, bullet in ipairs(self.bullets) do
        bullet:draw()
    end

    self.camera:detach()

    self:drawHUD()
end

function Play:drawHUD()
    if gFonts and gFonts.small then
        love.graphics.setFont(gFonts.small)
    end
    
    love.graphics.setColor(1, 1, 1)
    love.graphics.print('Health: ' .. self.player.healthLevel, 8, 8)
    love.graphics.print('Lives: ' .. self.player.lives, 8, 22)
    love.graphics.print('Score: ' .. self.player.score, 8, 36)
end

function Play:leave()
    if gMusic then
        if gMusic.level1 then gMusic.level1:stop() end
        if gMusic.level2 then gMusic.level2:stop() end
        if gMusic.boss1 then gMusic.boss1:stop() end 
        if gMusic.boss2 then gMusic.boss2:stop() end 
    end
end


return Play