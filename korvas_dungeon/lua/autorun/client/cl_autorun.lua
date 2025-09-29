KA = KA or {}
KA.Dungeon = KA.Dungeon or {}
KA.Dungeon.Dungeons = KA.Dungeon.Dungeons or {}




net.Receive("KA.Dungeon.SendToPlayer", function()
    KA.Dungeon.Dungeons = net.ReadTable()

    PrintTable(KA.Dungeon.Dungeons)
end)

net.Start("KA.Dungeon.PlayDungeon")
net.WriteUInt(2, 8)
net.WriteBool(true)
net.SendToServer()


-- local convar = GetConVar("dungeon_creator_name")
-- convar:SetString(dungeon["name"]) 
