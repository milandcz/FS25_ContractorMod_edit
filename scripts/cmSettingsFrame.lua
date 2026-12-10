cmSettingsFrame = {}

local cmModDirectory = g_currentModDirectory

ContractorModSettingsFrame = {}
ContractorModSettingsFrame._mt = Class(ContractorModSettingsFrame, TabbedMenuFrameElement)
ContractorModSettingsFrame.PAGE_NAME = "contractorModSettingsFrame"
-- Use a monochrome glyph in the pause menu; keep the mod's cover art separate.
ContractorModSettingsFrame.MENU_ICON_FILENAME = "gui/contractorMenuIcon.dds"
ContractorModSettingsFrame.MENU_ICON_SIZE = 256

function ContractorModSettingsFrame.new()
  local self = ContractorModSettingsFrame:superClass().new(nil, ContractorModSettingsFrame._mt)
  self.name = ContractorModSettingsFrame.PAGE_NAME
  self.workerRows = {}
  self.builtWorkerCount = -1
  self.refreshTimer = 0
  self.hireTypeIndex = 1
  self.hireDurationIndex = 1
  return self
end

function ContractorModSettingsFrame:delete()
  if self.menuHeaderGlyph ~= nil then
    self.menuHeaderGlyph:delete()
    self.menuHeaderGlyph = nil
  end
  if self.headerRow ~= nil then
    self.headerRow:delete()
    self.headerRow = nil
  end
  for _, row in ipairs(self.workerRows) do
    row:delete()
  end
  self.workerRows = {}
  ContractorModSettingsFrame:superClass().delete(self)
end

-- Draw directly over the stock badge, independently of Bitmap IDs or atlas slices.
function ContractorModSettingsFrame:onDrawMenuHeaderIcon(element)
  local badge = element.parent
  if badge == nil or cmModDirectory == nil then
    return
  end

  local x1, y1, x2, y2 = badge:getBorders()
  local width, height = (x2 - x1) * 0.76, (y2 - y1) * 0.76
  if width <= 0 or height <= 0 then
    return
  end

  local x, y = (x1 + x2 - width) * 0.5, (y1 + y2 - height) * 0.5
  if self.menuHeaderGlyph == nil then
    local filename = Utils.getFilename(ContractorModSettingsFrame.MENU_ICON_FILENAME, cmModDirectory)
    self.menuHeaderGlyph = Overlay.new(filename, x, y, width, height)
    self.menuHeaderGlyph:setColor(0.10, 0.13, 0.06, 1)
  end

  self.menuHeaderGlyph:setDimension(width, height)
  self.menuHeaderGlyph:setPosition(x, y)
  self.menuHeaderGlyph:render()
end

function ContractorModSettingsFrame:onGuiSetupFinished()
  ContractorModSettingsFrame:superClass().onGuiSetupFinished(self)
  if self.headerRowTemplate ~= nil then
    self.headerRowTemplate:setVisible(false)
  end
  if self.workerRowTemplateA ~= nil then
    self.workerRowTemplateA:setVisible(false)
  end
  if self.workerRowTemplateB ~= nil then
    self.workerRowTemplateB:setVisible(false)
  end
  if self.hireRowTemplate ~= nil then
    self.hireRowTemplate:setVisible(false)
  end
  if self.hirePanel ~= nil then
    self.hirePanel:setVisible(false)
  end
  self:wireHirePanelButtons()
end

function ContractorModSettingsFrame:wireHirePanelButtons()
  local buttons = {
    hireTypePrev = function() self:onHireCycleType(-1) end,
    hireTypeNext = function() self:onHireCycleType(1) end,
    hireDurationPrev = function() self:onHireCycleDuration(-1) end,
    hireDurationNext = function() self:onHireCycleDuration(1) end,
    hireConfirmButton = function() self:onClickHireConfirm() end,
    hireCancelButton = function() self:onClickHireCancel() end,
  }
  for name, callback in pairs(buttons) do
    local button = self:getDescendantByName(name)
    if button == nil then
      button = self[name]
    end
    if button ~= nil then
      button.onClickCallback = callback
    end
  end
end

function ContractorModSettingsFrame:onFrameOpen()
  ContractorModSettingsFrame:superClass().onFrameOpen(self)
  self.builtWorkerCount = -1
  if self.hirePanel ~= nil then
    self.hirePanel:setVisible(false)
  end
  if self.workersLayout ~= nil then
    self.workersLayout:setVisible(true)
  end
  self:updateWorkerRows()
end

function ContractorModSettingsFrame:onFrameClose()
  ContractorModSettingsFrame:superClass().onFrameClose(self)
end

function ContractorModSettingsFrame:update(dt)
  ContractorModSettingsFrame:superClass().update(self, dt)
  if self.visible then
    self.refreshTimer = self.refreshTimer + dt
    if self.refreshTimer >= 500 then
      self.refreshTimer = 0
      self:updateWorkerRows()
    end
  end
end

function ContractorModSettingsFrame:updateWorkerRows()
  if self.workersLayout == nil or self.workerRowTemplateA == nil or self.workerRowTemplateB == nil then
    return
  end
  if ContractorMod.workers == nil then
    return
  end
  if #ContractorMod.workers ~= self.builtWorkerCount then
    self:rebuildWorkerRows()
  else
    self:refreshWorkerRows()
  end
end

function ContractorModSettingsFrame:rebuildWorkerRows()
  if self.headerRow ~= nil then
    self.headerRow:delete()
    self.headerRow = nil
  end
  for _, row in ipairs(self.workerRows) do
    row:delete()
  end
  self.workerRows = {}
  if self.headerRowTemplate ~= nil and self.workersLayout ~= nil then
    local headerRow = self.headerRowTemplate:clone(self.workersLayout)
    headerRow:setVisible(true)
    pcall(FocusManager.loadElementFromCustomValues, FocusManager, headerRow)
    self.headerRow = headerRow
  end
  for i, worker in ipairs(ContractorMod.workers) do
    local template = self.workerRowTemplateA
    if i % 2 == 0 then
      template = self.workerRowTemplateB
    end
    local row = template:clone(self.workersLayout)
    row:setVisible(true)
    row.workerIndex = i
    local renameButton = row:getDescendantByName("renameButton")
    if renameButton ~= nil then
      renameButton.onClickCallback = function() self:onClickRenameWorker(i) end
    end
    local switchButton = row:getDescendantByName("switchButton")
    if switchButton ~= nil then
      switchButton.onClickCallback = function() self:onClickSwitchWorker(i) end
    end
    local fireButton = row:getDescendantByName("fireButton")
    if fireButton ~= nil then
      fireButton.onClickCallback = function() self:onClickFireWorker(i) end
    end
    pcall(FocusManager.loadElementFromCustomValues, FocusManager, row)
    table.insert(self.workerRows, row)
  end
  if self.hireRowTemplate ~= nil then
    local hireRow = self.hireRowTemplate:clone(self.workersLayout)
    hireRow:setVisible(true)
    local hireButton = hireRow:getDescendantByName("hireButton")
    if hireButton ~= nil then
      hireButton.onClickCallback = function() self:onClickHireWorker() end
      hireButton:setDisabled(#ContractorMod.workers >= ContractorMod.MAX_WORKERS)
    end
    pcall(FocusManager.loadElementFromCustomValues, FocusManager, hireRow)
    table.insert(self.workerRows, hireRow)
  end
  self.builtWorkerCount = #ContractorMod.workers
  self.workersLayout:invalidateLayout()
  self:refreshWorkerRows()
end

function ContractorModSettingsFrame:refreshWorkerRows()
  for _, row in ipairs(self.workerRows) do
    if row.workerIndex ~= nil then
      pcall(self.updateWorkerRow, self, row, row.workerIndex)
    end
  end
end

function ContractorModSettingsFrame:updateWorkerRow(row, index)
  local worker = ContractorMod.workers[index]
  if worker == nil then
    return
  end
  local renameButton = row:getDescendantByName("renameButton")
  if renameButton ~= nil then
    renameButton:setText("#" .. index .. " - " .. tostring(worker.name))
  end
  local locationText = row:getDescendantByName("locationText")
  if locationText ~= nil then
    locationText:setText(tostring(ContractorMod:getWorkerLocationText(worker)))
  end
  local state, remaining = ContractorMod:getWorkerStateTexts(worker)
  local stateText = row:getDescendantByName("stateText")
  if stateText ~= nil then
    stateText:setText(tostring(state))
  end
  local contractText = row:getDescendantByName("contractText")
  if contractText ~= nil then
    local ok, text = pcall(ContractorMod.getWorkerContractText, ContractorMod, worker)
    contractText:setText(ok and tostring(text) or "")
  end
  local remainingText = row:getDescendantByName("remainingText")
  if remainingText ~= nil then
    remainingText:setText(tostring(remaining))
  end
  local switchButton = row:getDescendantByName("switchButton")
  if switchButton ~= nil then
    switchButton:setDisabled(index == ContractorMod.currentID or worker.active == false)
  end
  local fireButton = row:getDescendantByName("fireButton")
  if fireButton ~= nil then
    if index == ContractorMod.PLAYER_WORKER_INDEX then
      fireButton:setVisible(false)
    else
      fireButton:setVisible(true)
      fireButton:setDisabled(ContractorMod:getWorkerVehicle(worker) ~= nil or #ContractorMod.workers <= ContractorMod.MIN_WORKERS)
    end
  end
end

function ContractorModSettingsFrame:onClickRenameWorker(workerIndex)
  local worker = nil
  if ContractorMod.workers ~= nil then
    worker = ContractorMod.workers[workerIndex]
  end
  if worker == nil then
    return
  end
  TextInputDialog.show(function(_, text, clickOk)
    if clickOk and type(text) == "string" and text ~= "" then
      ContractorMod:setWorkerName(worker, text)
      self:updateWorkerRows()
    end
  end, self, tostring(worker.name), g_i18n:getText("ContractorMod_RENAME_TITLE"), nil, 24)
end

function ContractorModSettingsFrame:onClickSwitchWorker(workerIndex)
  if ContractorMod.workers == nil or ContractorMod.workers[workerIndex] == nil then
    return
  end
  if ContractorMod:setCurrentContractorModWorker(workerIndex) then
    if g_inGameMenu ~= nil then
      g_inGameMenu:onButtonBack()
    end
  else
    ContractorMod:notify(g_i18n:getText("ContractorMod_WORKER_INACTIVE") .. " (" .. ContractorMod.workers[workerIndex].name .. ")", true)
  end
end

function ContractorModSettingsFrame:onClickFireWorker(workerIndex)
  local worker = nil
  if ContractorMod.workers ~= nil then
    worker = ContractorMod.workers[workerIndex]
  end
  if worker == nil then
    return
  end
  local frame = self
  local message
  if worker.noticeEndDay ~= nil then
    message = string.format(g_i18n:getText("ContractorMod_FIRE_CANCEL_NOTICE"), worker.name)
  else
    local contractType = ContractorMod:getContractType(worker)
    if contractType ~= nil and contractType.type == "indefinite" then
      message = string.format(g_i18n:getText("ContractorMod_FIRE_CONFIRM_NOTICE"), worker.name, contractType.noticeMonths)
    elseif contractType ~= nil then
      local remainingMonths = ContractorMod:getRemainingContractMonths(worker)
      if remainingMonths > 0 then
        message = string.format(g_i18n:getText("ContractorMod_FIRE_CONFIRM_PAYOUT"), worker.name, remainingMonths, ContractorMod:formatMoney(remainingMonths * contractType.salary))
      else
        message = string.format(g_i18n:getText("ContractorMod_FIRE_CONFIRM"), worker.name)
      end
    else
      message = string.format(g_i18n:getText("ContractorMod_FIRE_CONFIRM"), worker.name)
    end
  end
  YesNoDialog.show(function(_, clickOk)
    if clickOk then
      ContractorMod:removeWorker(workerIndex)
      frame:updateWorkerRows()
    end
  end, self, message)
end

function ContractorModSettingsFrame:onClickHireWorker()
  local frame = self
  local poolEntries = ContractorMod:getFreePoolEntries()
  local popupShown = false
  if ContractorModHireDialog ~= nil and type(ContractorModHireDialog.show) == "function" then
    popupShown = ContractorModHireDialog.show(function(contractType, contractMonths, poolEntry)
      ContractorMod:addWorker(contractType, contractMonths, poolEntry)
      frame:updateWorkerRows()
    end, poolEntries)
  end
  if popupShown then
    return
  end
  self.hireTypeIndex = 1
  self.hireDurationIndex = 1
  self:updateHirePanel()
  if self.workersLayout ~= nil then
    self.workersLayout:setVisible(false)
  end
  if self.hirePanel ~= nil then
    self.hirePanel:setVisible(true)
  end
end

function ContractorModSettingsFrame:onClickHireCancel()
  if self.hirePanel ~= nil then
    self.hirePanel:setVisible(false)
  end
  if self.workersLayout ~= nil then
    self.workersLayout:setVisible(true)
  end
end

function ContractorModSettingsFrame:onHireCycleType(direction)
  local count = #ContractorMod.CONTRACT_TYPES
  if count <= 0 then
    return
  end
  self.hireTypeIndex = ((self.hireTypeIndex - 1 + direction) % count) + 1
  self.hireDurationIndex = 1
  self:updateHirePanel()
end

function ContractorModSettingsFrame:onHireCycleDuration(direction)
  local contractType = ContractorMod.CONTRACT_TYPES[self.hireTypeIndex]
  local months = ContractorMod:getContractDurationMonths(contractType)
  if #months == 0 then
    return
  end
  self.hireDurationIndex = ((self.hireDurationIndex - 1 + direction) % #months) + 1
  self:updateHirePanel()
end

function ContractorModSettingsFrame:updateHirePanel()
  local contractType = ContractorMod.CONTRACT_TYPES[self.hireTypeIndex] or ContractorMod.CONTRACT_TYPES[1]
  if contractType == nil then
    return
  end
  local typeValue = self:getDescendantByName("hireTypeValue")
  if typeValue ~= nil then
    typeValue:setText(ContractorMod:getContractOptionText(contractType))
  end
  local months = ContractorMod:getContractDurationMonths(contractType)
  local durationValue = self:getDescendantByName("hireDurationValue")
  local durationPrev = self:getDescendantByName("hireDurationPrev")
  local durationNext = self:getDescendantByName("hireDurationNext")
  if #months == 0 then
    if durationValue ~= nil then
      durationValue:setText(g_i18n:getText("ContractorMod_CONTRACT_RANGE_INDEFINITE"))
    end
    if durationPrev ~= nil then
      durationPrev:setDisabled(true)
    end
    if durationNext ~= nil then
      durationNext:setDisabled(true)
    end
  else
    if self.hireDurationIndex > #months then
      self.hireDurationIndex = 1
    end
    if durationValue ~= nil then
      durationValue:setText(ContractorMod:getContractDurationText(months[self.hireDurationIndex]))
    end
    if durationPrev ~= nil then
      durationPrev:setDisabled(false)
    end
    if durationNext ~= nil then
      durationNext:setDisabled(false)
    end
  end
  local salaryText = self:getDescendantByName("hireSalaryText")
  if salaryText ~= nil then
    local ruleKey = "ContractorMod_CONTRACT_RULE_EARLY"
    if contractType.type == "indefinite" then
      ruleKey = "ContractorMod_CONTRACT_RULE_NOTICE"
    end
    local salary = ContractorMod:formatMoney(contractType.salary) .. "/" .. g_i18n:getText("ContractorMod_MONTH_ABBR")
    salaryText:setText(string.format(g_i18n:getText("ContractorMod_SALARY_LABEL"), salary) .. " - " .. g_i18n:getText(ruleKey))
  end
end

function ContractorModSettingsFrame:onClickHireConfirm()
  local contractType = ContractorMod.CONTRACT_TYPES[self.hireTypeIndex]
  if contractType == nil then
    return
  end
  local contractMonths = nil
  local months = ContractorMod:getContractDurationMonths(contractType)
  if #months > 0 then
    contractMonths = months[self.hireDurationIndex]
  end
  ContractorMod:addWorker(contractType.type, contractMonths)
  self:onClickHireCancel()
  self:updateWorkerRows()
end

function cmSettingsFrame.registerInGameMenuPage()
  local menu = g_inGameMenu
  if menu == nil and g_gui ~= nil and g_gui.screenControllers ~= nil then
    menu = g_gui.screenControllers[InGameMenu]
  end
  if menu == nil or menu.pagingElement == nil or menu.pageFrames == nil or cmModDirectory == nil then
    return
  end
  if menu.pageTypeControllers ~= nil and menu.pageTypeControllers[ContractorModSettingsFrame] ~= nil then
    return
  end
  if ContractorModSettingsFrame.instance ~= nil then
    return
  end
  local frame = ContractorModSettingsFrame.new()
  local ok, err = pcall(function()
    g_gui:loadGui(Utils.getFilename("gui/ContractorModSettingsFrame.xml", cmModDirectory), ContractorModSettingsFrame.PAGE_NAME, frame, true)
  end)
  if not ok or frame == nil or #frame.elements == 0 then
    print("ContractorMod: could not load settings page gui: " .. tostring(err))
    return
  end
  local frameFieldName = "pageContractorModSettings"
  local registered = pcall(function()
    local xmlFile = loadXMLFile("cmSettingsFrameRefXML", Utils.getFilename("gui/ContractorModSettingsFrameRef.xml", cmModDirectory))
    if xmlFile == nil or xmlFile == 0 then
      error("frame reference xml not found")
    end
    menu.controlIDs[frameFieldName] = nil
    g_gui:loadGuiRec(xmlFile, "FrameReferences", menu.pagingElement, menu)
    menu:exposeControlsAsFields(frameFieldName)
    menu.pagingElement:updatePageMapping()
    delete(xmlFile)
    local resolved = g_gui:resolveFrameReference(menu[frameFieldName])
    if resolved == nil then
      error("frame reference could not be resolved")
    end
    menu[frameFieldName] = resolved
    menu.pagingElement:removePageByElement(resolved)
    -- Keep worker management next to the map without replacing the default opening tab.
    local mapPage = menu.pageTypeControllers and menu.pageTypeControllers[InGameMenuMapFrame]
    local position = math.min(2, #menu.pageFrames + 1)
    if mapPage ~= nil then
      for index, page in ipairs(menu.pageFrames) do
        if page == mapPage then
          position = index + 1
          break
        end
      end
    end
    local _, actualPosition = menu:registerPage(resolved, position, function() return ContractorMod.workers ~= nil end)
    local iconFilename = Utils.getFilename(ContractorModSettingsFrame.MENU_ICON_FILENAME, cmModDirectory)
    local iconSize = ContractorModSettingsFrame.MENU_ICON_SIZE
    menu:addPageTab(resolved, iconFilename, GuiUtils.getUVs({ 0, 0, iconSize, iconSize }, { iconSize, iconSize }))
    menu.pagingElement:addPage(string.upper(ContractorModSettingsFrame.PAGE_NAME), resolved, g_i18n:getText("ui_" .. ContractorModSettingsFrame.PAGE_NAME), actualPosition)
    resolved:onGuiSetupFinished()
    menu.pagingElement:updateAbsolutePosition()
    menu.pagingElement:updatePageMapping()
    menu:rebuildTabList()
    ContractorModSettingsFrame.instance = resolved
  end)
  if not registered then
    print("ContractorMod: could not register settings page in in-game menu")
  end
end

InGameMenu.onMenuOpened = Utils.appendedFunction(InGameMenu.onMenuOpened, function()
  cmSettingsFrame.registerInGameMenuPage()
end)
