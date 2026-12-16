

--We will send tables from the Server to Client through here

if SERVER then

    --PrintTable(list.Get("NPC"))

    --SERVER weapons
    util.AddNetworkString("DRAGON_DTRIG_UpdateWeaponsListToCL")
    util.AddNetworkString("DRAGON_DTRIG_UpdateWeaponsListFromCL")

    net.Receive( "DRAGON_DTRIG_UpdateWeaponsListFromCL", function()
    
        local ply = net.ReadEntity()

        if ( !IsValid(ply) ) then return end

        net.Start("DRAGON_DTRIG_UpdateWeaponsListToCL")
        net.WriteTable( list.Get("Weapon"))
        net.Send(ply)

    end)

    --SERVER Ammos
    util.AddNetworkString("DRAGON_DTRIG_UpdateAmmosListToCL")
    util.AddNetworkString("DRAGON_DTRIG_UpdateAmmosListFromCL")

    net.Receive( "DRAGON_DTRIG_UpdateAmmosListFromCL", function()
    
        local ply = net.ReadEntity()

        if ( !IsValid(ply) ) then return end

        net.Start("DRAGON_DTRIG_UpdateAmmosListToCL")
        net.WriteTable( game.GetAmmoTypes() )
        net.Send(ply)

    end)

    --NPCS Table
    util.AddNetworkString("DRAGON_DTRIG_UpdateNPCListToCL")
    util.AddNetworkString("DRAGON_DTRIG_UpdateNPCListFromCL")

    net.Receive( "DRAGON_DTRIG_UpdateNPCListFromCL", function()
    
        local ply = net.ReadEntity()

        if ( !IsValid(ply) ) then return end

        net.Start("DRAGON_DTRIG_UpdateNPCListToCL")
        net.WriteTable( list.Get("NPC") )
        net.Send(ply)

    end)


    --NPCS Weps

    util.AddNetworkString("DRAGON_DTRIG_UpdateNPCWeaponsListToCL")
    util.AddNetworkString("DRAGON_DTRIG_UpdateNPCWeaponsListFromCL")

    net.Receive( "DRAGON_DTRIG_UpdateNPCWeaponsListFromCL", function()
    
        local ply = net.ReadEntity()

        if ( !IsValid(ply) ) then return end

        net.Start("DRAGON_DTRIG_UpdateNPCWeaponsListToCL")
        net.WriteTable( list.Get("NPCUsableWeapons") )
        net.Send(ply)

    end)

    --Server Weapons

    util.AddNetworkString("DRAGON_DTRIG_UpdateMaterialsListToCL")
    util.AddNetworkString("DRAGON_DTRIG_UpdateMaterialsListFromCL")

    net.Receive( "DRAGON_DTRIG_UpdateMaterialsListFromCL", function()
    
        local ply = net.ReadEntity()

        if ( !IsValid(ply) ) then return end

        net.Start("DRAGON_DTRIG_UpdateMaterialsListToCL")
        net.WriteTable( list.Get("OverrideMaterials"))
        net.Send(ply)

    end)


end

if CLIENT then

    --Server weapons
    D_DTrigs_ServerWeapons = D_DTrigs_ServerWeapons or {}

    net.Receive("DRAGON_DTRIG_UpdateWeaponsListToCL", function()
    
        local tbl = net.ReadTable()

        D_DTrigs_ServerWeapons = tbl

    end)

    --Server Ammos

    D_DTrigs_ServerAmmos = D_DTrigs_ServerAmmos or {}

    net.Receive("DRAGON_DTRIG_UpdateAmmosListToCL", function()
    
        local tbl = net.ReadTable()

        D_DTrigs_ServerAmmos = tbl

    end)

    D_DTrigs_ServerNpcClasses = D_DTrigs_ServerNpcClasses or {}

    --NPCS Classes Table
    net.Receive("DRAGON_DTRIG_UpdateNPCListToCL", function()
    
        local tbl = net.ReadTable()

        D_DTrigs_ServerNpcClasses = tbl

    end)

    --USable NPC Weapons Table

    D_DTrigs_ServerNPCWeapons = D_DTrigs_ServerNPCWeapons or {}

    net.Receive("DRAGON_DTRIG_UpdateNPCWeaponsListToCL", function()
    
        local tbl = net.ReadTable()

        D_DTrigs_ServerNPCWeapons = tbl

    end)

    D_DTrigs_ServerMaterials = D_DTrigs_ServerMaterials or {}

    net.Receive("DRAGON_DTRIG_UpdateMaterialsListToCL", function()
    
        local tbl = net.ReadTable()

        D_DTrigs_ServerMaterials = tbl

    end)



    --HookFinal

    hook.Add( "InitPostEntity", "DRAGON_DTRIGS_ReceiveServerTables", function()
    
        net.Start("DRAGON_DTRIG_UpdateWeaponsListFromCL")
        net.WriteEntity(LocalPlayer())
        net.SendToServer()

        net.Start("DRAGON_DTRIG_UpdateAmmosListFromCL")
        net.WriteEntity(LocalPlayer())
        net.SendToServer()

        net.Start("DRAGON_DTRIG_UpdateNPCListFromCL")
        net.WriteEntity(LocalPlayer())
        net.SendToServer()

        net.Start("DRAGON_DTRIG_UpdateNPCWeaponsListFromCL")
        net.WriteEntity(LocalPlayer())
        net.SendToServer()

        net.Start("DRAGON_DTRIG_UpdateMaterialsListFromCL")
        net.WriteEntity(LocalPlayer())
        net.SendToServer()
    
    
    end)

end