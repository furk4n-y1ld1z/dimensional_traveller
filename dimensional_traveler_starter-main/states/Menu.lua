Menu = {}

function Menu:enter()
    self.selection = 1
    self.options = {'Start','Music Vol', 'SFX Vol','High Scores', 'Quit'}
    
    self.pulseTimer = 0 

    self.background = love.graphics.newImage('assets/sprites/menu_bg.png')

    if gMusic and gMusic.menu then
        gMusic.menu:play()
    end

    if HighScore and HighScore.loadScores then
        self.topScores = HighScore.loadScores()
    else
        self.topScores = {0, 0, 0}
    end
end

function Menu:update(dt)
    self.pulseTimer = self.pulseTimer + dt * 6 
end

function Menu:keypressed(key)
    if key == 'up' or key == 'w' then
        self.selection = math.max(1, self.selection - 1)
    elseif key == 'down' or key == 's' then
        self.selection = math.min(#self.options, self.selection + 1)
    elseif key == 'left' or key == 'a' then
        if self.selection == 2 then 
            _G.musicVolume = math.max(0, _G.musicVolume - 0.05)
            updateVolume()
        elseif self.selection == 3 then 
            _G.sfxVolume = math.max(0, _G.sfxVolume - 0.05)
            updateVolume()
            gSounds.shoot:clone():play() 
        end
    elseif key == 'right' or key == 'd' then
        if self.selection == 2 then 
            _G.musicVolume = math.min(1, _G.musicVolume + 0.05)
            updateVolume()
        elseif self.selection == 3 then 
            _G.sfxVolume = math.min(1, _G.sfxVolume + 0.05)
            updateVolume()
            gSounds.shoot:clone():play() 
        end
    elseif key == 'return' or key == 'enter' then
        if self.selection == 1 then
            Gamestate.switch(Play, 1)
        elseif self.selection == 4 then
            Gamestate.switch(HighScore)
        elseif self.selection == 5 then
            love.event.quit()
        end
    end
end

function Menu:draw()
    love.graphics.clear(0, 0, 0)
    
    if self.background then
        local scaleX = VIRTUAL_WIDTH / self.background:getWidth()
        local scaleY = VIRTUAL_HEIGHT / self.background:getHeight()
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.draw(self.background, 0, 0, 0, scaleX, scaleY)
    end

    if gFonts and gFonts.medium then love.graphics.setFont(gFonts.medium) end
    
    love.graphics.setColor(0, 0, 0, 0.9)
    love.graphics.printf('The Dimensional\nTraveler', 21, 31, VIRTUAL_WIDTH, 'left')
    
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.printf('The Dimensional\nTraveler', 20, 30, VIRTUAL_WIDTH, 'left')

    if gFonts and gFonts.medium then love.graphics.setFont(gFonts.medium) end
    
    local pulseAlpha = (math.sin(self.pulseTimer) + 1) / 4 + 0.5

    for i, option in ipairs(self.options) do
    local y = 65 + (i - 1) * 18 
    local displayLabel = option
    
    if i == 2 then 
    
    displayLabel = option .. ": " .. math.floor(_G.musicVolume * 100 + 0.5) .. "%"
elseif i == 3 then 
    displayLabel = option .. ": " .. math.floor(_G.sfxVolume * 100 + 0.5) .. "%"
end

    if i == self.selection then
        love.graphics.setColor(0.2, 0.8, 1, pulseAlpha)
        love.graphics.printf('> ' .. displayLabel, 20, y, VIRTUAL_WIDTH, 'left')
    else
        love.graphics.setColor(0.6, 0.6, 0.6, 1)
        love.graphics.printf('  ' .. displayLabel, 20, y, VIRTUAL_WIDTH, 'left')
    end
end
    
    love.graphics.setColor(1, 1, 1, 1)
    
end

function Menu:leave()
    if gMusic and gMusic.menu then
        gMusic.menu:stop()
    end
end

return Menu