-- Floppy Ball (LÖVE / Love2D)

local textures = {}
local gameState = "start" -- "start", "play", "gameover"
local score = 0
local highScore = 0

-- Cute ball properties
local ball = {
    x = 120,
    y = 300,
    radius = 18,
    vy = 0,
    gravity = 1100,
    flapForce = -360,
    rotation = 0,
    scaleX = 1,
    scaleY = 1
}

-- Pipe & ground properties
local pipes = {}
local pipeTimer = 0
local pipeInterval = 1.65
local pipeSpeed = 190
local pipeGap = 155
local pipeWidth = 70
local groundHeight = 80
local groundScroll = 0

-- Helper to safely load textures from Texture/ folder
local function loadTexture(path)
    if love.filesystem.getInfo(path) then
        local img = love.graphics.newImage(path)
        img:setFilter("linear", "linear")
        return img
    end
    return nil
end

function love.load()
    math.randomseed(os.time())

    -- Load your custom textures
    textures.ball = loadTexture("Texture/ball.png")
    textures.pipe = loadTexture("Texture/pipe.png")
    textures.bg = loadTexture("Texture/bg.png")
    textures.ground = loadTexture("Texture/ground.png")

    -- Set a cute readable font
    fontLarge = love.graphics.newFont(36)
    fontMedium = love.graphics.newFont(20)
end

local function resetGame()
    ball.y = 300
    ball.vy = 0
    ball.rotation = 0
    ball.scaleX = 1
    ball.scaleY = 1
    pipes = {}
    pipeTimer = 0
    score = 0
    gameState = "play"
end

local function spawnPipe()
    local minTop = 70
    local maxTop = love.graphics.getHeight() - groundHeight - pipeGap - 70
    local topHeight = math.random(minTop, maxTop)

    table.insert(pipes, {
        x = love.graphics.getWidth() + 20,
        topHeight = topHeight,
        passed = false
    })
end

local function checkCollision(pipe)
    local bx, by, br = ball.x, ball.y, ball.radius - 3 -- slightly forgiving hitbox

    -- Top pipe box
    if bx + br > pipe.x and bx - br < pipe.x + pipeWidth and by - br < pipe.topHeight then
        return true
    end

    -- Bottom pipe box
    local bottomY = pipe.topHeight + pipeGap
    if bx + br > pipe.x and bx - br < pipe.x + pipeWidth and by + br > bottomY then
        return true
    end

    return false
end

function love.update(dt)
    -- Smoothly recover ball squish/stretch
    ball.scaleX = ball.scaleX + (1 - ball.scaleX) * 10 * dt
    ball.scaleY = ball.scaleY + (1 - ball.scaleY) * 10 * dt

    if gameState == "start" then
        -- Cute gentle bobbing animation on title screen
        ball.y = 290 + math.sin(love.timer.getTime() * 5) * 10
        groundScroll = (groundScroll + pipeSpeed * 0.5 * dt) % 480

    elseif gameState == "play" then
        groundScroll = (groundScroll + pipeSpeed * dt) % 480

        -- Ball physics
        ball.vy = ball.vy + ball.gravity * dt
        ball.y = ball.y + ball.vy * dt
        ball.rotation = math.min(math.max(ball.vy / 500, -0.5), 1.2)

        -- Ceiling clamp
        if ball.y - ball.radius < 0 then
            ball.y = ball.radius
            ball.vy = 0
        end

        -- Ground collision
        if ball.y + ball.radius >= love.graphics.getHeight() - groundHeight then
            ball.y = love.graphics.getHeight() - groundHeight - ball.radius
            gameState = "gameover"
        end

        -- Pipe spawning
        pipeTimer = pipeTimer + dt
        if pipeTimer >= pipeInterval then
            pipeTimer = 0
            spawnPipe()
        end

        -- Update pipes
        for i = #pipes, 1, -1 do
            local p = pipes[i]
            p.x = p.x - pipeSpeed * dt

            -- Score point
            if not p.passed and p.x + pipeWidth < ball.x then
                p.passed = true
                score = score + 1
                if score > highScore then
                    highScore = score
                end
            end

            -- Check hit
            if checkCollision(p) then
                gameState = "gameover"
            end

            -- Remove off-screen pipes
            if p.x + pipeWidth < -50 then
                table.remove(pipes, i)
            end
        end
    end
end

local function flap()
    if gameState == "start" then
        resetGame()
        ball.vy = ball.flapForce
        ball.scaleX, ball.scaleY = 1.25, 0.75
    elseif gameState == "play" then
        ball.vy = ball.flapForce
        -- Cute squash & stretch effect on jump
        ball.scaleX, ball.scaleY = 1.25, 0.75
    elseif gameState == "gameover" then
        resetGame()
    end
end

function love.keypressed(key)
    if key == "space" or key == "up" or key == "w" then
        flap()
    elseif key == "escape" then
        love.event.quit()
    end
end

function love.mousepressed(x, y, button)
    if button == 1 then
        flap()
    end
end

function love.draw()
    local w, h = love.graphics.getWidth(), love.graphics.getHeight()

    -- 1. Background
    love.graphics.setColor(1, 1, 1)
    if textures.bg then
        love.graphics.draw(textures.bg, 0, 0, 0, w / textures.bg:getWidth(), h / textures.bg:getHeight())
    else
        -- Cute pastel sky fallback
        love.graphics.clear(0.75, 0.92, 1.0)
    end

    -- 2. Pipes
    for _, p in ipairs(pipes) do
        local bottomY = p.topHeight + pipeGap
        local bottomHeight = h - groundHeight - bottomY

        if textures.pipe then
            love.graphics.setColor(1, 1, 1)
            local pw, ph = textures.pipe:getWidth(), textures.pipe:getHeight()
            -- Top pipe (flipped vertically)
            love.graphics.draw(textures.pipe, p.x, p.topHeight, 0, pipeWidth / pw, -p.topHeight / ph)
            -- Bottom pipe
            love.graphics.draw(textures.pipe, p.x, bottomY, 0, pipeWidth / pw, bottomHeight / ph)
        else
            -- Cute pastel mint pipe fallback
            love.graphics.setColor(0.55, 0.90, 0.68)
            love.graphics.rectangle("fill", p.x, 0, pipeWidth, p.topHeight, 10, 10)
            love.graphics.rectangle("fill", p.x, bottomY, pipeWidth, bottomHeight, 10, 10)
            love.graphics.setColor(0.35, 0.72, 0.50)
            love.graphics.setLineWidth(3)
            love.graphics.rectangle("line", p.x, 0, pipeWidth, p.topHeight, 10, 10)
            love.graphics.rectangle("line", p.x, bottomY, pipeWidth, bottomHeight, 10, 10)
        end
    end

    -- 3. Ground
    local groundY = h - groundHeight
    if textures.ground then
        love.graphics.setColor(1, 1, 1)
        local gw, gh = textures.ground:getWidth(), textures.ground:getHeight()
        local scaleX = w / gw
        local scaleY = groundHeight / gh
        love.graphics.draw(textures.ground, -groundScroll, groundY, 0, scaleX, scaleY)
        love.graphics.draw(textures.ground, w - groundScroll, groundY, 0, scaleX, scaleY)
    else
        -- Cute pastel cream/pink ground fallback
        love.graphics.setColor(0.98, 0.85, 0.72)
        love.graphics.rectangle("fill", 0, groundY, w, groundHeight)
        love.graphics.setColor(0.65, 0.92, 0.62)
        love.graphics.rectangle("fill", 0, groundY, w, 16)
    end

    -- 4. Flop Ball
    love.graphics.push()
    love.graphics.translate(ball.x, ball.y)
    love.graphics.rotate(ball.rotation)
    love.graphics.scale(ball.scaleX, ball.scaleY)

    if textures.ball then
        love.graphics.setColor(1, 1, 1)
        local bw, bh = textures.ball:getWidth(), textures.ball:getHeight()
        local targetSize = ball.radius * 2.2
        love.graphics.draw(textures.ball, 0, 0, 0, targetSize / bw, targetSize / bh, bw / 2, bh / 2)
    else
        -- Cute pink ball with cheeks & eyes fallback
        love.graphics.setColor(1.0, 0.55, 0.70)
        love.graphics.circle("fill", 0, 0, ball.radius)
        love.graphics.setColor(0.2, 0.2, 0.25)
        love.graphics.circle("fill", 7, -4, 3) -- eye
        love.graphics.setColor(1.0, 0.35, 0.50)
        love.graphics.circle("fill", 4, 3, 4)  -- blush
    end
    love.graphics.pop()

    -- 5. UI & Score
    love.graphics.setFont(fontLarge)
    if gameState == "play" then
        love.graphics.setColor(0.2, 0.2, 0.3, 0.4)
        love.graphics.printf(tostring(score), 2, 42, w, "center")
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf(tostring(score), 0, 40, w, "center")
    elseif gameState == "start" then
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf("Floppy Ball", 0, 140, w, "center")
        love.graphics.setFont(fontMedium)
        love.graphics.printf("Click or Press Space to Flopping!", 0, 195, w, "center")
    elseif gameState == "gameover" then
        -- Cute rounded card
        love.graphics.setColor(1, 1, 1, 0.92)
        love.graphics.rectangle("fill", w / 2 - 140, 190, 280, 190, 20, 20)

        love.graphics.setColor(1.0, 0.45, 0.60)
        love.graphics.printf("Oops!", 0, 205, w, "center")

        love.graphics.setFont(fontMedium)
        love.graphics.setColor(0.3, 0.3, 0.4)
        love.graphics.printf("Score: " .. score, 0, 265, w, "center")
        love.graphics.printf("Best: " .. highScore, 0, 295, w, "center")
        love.graphics.printf("Space / Click to Retry", 0, 338, w, "center")
    end
end
