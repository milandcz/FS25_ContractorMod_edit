cmEconomy = {}

-- Set to true while the mod itself charges a MoneyType.AI amount (employee
-- salaries) so the hook below lets it through and books it under "vyplaty"
cmEconomy.allowAICharge = false

-- All work (CoursePlay, AutoDrive, FollowMe, vanilla hired worker) is free:
-- skip every AI wage charge (MoneyType.AI) on the mission, except our own salary charges
function cmEconomy:addMoney(superfunc, self, amount, farmId, moneyType, ...)
  if type(self) == "number" then
    -- dot-call like FSBaseMission.addMoney(amount, farmId, moneyType, ...):
    -- the first argument is the amount, not the mission instance
    moneyType = farmId
    farmId = amount
    amount = self
    self = g_currentMission
  end
  if MoneyType ~= nil and moneyType ~= nil and moneyType == MoneyType.AI and not cmEconomy.allowAICharge then
    return
  end
  if type(self) == "number" then
    return
  end
  return superfunc(self, amount, farmId, moneyType, ...)
end

local cmBaseAddMoney = FSBaseMission ~= nil and FSBaseMission.addMoney or nil
local cmMissionAddMoney = Mission00 ~= nil and Mission00.addMoney or nil
if type(cmBaseAddMoney) == "function" then
  FSBaseMission.addMoney = Utils.overwrittenFunction(cmBaseAddMoney, cmEconomy.addMoney)
end
if type(cmMissionAddMoney) == "function" and cmMissionAddMoney ~= cmBaseAddMoney then
  Mission00.addMoney = Utils.overwrittenFunction(cmMissionAddMoney, cmEconomy.addMoney)
end

-- The vanilla AI job itself never charges wages
if AIJob ~= nil and type(AIJob.updateCost) == "function" then
  AIJob.updateCost = Utils.overwrittenFunction(AIJob.updateCost, function(superfunc, self, ...)
    return
  end)
end
