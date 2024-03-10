-- NUI Callback

RegisterNUICallback('GetGalleryData', function(_, cb)
    local data = PhoneData.Images
    cb(data)
end)

RegisterNUICallback('DeleteImage', function(image,cb)
    TriggerServerEvent('zro-phone:server:RemoveImageFromGallery',image)
    Wait(400)
    TriggerServerEvent('zro-phone:server:getImageFromGallery')
    cb(true)
end)

-- Events

RegisterNetEvent('zro-phone:refreshImages', function(images)
    PhoneData.Images = images
end)