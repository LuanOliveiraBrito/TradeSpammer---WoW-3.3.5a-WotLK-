-- ============================================================================
-- TradeSpammer v2.0 - GUI (Janela Principal)
-- ============================================================================

local TS = TradeSpammer

-- Cores
local COLOR_GREEN  = {0, 1, 0, 1}
local COLOR_RED    = {1, 0, 0, 1}
local COLOR_YELLOW = {1, 0.82, 0, 1}
local COLOR_WHITE  = {1, 1, 1, 1}
local COLOR_GRAY   = {0.5, 0.5, 0.5, 1}
local COLOR_CYAN   = {0.4, 0.8, 1, 1}

-- ============================================================================
-- Helper: Criar um EditBox estilizado
-- ============================================================================
local function CreateStyledEditBox(parent, name, width, height)
    local eb = CreateFrame("EditBox", name, parent)
    eb:SetWidth(width)
    eb:SetHeight(height)
    eb:SetFontObject(ChatFontNormal)
    eb:SetAutoFocus(false)
    eb:SetTextInsets(6, 6, 2, 2)

    eb.Left = eb:CreateTexture(nil, "BACKGROUND")
    eb.Left:SetTexture("Interface\\Common\\Common-Input-Border")
    eb.Left:SetTexCoord(0, 0.0625, 0, 0.625)
    eb.Left:SetWidth(8)
    eb.Left:SetHeight(height)
    eb.Left:SetPoint("LEFT", -5, 0)

    eb.Right = eb:CreateTexture(nil, "BACKGROUND")
    eb.Right:SetTexture("Interface\\Common\\Common-Input-Border")
    eb.Right:SetTexCoord(0.9375, 1, 0, 0.625)
    eb.Right:SetWidth(8)
    eb.Right:SetHeight(height)
    eb.Right:SetPoint("RIGHT", 5, 0)

    eb.Mid = eb:CreateTexture(nil, "BACKGROUND")
    eb.Mid:SetTexture("Interface\\Common\\Common-Input-Border")
    eb.Mid:SetTexCoord(0.0625, 0.9375, 0, 0.625)
    eb.Mid:SetHeight(height)
    eb.Mid:SetPoint("LEFT", eb.Left, "RIGHT")
    eb.Mid:SetPoint("RIGHT", eb.Right, "LEFT")

    eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

    return eb
end

-- ============================================================================
-- Helper: Criar uma label
-- ============================================================================
local function CreateLabel(parent, text, size)
    local fs = parent:CreateFontString(nil, "OVERLAY", size or "GameFontNormal")
    fs:SetText(text)
    return fs
end

-- ============================================================================
-- Helper: Criar um botão
-- ============================================================================
local function CreateStyledButton(parent, name, width, height, text)
    local btn = CreateFrame("Button", name, parent, "UIPanelButtonTemplate")
    btn:SetWidth(width)
    btn:SetHeight(height)
    btn:SetText(text)
    return btn
end

-- ============================================================================
-- Helper: Criar um checkbox
-- ============================================================================
local function CreateCheckbox(parent, name, label, onClick)
    local cb = CreateFrame("CheckButton", name, parent, "UICheckButtonTemplate")
    local text = getglobal(name .. "Text") or cb:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    text:SetText(label)
    text:SetPoint("LEFT", cb, "RIGHT", 2, 0)
    cb.text = text
    if onClick then
        cb:SetScript("OnClick", onClick)
    end
    return cb
end

-- ============================================================================
-- Dropdown simples (canal)
-- ============================================================================
local function CreateChannelDropdown(parent, name)
    local dd = CreateFrame("Frame", name, parent, "UIDropDownMenuTemplate")
    dd:SetPoint("LEFT", 0, 0)

    local channels = {"trade", "general", "say", "yell", "guild"}

    local function OnClick(self)
        UIDropDownMenu_SetSelectedID(dd, self:GetID())
        TS:SetConfig("channel", channels[self:GetID()])
    end

    local function Initialize(self, level)
        local info = UIDropDownMenu_CreateInfo()
        for i, ch in ipairs(channels) do
            info.text = ch:sub(1,1):upper() .. ch:sub(2)
            info.value = ch
            info.func = OnClick
            info.checked = nil
            UIDropDownMenu_AddButton(info)
        end
    end

    UIDropDownMenu_Initialize(dd, Initialize)
    UIDropDownMenu_SetWidth(dd, 100)

    -- Selecionar o canal atual
    local current = TS:GetConfig("channel"):lower()
    for i, ch in ipairs(channels) do
        if ch == current then
            UIDropDownMenu_SetSelectedID(dd, i)
            break
        end
    end

    dd.channels = channels
    return dd
end

-- ============================================================================
-- JANELA PRINCIPAL
-- ============================================================================
local mainFrame = CreateFrame("Frame", "TS_MainFrame", UIParent)
mainFrame:SetWidth(420)
mainFrame:SetHeight(500)
mainFrame:SetPoint("CENTER", UIParent, "CENTER")
mainFrame:SetFrameStrata("DIALOG")
mainFrame:SetMovable(true)
mainFrame:EnableMouse(true)
mainFrame:RegisterForDrag("LeftButton")
mainFrame:SetScript("OnDragStart", function(self) self:StartMoving() end)
mainFrame:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
mainFrame:SetClampedToScreen(true)
mainFrame:Hide()

-- Background escuro
mainFrame.bg = mainFrame:CreateTexture(nil, "BACKGROUND")
mainFrame.bg:SetAllPoints()
mainFrame.bg:SetTexture(0, 0, 0, 0.9)

-- Borda
mainFrame.borderTop = mainFrame:CreateTexture(nil, "BORDER")
mainFrame.borderTop:SetTexture(0.3, 0.3, 0.3, 1)
mainFrame.borderTop:SetHeight(2)
mainFrame.borderTop:SetPoint("TOPLEFT")
mainFrame.borderTop:SetPoint("TOPRIGHT")

mainFrame.borderBot = mainFrame:CreateTexture(nil, "BORDER")
mainFrame.borderBot:SetTexture(0.3, 0.3, 0.3, 1)
mainFrame.borderBot:SetHeight(2)
mainFrame.borderBot:SetPoint("BOTTOMLEFT")
mainFrame.borderBot:SetPoint("BOTTOMRIGHT")

mainFrame.borderLeft = mainFrame:CreateTexture(nil, "BORDER")
mainFrame.borderLeft:SetTexture(0.3, 0.3, 0.3, 1)
mainFrame.borderLeft:SetWidth(2)
mainFrame.borderLeft:SetPoint("TOPLEFT")
mainFrame.borderLeft:SetPoint("BOTTOMLEFT")

mainFrame.borderRight = mainFrame:CreateTexture(nil, "BORDER")
mainFrame.borderRight:SetTexture(0.3, 0.3, 0.3, 1)
mainFrame.borderRight:SetWidth(2)
mainFrame.borderRight:SetPoint("TOPRIGHT")
mainFrame.borderRight:SetPoint("BOTTOMRIGHT")

-- Barra de título verde
local titleBar = CreateFrame("Frame", nil, mainFrame)
titleBar:SetHeight(28)
titleBar:SetPoint("TOPLEFT", 2, -2)
titleBar:SetPoint("TOPRIGHT", -2, -2)
titleBar.bg = titleBar:CreateTexture(nil, "ARTWORK")
titleBar.bg:SetAllPoints()
titleBar.bg:SetTexture(0.1, 0.4, 0.1, 0.9)

local titleText = titleBar:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
titleText:SetPoint("LEFT", 10, 0)
titleText:SetText("|cff00ff00Trade Spammer|r")

-- Botão X (fechar)
local closeBtn = CreateFrame("Button", nil, mainFrame, "UIPanelCloseButton")
closeBtn:SetPoint("TOPRIGHT", -2, -1)
closeBtn:SetScript("OnClick", function() mainFrame:Hide() end)

-- ============================================================================
-- STATUS BAR (topo)
-- ============================================================================
local statusBar = CreateFrame("Frame", nil, mainFrame)
statusBar:SetHeight(30)
statusBar:SetPoint("TOPLEFT", 10, -35)
statusBar:SetPoint("TOPRIGHT", -10, -35)

local statusIcon = statusBar:CreateTexture(nil, "OVERLAY")
statusIcon:SetWidth(14)
statusIcon:SetHeight(14)
statusIcon:SetPoint("LEFT", 0, 0)
statusIcon:SetTexture(1, 0, 0, 1) -- vermelho = parado

local statusText = statusBar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
statusText:SetPoint("LEFT", statusIcon, "RIGHT", 6, 0)
statusText:SetText("|cffff0000PARADO|r")

local spamCountText = statusBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
spamCountText:SetPoint("RIGHT", statusBar, "RIGHT", 0, 0)
spamCountText:SetTextColor(0.6, 0.6, 0.6)
spamCountText:SetText("Msgs: 0 | Whispers: 0")

-- ============================================================================
-- SEPARADOR
-- ============================================================================
local function CreateSeparator(parent, yOffset)
    local sep = parent:CreateTexture(nil, "ARTWORK")
    sep:SetHeight(1)
    sep:SetPoint("LEFT", 10, 0)
    sep:SetPoint("RIGHT", -10, 0)
    sep:SetPoint("TOP", 0, yOffset)
    sep:SetTexture(0.3, 0.3, 0.3, 1)
    return sep
end

CreateSeparator(mainFrame, -62)

-- ============================================================================
-- SEÇÃO: Mensagem
-- ============================================================================
local msgLabel = CreateLabel(mainFrame, "Mensagem:")
msgLabel:SetPoint("TOPLEFT", 12, -70)

local msgEditBox = CreateStyledEditBox(mainFrame, "TS_MsgEditBox", 390, 22)
msgEditBox:SetPoint("TOPLEFT", 12, -86)
msgEditBox:SetText(TS:GetConfig("message"))
msgEditBox:SetScript("OnEnterPressed", function(self)
    TS:SetConfig("message", self:GetText())
    self:ClearFocus()
    TS:Print("Mensagem atualizada!")
end)

-- ============================================================================
-- SEÇÃO: Canal + Intervalo (mesma linha)
-- ============================================================================
local chanLabel = CreateLabel(mainFrame, "Canal:")
chanLabel:SetPoint("TOPLEFT", 12, -116)

local channelDropdown = CreateChannelDropdown(mainFrame, "TS_ChannelDropdown")
channelDropdown:SetPoint("TOPLEFT", 40, -110)

local intLabel = CreateLabel(mainFrame, "Intervalo (s):")
intLabel:SetPoint("TOPLEFT", 230, -116)

local intEditBox = CreateStyledEditBox(mainFrame, "TS_IntEditBox", 50, 22)
intEditBox:SetPoint("TOPLEFT", 325, -114)
intEditBox:SetText(tostring(TS:GetConfig("interval")))
intEditBox:SetNumeric(true)
intEditBox:SetMaxLetters(4)
intEditBox:SetScript("OnEnterPressed", function(self)
    local n = tonumber(self:GetText())
    if n and n >= 5 then
        TS:SetConfig("interval", n)
        TS:Print("Intervalo: " .. n .. "s")
    else
        TS:PrintError("Minimo 5 segundos!")
        self:SetText(tostring(TS:GetConfig("interval")))
    end
    self:ClearFocus()
end)

CreateSeparator(mainFrame, -142)

-- ============================================================================
-- SEÇÃO: Checkboxes (alertas)
-- ============================================================================
local cbAlert = CreateCheckbox(mainFrame, "TS_CB_Alert", "Popup de alerta", function(self)
    TS:SetConfig("alertEnabled", self:GetChecked() == 1)
end)
cbAlert:SetPoint("TOPLEFT", 8, -150)
cbAlert:SetChecked(TS:GetConfig("alertEnabled"))

local cbSound = CreateCheckbox(mainFrame, "TS_CB_Sound", "Som no whisper", function(self)
    TS:SetConfig("soundEnabled", self:GetChecked() == 1)
end)
cbSound:SetPoint("TOPLEFT", 200, -150)
cbSound:SetChecked(TS:GetConfig("soundEnabled"))

local cbScreenshot = CreateCheckbox(mainFrame, "TS_CB_Screenshot", "Screenshot (Python)", function(self)
    TS:SetConfig("screenshotEnabled", self:GetChecked() == 1)
end)
cbScreenshot:SetPoint("TOPLEFT", 8, -172)
cbScreenshot:SetChecked(TS:GetConfig("screenshotEnabled"))

CreateSeparator(mainFrame, -200)

-- ============================================================================
-- SEÇÃO: Botões START / STOP / TEST
-- ============================================================================
local startBtn = CreateStyledButton(mainFrame, "TS_StartBtn", 120, 30, "|cff00ff00INICIAR|r")
startBtn:SetPoint("TOPLEFT", 15, -208)
startBtn:SetScript("OnClick", function()
    local msg = TS_MsgEditBox:GetText()
    if msg and msg ~= "" then
        TS:SetConfig("message", msg)
    end
    local n = tonumber(TS_IntEditBox:GetText())
    if n and n >= 5 then
        TS:SetConfig("interval", n)
    end
    TS:StartSpam()
end)

local stopBtn = CreateStyledButton(mainFrame, "TS_StopBtn", 120, 30, "|cffff0000PARAR|r")
stopBtn:SetPoint("LEFT", startBtn, "RIGHT", 10, 0)
stopBtn:SetScript("OnClick", function() TS:StopSpam() end)

local testBtn = CreateStyledButton(mainFrame, "TS_TestBtn", 120, 30, "Testar Alerta")
testBtn:SetPoint("LEFT", stopBtn, "RIGHT", 10, 0)
testBtn:SetScript("OnClick", function()
    TS:OnWhisperReceived("TestPlayer", "Oi, quanto custa?")
end)

CreateSeparator(mainFrame, -244)

-- ============================================================================
-- SEÇÃO: Countdown / próximo envio
-- ============================================================================
local countdownLabel = CreateLabel(mainFrame, "Proximo envio em:", "GameFontNormalSmall")
countdownLabel:SetPoint("TOPLEFT", 12, -250)
countdownLabel:SetTextColor(0.7, 0.7, 0.7)

local countdownText = mainFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
countdownText:SetPoint("LEFT", countdownLabel, "RIGHT", 8, 0)
countdownText:SetTextColor(1, 0.82, 0)
countdownText:SetText("--")

-- Timer de atualização do countdown
local countdownTimer = CreateFrame("Frame", nil, mainFrame)
countdownTimer:SetScript("OnUpdate", function(self, elapsed)
    if not mainFrame:IsShown() then return end
    if TS.spamActive then
        local remaining = math.max(0, TS:GetConfig("interval") - TS.timeSinceLastSpam)
        countdownText:SetText(string.format("%.0fs", remaining))
    else
        countdownText:SetText("--")
    end
end)

CreateSeparator(mainFrame, -270)

-- ============================================================================
-- SEÇÃO: Histórico de Whispers
-- ============================================================================
local whisperLabel = CreateLabel(mainFrame, "Whispers recebidos:", "GameFontNormal")
whisperLabel:SetPoint("TOPLEFT", 12, -276)

-- ScrollFrame para whispers
local scrollFrame = CreateFrame("ScrollFrame", "TS_WhisperScrollFrame", mainFrame, "UIPanelScrollFrameTemplate")
scrollFrame:SetPoint("TOPLEFT", 12, -294)
scrollFrame:SetPoint("BOTTOMRIGHT", -30, 40)

local scrollChild = CreateFrame("Frame", "TS_WhisperScrollChild", scrollFrame)
scrollChild:SetWidth(370)
scrollChild:SetHeight(1) -- será ajustado dinamicamente
scrollFrame:SetScrollChild(scrollChild)

-- Conteúdo do scroll (FontStrings reutilizáveis)
local whisperLines = {}
local MAX_VISIBLE_WHISPERS = 20

for i = 1, MAX_VISIBLE_WHISPERS do
    local line = scrollChild:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    line:SetPoint("TOPLEFT", 0, -((i-1) * 18))
    line:SetPoint("RIGHT", scrollChild, "RIGHT", 0, 0)
    line:SetJustifyH("LEFT")
    line:SetWordWrap(false)
    line:Hide()
    whisperLines[i] = line
end

-- ============================================================================
-- SEÇÃO: Barra inferior
-- ============================================================================
local bottomBar = CreateFrame("Frame", nil, mainFrame)
bottomBar:SetHeight(32)
bottomBar:SetPoint("BOTTOMLEFT", 2, 2)
bottomBar:SetPoint("BOTTOMRIGHT", -2, 2)
bottomBar.bg = bottomBar:CreateTexture(nil, "ARTWORK")
bottomBar.bg:SetAllPoints()
bottomBar.bg:SetTexture(0.1, 0.1, 0.1, 0.8)

local versionText = bottomBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
versionText:SetPoint("LEFT", 10, 0)
versionText:SetTextColor(0.4, 0.4, 0.4)
versionText:SetText("TradeSpammer v2.0 | /spam help")

-- ============================================================================
-- Funções de atualização
-- ============================================================================
function TS:UpdateStatus()
    if self.spamActive then
        statusIcon:SetTexture(0, 1, 0, 1)
        statusText:SetText("|cff00ff00ATIVO|r - " .. self:GetConfig("channel"))
    else
        statusIcon:SetTexture(1, 0, 0, 1)
        statusText:SetText("|cffff0000PARADO|r")
    end
    spamCountText:SetText(string.format("Msgs: %d | Whispers: %d", self.spamCount, #self.whisperHistory))
end

function TS:RefreshWhisperList()
    local history = self.whisperHistory
    local height = 0
    for i = 1, MAX_VISIBLE_WHISPERS do
        local line = whisperLines[i]
        if history[i] then
            local w = history[i]
            line:SetText(string.format("|cff888888[%s]|r |cff00ccff%s:|r %s", w.time, w.sender, w.message))
            line:Show()
            height = height + 18
        else
            line:Hide()
        end
    end
    scrollChild:SetHeight(math.max(1, height))
end

function TS:RefreshGUI()
    if not mainFrame:IsShown() then return end
    TS_MsgEditBox:SetText(self:GetConfig("message"))
    TS_IntEditBox:SetText(tostring(self:GetConfig("interval")))
    cbAlert:SetChecked(self:GetConfig("alertEnabled"))
    cbSound:SetChecked(self:GetConfig("soundEnabled"))
    cbScreenshot:SetChecked(self:GetConfig("screenshotEnabled"))

    -- Atualizar dropdown
    local current = self:GetConfig("channel"):lower()
    local channels = channelDropdown.channels
    for i, ch in ipairs(channels) do
        if ch == current then
            UIDropDownMenu_SetSelectedID(channelDropdown, i)
            break
        end
    end

    self:UpdateStatus()
    self:RefreshWhisperList()
end

function TS:ToggleGUI()
    if mainFrame:IsShown() then
        mainFrame:Hide()
    else
        self:RefreshGUI()
        mainFrame:Show()
    end
end

-- Atualizar ao abrir
mainFrame:SetScript("OnShow", function()
    TS:RefreshGUI()
end)

-- ============================================================================
-- Popup de Whisper Alert (separado da janela principal)
-- ============================================================================
local alertFrame = CreateFrame("Frame", "TS_AlertFrame", UIParent)
alertFrame:SetWidth(450)
alertFrame:SetHeight(160)
alertFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 180)
alertFrame:SetFrameStrata("FULLSCREEN_DIALOG")
alertFrame:SetMovable(true)
alertFrame:EnableMouse(true)
alertFrame:RegisterForDrag("LeftButton")
alertFrame:SetScript("OnDragStart", function(self) self:StartMoving() end)
alertFrame:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
alertFrame:Hide()

-- BG
alertFrame.bg = alertFrame:CreateTexture(nil, "BACKGROUND")
alertFrame.bg:SetAllPoints()
alertFrame.bg:SetTexture(0, 0, 0, 0.92)

-- Borda vermelha
alertFrame.border = CreateFrame("Frame", nil, alertFrame)
alertFrame.border:SetPoint("TOPLEFT", -3, 3)
alertFrame.border:SetPoint("BOTTOMRIGHT", 3, -3)
alertFrame.border:SetFrameLevel(alertFrame:GetFrameLevel() - 1)
alertFrame.border.bg = alertFrame.border:CreateTexture(nil, "BACKGROUND")
alertFrame.border.bg:SetAllPoints()
alertFrame.border.bg:SetTexture(1, 0, 0, 0.9)

-- Título
alertFrame.title = alertFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
alertFrame.title:SetPoint("TOP", 0, -12)
alertFrame.title:SetText("|cffff0000>>> WHISPER RECEBIDO! <<<|r")

-- Sender
alertFrame.sender = alertFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
alertFrame.sender:SetPoint("TOP", 0, -42)
alertFrame.sender:SetTextColor(0.4, 0.8, 1.0)

-- Message
alertFrame.message = alertFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
alertFrame.message:SetPoint("TOP", 0, -66)
alertFrame.message:SetPoint("LEFT", 20, 0)
alertFrame.message:SetPoint("RIGHT", -20, 0)
alertFrame.message:SetJustifyH("CENTER")
alertFrame.message:SetTextColor(1, 1, 1)

-- Hora
alertFrame.timeText = alertFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
alertFrame.timeText:SetPoint("BOTTOM", 0, 38)
alertFrame.timeText:SetTextColor(0.6, 0.6, 0.6)

-- Close
local alertClose = CreateFrame("Button", nil, alertFrame, "UIPanelCloseButton")
alertClose:SetPoint("TOPRIGHT", -2, -2)
alertClose:SetScript("OnClick", function() alertFrame:Hide() end)

-- Reply
local replyBtn = CreateStyledButton(alertFrame, nil, 120, 24, "Responder")
replyBtn:SetPoint("BOTTOMRIGHT", -10, 8)
replyBtn:SetScript("OnClick", function()
    if alertFrame.currentSender then
        ChatFrame_OpenChat("/w " .. alertFrame.currentSender .. " ")
    end
    alertFrame:Hide()
end)

-- Dismiss
local dismissBtn = CreateStyledButton(alertFrame, nil, 80, 24, "Fechar")
dismissBtn:SetPoint("BOTTOMLEFT", 10, 8)
dismissBtn:SetScript("OnClick", function() alertFrame:Hide() end)

-- Piscar borda
local flashTimer = 0
local flashState = true
alertFrame:SetScript("OnUpdate", function(self, elapsed)
    flashTimer = flashTimer + elapsed
    if flashTimer >= 0.4 then
        flashTimer = 0
        flashState = not flashState
        self.border.bg:SetTexture(flashState and 1 or 1, flashState and 0 or 0.4, 0, 0.9)
    end
end)

function TS:ShowWhisperAlert(sender, message)
    alertFrame.sender:SetText("De: " .. sender)
    alertFrame.message:SetText('"' .. message .. '"')
    alertFrame.timeText:SetText(date("%H:%M:%S"))
    alertFrame.currentSender = sender
    alertFrame:Show()
end
