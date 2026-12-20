--[[
	customHUD.lua  -  "My Mod"
	Hides Psych Engine's default health bar, icons, score text and time bar,
	and draws a clean minimal HUD instead:

	  • a big score number with a soft bounce on every note hit
	  • a slim health line that pulses on hits and turns red when you're low
	  • a stats line (accuracy · misses · combo · FC rating)
	  • a thin song-progress line with elapsed / total time

	Works on Psych Engine 0.6.x, 0.7.x and 1.0.
	Everything is drawn on camHUD and flips automatically for downscroll.
]]

---------------------------------------------------------------- settings
local FONT        = 'vcr.ttf'
local ACCENT      = '31B0D1'   -- fallback; replaced by BF's health bar colour
local LOW_COLOR   = 'FF5A5A'
local BAR_W, BAR_H  = 360, 4   -- health line
local TIME_W, TIME_H = 240, 3  -- progress line
local HIT_BOUNCE  = 1.08       -- score scale on a normal hit
local SICK_BOUNCE = 1.14       -- score scale on a "sick"
local EASE_SPEED  = 12         -- higher = snappier return to rest

---------------------------------------------------------------- state
local enabled    = true
local scoreScale = 1
local barPulse   = 1
local missFlash  = 0
local shake      = 0
local shownHp    = 1
local shownScore = 0
local scoreBaseX = 0

---------------------------------------------------------------- helpers
local function commas(n)
	local s = tostring(math.floor(n + 0.5))
	local k
	repeat s, k = s:gsub('^(-?%d+)(%d%d%d)', '%1,%2') until k == 0
	return s
end

local function clock(ms)
	if ms == nil or ms < 0 then ms = 0 end
	local t = math.floor(ms / 1000)
	return string.format('%d:%02d', math.floor(t / 60), t % 60)
end

local function lerp(a, b, t) return a + (b - a) * t end

local function hide(obj)
	setProperty(obj .. '.visible', false)
end

local function hideDefaultHUD()
	for _, obj in ipairs({'healthBar', 'iconP1', 'iconP2', 'scoreTxt', 'timeBar', 'timeTxt'}) do
		hide(obj)
	end
	-- 0.6.x keeps the bar backgrounds as separate sprites
	if version ~= nil and string.sub(version, 1, 3) == '0.6' then
		hide('healthBarBG')
		hide('timeBarBG')
	end
end

local function bfColor()
	local c = getProperty('boyfriend.healthColorArray')
	if type(c) == 'table' and #c >= 3 then
		return string.format('%02X%02X%02X', c[1], c[2], c[3])
	end
	return ACCENT
end

local function makeBar(tag, x, y, w, h, color, alpha)
	makeLuaSprite(tag, '', x, y)
	makeGraphic(tag, w, h, 'FFFFFF')
	setObjectCamera(tag, 'hud')
	setProperty(tag .. '.color', getColorFromHex(color))
	setProperty(tag .. '.alpha', alpha)
	addLuaSprite(tag, true)
end

local function makeText(tag, txt, w, x, y, size, color)
	makeLuaText(tag, txt, w, x, y)
	setTextFont(tag, FONT)
	setTextSize(tag, size)
	setTextColor(tag, color)
	setTextAlignment(tag, 'center')
	setTextBorder(tag, 1.5, '000000')
	setObjectCamera(tag, 'hud')
	addLuaText(tag)
end

local HUD_OBJECTS = {'hudScore', 'hudStats', 'hpTrack', 'hpFill', 'timeTrack', 'timeFill', 'hudTime'}

---------------------------------------------------------------- build
function onCreatePost()
	hideDefaultHUD()
	if hideHud then enabled = false return end -- respect the player's "Hide HUD" option

	ACCENT = bfColor()
	local sw, sh = screenWidth or 1280, screenHeight or 720
	local cx = sw / 2

	-- bottom block (score + health + stats) sits opposite the strums
	local barY   = downscroll and 92 or (sh - 58)
	local scoreY = barY - 40
	local statsY = barY + 12
	-- progress line sits on the same side as the strums, at the very edge
	local timeY  = downscroll and (sh - 18) or 14

	makeText('hudScore', '0', 400, cx - 200, scoreY, 30, 'FFFFFF')
	scoreBaseX = cx - 200

	makeBar('hpTrack', cx - BAR_W / 2, barY, BAR_W, BAR_H, 'FFFFFF', 0.18)
	makeBar('hpFill',  cx - BAR_W / 2, barY, BAR_W, BAR_H, ACCENT, 1)
	setProperty('hpFill.origin.x', 0)

	makeText('hudStats', '', 600, cx - 300, statsY, 14, 'DDDDDD')
	setTextBorder('hudStats', 1, '000000')

	makeBar('timeTrack', cx - TIME_W / 2, timeY, TIME_W, TIME_H, 'FFFFFF', 0.18)
	makeBar('timeFill',  cx - TIME_W / 2, timeY, TIME_W, TIME_H, 'FFFFFF', 0.85)
	setProperty('timeFill.origin.x', 0)
	setProperty('timeFill.scale.x', 0)

	makeText('hudTime', '0:00 / 0:00', 200, cx + TIME_W / 2 + 10, timeY - 6, 12, 'BBBBBB')
	setTextAlignment('hudTime', 'left')
	setTextBorder('hudTime', 1, '000000')

	-- start invisible, fade in with the countdown
	for _, obj in ipairs(HUD_OBJECTS) do
		setProperty(obj .. '.alpha', 0)
	end
end

function onCountdownStarted()
	if not enabled then return end
	local target = {hudScore = 1, hudStats = 1, hpTrack = 0.18, hpFill = 1,
	                timeTrack = 0.18, timeFill = 0.85, hudTime = 1}
	for _, obj in ipairs(HUD_OBJECTS) do
		doTweenAlpha('hudFade_' .. obj, obj, target[obj], 0.6, 'quadOut')
	end
end

function onSongStart()
	hideDefaultHUD() -- some versions re-show the time bar when the song starts
end

---------------------------------------------------------------- reactions
function goodNoteHit(id, dir, noteType, isSustainNote)
	if not enabled or isSustainNote then return end
	local rating = getPropertyFromGroup('notes', id, 'rating')
	scoreScale = (rating == 'sick') and SICK_BOUNCE or HIT_BOUNCE
	barPulse = 2.2
end

function noteMiss(id, dir, noteType, isSustainNote)
	if not enabled then return end
	missFlash = 1
	shake = 6
end

function noteMissPress(dir) -- ghost-tapping off
	noteMiss(0, dir, '', false)
end

---------------------------------------------------------------- per-frame
function onUpdatePost(elapsed)
	if not enabled then return end
	local k = math.min(1, elapsed * EASE_SPEED)

	-- score (counts up smoothly) + bounce
	local score = getProperty('songScore') or 0
	shownScore = lerp(shownScore, score, math.min(1, elapsed * 15))
	if math.abs(score - shownScore) < 1 then shownScore = score end
	setTextString('hudScore', commas(shownScore))

	scoreScale = lerp(scoreScale, 1, k)
	setProperty('hudScore.scale.x', scoreScale)
	setProperty('hudScore.scale.y', scoreScale)

	shake = lerp(shake, 0, k)
	setProperty('hudScore.x', scoreBaseX + (math.random() * 2 - 1) * shake)

	-- health line
	local hp = getProperty('health') or 1
	shownHp = lerp(shownHp, hp, math.min(1, elapsed * 10))
	setProperty('hpFill.scale.x', math.max(0, math.min(1, shownHp / 2)))
	setProperty('hpFill.color', getColorFromHex(hp < 0.4 and LOW_COLOR or ACCENT))

	barPulse = lerp(barPulse, 1, k)
	setProperty('hpFill.scale.y', barPulse)
	setProperty('hpTrack.scale.y', barPulse)

	-- stats line
	local misses = getProperty('songMisses') or 0
	local hits   = getProperty('songHits') or 0
	local combo  = getProperty('combo') or 0
	local fc     = getProperty('ratingFC') or ''
	local acc    = '--'
	if hits + misses > 0 then
		acc = string.format('%.2f%%', (getProperty('ratingPercent') or 0) * 100)
	end
	local stats = acc .. '  |  ' .. misses .. ' MISS  |  ' .. combo .. 'x'
	if fc ~= '' and hits + misses > 0 then stats = stats .. '  |  ' .. fc end
	setTextString('hudStats', stats)

	missFlash = lerp(missFlash, 0, math.min(1, elapsed * 5))
	if missFlash > 0.05 then
		setTextColor('hudStats', LOW_COLOR)
	else
		setTextColor('hudStats', 'DDDDDD')
	end

	-- progress line
	local len = getProperty('songLength') or 0
	local pos = getSongPosition() or 0
	if len > 0 then
		setProperty('timeFill.scale.x', math.max(0, math.min(1, pos / len)))
		setTextString('hudTime', clock(pos) .. ' / ' .. clock(len))
	end
end
