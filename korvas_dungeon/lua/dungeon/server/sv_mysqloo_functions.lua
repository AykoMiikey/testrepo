if KA.Dungeon.SaveMethod != "MySQL" then return end

require( "mysqloo" )

local dungeonDB = dungeonDB or {}
local dungeonFuncs = dungeonFuncs or {}

function dungeonFuncs.ConnectToDB()
    dungeonDB = mysqloo.connect( KA.Dungeon.SQL.Host, KA.Dungeon.SQL.Username, KA.Dungeon.SQL.Password, KA.Dungeon.SQL.Database, KA.Dungeon.SQL.Port, KA.Dungeon.SQL.Socket )

    dungeonDB:connect()

    local dungeonCreate = dungeonDB:query([[
        CREATE TABLE IF NOT EXISTS `dungeon_list` (
            `key` INT NOT NULL PRIMARY KEY,
            `name` VARCHAR(255) NOT NULL,
            `data` LONGTEXT NOT NULL
        )
    ]])
    function dungeonCreate:onError( err, sql )

        print( "Create Dungeon List query errored!" )
        print( "Query:", sql )
        print( "Error:", err )

    end
    dungeonCreate:start()
end

function dungeonFuncs.saveData(dungeonInfo)
    if not dungeonInfo then return end

    if dungeonInfo.key then

        local name = dungeonInfo.name
        dungeonInfo.name = nil
        local key = dungeonInfo.key
        dungeonInfo.key = nil

        local updateQuery = dungeonDB:query([[UPDATE `dungeon_list` SET
            `name` = ]] .. sql.SQLStr(name) .. [[,
            `data` = ]] .. sql.SQLStr(util.TableToJSON(dungeonInfo)) .. [[
            WHERE `key` = ]] .. key
        )
        function updateQuery:onSuccess( dungeonInfo )
            print("Dungeon Successfully updated")
        end
        function updateQuery:onError( err, sql )
            
            print( "Update Dungeon List query errored!" )
            print( "Query:", sql )
            print( "Error:", err )

        end
        updateQuery:start()

    else

        local name = dungeonInfo.name
        dungeonInfo.name = nil

        local insertQuery = dungeonDB:query([[
            INSERT INTO `dungeon_list` (`key`, `name`, `data`)
            SELECT COALESCE(MAX(`key`), 0) + 1, 
                ]] .. sql.SQLStr(name) .. [[, 
                ]] .. sql.SQLStr(util.TableToJSON(dungeonInfo)) .. [[
            FROM `dungeon_list`
        ]])
        function insertQuery:onSuccess( data )
            print("New dungeon sucessfully inserted")

            local selectQuery = dungeonDB:query([[
                SELECT `key` 
                FROM `dungeon_list` 
                WHERE `key` = (
                    SELECT MAX(`key`) FROM `dungeon_list`
                )
            ]])
            
            function selectQuery:onSuccess(data)
                local key = data[1]["key"]
                
                KA.Dungeon.Dungeons[key] = dungeonInfo

                local plyDungeonInfo = {
                    name = name,
                    key = key,
                    available = true
                }
            
                KA.Dungeon.PlyDungeonInfo[key] = plyDungeonInfo
            end
            
            selectQuery:start()
        end
        function insertQuery:onError( err, sql )
            
            print( "Create Dungeon List query errored!" )
            print( "Query:", sql )
            print( "Error:", err )

        end
        insertQuery:start()
        
    end
end

function dungeonFuncs.loadData()

    local receiveQuery = dungeonDB:query("SELECT * FROM `dungeon_list`")
    function receiveQuery:onSuccess( data )

        for k, v in pairs(data) do
            v.data = util.JSONToTable(v.data)
        end
        
        KA.Dungeon.Dungeons = {}

        for k, v in pairs(data) do
            KA.Dungeon.Dungeons[v.key] = v
        end

        KA.Dungeon.PlyDungeonInfo = {}

        // Information that gets sent to the player
        for k, v in pairs(KA.Dungeon.Dungeons) do
            KA.Dungeon.PlyDungeonInfo[k] = {
                name = v.name,
                key = v.key,
                available = true
            }
        end
    
    end
    function receiveQuery:onError( err, sql )

        print( "receiveDungeon query errored!" )
        print( "Query:", sql )
        print( "Error:", err )

    end
    receiveQuery:start()
end

return dungeonFuncs