KA = KA or {}
KA.Dungeon = KA.Dungeon or {}




-- Config starts below here --

-------------------------------------------------------
-- The max number of phases a dungeon can have --
-------------------------------------------------------
KA.Dungeon.MaxPhases = 20

-------------------------------------------------------
-- The max number of npcs groups in a phase --
-------------------------------------------------------
KA.Dungeon.MaxNPCGroups = 10

-------------------------------------------------------
-- The max health of npcs groups in a phase --
-------------------------------------------------------
KA.Dungeon.MaxNPCHealth = 500000

-------------------------------------------------------
-- The time before the dungeon will launch after selected --
-------------------------------------------------------
KA.Dungeon.FirstPhaseDelay = 60

-------------------------------------------------------
-- The time before the first phase begins --
-------------------------------------------------------
KA.Dungeon.FirstPhaseDelay = 15

-------------------------------------------------------
-- The time between phases --
-------------------------------------------------------
KA.Dungeon.PhaseDelay = 5

-------------------------------------------------------
-- The message displayed on phase advance --
-------------------------------------------------------
KA.Dungeon.PhaseAdvanceMessage = "The next wave will start in " .. KA.Dungeon.PhaseDelay .. " seconds"

-------------------------------------------------------
-- How your logo is set up -------------
-------------------------------------------------------
-- Options are ----------------------------------------
-- "Any" will run checks to determine the type --------
-- "Link" a link to a png on sites such as imgur ------
-- "Material" the file path to a meterial -------------
-------------------------------------------------------
KA.Dungeon.LogoType = "Any"

-------------------------------------------------------
-- The logo to be displayed in the UI elements --
-------------------------------------------------------
KA.Dungeon.Logo = ""

-------------------------------------------------------
-- Ranks allowed to edit or create dungeons --
-------------------------------------------------------
KA.Dungeon.AllowedRanks = {
    ["owner"] = true,
    ["superadmin"] = true,
    ["developer"] = true,
    ["admin"] = true,
}

-------------------------------------------------------
-- SteamID's allowed to edit or create dungeons --
-------------------------------------------------------
KA.Dungeon.AllowedSteamIDs = {
    ["STEAM_0:1:92762285"] = true, -- Korvas
}

-------------------------------------------------------
-- Entities to ignore in the creation of dungeons --
-------------------------------------------------------
KA.Dungeon.DisallowedEnts = {
    ["personal_holocron"] = true,
    ["predicted_viewmodel"] = true,
    ["manipulate_bone"] = true,
}

-------------------------------------------------------
-- The method of saving dungeons -------------
-------------------------------------------------------
-- Options are ----------------------------------------
-- "Data" Saves in data folder. Not recomended --------
-- "SQL" Stores in your servers sv.db through sql -----
-- "MySQL" store in an external MySQL database --------
----- Setup MySQL in sv_sql_config.lua in server folder
-------------------------------------------------------
KA.Dungeon.SaveMethod = "MySQL"