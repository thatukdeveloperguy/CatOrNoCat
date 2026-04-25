local spawnedAnimals = {}

local Config = {
    Command = 'cat',
    HouseCatModel = 'a_c_cat_01',
    CougarModel = 'a_c_mtlion',
    SpawnDistance = 2.5,
    DeleteSpawnedAnimalsOnResourceStop = true,
    SendChatMessage = true
}

local function notify(message)
    if not Config.SendChatMessage then return end

    TriggerEvent('chat:addMessage', {
        color = { 255, 255, 255 },
        multiline = true,
        args = { 'CAT', message }
    })
end

local function loadModel(model)
    local hash = joaat(model)

    if not IsModelInCdimage(hash) or not IsModelValid(hash) then
        print(('[cat_dice] Invalid model: %s'):format(model))
        notify(('Invalid model: %s'):format(model))
        return nil
    end

    RequestModel(hash)

    local timeout = GetGameTimer() + 5000
    while not HasModelLoaded(hash) do
        Wait(10)

        if GetGameTimer() > timeout then
            print(('[cat_dice] Timed out loading model: %s'):format(model))
            notify(('Timed out loading model: %s'):format(model))
            return nil
        end
    end

    return hash
end

local function getSpawnCoords()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local forward = GetEntityForwardVector(playerPed)

    return vector3(
        playerCoords.x + forward.x * Config.SpawnDistance,
        playerCoords.y + forward.y * Config.SpawnDistance,
        playerCoords.z
    )
end

local function spawnAnimal(model)
    local hash = loadModel(model)
    if not hash then return nil end

    local playerPed = PlayerPedId()
    local spawnCoords = getSpawnCoords()
    local heading = GetEntityHeading(playerPed)

    local foundGround, groundZ = GetGroundZFor_3dCoord(
        spawnCoords.x,
        spawnCoords.y,
        spawnCoords.z + 10.0,
        false
    )

    if foundGround then
        spawnCoords = vector3(spawnCoords.x, spawnCoords.y, groundZ + 0.05)
    end

    local animal = CreatePed(
        28,
        hash,
        spawnCoords.x,
        spawnCoords.y,
        spawnCoords.z,
        heading,
        true,
        true
    )

    if DoesEntityExist(animal) then
        SetEntityAsMissionEntity(animal, true, true)
        SetBlockingOfNonTemporaryEvents(animal, false)
        TaskWanderStandard(animal, 10.0, 10)
        SetPedAsNoLongerNeeded(animal)
        table.insert(spawnedAnimals, animal)
    else
        animal = nil
    end

    SetModelAsNoLongerNeeded(hash)
    return animal
end

RegisterCommand(Config.Command, function()
    local result = math.random(1, 2)

    if result == 1 then
        local animal = spawnAnimal(Config.HouseCatModel)
        if animal then
            notify('Its a cat.')
        end
    else
        local animal = spawnAnimal(Config.CougarModel)
        if animal then
            notify('Its a cougar.')
        end
    end
end, false)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    if not Config.DeleteSpawnedAnimalsOnResourceStop then return end

    for _, animal in ipairs(spawnedAnimals) do
        if DoesEntityExist(animal) then
            DeleteEntity(animal)
        end
    end
end)
