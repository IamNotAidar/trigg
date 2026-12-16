--Named Timers
D_Timers_DTrigs = D_Timers_DTrigs or {}

function D_AddTimer_DTrigs( name, delay, repeats, func )

    D_Timers_DTrigs[#D_Timers_DTrigs + 1] = { Name = name, Delay = CurTime() + delay, OG_Delay = delay, repeats = repeats, Func = func }

end

function D_RemoveTimer_DTrigs( name )

    for _, t in ipairs( D_Timers_DTrigs ) do
        if ( t.Name == name ) then
            table.remove(D_Timers_DTrigs, _)
            return
        end
    end

end

function D_ProcessTimers_DTrigs()

    if ( #D_Timers_DTrigs <= 0 ) then return end

    for _, t in ipairs( D_Timers_DTrigs ) do

        if ( t.Delay >= CurTime() ) then continue end

        if ( t.repeats > 1 ) then
            t.Delay = CurTime() + t.OG_Delay 
            t.Func()
            t.repeats = t.repeats - 1
            continue
        end

        t.Delay = CurTime() + t.OG_Delay 
        t.Func()
        table.remove(D_Timers_DTrigs, _)
        continue

    end

end


hook.Add("Think", "DRAGON_Timers_DTrigs", D_ProcessTimers_DTrigs )

--No Name Timers

D_NoNameTimers_DTrigs = {}

function D_Timer_DTrigs( delay, reps, func )

    D_NoNameTimers_DTrigs[#D_NoNameTimers_DTrigs + 1] = { initial_delay = delay, delay = CurTime() + delay, reps = reps, completed_reps = 0, action = func }

end

function D_ProcessNoNameTimers_DTrigs()

    for _, timer in ipairs( D_NoNameTimers_DTrigs ) do

        if ( timer.delay < CurTime() ) then
            timer.action()
            timer.completed_reps = timer.completed_reps + 1
            if ( timer.completed_reps >= timer.reps ) then
                table.remove( D_NoNameTimers_DTrigs, _ )
                continue
            end
            timer.delay = CurTime() + timer.initial_delay
            continue
        end

    end

end

hook.Add("Think", "DRAGON_NoNameTimers_DTrigs", D_ProcessNoNameTimers_DTrigs )