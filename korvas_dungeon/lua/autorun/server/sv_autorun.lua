include("autorun/dungeon_config.lua") // Ensure config runs first

util.AddNetworkString("KA.Dungeon.DrawDungeon")
util.AddNetworkString("KA.Dungeon.DrawGreen")
util.AddNetworkString("KA.Dungeon.DrawNPC")
util.AddNetworkString("KA.Dungeon.UpdateNPCPhase")
util.AddNetworkString("KA.Dungeon.Save")
util.AddNetworkString("KA.Dungeon.SendToPlayer")
util.AddNetworkString("KA.Dungeon.PlayDungeon")
util.AddNetworkString("KA.Dungeon.GetPhases")

local playerMeta = FindMetaTable("Player")

function playerMeta:AllowedDungeonEdit()
    return KA.Dungeon.AllowedRanks[self:GetUserGroup()] ||
           KA.Dungeon.AllowedSteamIDs[self:SteamID()]
end
function playerMeta:SendDungeonInfo()
    net.Start("KA.Dungeon.SendToPlayer")
    net.WriteTable(KA.Dungeon.PlyDungeonInfo)
    net.Send(self)
end


KA.Dungeon.PlyDungeonInfo = KA.Dungeon.PlyDungeonInfo or {}
KA.Dungeon.Dungeons = KA.Dungeon.Dungeons or {}

local dbFuncs = {}

if KA.Dungeon.SaveMethod == "SQL" then
    dbFuncs = include("dungeon/server/sv_sql_functions.lua")
elseif KA.Dungeon.SaveMethod == "MySQL" then
    include("autorun/server/sv_mysql_config.lua")
    dbFuncs = include("dungeon/server/sv_mysqloo_functions.lua")
    dbFuncs.ConnectToDB()
elseif KA.Dungeon.SaveMethod == "data" then
    dbFuncs = include("dungeon/server/sv_data_functions.lua")
end


hook.Add("InitPostEntity", "KA.Dungeon.PopulateDungeonTable", dbFuncs.loadData)

hook.Add("PlayerInitialSpawn", "KA.Dungeon.SendDungeons", function( ply )
    if not IsValid(ply) then return end

    timer.Simple(5, function()
        ply:SendDungeonInfo()
    
    end)
end)



local function allowedEnts(copyEnts)
    local disallowedEnts = table.Copy(KA.Dungeon.DisallowedEnts)
    local newCopyEnts = {}
    for k, v in pairs(copyEnts) do
        if not (disallowedEnts[v:GetClass()] or v:IsPlayer() or v:IsNPC()) then
            table.insert(newCopyEnts, v)
        end
    end

    copyEnts = nil

    return newCopyEnts
end

net.Receive("KA.Dungeon.Save", function(len, ply)
    if not ply:AllowedDungeonEdit() then return end

    local name = net.ReadString()
    local dungeonInfo = net.ReadTable()

    if #dungeonInfo.dungeonArea < 2 then
        ply:SendLua([[ notification.AddLegacy( "No area set for dungeon", NOTIFY_GENERIC, 3 ) ]])
        return
    end

    local entPool = ents.FindInBox(dungeonInfo.dungeonArea[1], dungeonInfo.dungeonArea[2])

    entPool = allowedEnts(entPool)


    local entTable = {}

    for k, v in pairs(entPool) do
        entTable[k] = {}

        entTable[k].class = v:GetClass()
        entTable[k].model = v:GetModel()
        entTable[k].pos = v:GetPos()
        entTable[k].angles = v:GetAngles()
        entTable[k].color = v:GetColor()
        entTable[k].material = v:GetMaterial()
        
        if v.IsDatapad then // My own datapad addon
            entTable[k].IsDatapad = true 
            entTable[k].title = v.title
            entTable[k].body = v.body
            entTable[k].font = v.font
        end
    end

    entPool = nil

    dungeonInfo.build = entTable
    dungeonInfo.dungeonArea = nil
    dungeonInfo.name = name

    dbFuncs.saveData(dungeonInfo)


    timer.Simple(1, function() // Send new dungeons to all players
        local plyList = player.GetAll()

        for _, ply in pairs(plyList) do
            ply:SendDungeonInfo()
        end
    end)

end)



net.Receive("KA.Dungeon.PlayDungeon", function( len, ply )
    local dungeonKey = net.ReadUInt( 8 )
    local editMode = net.ReadBool()
    local dungeon = KA.Dungeon.Dungeons[dungeonKey]
    local tool = ply:GetTool("dungeon_creator")

    if not dungeon then
        print("Error loading dungeon with key", dungeonKey)
        return
    end

    if editMode and not ply:AllowedDungeonEdit() then 
        print(ply:Nick() .. " attempted to edit a dungeon without permissions to.")
        return
    end

    if editMode then
        tool.Phases = dungeon["phases"]
        
    end

    local largest = Vector(0,0,0)
    local smallest = Vector(0,0,0)

    for _, v in pairs(dungeon["build"]) do

        local ent = ents.Create(v.class)

        ent:SetModel(v.model)
        ent:SetPos(v.pos)
        ent:SetAngles(v.angles)
        ent:SetColor(v.color)
        ent:SetMaterial(v.material)
        
        ent:PhysicsInit(SOLID_VPHYSICS)
        ent:SetMoveType(MOVETYPE_VPHYSICS)
        ent:SetSolid(SOLID_VPHYSICS)
        ent:CollisionRulesChanged()
        ent:Spawn()
        ent:Activate()
        
        local phys = ent:GetPhysicsObject()
        if IsValid(phys) then
            phys:Wake()
            if v.class != "prop_ragdoll" then
                phys:EnableMotion(false)
            end
        end
        

        if v.IsDatapad then
            ent.IsDatapad = true
            ent.title = v.title
            ent.body = v.body
            ent.font = v.font
        end

        if editMode then
            if largest.x < v.pos.x || largest.x == 0 then
                largest.x = v.pos.x
            end
            if largest.y < v.pos.y || largest.y == 0 then
                largest.y = v.pos.y
            end
            if largest.z < v.pos.z || largest.z == 0 then
                largest.z = v.pos.z
            end
            if smallest.x > v.pos.x || smallest.x == 0 then
                smallest.x = v.pos.x
            end
            if smallest.y > v.pos.y || smallest.y == 0 then
                smallest.y = v.pos.y
            end
            if smallest.z > v.pos.z || smallest.z == 0 then
                smallest.z = v.pos.z
            end
        end
    end

    tool.DungeonArea = {
        [1] = smallest,
        [2] = largest
    }

    net.Start("KA.Dungeon.GetPhases")
    net.WriteTable(dungeon["phases"])
    net.WriteTable(tool.DungeonArea)
    net.WriteString(dungeon["name"] or "")
    net.Send(ply)
end)