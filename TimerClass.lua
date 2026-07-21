--!strict
--!optimize 2

--[[
    Class: Timer

    Description:
        Timer is a module that handles the creation of timers, and gives control of timers through methods.

    Usage:
        local obj = Timer.new(...)
        obj._callback = function() -- you write your function or pass it one
		obj._step = function() - you write your function or pass it one
		obj:Start()
		

    Notes:
        - Keep this module single-responsibility
]]

--// Types

export type Timer = {
	time: number,
	id: string,
	secondLength: number,
	elapsed: number,
	timeRemaining: number,
	isRunning: boolean,
	isPaused: boolean,
	_callback: () -> (),
	_step: () -> (),

	Start: (self: Timer, isLooped: boolean?) -> (),
	Pause: (self: Timer) -> (),
	Resume: (self: Timer) -> (),
	Reset: (self: Timer) -> (),
	Destroy: (self: Timer) -> (),
	Stop: (self: Timer) -> (),
}


--// Class
local Timer = {}
Timer.__index = Timer
Timer.ActiveTimers = {}


--// Constructor
function Timer.new(time: number, id: string, secondLength: number?): (Timer)
	local self = setmetatable({

		time = time,
		id = id,
		secondLength = secondLength or 1,
		elapsed = 0,
		timeRemaining = time,
		isRunning = false,
		isPaused = false,
		_callback = function() end, 
		_step = function() end,

	}, Timer)

	Timer.ActiveTimers[id] = self
	return (self:: any):: Timer
end

--// Public Methods

-- Start
function Timer:Start(isLooped: boolean?): ()
	local timer = self :: Timer

	if timer.isRunning then
		return
	end

	timer.isRunning = true

	task.spawn(function()
		while timer.isRunning do
			task.wait(timer.secondLength)

			if timer.isPaused then
				continue
			end

			timer.elapsed += 1
			timer.timeRemaining -= 1
			timer._step()

			if timer.timeRemaining <= 0 then
				timer._callback()

				if isLooped then
					timer:Reset()
				else
					timer:Stop()
				end
			end
		end
	end)
end

-- Stop
function Timer:Stop(): ()
	self.isRunning = false

	self:Destroy()
end

-- pause
function Timer:Resume(): ()
	self.isPaused = false
end

-- Destroy
function Timer:Destroy(): ()
	Timer.ActiveTimers[self.id] = nil
end

-- Pause
function Timer:Pause(): ()
	self.isPaused = true
end

-- Reset
function Timer:Reset(): ()
	self.elapsed = 0
	self.timeRemaining = self.time

	warn(`[{script}] Resetted {self.id}`)
end

--// Return
return Timer
