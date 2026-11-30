cmEconomy = {}

-- All work (CoursePlay, AutoDrive, FollowMe, vanilla hired worker) is free:
-- skip every AI wage charge (MoneyType.AI) on the mission
function cmEconomy:addMoney(superfunc, self, amount, farmId, moneyType, ...)
  if MoneyType ~= nil and moneyType ~= nil and moneyType == MoneyType.AI then
    return
  end
  return superfunc(self, amount, farmId, moneyType, ...)
end

local cmBaseAddMoney = FSBaseMission ~= nil and FSBaseMission.addMoney or nil
local cmMissionAddMoney = Mission00 ~= nil and Mission00.addMoney or nil
if cmBaseAddMoney ~= nil then
  FSBaseMission.addMoney = Utils.overwrittenFunction(cmBaseAddMoney, cmEconomy.addMoney)
end
if cmMissionAddMoney ~= nil and cmMissionAddMoney ~= cmBaseAddMoney then
  Mission00.addMoney = Utils.overwrittenFunction(cmMissionAddMoney, cmEconomy.addMoney)
end

-- The vanilla AI job itself never charges wages
if AIJob ~= nil and AIJob.updateCost ~= nil then
  AIJob.updateCost = Utils.overwrittenFunction(AIJob.updateCost, function(superfunc, self, ...)
    return
  end)
end
