-- ============================================================================
-- TradeSpammer v2.0 - Core
-- ============================================================================

-- SavedVariables
TRADESPAMMER_CONFIG = TRADESPAMMER_CONFIG or {}
TRADESPAMMER_CHAR = TRADESPAMMER_CHAR or {}

-- Namespace global do addon
TradeSpammer = TradeSpammer or {}

-- ============================================================================
-- Configurações padrão
-- ============================================================================
local defaults = {
    message = "WTS [Item] - PST!",
    interval = 30,
    channel = "trade",
    alertEnabled = true,
    soundEnabled = true,
    screenshotEnabled = true,
    minimapPos = 220,
    minimapHidden = false,
}

function TradeSpammer:GetConfig(key)
    if TRADESPAMMER_CONFIG[key] == nil then
        return defaults[key]
    end
    return TRADESPAMMER_CONFIG[key]
end

function TradeSpammer:SetConfig(key, value)
    TRADESPAMMER_CONFIG[key] = value
end

-- ============================================================================
-- Estado
-- ============================================================================
TradeSpammer.spamActive = false
TradeSpammer.timeSinceLastSpam = 0
TradeSpammer.whisperHistory = {}
TradeSpammer.MAX_HISTORY = 50
TradeSpammer.spamCount = 0
TradeSpammer.sessionStart = nil

-- ============================================================================
-- Utilitários
-- ============================================================================
function TradeSpammer:Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00[TradeSpammer]|r " .. msg)
end

function TradeSpammer:PrintError(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cffff0000[TradeSpammer]|r " .. msg)
end

-- ============================================================================
-- Flash na tela
-- ============================================================================
local flashFrame = CreateFrame("Frame", "TS_FlashFrame", UIParent)
flashFrame:SetAllPoints(UIParent)
flashFrame:SetFrameStrata("FULLSCREEN")
flashFrame:SetFrameLevel(0)
flashFrame:Hide()

flashFrame.texture = flashFrame:CreateTexture(nil, "BACKGROUND")
flashFrame.texture:SetAllPoints(flashFrame)
flashFrame.texture:SetTexture(1, 0, 0, 0.3)

local flashDuration = 0
flashFrame:SetScript("OnUpdate", function(self, elapsed)
    flashDuration = flashDuration - elapsed
    if flashDuration <= 0 then
        self:Hide()
    else
        local alpha = math.min(0.3, flashDuration * 0.3)
        self.texture:SetTexture(1, 0, 0, alpha)
    end
end)

function TradeSpammer:FlashScreen()
    flashDuration = 1.5
    flashFrame:Show()
end

-- ============================================================================
-- Alerta de Whisper (so funciona com spam ativo)
-- ============================================================================
function TradeSpammer:OnWhisperReceived(sender, message)
    -- Ignorar whispers se o spam nao estiver ativo
    if not self.spamActive then return end

    table.insert(self.whisperHistory, 1, {
        sender = sender,
        message = message,
        time = date("%H:%M:%S"),
        timestamp = time(),
    })
    if #self.whisperHistory > self.MAX_HISTORY then
        table.remove(self.whisperHistory)
    end

    if self:GetConfig("alertEnabled") and TradeSpammer.ShowWhisperAlert then
        TradeSpammer:ShowWhisperAlert(sender, message)
        self:FlashScreen()
    end

    if self:GetConfig("soundEnabled") then
        PlaySoundFile("Sound\\Interface\\RaidWarning.wav")
        PlaySoundFile("Sound\\Interface\\levelup2.wav")
    end

    if self:GetConfig("screenshotEnabled") then
        Screenshot()
    end

    self:Print(string.format("|cff00ccffWhisper de %s:|r %s", sender, message))

    if TradeSpammer.RefreshWhisperList then
        TradeSpammer:RefreshWhisperList()
    end
    if TradeSpammer.UpdateStatus then
        TradeSpammer:UpdateStatus()
    end
end

-- ============================================================================
-- Spam Engine
-- ============================================================================
function TradeSpammer:GetChannelNumber(channelName)
    local name = channelName:lower()
    for i = 1, 20 do
        local id, cname = GetChannelName(i)
        if cname and cname:lower():find(name) then
            return i
        end
    end
    return nil
end

function TradeSpammer:SendSpamMessage()
    local msg = self:GetConfig("message")
    local channel = self:GetConfig("channel"):lower()

    if channel == "say" then
        SendChatMessage(msg, "SAY")
    elseif channel == "yell" then
        SendChatMessage(msg, "YELL")
    elseif channel == "guild" then
        SendChatMessage(msg, "GUILD")
    else
        local chanNum = self:GetChannelNumber(channel)
        if chanNum then
            SendChatMessage(msg, "CHANNEL", nil, chanNum)
        else
            self:PrintError("Canal '" .. channel .. "' nao encontrado!")
            return
        end
    end

    self.spamCount = self.spamCount + 1
    if TradeSpammer.UpdateStatus then
        TradeSpammer:UpdateStatus()
    end
end

function TradeSpammer:StartSpam()
    if self.spamActive then return end
    self.spamActive = true
    self.timeSinceLastSpam = self:GetConfig("interval")
    self.sessionStart = time()
    self.spamCount = 0
    TS_SpamTimer:Show()
    self:Print("|cff00ff00Spam INICIADO!|r")
    if TradeSpammer.UpdateStatus then TradeSpammer:UpdateStatus() end
    if TradeSpammer.UpdateMinimapIcon then TradeSpammer:UpdateMinimapIcon() end
end

function TradeSpammer:StopSpam()
    if not self.spamActive then return end
    self.spamActive = false
    TS_SpamTimer:Hide()
    self:Print("|cffff0000Spam PARADO.|r")
    if TradeSpammer.UpdateStatus then TradeSpammer:UpdateStatus() end
    if TradeSpammer.UpdateMinimapIcon then TradeSpammer:UpdateMinimapIcon() end
end

function TradeSpammer:ToggleSpam()
    if self.spamActive then
        self:StopSpam()
    else
        self:StartSpam()
    end
end

-- Timer
local spamTimer = CreateFrame("Frame", "TS_SpamTimer", UIParent)
spamTimer:Hide()
spamTimer:SetScript("OnUpdate", function(self, elapsed)
    if not TradeSpammer.spamActive then self:Hide() return end
    TradeSpammer.timeSinceLastSpam = TradeSpammer.timeSinceLastSpam + elapsed
    local interval = TradeSpammer:GetConfig("interval")
    if TradeSpammer.timeSinceLastSpam >= interval then
        TradeSpammer.timeSinceLastSpam = 0
        TradeSpammer:SendSpamMessage()
    end
end)

-- ============================================================================
-- Events
-- ============================================================================
local eventFrame = CreateFrame("Frame", "TS_EventFrame", UIParent)
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("CHAT_MSG_WHISPER")

eventFrame:SetScript("OnEvent", function(self, event, ...)
    if event == "ADDON_LOADED" then
        local addon = ...
        if addon == "TradeSpammer" then
            TradeSpammer.spamActive = false
            TradeSpammer:Print("v2.0 carregado! Clique no minimap ou use |cffffff00/spam|r")
        end
    elseif event == "CHAT_MSG_WHISPER" then
        local message, sender = ...
        local playerName = UnitName("player")
        if sender and sender ~= playerName then
            TradeSpammer:OnWhisperReceived(sender, message)
        end
    end
end)

-- ============================================================================
-- Slash commands
-- ============================================================================
local function HandleSpamCommand(input)
    if not input or input == "" then
        if TradeSpammer.ToggleGUI then
            TradeSpammer:ToggleGUI()
        end
        return
    end
    local command, rest = input:match("^(%S+)%s*(.*)")
    command = command:lower()

    if command == "help" then
        TradeSpammer:Print("=== Comandos ===")
        TradeSpammer:Print("|cffffff00/spam|r - Abre/fecha a janela")
        TradeSpammer:Print("|cffffff00/spam start|r / |cffffff00stop|r")
        TradeSpammer:Print("|cffffff00/spam msg <texto>|r")
        TradeSpammer:Print("|cffffff00/spam interval <seg>|r")
        TradeSpammer:Print("|cffffff00/spam channel <canal>|r")
        TradeSpammer:Print("|cffffff00/spam test|r - Testa alerta")
        TradeSpammer:Print("|cffffff00/spam minimap|r - Mostra/esconde botao")
    elseif command == "start" then
        TradeSpammer:StartSpam()
    elseif command == "stop" then
        TradeSpammer:StopSpam()
    elseif command == "msg" and rest ~= "" then
        TradeSpammer:SetConfig("message", rest)
        TradeSpammer:Print("Mensagem: |cffffff00" .. rest .. "|r")
        if TradeSpammer.RefreshGUI then TradeSpammer:RefreshGUI() end
    elseif command == "interval" then
        local n = tonumber(rest)
        if n and n >= 5 then
            TradeSpammer:SetConfig("interval", n)
            TradeSpammer:Print("Intervalo: |cffffff00" .. n .. "s|r")
            if TradeSpammer.RefreshGUI then TradeSpammer:RefreshGUI() end
        else
            TradeSpammer:PrintError("Minimo 5 segundos!")
        end
    elseif command == "channel" and rest ~= "" then
        TradeSpammer:SetConfig("channel", rest:lower())
        TradeSpammer:Print("Canal: |cffffff00" .. rest .. "|r")
        if TradeSpammer.RefreshGUI then TradeSpammer:RefreshGUI() end
    elseif command == "test" then
        TradeSpammer:OnWhisperReceived("TestPlayer", "Oi, quanto custa o item?")
    elseif command == "minimap" then
        local hidden = not TradeSpammer:GetConfig("minimapHidden")
        TradeSpammer:SetConfig("minimapHidden", hidden)
        if TradeSpammer.UpdateMinimapVisibility then TradeSpammer:UpdateMinimapVisibility() end
    else
        TradeSpammer:Print("Use |cffffff00/spam help|r")
    end
end

SLASH_TRADESPAMMER1 = "/spam"
SLASH_TRADESPAMMER2 = "/ts"
SlashCmdList["TRADESPAMMER"] = HandleSpamCommand
