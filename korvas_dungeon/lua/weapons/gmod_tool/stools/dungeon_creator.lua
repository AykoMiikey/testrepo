TOOL.Category = "Korvas Tools"
TOOL.Name = "#tool.dungeon_creator.name"
TOOL.Command = nil
TOOL.ConfigName = ""

TOOL.ClientConVar = {
    ["type"] = "",
    ["phase"] = "",
    ["npc_spawn_phase"] = "1",
    ["name"] = ""
}


KA = KA or {}
KA.Dungeon = KA.Dungeon or {}

TOOL.DungeonArea = {}
TOOL.Phases = {}

for phase = 1, KA.Dungeon.MaxPhases do
    TOOL.Phases[phase] = {}
    TOOL.Phases[phase]["door"] = {}

    TOOL.Phases[phase]["npc"] = {}
    for group = 1, KA.Dungeon.MaxNPCGroups do
        TOOL.Phases[phase]["npc"][group] = {}
    end
end


-- Add tool parameters
if CLIENT then
    language.Add("tool.dungeon_creator.name", "Dungeon Creator")
    language.Add("tool.dungeon_creator.desc", "Used to customize and create dungeons")
    language.Add("tool.dungeon_creator.0", "Select an option from the top drop down.")


    local Area = {}
    local GreenEntities = {}
    local DrawSelect = false
    local DrawGreen = false
    
    KA.Dungeon.EntityColors = KA.Dungeon.EntityColors or {}
    KA.Dungeon.LastUpdate = KA.Dungeon.LastUpdate or 0

    function TOOL.BuildCPanel(panel)
        local tool = LocalPlayer():GetTool("dungeon_creator")

        -- Pre-Initialize NPC options
        local NPCSpawnNumSlider
        local NPCSpawnClass
        local NPCSpawnModel
        local NPCSpawnHealth
        local NPCSpawnArmor
        local NPCSpawnAmount

        
        local nameTextEnty = panel:TextEntry("Name: ", "dungeon_creator_name")

        local typeCombo = panel:ComboBox("Setup Type:", "dungeon_creator_type")
        typeCombo:AddChoice("Area Selector", "Area Selector")
        typeCombo:AddChoice("Door Selector", "Door Selector")
        typeCombo:AddChoice("NPC Selector", "NPC Selector")




        local AreaCategory = vgui.Create("DCollapsibleCategory")
		AreaCategory:SetLabel("Dungeon Area Selector")
		AreaCategory:SetExpanded(0)
        
		panel:AddItem(AreaCategory)

		local AreaContent = vgui.Create( "DPanelList" )
		AreaContent:SetAutoSize( true )
		AreaContent:SetDrawBackground( false )
		AreaContent:SetSpacing( 1 )
		AreaContent:SetPadding( 2 )
        
		AreaCategory:SetContents( AreaContent )

        local areaLabel = vgui.Create("DLabel")
        areaLabel:SetText("Surround your entire build in the green box. This box is")
        areaLabel:SetTextColor(Color(0,0,0))
        AreaContent:AddItem(areaLabel)

        areaLabel = vgui.Create("DLabel")
        areaLabel:SetText("made by left clicking on one corner, and right clicking on")
        areaLabel:SetTextColor(Color(0,0,0))
        AreaContent:AddItem(areaLabel)

        areaLabel = vgui.Create("DLabel")
        areaLabel:SetText("the opposite.")
        areaLabel:SetTextColor(Color(0,0,0))
        AreaContent:AddItem(areaLabel)



        local DoorCategory = vgui.Create("DCollapsibleCategory")
		DoorCategory:SetLabel("Door Selector")
		DoorCategory:SetExpanded(0)
		panel:AddItem(DoorCategory)

        local DoorContent = vgui.Create( "DPanelList" )
		DoorContent:SetAutoSize( true )
		DoorContent:SetDrawBackground( false )
		DoorContent:SetSpacing( 1 )
		DoorContent:SetPadding( 2 )
		DoorCategory:SetContents( DoorContent )

        local NumSlider = vgui.Create( "DNumSlider" )
		NumSlider:SetText( "Phase" )
		NumSlider.Label:SetDark(true)
        NumSlider:SetValue( 1 )
		NumSlider:SetMin( 1 )
		NumSlider:SetMax( KA.Dungeon.MaxPhases )
		NumSlider:SetDecimals( 0 )
		NumSlider:SetConVar( "dungeon_creator_phase" )
		NumSlider:SetToolTip("Set the phase for the door to be removed")
		DoorContent:AddItem(NumSlider)

        function NumSlider:OnValueChanged(value)
            local convar = GetConVar("dungeon_creator_phase")
            value = math.Round(value, 0)
            convar:SetString(value)

            GreenEntities = tool.Phases[value]["door"]
        end



        local NPCCategory = vgui.Create("DCollapsibleCategory")
		NPCCategory:SetLabel("NPC Selector")
		NPCCategory:SetExpanded(0)
        
		panel:AddItem(NPCCategory)

        local NPCContent = vgui.Create( "DPanelList" )
		NPCContent:SetAutoSize( true )
		NPCContent:SetDrawBackground( false )
		NPCContent:SetSpacing( 1 )
		NPCContent:SetPadding( 2 )
        
		NPCCategory:SetContents( NPCContent )

        NumSlider = vgui.Create( "DNumSlider" )
		NumSlider:SetText( "Phase" )
		NumSlider.Label:SetDark(true)
        NumSlider:SetValue( 1 )
		NumSlider:SetMin( 1 )
		NumSlider:SetMax( KA.Dungeon.MaxPhases )
		NumSlider:SetDecimals( 0 )
		NumSlider:SetConVar( "dungeon_creator_phase" )
		NumSlider:SetToolTip("Set the phase for the npcs to be spawned")
		NPCContent:AddItem(NumSlider)

        function NumSlider:OnValueChanged(value)
            local convar = GetConVar("dungeon_creator_phase")
            value = math.Round(value, 0)
            convar:SetString(value)

            NPCSpawnNumSlider:SetValue(1)
            NPCSpawnClass:SetText(tool.Phases[value]["npc"][1] and tool.Phases[value]["npc"][1].class or "")
            NPCSpawnModel:SetText(tool.Phases[value]["npc"][1] and tool.Phases[value]["npc"][1].model or "")
            NPCSpawnHealth:SetValue(tool.Phases[value]["npc"][1] and tool.Phases[value]["npc"][1].health or 1)
            NPCSpawnArmor:SetValue(tool.Phases[value]["npc"][1] and tool.Phases[value]["npc"][1].armor or 0)
            NPCSpawnAmount:SetValue(tool.Phases[value]["npc"][1] and tool.Phases[value]["npc"][1].amount or 0)

            if tool.Phases[value]["npc"][1].area then
                Area = {
                    [1] = {AreaOne = tool.Phases[value]["npc"][1].area.AreaOne, AreaTwo = tool.Phases[value]["npc"][1].area.AreaTwo}
                }
            else
                drawSelect = false
                Area = {}
            end
        end

        NPCSpawnNumSlider = vgui.Create( "DNumSlider" )
		NPCSpawnNumSlider:SetText( "NPC Spawn" )
		NPCSpawnNumSlider.Label:SetDark(true)
        NPCSpawnNumSlider:SetValue( 1 )
		NPCSpawnNumSlider:SetMin( 1 )
		NPCSpawnNumSlider:SetMax( KA.Dungeon.MaxNPCGroups )
		NPCSpawnNumSlider:SetDecimals( 0 )
		NPCSpawnNumSlider:SetConVar( "dungeon_creator_npc_spawn_phase" )
		NPCSpawnNumSlider:SetToolTip("Select the NPC Spawn Group to make changes to. Specific to the selected phase")
		NPCContent:AddItem(NPCSpawnNumSlider)

        function NPCSpawnNumSlider:OnValueChanged(value)
            local convar = GetConVar("dungeon_creator_npc_spawn_phase")
            value = math.Round(value, 0)
            convar:SetString(value)

            convar = GetConVar("dungeon_creator_phase")
            local phase = tonumber(convar:GetString())

            NPCSpawnClass:SetText(tool.Phases[phase]["npc"][value] and tool.Phases[phase]["npc"][value].class or "")
            NPCSpawnModel:SetText(tool.Phases[phase]["npc"][value] and tool.Phases[phase]["npc"][value].model or "")
            NPCSpawnHealth:SetValue(tool.Phases[phase]["npc"][value] and tool.Phases[phase]["npc"][value].health or 1)
            NPCSpawnArmor:SetValue(tool.Phases[phase]["npc"][value] and tool.Phases[phase]["npc"][value].armor or 0)
            NPCSpawnAmount:SetValue(tool.Phases[phase]["npc"][value] and tool.Phases[phase]["npc"][value].amount or 0)

            if tool.Phases[phase]["npc"][value].area then
                Area = {
                    [1] = {AreaOne = tool.Phases[phase]["npc"][value].area.AreaOne, AreaTwo = tool.Phases[phase]["npc"][value].area.AreaTwo}
                }
            else
                drawSelect = false
                Area = {}
            end
        end

        local NPCSpawnClassLabel = vgui.Create("DLabel")
        NPCSpawnClassLabel:SetText("NPC Class")
        NPCSpawnClassLabel:SetTextColor(Color(0,0,0))
		NPCContent:AddItem(NPCSpawnClassLabel) -- Creates a gap
		NPCContent:AddItem(NPCSpawnClassLabel)

        NPCSpawnClass = vgui.Create("DTextEntry")
		NPCContent:AddItem(NPCSpawnClass)

        function NPCSpawnClass:OnChange()
            local value = self:GetValue()

            local convar = GetConVar("dungeon_creator_npc_spawn_phase")
            local npcPhase = tonumber(convar:GetString())
            convar = GetConVar("dungeon_creator_phase")
            local phase = tonumber(convar:GetString())

            tool.Phases[phase]["npc"][npcPhase].class = value
        end

        local NPCSpawnModelLabel = vgui.Create("DLabel")
        NPCSpawnModelLabel:SetText("NPC Model")
        NPCSpawnModelLabel:SetTextColor(Color(0,0,0))
		NPCContent:AddItem(NPCSpawnModelLabel)

        NPCSpawnModel = vgui.Create("DTextEntry")
		NPCContent:AddItem(NPCSpawnModel)

        function NPCSpawnModel:OnChange()
            local value = self:GetValue()

            local convar = GetConVar("dungeon_creator_npc_spawn_phase")
            local npcPhase = tonumber(convar:GetString())
            convar = GetConVar("dungeon_creator_phase")
            local phase = tonumber(convar:GetString())

            tool.Phases[phase]["npc"][npcPhase].model = value
        end

        NPCSpawnHealth = vgui.Create( "DNumSlider" )
		NPCSpawnHealth:SetText( "NPC Health" )
		NPCSpawnHealth.Label:SetDark(true)
        NPCSpawnHealth:SetValue( 1 )
		NPCSpawnHealth:SetMin( 1 )
		NPCSpawnHealth:SetMax( KA.Dungeon.MaxNPCHealth )
		NPCSpawnHealth:SetDecimals( 0 )
		NPCSpawnHealth:SetToolTip("Set the NPC Health of your current spawn group and phase")
		NPCContent:AddItem(NPCSpawnHealth)

        function NPCSpawnHealth:OnValueChanged(value)
            local convar = GetConVar("dungeon_creator_npc_spawn_phase")
            local npcPhase = tonumber(convar:GetString())
            convar = GetConVar("dungeon_creator_phase")
            local phase = tonumber(convar:GetString())
            
            value = math.Round(value, 0)

            tool.Phases[phase]["npc"][npcPhase].health = value
        end

        NPCSpawnArmor = vgui.Create( "DNumSlider" )
		NPCSpawnArmor:SetText( "NPC Armor" )
		NPCSpawnArmor.Label:SetDark(true)
        NPCSpawnArmor:SetValue( 0 )
		NPCSpawnArmor:SetMin( 0 )
		NPCSpawnArmor:SetMax( 1000 )
		NPCSpawnArmor:SetDecimals( 0 )
		NPCSpawnArmor:SetToolTip("Set the NPC Armor of your current spawn group and phase")
		NPCContent:AddItem(NPCSpawnArmor)

        function NPCSpawnArmor:OnValueChanged(value)
            local convar = GetConVar("dungeon_creator_npc_spawn_phase")
            local npcPhase = tonumber(convar:GetString())
            convar = GetConVar("dungeon_creator_phase")
            local phase = tonumber(convar:GetString())
            
            value = math.Round(value, 0)

            tool.Phases[phase]["npc"][npcPhase].armor = value
        end

        NPCSpawnAmount = vgui.Create( "DNumSlider" )
		NPCSpawnAmount:SetText( "NPC Amount" )
		NPCSpawnAmount.Label:SetDark(true)
        NPCSpawnAmount:SetValue( 0 )
		NPCSpawnAmount:SetMin( 0 )
		NPCSpawnAmount:SetMax( 20 )
		NPCSpawnAmount:SetDecimals( 0 )
		NPCSpawnAmount:SetToolTip("Set the number of NPC's to spawn in this phase and group")
		NPCContent:AddItem(NPCSpawnAmount)

        function NPCSpawnAmount:OnValueChanged(value)
            local convar = GetConVar("dungeon_creator_npc_spawn_phase")
            local npcPhase = tonumber(convar:GetString())
            convar = GetConVar("dungeon_creator_phase")
            local phase = tonumber(convar:GetString())

            value = math.Round(value, 0)

            tool.Phases[phase]["npc"][npcPhase].amount = value
        end



        function typeCombo:OnSelect( index, text, data )
            DrawSelect = false
            DrawGreen = false

            if text == "Area Selector" then
                AreaCategory:DoExpansion(true)
                DoorCategory:DoExpansion(false)
                NPCCategory:DoExpansion(false)

                language.Add("tool.dungeon_creator.name", "Dungeon Area Selector")
                language.Add("tool.dungeon_creator.0", "Left click to set one area of the dungeon, right click to set the other.")

                net.Start("KA.Dungeon.DrawDungeon")
                net.SendToServer(ply)
            elseif text == "Door Selector" then
                AreaCategory:DoExpansion(false)
                DoorCategory:DoExpansion(true)
                NPCCategory:DoExpansion(false)

                language.Add("tool.dungeon_creator.name", "Dungeon Door Selector")
                language.Add("tool.dungeon_creator.0", "Select a phase for the prop to be removed, allowing it to act like a door")

                net.Start("KA.Dungeon.DrawGreen")
                net.SendToServer()
            elseif text == "NPC Selector" then
                AreaCategory:DoExpansion(false)
                DoorCategory:DoExpansion(false)
                NPCCategory:DoExpansion(true)

                language.Add("tool.dungeon_creator.name", "Dungeon NPC Selector")
                language.Add("tool.dungeon_creator.0", "Create an area for npcs to spawn, select an npc class, a phase, health, amount, etc")

                net.Start("KA.Dungeon.DrawNPC")
                net.SendToServer(ply)
            end

            local convar = GetConVar("dungeon_creator_type")
            convar:SetString(text)
        end


        local saveButton = vgui.Create("DButton")
        saveButton:SetText("Save Dungeon")

        function saveButton:DoClick()
            local newTbl = table.Copy(tool.Phases)

            for k, v in pairs(newTbl) do
                -- Removing empty "door" table
                if next(v["door"]) == nil then
                    newTbl[k]["door"] = nil
                end
                
                -- Removing empty "npc" sub-table
                for i, j in pairs(v["npc"]) do
                    if next(j) == nil then
                        v["npc"][i] = nil
                    end
                end

                // Remove empty "npc" table
                if next(v["npc"]) == nil then
                    newTbl[k]["npc"] = nil
                end

                // Remove empty phase info
                if not (v["npc"] or v["door"]) then
                    newTbl[k] = nil
                end
                
            end
            
            
            local tbl = {
                dungeonArea = tool.DungeonArea,
                phases = newTbl,
            }
            net.Start("KA.Dungeon.Save")
            net.WriteString(nameTextEnty:GetValue() or "Name")
            net.WriteTable(tbl)
            net.SendToServer()
        end
        panel:AddItem(saveButton)

    end

    hook.Add("HUDPaint", "Korvas_Dungeon_SelectionCube", function()
        if DrawSelect then
            for k, v in pairs(Area) do
                local A1 = v.AreaOne
                local A2 = v.AreaTwo
            
                surface.SetDrawColor(0, 255, 0, 255)
            
                -- Calculate the remaining corners of the cube
                local A3 = Vector(A1.x, A2.y, A1.z)
                local A4 = Vector(A2.x, A1.y, A1.z)
                local A5 = Vector(A1.x, A1.y, A2.z)
                local A6 = Vector(A2.x, A2.y, A1.z)
                local A7 = Vector(A1.x, A2.y, A2.z)
                local A8 = Vector(A2.x, A1.y, A2.z)
            
                -- Convert 3D world coordinates to 2D screen coordinates
                local scrA1 = A1:ToScreen()
                local scrA2 = A2:ToScreen()
                local scrA3 = A3:ToScreen()
                local scrA4 = A4:ToScreen()
                local scrA5 = A5:ToScreen()
                local scrA6 = A6:ToScreen()
                local scrA7 = A7:ToScreen()
                local scrA8 = A8:ToScreen()


                -- Top Square
                surface.DrawLine(scrA5.x, scrA5.y, scrA8.x, scrA8.y)
                surface.DrawLine(scrA2.x, scrA2.y, scrA8.x, scrA8.y)
                surface.DrawLine(scrA2.x, scrA2.y, scrA7.x, scrA7.y)
                surface.DrawLine(scrA7.x, scrA7.y, scrA5.x, scrA5.y)

                -- Bottom Square
                surface.DrawLine(scrA3.x, scrA3.y, scrA6.x, scrA6.y)
                surface.DrawLine(scrA1.x, scrA1.y, scrA4.x, scrA4.y)
                surface.DrawLine(scrA6.x, scrA6.y, scrA4.x, scrA4.y)
                surface.DrawLine(scrA1.x, scrA1.y, scrA3.x, scrA3.y)

                -- Connecting Lines
                surface.DrawLine(scrA7.x, scrA7.y, scrA3.x, scrA3.y)
                surface.DrawLine(scrA4.x, scrA4.y, scrA8.x, scrA8.y)
                surface.DrawLine(scrA5.x, scrA5.y, scrA1.x, scrA1.y)
                surface.DrawLine(scrA2.x, scrA2.y, scrA6.x, scrA6.y)
            end
        end

        if KA.Dungeon.LastUpdate > CurTime() then return end

        for k, v in pairs(GreenEntities) do
            if not IsValid(v) then
                table.remove(GreenEntities, k)
            end
        end
        if KA.Dungeon.EntityColors then
            for k, v in pairs(KA.Dungeon.EntityColors) do
                if not IsValid(k) then
                    KA.Dungeon.EntityColors[k] = nil
                end
            end
        end

        if DrawGreen then
            if KA.Dungeon.EntityColors then
                for k, v in pairs(KA.Dungeon.EntityColors) do
                    if not IsValid(k) then continue end
                    k:SetColor(v)
                end
            end
            KA.Dungeon.EntityColors = {}
            for k, v in pairs(GreenEntities) do
                if not IsValid(v) then continue end
                KA.Dungeon.EntityColors[v] = v:GetColor()
                v:SetColor(Color(0,255,0))
            end
        elseif KA.Dungeon.EntityColors then
            for k, v in pairs(KA.Dungeon.EntityColors) do
                if not IsValid(k) then continue end
                k:SetColor(v)
            end
            KA.Dungeon.EntityColors = nil
        end

        KA.Dungeon.LastUpdate = CurTime() + 0.25
    end)

    net.Receive("KA.Dungeon.DrawDungeon", function()
        local tool = LocalPlayer():GetTool("dungeon_creator")

        local A1 = net.ReadVector()
        local A2 = net.ReadVector()
        Area = {
            [1] = {AreaOne = A1, AreaTwo = A2}
        }
        DrawSelect = true

        GreenEntities = ents.FindInBox(A1, A2)
        if #GreenEntities > 0 then
            DrawGreen = true
        else
            DrawGreen = false
        end

        tool.DungeonArea = {
            [1] = A1,
            [2] = A2,
        }
    end)
    net.Receive("KA.Dungeon.DrawGreen", function()
        local tool = LocalPlayer():GetTool("dungeon_creator")
        tool.Phases = net.ReadTable()
        local phase = math.Clamp(tool:GetClientInfo("phase"), 1, KA.Dungeon.MaxPhases)

        GreenEntities = tool.Phases[phase]["door"]
        if #GreenEntities > 0 then
            DrawGreen = true
        else
            DrawGreen = false
        end
    end)
    net.Receive("KA.Dungeon.DrawNPC", function()
        local areaPoints = net.ReadTable()
        local tool = LocalPlayer():GetTool("dungeon_creator")
        local phase = math.Clamp(tool:GetClientInfo("phase"), 1, KA.Dungeon.MaxNPCGroups)
        local npcPhase = math.Clamp(tool:GetClientInfo("npc_spawn_phase"), 1, KA.Dungeon.MaxNPCGroups)

        tool.Phases[phase]["npc"][npcPhase].area = areaPoints

        Area = {
            [1] = {AreaOne = areaPoints.AreaOne, AreaTwo = areaPoints.AreaTwo}
        }
        DrawSelect = true
    end)
    net.Receive("KA.Dungeon.GetPhases", function()
        local tool = LocalPlayer():GetTool("dungeon_creator")
        tool.Phases = net.ReadTable()
        tool.DungeonArea = net.ReadTable()
        
        local convar = GetConVar("dungeon_creator_name")
        convar:SetString(net.ReadString())
    end)
else

    net.Receive("KA.Dungeon.DrawDungeon", function(len, ply)
        if ply:GetActiveWeapon():GetClass() != "gmod_tool" then return end
        local tool = ply:GetTool("dungeon_creator")
        
        if tool.DungeonArea[1] and tool.DungeonArea[2] then
            net.Start("KA.Dungeon.DrawDungeon")
            net.WriteVector(tool.DungeonArea[1])
            net.WriteVector(tool.DungeonArea[2])
            net.Send(ply)
        end
    end)

    net.Receive("KA.Dungeon.DrawGreen", function(len, ply)
        if ply:GetActiveWeapon():GetClass() != "gmod_tool" then return end
        local tool = ply:GetTool("dungeon_creator")

        net.Start("KA.Dungeon.DrawGreen")
        net.WriteTable(tool.Phases)
        net.Send(ply)
    end)

    net.Receive("KA.Dungeon.DrawNPC", function(len, ply)
        if ply:GetActiveWeapon():GetClass() != "gmod_tool" then return end
        local tool = ply:GetTool("dungeon_creator")


    end)

    net.Receive("KA.Dungeon.UpdateNPCPhase", function(len, ply)
        local tool = ply:GetTool("dungeon_creator")

        local phase = tool:GetClientInfo("phase")
        local npcPhase = tool:GetClientInfo("npc_spawn_phase")
        local class = tool:GetClientInfo("npc_spawn_class")
        local model = tool:GetClientInfo("npc_spawn_model")
        local health = tool:GetClientInfo("npc_spawn_health")
        local armor = tool:GetClientInfo("npc_spawn_armor")
        local amount = tool:GetClientInfo("npc_spawn_amount")
        local area = {}

        tool.Phases[phase]["npc"][npcPhase] = {
            class = class,
            model = model,
            health = health,
            armor = armor,
            amount = amount,
            area = area
        }
    end)
end



local clickFunctions = {
    ["Area Selector"] = function(trace, tool, leftClick)
        local ply = tool:GetOwner()
        local hitpos = trace.HitPos

        if hitpos then
            if leftClick then
                tool.DungeonArea[1] = hitpos
                
                if tool.DungeonArea[2] then
                    net.Start("KA.Dungeon.DrawDungeon")
                    net.WriteVector(tool.DungeonArea[1])
                    net.WriteVector(tool.DungeonArea[2])
                    net.Send(ply)
                end
            else
                tool.DungeonArea[2] = hitpos

                if tool.DungeonArea[1] then
                    net.Start("KA.Dungeon.DrawDungeon")
                    net.WriteVector(tool.DungeonArea[1])
                    net.WriteVector(tool.DungeonArea[2])
                    net.Send(ply)
                end
            end
        end
    end,
    ["Door Selector"] = function(trace, tool, leftClick)
        local ply = tool:GetOwner()
        local hitEnt = trace.Entity
        local phase = math.Clamp(tool:GetClientInfo("phase"), 1, 20)

        if hitEnt and IsValid(hitEnt) then
            if leftClick then
                table.insert(tool.Phases[phase]["door"], hitEnt)

                net.Start("KA.Dungeon.DrawGreen")
                net.WriteTable(tool.Phases)
                net.Send(ply)
            else
                for k, v in pairs(tool.Phases[phase]["door"]) do
                    if v == hitEnt then
                        tool.Phases[phase]["door"][k] = nil
                        break
                    end
                end

                net.Start("KA.Dungeon.DrawGreen")
                net.WriteTable(tool.Phases)
                net.WriteEntity(hitEnt)
                net.Send(ply)
            end
        end
    end,
    ["NPC Selector"] = function(trace, tool, leftClick)
        local ply = tool:GetOwner()
        local hitpos = trace.HitPos
        local phase = tonumber(tool:GetClientInfo("phase"))
        local npcPhase = tonumber(tool:GetClientInfo("npc_spawn_phase"))
        
        if hitpos then
            if leftClick then
                tool.Phases[phase]["npc"][npcPhase].area = tool.Phases[phase]["npc"][npcPhase].area or {}

                tool.Phases[phase]["npc"][npcPhase].area.AreaOne = hitpos
                
            else
                tool.Phases[phase]["npc"][npcPhase].area = tool.Phases[phase]["npc"][npcPhase].area or {}

                tool.Phases[phase]["npc"][npcPhase].area.AreaTwo = hitpos

            end

            if tool.Phases[phase]["npc"][npcPhase].area.AreaOne and tool.Phases[phase]["npc"][npcPhase].area.AreaTwo then
                net.Start("KA.Dungeon.DrawNPC")
                net.WriteTable(tool.Phases[phase]["npc"][npcPhase].area)
                net.Send(ply)
            end

        end
    end,
}

-- Spawn the entity when the tool is used
function TOOL:LeftClick(trace)
    if CLIENT then return true end

    clickFunctions[self:GetClientInfo("type")](trace, self, true)
end

function TOOL:RightClick(trace)
    if CLIENT then return true end

    clickFunctions[self:GetClientInfo("type")](trace, self, false)
end


function TOOL:Reload(trace)
    if CLIENT then return true end

    -- if self:GetClientInfo("type") == "NPC Selector" then
    --     local ply = self:GetOwner()

    --     if ply:KeyDown(IN_SPEED) then
    --         net.Start("KA.Dungeon.UpdateNPCPhase")
    --         net.WriteBool(false)
    --         net.Send(ply)
    --     else
    --         net.Start("KA.Dungeon.UpdateNPCPhase")
    --         net.WriteBool(true)
    --         net.Send(ply)
    --     end
    -- end

end