Pause = {}

function Pause:enter(returnState)
    
    self.returnState = returnState 
end

function Pause:keypressed(key)
    if key == 'p' then
        
        if self.returnState then
            Gamestate.switch(self.returnState)
        else
            Gamestate.switch(Play) 
        end
        
    elseif key == 'escape' then 
        
        if Play then Play.isPaused = false end
        if BossArena then BossArena.isPaused = false end
        Gamestate.switch(Menu)
    end
end

function Pause:draw()
    
    if self.returnState and self.returnState.draw then
        self.returnState:draw()
    end

    love.graphics.setColor(0, 0, 0, 0.5)
    love.graphics.rectangle('fill', 0, 0, VIRTUAL_WIDTH, VIRTUAL_HEIGHT)
    
    love.graphics.setColor(1, 1, 1)
    if gFonts and gFonts.large then love.graphics.setFont(gFonts.large) end
    love.graphics.printf('PAUSED', 0, VIRTUAL_HEIGHT / 2 - 16, VIRTUAL_WIDTH, 'center')
end

return Pause