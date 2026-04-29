push = require 'lib.push'
Gamestate = require 'lib.hump.gamestate'

require 'states.Menu'
require 'states.Play'
require 'states.Pause'
require 'states.Win'
require 'states.GameOver'
require 'states.HighScore'
require 'states.BossArena'
require 'objects.Player'
require 'objects.Bullet'
require 'objects.Enemy'
require 'objects.Boss'
require 'objects.Animation'
require 'objects.Platform'
require 'objects.Teleporter'


VIRTUAL_WIDTH = 320
VIRTUAL_HEIGHT = 180
WINDOW_WIDTH = 1280
WINDOW_HEIGHT = 720

function love.load()

    _G.musicVolume = 0.5
    _G.sfxVolume = 0.5

    love.graphics.setDefaultFilter('nearest', 'nearest')
    love.window.setTitle('The Dimensional Traveler')

    gFonts = {
        
        small = love.graphics.newFont('assets/fonts/terminal.ttf', 8),
        medium = love.graphics.newFont('assets/fonts/terminal.ttf', 16),
        large = love.graphics.newFont('assets/fonts/terminal.ttf', 32)
    }
    
    for _, font in pairs(gFonts) do
        font:setFilter('nearest', 'nearest')
    end

    gSounds = {
        land = love.audio.newSource('assets/sounds/land.mp3', 'static'),
        jump = love.audio.newSource('assets/sounds/jump.mp3', 'static'),
        shoot = love.audio.newSource('assets/sounds/shoot.ogg', 'static'),
        victory = love.audio.newSource('assets/sounds/victory.mp3', 'static'),
        enemyHit = love.audio.newSource('assets/sounds/hit.ogg', 'static'),
        hurt = love.audio.newSource('assets/sounds/hurt.wav', 'static')
    }

    gMusic = {
        menu = love.audio.newSource('assets/music/menu.mp3', 'stream'),
        level1 = love.audio.newSource('assets/music/level1.mp3', 'stream'),
        level2 = love.audio.newSource('assets/music/level2.mp3', 'stream'),
        boss1 = love.audio.newSource('assets/music/boss1_theme.mp3', 'stream'),
        boss2 = love.audio.newSource('assets/music/boss2_theme.mp3', 'stream')
    }

    for key, track in pairs(gMusic) do
        track:setLooping(true)
        track:setVolume(0.5)
    end

    push:setupScreen(VIRTUAL_WIDTH, VIRTUAL_HEIGHT, WINDOW_WIDTH, WINDOW_HEIGHT, {
        fullscreen = false,
        resizable = true,
        vsync = true
    })

    Gamestate.switch(Menu)
end

function love.resize(w, h)
    push:resize(w, h)
end

function love.update(dt)
    Gamestate.update(dt)
end

function love.keypressed(key)
    
    if key == 'f11' then
        push:switchFullscreen()
    end

    
    Gamestate.keypressed(key)
end

function love.draw()
    push:start()
        Gamestate.draw()
    push:finish()
end

function updateVolume()
    
    for _, track in pairs(gMusic) do
        track:setVolume(_G.musicVolume)
    end
    
    for _, sound in pairs(gSounds) do
        sound:setVolume(_G.sfxVolume)
    end
end