local images = {}
local sounds = {}
local planets = {}

local player = { x = 254, y = 550, w = 32, h = 32, angle = 0, dx = 0, dy = 0, speed = 400}

local currentPlanet = nil
local lastPlanet = nil
local orbitAngle = 0
local highestPlanetY = 500
local score = 0
local highScore = 0

local gameOver = false
local menu = true

local function drawSprite(image, box)
    local scaleX = box.w / image:getWidth()
    local scaleY = box.h / image:getHeight()
    local originX = image:getWidth() / 2
    local originY = image:getHeight() / 2

    love.graphics.draw(image, box.x + box.w / 2, box.y + box.h / 2, box.angle or 0, scaleX, scaleY, originX, originY)
end

local function play(sound)
  sound:stop()
  sound:play()
end

local function spawnPlanet(yPos)
  --picks planet
  local pick = math.random(1, 3)
  local w, h, orbitDist, spinSpeed, sprite

  if pick == 1 then
    w, h, orbitDist, spinSpeed, sprite = 128, 128, 82, 2.0, images.planet_big
  elseif pick == 2 then
    w, h, orbitDist, spinSpeed, sprite = 64, 64, 50, 2.5, images.planet_med
  elseif pick == 3 then
    w, h, orbitDist, spinSpeed, sprite = 32, 32, 35, 3, images.planet_small
  end

  --dont spawn off screen
  local x = math.random(50, 490 - w)

  --spin
  if math.random(1, 2) == 1 then
    spinSpeed = -spinSpeed
  end

  table.insert(planets, {x  = x, y = yPos, w = w, h = h, orbitDist = orbitDist, spinSpeed = spinSpeed, sprite = sprite})

end

local function resetGame()
  gameOver = false
  score = 0
  planets = {}
  lastPlanet = nil
  orbitAngle = 0

  table.insert(planets, { x = 222, y = 520, w = 128, h = 128, orbitDist = 82, spinSpeed = 2.0, sprite = images.planet_big, visited = true})
  currentPlanet = planets[1]

  for i = 1, 5 do
    highestPlanetY = 500 - (i * 155)
    spawnPlanet(highestPlanetY)
  end
end

function love.load()
  love.graphics.setDefaultFilter("nearest")
  math.randomseed(os.time())

  score_font = love.graphics.newFont(50)
  small_font = love.graphics.newFont(20)
  big_font = love.graphics.newFont(70)

  --load high score
  if love.filesystem.getInfo("highscore.txt") then
    local saved = love.filesystem.read("highscore.txt")
    highScore = tonumber(saved) or 0
  end

  --player
  images.player = love.graphics.newImage("sprites/player.png")

  --planets
  images.planet_big = love.graphics.newImage("sprites/big_planet.png")
  images.planet_med = love.graphics.newImage("sprites/med_planet.png")
  images.planet_small = love.graphics.newImage("sprites/small_planet.png")

  --sounds
  sounds.blast = love.audio.newSource("sfx/blast.wav", "static")
  sounds.button = love.audio.newSource("sfx/button.wav", "static")

  --starting planet
  table.insert(planets, { x = 222, y = 520, w = 128, h = 128, orbitDist = 82, spinSpeed = 2.0, sprite = images.planet_big, visited = true})
  currentPlanet = planets[1]

  for i = 1, 5 do
    highestPlanetY = 500 - (i * 155)
    spawnPlanet(highestPlanetY)
  end

end

function love.draw()
  for _, p in ipairs(planets) do
    love.graphics.setColor(1, 1, 1, 0.3)
    love.graphics.circle("line", p.x + p.w / 2, p.y + p.h / 2, p.orbitDist)
    love.graphics.setColor(1, 1, 1, 1)

      drawSprite(p.sprite, p)
  end

  drawSprite(images.player, player)

  --score text
  love.graphics.setFont(score_font)
  love.graphics.printf(score, 0, 20, 540, "center")

  love.graphics.setFont(small_font)
  love.graphics.printf("Best: " .. highScore, 0, 80, 540, "center")

  --menu
  if menu == true then
    love.graphics.setColor(0, 0, 0, 0.7)
    love.graphics.rectangle("fill", 0, 0, 540, 720)

    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.setFont(big_font)
    love.graphics.printf("Orbit Jumper", 0, 275, 540, "center")

    love.graphics.setFont(small_font)
    love.graphics.printf("Press SPACE", 0, 365, 540, "center")
  end

  --game over
  if gameOver == true then
    love.graphics.setColor(0, 0, 0, 0.7)
    love.graphics.rectangle("fill", 0, 0, 540, 720)

    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.setFont(big_font)
    love.graphics.printf("GAME OVER", 0, 275, 540, "center")

    love.graphics.setFont(small_font)
    love.graphics.printf("Press R to restart", 0, 365, 540, "center")
  end
end

--launch the player, just read the function
local function launchPlayer()
  if currentPlanet ~= nil then
    local moveAngle = orbitAngle + (math.pi / 2)
    if currentPlanet.spinSpeed < 0 then
      moveAngle = orbitAngle - (math.pi / 2)
    end

    play(sounds.blast)
    player.dx = math.cos(moveAngle) * player.speed
    player.dy = math.sin(moveAngle) * player.speed
    lastPlanet = currentPlanet
    currentPlanet = nil
  end
end

function love.keypressed(key)
  if menu == true then
    if key == "space" then
      menu = false
      play(sounds.button)
    end
    return
  end

  if gameOver == true then
    if key == "r" then
    resetGame()
    play(sounds.button)
    end
    return
  end


  if key == "space" then
    launchPlayer()
  end
end

function love.update(dt)
  if gameOver == true or menu == true then
    return
  end

  if currentPlanet ~= nil then
    orbitAngle = orbitAngle + currentPlanet.spinSpeed * dt

    local centerX = currentPlanet.x + currentPlanet.w / 2
    local centerY = currentPlanet.y + currentPlanet.h / 2

    player.x = (centerX + math.cos(orbitAngle) * currentPlanet.orbitDist) - player.w / 2
    player.y = (centerY + math.sin(orbitAngle) * currentPlanet.orbitDist) - player.h / 2
  else
    --flying through THE DARK UNKOWN(kinda, we know it pretty well)
    player.x = player.x + player.dx * dt
    player.y = player.y + player.dy * dt

    local px = player.x + player.w / 2
    local py = player.y + player.h / 2

    if player.x + player.w < 0 or player.x > 540 or player.y + player.h < 0 or player.y > 720 then
      gameOver = true
    end

    for _, p in ipairs(planets) do
      if p ~= lastPlanet then
        local cx = p.x + p.w / 2
        local cy = p.y + p.h / 2
        local dist = math.sqrt((px - cx) ^ 2 + (py - cy) ^ 2)

        if dist <= p.orbitDist then
          currentPlanet = p
          lastPlanet = nil
          orbitAngle = math.atan2(py - cy, px - cx)

          if not p.visited == true then
            p.visited = true
            score = score + 1

            if score > highScore then
              highScore = score
              love.filesystem.write("highscore.txt", tostring(highScore))
            end
          end

          break
        end
      end
    end
  end

  --scrolling
  local targetY = 520
  if currentPlanet ~= nil and currentPlanet.y < targetY then
    local scrollAmount = (targetY - currentPlanet.y) * 2 * dt
    player.y = player.y + scrollAmount
    highestPlanetY = highestPlanetY + scrollAmount

    for i = #planets, 1, -1 do
      local p = planets[i]
      p.y = p.y + scrollAmount

      if p.y > 720 then
        table.remove(planets, i)
      end
    end
  end

  while highestPlanetY > -150 do
    highestPlanetY = highestPlanetY - 155
    spawnPlanet(highestPlanetY)
  end
end
