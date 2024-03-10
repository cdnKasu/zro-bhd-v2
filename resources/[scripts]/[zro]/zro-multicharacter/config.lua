Config = {}
Config.StartingApartment = true -- Enable/disable starting apartments (make sure to set default spawn coords)
Config.Interior = vector3(4186.87, 5109.243, 516.5378) -- Interior to load where characters are previewed
Config.DefaultSpawn = vector3(4223.016, 7744.038, 516.5378) -- Default spawn coords if you have start apartments disabled
Config.PedCoords = vector4(4185.52, 5132.32, 517.14, 184.15) -- Create preview ped at these coordinates
--- Left side of Trailer (Hidden Ped Before Routing) vector4(4183.7, 5132.71, 517.14, 261.1)
--- Trailer door  (final location to go to: vector4(4185.52, 5132.32, 517.14, 184.15) )
Config.HiddenCoords = vector4(3.3, 523.88, 170.62, 70.87) -- Hides your actual ped Ma-cro guapo while you are in selection
Config.CamCoords = vector4(4185.85, 5129.18, 517., 4.86) -- Camera coordinates for character preview screen 
Config.EnableDeleteButton = true -- Define if the player can delete the character or not

Config.BirthyearMinimum = 2005
Config.OldMfYear = 1920

Config.DefaultNumberOfCharacters = 5 -- Define maximum amount of default characters (maximum 5 characters defined by default)
Config.PlayersNumberOfCharacters = { -- Define maximum amount of player characters by rockstar license (you can find this license in your server's database in the player table)
    { license = "license:xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx", numberOfChars = 2 },
}
