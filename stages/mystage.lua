-- mystage.lua
-- Rebuilds the default "stage" background using Psych Engine's built-in
-- shared textures (stageback, stagefront, stage_light, stagecurtains).
-- Replace these with your own images in images/ when you make a real stage.

function onCreate()
	makeLuaSprite('stageback', 'stageback', -600, -200)
	setScrollFactor('stageback', 0.9, 0.9)
	addLuaSprite('stageback', false)

	makeLuaSprite('stagefront', 'stagefront', -650, 600)
	setScrollFactor('stagefront', 0.9, 0.9)
	scaleObject('stagefront', 1.1, 1.1)
	addLuaSprite('stagefront', false)

	if not lowQuality then
		makeLuaSprite('stagelightL', 'stage_light', -125, -100)
		setScrollFactor('stagelightL', 0.9, 0.9)
		scaleObject('stagelightL', 1.1, 1.1)
		addLuaSprite('stagelightL', false)

		makeLuaSprite('stagelightR', 'stage_light', 1225, -100)
		setScrollFactor('stagelightR', 0.9, 0.9)
		scaleObject('stagelightR', 1.1, 1.1)
		setProperty('stagelightR.flipX', true)
		addLuaSprite('stagelightR', false)

		makeLuaSprite('stagecurtains', 'stagecurtains', -500, -300)
		setScrollFactor('stagecurtains', 1.3, 1.3)
		scaleObject('stagecurtains', 0.9, 0.9)
		addLuaSprite('stagecurtains', true) -- in front of the characters
	end
end
