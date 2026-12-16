AddCSLuaFile()

DEFINE_BASECLASS( "base_anim" )

ENT.PrintName = D_DTrigs_T("Универсальный спавнер")
ENT.Author = "Dragonred"
ENT.Information = D_DTrigs_T("Создаёт спавнер, который при загрузке сохранения телепортирует игроков в эту позицию и затем удаляется. Красная линия показывает, куда игроки будут смотреть после телепорта.")
ENT.Category = D_DTrigs_T("Dragonred - Динамические триггеры")

ENT.Editable = false
ENT.Spawnable = true
ENT.AdminOnly = false


function ENT:SetupDataTables()
    
end

if SERVER then

    --Duplicator function, what save files will run on load

    duplicator.RegisterEntityClass("d_dynamictriggers_universalspawner", function(ply, data)

        local univ_spawner = ents.Create( "d_dynamictriggers_universalspawner" )

        if ( univ_spawner ) then

            univ_spawner:SetPos( data.Pos )
            univ_spawner:SetAngles( data.Angle )

            univ_spawner:Spawn()
            univ_spawner:Activate()

            univ_spawner:SetCollisionGroup(COLLISION_GROUP_WEAPON)

            univ_spawner:Teleport_Players(data.Pos, univ_spawner:GetAngles())

            return univ_spawner
        end

    end, "Data")

end

function ENT:Initialize()

    if ( CLIENT ) then return end

    self:SetModel("models/hunter/plates/plate1x1.mdl")
    
    self:SetRenderMode(RENDERMODE_TRANSALPHA)

    self:DrawShadow(false)

    self:SetColor(Color(0,0,0,255))

    self:RebuildPhysics()

    self:SetCollisionGroup(COLLISION_GROUP_WEAPON)

    --remove any other universal spawners

    for _, spas in ipairs( ents.FindByClass("d_dynamictriggers_universalspawner") ) do

        if ( spas == self ) then
            continue
        end

        spas:Remove()

    end

end

local function continue_co( co, delay )

    if ( !co ) then return end

    D_Timer_DTrigs( delay, 1, function()
        coroutine.resume(co)
    end)

end

ENT.PlysTeleported = 0

function ENT:Teleport_Players(pos, ang)

    for _, p in ipairs( player.GetAll() ) do

        local tp_co = coroutine.create( function(p, tp_co)
                
            local a = p:GetNWInt( "D_DTrigs_ScreenFade" )
        
            while( a < 265 ) do
                a = a + 10
                p:SetNWInt("D_DTrigs_ScreenFade", a )
                coroutine.yield(continue_co(tp_co, 0.002))
            end

            --from cmd_hooks
            p:SetNWFloat("D_DTRIG_KILLMOVEMENT", CurTime() + 0.2 )
            coroutine.yield(continue_co(tp_co, 0.05))

            p:SetPos( pos )
            p:SetEyeAngles( Angle( 0, ang.y, 0 ) )
            
            --Here's the function
            D_DTrig_SpawnTPProtectionSync(p)

            p:SetMoveType(MOVETYPE_WALK)

            coroutine.yield(continue_co(tp_co, 0.25))

            while( a > 0 ) do
                a = a - 8
                p:SetNWInt("D_DTrigs_ScreenFade", a )
                coroutine.yield(continue_co(tp_co, 0.002))
            end


        end)

        coroutine.resume( tp_co, p, tp_co )

    end 

    self:Remove()

end


--Do not allow to be duped by tool

function ENT:CanTool( ply, trace, mode, tool, button )

	if ( mode == "duplicator" ) then 
        
        ply:PrintMessage( HUD_PRINTTALK, D_DTrigs_T("Универсальные спавнеры нельзя копировать."))

        return false 
    end

	return true

end

function ENT:RebuildPhysics()

    self:PhysicsInit( SOLID_VPHYSICS )
    self:SetMoveType( MOVETYPE_NONE )
    self:SetSolid( SOLID_VPHYSICS )

    self:PhysWake()

end


function ENT:Think()

    return true
end

function ENT:Draw()

    self:DrawModel()

    self:SetMaterial("models/wireframe")
    self:SetColor( Color(10, 10, 230, 255 ))

    render.DrawLine( self:GetPos(), self:GetPos() + self:GetAngles():Forward() * 50, Color( 255, 15, 15 ), false )

    local pos = self:GetPos() + self:GetUp() * 2.9 + self:GetForward() * -9.4 + self:GetRight() * -11.5
    local ang = self:GetAngles()
    ang:RotateAroundAxis( ang:Up(), -360 )

	cam.Start3D2D( pos, ang, 0.65 )

        draw.DrawText( ">", "DermaLarge", 0, 0, Color( 210, 25, 255, 255 ),  TEXT_ALIGN_LEFT)

	cam.End3D2D()

end

