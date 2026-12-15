TIMERS_VERSION = "1.1" -- Custom timers
TIMERS_THINK = 0.033--0.01

-- A basic min-heap implementation
Heap = {}
Heap.__index = Heap

local errorHandler = (debug and debug.traceback) or function(err)
    return err
end

function Heap:Create()
    local obj = {}
    setmetatable(obj, Heap)
    obj.heap = {}
    return obj
end

function Heap:Push(value)
    table.insert(self.heap, value)
    self:BubbleUp(#self.heap)
end

function Heap:Pop()
    local result = self.heap[1]
    local last = table.remove(self.heap)
    if #self.heap > 0 then
        self.heap[1] = last
        self:SinkDown(1)
    end
    return result
end

function Heap:BubbleUp(index)
    while index > 1 do
        local parent = math.floor(index / 2)
        if self.heap[index].endTime < self.heap[parent].endTime then
            self.heap[index], self.heap[parent] = self.heap[parent], self.heap[index]
            index = parent
        else
            break
        end
    end
end

function Heap:SinkDown(index)
    local left = 2 * index
    local right = left + 1
    local smallest = index

    if left <= #self.heap and self.heap[left].endTime < self.heap[smallest].endTime then
        smallest = left
    end
    if right <= #self.heap and self.heap[right].endTime < self.heap[smallest].endTime then
        smallest = right
    end
    if smallest ~= index then
        self.heap[index], self.heap[smallest] = self.heap[smallest], self.heap[index]
        self:SinkDown(smallest)
    end
end

-- Timers
Timers = Timers or {
    timersHeap = Heap:Create(),
    timersMap = {}
}

function Timers:CurrentTime()
    return GameRules:GetGameTime()
end

function Timers:Think()
    local now = self:CurrentTime()

    while #self.timersHeap.heap > 0 and self.timersHeap.heap[1].endTime <= now do
        local timer = self.timersHeap:Pop()

        local status, nextCall
        if timer.context then
            status, nextCall = xpcall(function() return timer.callback(timer.context, timer) end, errorHandler)
        else
            status, nextCall = xpcall(function() return timer.callback(timer) end, errorHandler)
        end

        if status and nextCall then
            timer.endTime = now + nextCall
            self.timersHeap:Push(timer)
        else
            self.timersMap[timer.name] = nil
            self:HandleEventError('Timer', timer.name, nextCall)
        end
    end

    return TIMERS_THINK
end

function Timers:HandleEventError(name, event, err)
    if err then
        print("Error in", name, "on event", event, ":", err)
    end
end


function Timers:RemainingTime(name)
    local timer = self.timersMap[name]
    return timer and (timer.endTime - self:CurrentTime()) or 0
end

function Timers:CreateTimer(name, args, context)
    if type(name) == "function" then
        context = args
        args = {callback = name}
        name = DoUniqueString("timer")
    elseif type(name) == "table" then
        args = name
        name = DoUniqueString("timer")
    elseif type(name) == "number" then
        args = {endTime = name, callback = args}
        name = DoUniqueString("timer")
    end
    if not args.callback then
        print("Invalid timer created:", name)
        return
    end

    local now = self:CurrentTime()
    args.endTime = (args.useOldStyle and args.endTime) or (now + (args.endTime or 0))
    args.context = context
    local timer = {
        name = name,
        endTime = args.endTime,
        callback = args.callback,
        context = context
    }

    self.timersMap[name] = timer
    self.timersHeap:Push(timer)

    return name
end

function Timers:RemoveTimer(name)
    local timer = self.timersMap[name]
    if timer then
        timer.endTime = math.huge
    end
    self.timersMap[name] = nil
end

function Timers:RemoveTimers(killAll)
    if killAll then
        self.timers = {}
    else
        for k, v in pairs(self.timersMap) do
            if not v.persist then
                v.endTime = math.huge
                self.timersMap[k] = nil
            end
        end
    end
end

function Timers:Start()
    local ent = SpawnEntityFromTableSynchronous("info_target", {targetname="timers_lua_thinker"})
    ent:SetThink(function() return Timers:Think() end, "timers", TIMERS_THINK)
end

if not next(Timers.timersMap) then Timers:Start() end

GameRules.Timers = Timers