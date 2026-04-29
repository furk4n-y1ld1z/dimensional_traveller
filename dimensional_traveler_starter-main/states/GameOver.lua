GameOver = {}

function GameOver:enter(previousScore)
    self.previousScore = previousScore or 0
    self.selection = 1
    self.options = {'Retry', 'Main Menu'}

    if HighScore and HighScore.addScore then
        HighScore.addScore(self.previousScore)
    end
end

function GameOver:keypressed(key)
    if key == 'up' or key == 'w' or key == 'down' or key == 's' then
        self.selection = 3 - self.selection
    elseif key == 'return' or key == 'enter' then
        if self.selection == 1 then
            Gamestate.switch(Play)
        else
            Gamestate.switch(Menu)
        end
    end
end

function GameOver:draw()
    love.graphics.clear(0.1, 0, 0)
    love.graphics.setFont(gFonts.large)
    love.graphics.printf('Game Over', 0, 40, VIRTUAL_WIDTH, 'center')
    love.graphics.setFont(gFonts.medium)
    love.graphics.printf('Score: ' .. self.previousScore, 0, 80, VIRTUAL_WIDTH, 'center')

    for i, option in ipairs(self.options) do
        local y = 100 + i * 22
        love.graphics.setColor(i == self.selection and {1, 0.6, 0.6} or {1, 1, 1})
        love.graphics.printf(option, 0, y, VIRTUAL_WIDTH, 'center')
    end
    love.graphics.setColor(1, 1, 1)
end

return GameOver