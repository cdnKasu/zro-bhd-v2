local DataStore = {}

local CachedKeys = {
    "apartments",
    "bank_accounts",
    "bank_cards",
    "bank_statements",
    "bans",
    "crypto",
    "crypto_transactions",
    "dealers",
    "gloveboxitems",
    "houselocations",
    "management_funds",
    "management_outfits",
    "max_cid",
    "occasion_vehicles",
    "ox_inventory",
    "phone_chatrooms",
    "phone_chatroom_messages",
    "phone_gallery",
    "phone_invoices",
    "phone_messages",
    "phone_note",
    "phone_tweets",
    "players",
    "playerskins",
    "player_contacts",
    "player_houses",
    "player_jobs",
    "player_mails",
    "player_outfits",
    "player_vehicles",
    "player_warns",
    "stashitems",
    "trunkitems"
}

---@param cacheName string

Modules["Database"] = {
    Fetch = function(cacheName, toSelect, toMatch)
        -- return the value in the key or just the entire table in the database cache, if key left nil.
        -- Database.Fetch("apartments", {["id"] = 20})
        if not cacheName then
            return false, "cacheName is not defined!"
        end

        if not CachedKeys[cacheName] then
            return false, string.format("cacheName (%s) is not listed as a valid cached value.\n\nDid you add it to `./library/modules/server/database.lua`?\n", cacheName)
        end

        if toMatch then
            local CachedData = DataStore[cacheName]

            -- We'll loop through the cache for that data stored in the "cacheName" table, ex: `apartments`
            for k, _ in pairs(CachedData) do
                local currentCache = CachedData[k]
                local results = {}

                -- Check the current cache (iterated through each row) to make sure that data matches, if it does, it will return that row)
                for toMatchKey, toMatchValue in pairs(toMatch) do
                    -- Make sure that the current cache has a key that matches, if not do nothing.
                    if currentCache[toMatchKey] then
                        -- Make sure the value inside of the cache, matches the value provided
                        if currentCache[toMatchKey] == toMatchValue then
                            -- If the value matches, we will add this to our results table,
                            -- which will be returned once we loop through all cached data.
                            -- Before we return the data, we make sure that there is not specific data,
                            -- instead of the entire table
                            if not toSelect then
                                -- If not, we just return the entire cache, instead of specific values
                                results[#results+1] = currentCache
                            else
                                -- Save key
                                local resultKey = #results+1

                                -- If a table
                                if type(toSelect) == "table" then
                                    -- Loop Through Selections
                                    for _, selection in pairs(toSelect) do
                                        -- Check if it's a valid selection
                                        if currentCache[selection] then
                                            -- If so, we add that to our results
                                            results[resultKey][selection] = currentCache[selection]
                                        end
                                    end
                                else
                                    if currentCache[toSelect] then
                                        results[resultKey][toSelect] = currentCache[toSelect]
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end

        -- If the results table is {} or "empty" then it will return false,
        -- (meaning there was no data that matched the requirements),
        --  otherwise it will return all results that match.
        return results == {} and false or results
    end,
    UpdateSingle = function(cacheName, key, value)
        -- Update a specific table cache value.
        -- Example:
        -- Database.UpdateSingle("apartments", 20, {
        --     ["name"] = "starter552252_23",
        -- })
        if not cacheName then
            return false, "cacheName is not defined!"
        end

        if not CachedKeys[cacheName] then
            return false, string.format("cacheName (%s) is not listed as a valid cached value.\n\nDid you add it to `./library/modules/server/database.lua`?\n", cacheName)
        end

        if not key then
            return false, string.format("You didn't provide a key to update.")
        end

        if not value then
            return false, string.format("You did not provide a value to update for key: %s", key)
        end

        -- If all provided data is valid, we'll check to see if it is the correct type (string, int, json, etc.)
        if DataStore[cacheName][key] then
            local CacheDataType = type(DataStore[cacheName][key])
            local NewValueType = type(value)

            if NewValueType ~= DataType then
                return false, string.format("Incorrect Type! The cached data type (%s) - doesn't match the provided data type (%s) - these values must match.", CacheDataType, NewValueType)
            end
        end

        -- this isn't the correct method:
        -- i need to use key differently, like get a mf where thing cooking
        -- key should get some sort of data like {id = 20}, then i check the whole datastore for that
        -- specific column with that value, so i can update it.


        return true, string.format(
            "Successfully updated DataStore for %s, with the new data: \n%s",
            cacheName,
            type(value) == "table" and json.encode(value) or tostring(value)
        )

        -- If it's the correct type, then we update it:
        -- DataStore[cacheName][key] = value

        -- Set the hasBeenUpdated variable, so we can later validate that there was a change that we have to update.
        -- DataStore[cacheName].hasBeenUpdated = true
    end,
    Update = function (cacheName, keys, values)
        -- Example: Database.Update("apartments", [331, 332, 334], {334 = {"storage" = newdata}, 332 = {}, 331 = {}, etc}) etc.
    end,
    FetchAll = function()
        -- Fetches and returns the entire database (Should only be triggered when the server starts.)
        for _, v in pairs(CachedKeys) do
            local response = MySQL.query.await(
                string.format('SELECT * FROM `%s`', v)
            )

            if response then
                DataStore[v] = response

                print(string.format("Successfully Fetched %s Table from Database:\n%s", v, json.encode(DataStore[v])))
            end
        end
    end,
    ForceSave = function ()
        -- Saves the current database values to DB. (Every 30m - 1hr)
    end
}

function Startup()
    local Database = Modules["Database"].FetchAll()

    if Database then
        DataStore = Database
    end
end