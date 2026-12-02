local cmModDirectory = g_currentModDirectory

ContractorModHireDialog = {}
if MessageDialog ~= nil then
  ContractorModHireDialog._mt = Class(ContractorModHireDialog, MessageDialog)
else
  ContractorModHireDialog._mt = Class(ContractorModHireDialog)
end
ContractorModHireDialog.GUI_NAME = "contractorModHireDialog"
ContractorModHireDialog.instance = nil

function ContractorModHireDialog.new(onDone, poolEntries)
  if MessageDialog == nil then
    return nil
  end
  local self = MessageDialog.new(ContractorMod, ContractorModHireDialog._mt)
  self.onDone = onDone
  self.poolEntries = type(poolEntries) == "table" and poolEntries or {}
  self.poolIndex = 1
  self.contractTypeIndex = 1
  self.durationIndex = 1
  return self
end

function ContractorModHireDialog:onOpen()
  ContractorModHireDialog:superClass().onOpen(self)
  self:updateContent()
end

function ContractorModHireDialog:onClose()
  ContractorModHireDialog:superClass().onClose(self)
end

function ContractorModHireDialog:getSelectedPoolEntry()
  if #self.poolEntries == 0 then
    return nil
  end
  if self.poolIndex < 1 or self.poolIndex > #self.poolEntries then
    self.poolIndex = 1
  end
  return self.poolEntries[self.poolIndex]
end

function ContractorModHireDialog:getWorkerName()
  local entry = self:getSelectedPoolEntry()
  if entry ~= nil and entry.name ~= nil then
    return tostring(entry.name)
  end
  local count = 0
  if ContractorMod.workers ~= nil then
    count = #ContractorMod.workers
  end
  return string.format(g_i18n:getText("ContractorMod_WORKER"), count + 1)
end

function ContractorModHireDialog:updateContent()
  local contractType = ContractorMod.CONTRACT_TYPES[self.contractTypeIndex] or ContractorMod.CONTRACT_TYPES[1]
  if contractType == nil then
    return
  end
  if self.dialogTitle ~= nil then
    self.dialogTitle:setText(g_i18n:getText("ContractorMod_HIRE_CONTRACT_TITLE"))
  end
  if self.workerNameText ~= nil then
    self.workerNameText:setText(self:getWorkerName())
  end
  local workerArrowsDisabled = #self.poolEntries <= 1
  if self.workerPrev ~= nil then
    self.workerPrev:setDisabled(workerArrowsDisabled)
  end
  if self.workerNext ~= nil then
    self.workerNext:setDisabled(workerArrowsDisabled)
  end
  if self.typeValue ~= nil then
    self.typeValue:setText(ContractorMod:getContractOptionText(contractType))
  end
  local months = ContractorMod:getContractDurationMonths(contractType)
  if #months == 0 then
    if self.durationValue ~= nil then
      self.durationValue:setText(g_i18n:getText("ContractorMod_CONTRACT_RANGE_INDEFINITE"))
    end
    if self.durationPrev ~= nil then
      self.durationPrev:setDisabled(true)
    end
    if self.durationNext ~= nil then
      self.durationNext:setDisabled(true)
    end
  else
    if self.durationIndex > #months then
      self.durationIndex = 1
    end
    if self.durationValue ~= nil then
      self.durationValue:setText(ContractorMod:getContractDurationText(months[self.durationIndex]))
    end
    if self.durationPrev ~= nil then
      self.durationPrev:setDisabled(false)
    end
    if self.durationNext ~= nil then
      self.durationNext:setDisabled(false)
    end
  end
  if self.salaryText ~= nil then
    local ruleKey = "ContractorMod_CONTRACT_RULE_EARLY"
    if contractType.type == "indefinite" then
      ruleKey = "ContractorMod_CONTRACT_RULE_NOTICE"
    end
    local salary = ContractorMod:formatMoney(contractType.salary) .. "/" .. g_i18n:getText("ContractorMod_MONTH_ABBR")
    self.salaryText:setText(string.format(g_i18n:getText("ContractorMod_SALARY_LABEL"), salary) .. " - " .. g_i18n:getText(ruleKey))
  end
end

function ContractorModHireDialog:onClickWorkerPrev()
  if #self.poolEntries > 0 then
    self.poolIndex = ((self.poolIndex - 1 - 1) % #self.poolEntries) + 1
  end
  self:updateContent()
end

function ContractorModHireDialog:onClickWorkerNext()
  if #self.poolEntries > 0 then
    self.poolIndex = ((self.poolIndex - 1 + 1) % #self.poolEntries) + 1
  end
  self:updateContent()
end

function ContractorModHireDialog:onClickTypePrev()
  local count = #ContractorMod.CONTRACT_TYPES
  if count > 0 then
    self.contractTypeIndex = ((self.contractTypeIndex - 1 - 1) % count) + 1
  end
  self.durationIndex = 1
  self:updateContent()
end

function ContractorModHireDialog:onClickTypeNext()
  local count = #ContractorMod.CONTRACT_TYPES
  if count > 0 then
    self.contractTypeIndex = ((self.contractTypeIndex - 1 + 1) % count) + 1
  end
  self.durationIndex = 1
  self:updateContent()
end

function ContractorModHireDialog:onClickDurationPrev()
  local contractType = ContractorMod.CONTRACT_TYPES[self.contractTypeIndex]
  local months = ContractorMod:getContractDurationMonths(contractType)
  if #months > 0 then
    self.durationIndex = ((self.durationIndex - 1 - 1) % #months) + 1
  end
  self:updateContent()
end

function ContractorModHireDialog:onClickDurationNext()
  local contractType = ContractorMod.CONTRACT_TYPES[self.contractTypeIndex]
  local months = ContractorMod:getContractDurationMonths(contractType)
  if #months > 0 then
    self.durationIndex = ((self.durationIndex - 1 + 1) % #months) + 1
  end
  self:updateContent()
end

function ContractorModHireDialog:onClickConfirm()
  local contractType = ContractorMod.CONTRACT_TYPES[self.contractTypeIndex]
  local contractMonths = nil
  if contractType ~= nil then
    local months = ContractorMod:getContractDurationMonths(contractType)
    if #months > 0 then
      contractMonths = months[self.durationIndex]
    end
  end
  local poolEntry = self:getSelectedPoolEntry()
  self:close()
  if type(self.onDone) == "function" then
    self.onDone(contractType ~= nil and contractType.type or "indefinite", contractMonths, poolEntry)
  end
end

function ContractorModHireDialog:onClickCancel()
  self:close()
end

-- Shows the hire contract popup. Returns true when the popup was opened.
function ContractorModHireDialog.show(onDone, poolEntries)
  if g_gui == nil or ContractorMod == nil then
    return false
  end
  local dialog = ContractorModHireDialog.instance
  local loaded = g_gui.guis ~= nil and g_gui.guis[ContractorModHireDialog.GUI_NAME] ~= nil
  if dialog == nil or not loaded then
    local ok, err = pcall(function()
      dialog = ContractorModHireDialog.new(onDone, poolEntries)
      g_gui:loadGui(Utils.getFilename("gui/ContractorModHireDialog.xml", cmModDirectory), ContractorModHireDialog.GUI_NAME, dialog)
    end)
    if not ok or dialog == nil or g_gui.guis == nil or g_gui.guis[ContractorModHireDialog.GUI_NAME] == nil then
      print("ContractorMod: could not load hire dialog gui: " .. tostring(err))
      return false
    end
    ContractorModHireDialog.instance = dialog
  end
  dialog.onDone = onDone
  dialog.poolEntries = type(poolEntries) == "table" and poolEntries or {}
  dialog.poolIndex = 1
  dialog.contractTypeIndex = 1
  dialog.durationIndex = 1
  local ok, err = pcall(g_gui.showDialog, g_gui, ContractorModHireDialog.GUI_NAME)
  if not ok then
    print("ContractorMod: could not show hire dialog: " .. tostring(err))
    return false
  end
  return true
end
