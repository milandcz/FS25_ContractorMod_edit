
-- Save ContractorMod workers data
SavegameController.onSaveComplete = Utils.prependedFunction(SavegameController.onSaveComplete, function(self)
  if ContractorMod.debug then print("cmSavegameController:pre_onSaveComplete") end
  if ContractorMod.workers ~= nil then
    local xmlFile
    if fileExists(ContractorMod.ContractorModXmlFilePath) then
      xmlFile = XMLFile.load('ContractorMod', ContractorMod.ContractorModXmlFilePath, ContractorMod.xmlSchema)
    else
      xmlFile = XMLFile.create('ContractorMod', ContractorMod.ContractorModXmlFilePath, 'ContractorMod', ContractorMod.xmlSchema)
      xmlFile:save()
    end

    if xmlFile ~= nil then
      local rootXmlKey = "ContractorMod"      
      local workerKey = rootXmlKey .. ".workers"
      xmlFile:setInt(workerKey.."#numWorkers", ContractorMod.numWorkers)
      xmlFile:setBool(workerKey.."#enablePassenger", ContractorMod.enablePassenger)
      if ContractorMod.lastSalaryMonth ~= nil then
        xmlFile:setInt(workerKey.."#lastSalaryMonth", ContractorMod.lastSalaryMonth)
      end
      for i = 1, ContractorMod.numWorkers do
        local worker = ContractorMod.workers[i]
        local key = string.format(rootXmlKey .. ".workers.worker(%d)", i - 1)
        xmlFile:setString(key.."#name", worker.name)
        if worker.poolId ~= nil then
          xmlFile:setInt(key.."#poolId", worker.poolId)
        end
        if worker.contractType ~= nil then
          xmlFile:setString(key.."#contractType", worker.contractType)
        end
        if worker.contractMonths ~= nil then
          xmlFile:setInt(key.."#contractMonths", worker.contractMonths)
        end
        if worker.contractStartDay ~= nil then
          xmlFile:setInt(key.."#contractStartDay", worker.contractStartDay)
        end
        if worker.noticeEndDay ~= nil then
          xmlFile:setInt(key.."#noticeEndDay", worker.noticeEndDay)
        end
        worker.playerStyle:saveToXMLFile(xmlFile, key .. ".style")
        local x, y, z = ContractorMod:getWorkerPosition(worker)
        local pos = Utils.getNoNil(x, "0.")..' '..Utils.getNoNil(y, "0.")..' '..Utils.getNoNil(z, "0.")
        xmlFile:setString(key.."#position", pos)
        local yaw = tostring(Utils.getNoNil(ContractorMod:getWorkerYaw(worker), "0.0"))
        xmlFile:setString(key.."#yaw", yaw)
        local vehicleID = "0"
        local currentVehicle = ContractorMod:getWorkerVehicle(worker)
        if currentVehicle ~= nil then
          vehicleID = worker.saveId
        end
        xmlFile:setString(key.."#vehicleID", Utils.getNoNil(vehicleID, "0"))
        if worker.currentSeat ~= nil then
          xmlFile:setString(key.."#currentSeat", Utils.getNoNil(tostring(worker.currentSeat), "0"))
        end
      end
      local xmlKey = rootXmlKey .. ".displaySettings.characterName"
      xmlFile:setFloat(xmlKey .. "#x", ContractorMod.displaySettings.characterName.x)
      xmlFile:setFloat(xmlKey .. "#y", ContractorMod.displaySettings.characterName.y)
      xmlFile:setFloat(xmlKey .. "#size", ContractorMod.displaySettings.characterName.size)
      xmlKey = rootXmlKey .. ".displaySettings.playerName"
      xmlFile:setBool(xmlKey .. "#displayPlayerNames", ContractorMod.displayPlayerNames)
      xmlFile:save()
      xmlFile:delete()
    end
  end
end)
