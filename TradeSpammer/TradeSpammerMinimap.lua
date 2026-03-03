-- ============================================================================
-- TradeSpammer v2.0 - Botão do Minimap
-- ============================================================================
-- Botão arrastável ao redor do minimap
-- Clique esquerdo: abre/fecha a janela
-- Clique direito: start/stop rápido
-- Tooltip com status
-- ============================================================================

local TS = TradeSpammer

-- ============================================================================
-- Criar o botão do minimap
-- ============================================================================
local minimapBtn = CreateFrame("Button", "TS_MinimapButton", Minimap)
minimapBtn:SetWidth(33)
minimapBtn:SetHeight(33)
minimapBtn:SetFrameStrata("MEDIUM")
minimapBtn:SetFrameLevel(8)
minimapBtn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
minimapBtn:SetMovable(true)
minimapBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
minimapBtn:RegisterForDrag("LeftButton")

-- Ícone do botão (círculo verde com $)
local overlay = minimapBtn:CreateTexture(nil, "OVERLAY")
overlay:SetWidth(53)
overlay:SetHeight(53)
overlay:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
overlay:SetPoint("TOPLEFT")

local icon = minimapBtn:CreateTexture(nil, "BACKGROUND")
icon:SetWidth(21)
icon:SetHeight(21)
icon:SetTexture("Interface\\Icons\\INV_Misc_Coin_01")
icon:SetPoint("TOPLEFT", 7, -5)
minimapBtn.icon = icon

-- Status: Colorir o ícone (verde = ativo, branco = parado)
-- Sem dot separado pra evitar quadrado feio

-- ============================================================================
-- Posicionamento ao redor do minimap
-- ============================================================================
local function UpdateMinimapPosition()
    local angle = math.rad(TS:GetConfig("minimapPos") or 220)
    local x = 80 * math.cos(angle)
    local y = 80 * math.sin(angle)
    minimapBtn:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

-- Drag para reposicionar
local isDragging = false

minimapBtn:SetScript("OnDragStart", function(self)
    isDragging = true
    self:SetScript("OnUpdate", function(self)
        local mx, my = Minimap:GetCenter()
        local cx, cy = GetCursorPosition()
        local scale = Minimap:GetEffectiveScale()
        cx, cy = cx / scale, cy / scale
        local angle = math.atan2(cy - my, cx - mx)
        local degrees = math.deg(angle)
        TS:SetConfig("minimapPos", degrees)
        UpdateMinimapPosition()
    end)
end)

minimapBtn:SetScript("OnDragStop", function(self)
    isDragging = false
    self:SetScript("OnUpdate", nil)
end)

-- ============================================================================
-- Cliques
-- ============================================================================
minimapBtn:SetScript("OnClick", function(self, button)
    if button == "LeftButton" then
        -- Abre/fecha GUI
        if TS.ToggleGUI then
            TS:ToggleGUI()
        end
    elseif button == "RightButton" then
        -- Start/Stop rápido
        TS:ToggleSpam()
    end
end)

-- ============================================================================
-- Tooltip
-- ============================================================================
minimapBtn:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:ClearLines()
    GameTooltip:AddLine("|cff00ff00Trade Spammer|r", 1, 1, 1)
    GameTooltip:AddLine(" ")

    if TS.spamActive then
        GameTooltip:AddLine("Status: |cff00ff00ATIVO|r", 1, 1, 1)
        GameTooltip:AddLine("Canal: |cffffff00" .. TS:GetConfig("channel") .. "|r", 1, 1, 1)
        GameTooltip:AddLine("Intervalo: |cffffff00" .. TS:GetConfig("interval") .. "s|r", 1, 1, 1)
        GameTooltip:AddLine("Msgs enviadas: |cffffff00" .. TS.spamCount .. "|r", 1, 1, 1)
    else
        GameTooltip:AddLine("Status: |cffff0000PARADO|r", 1, 1, 1)
    end

    GameTooltip:AddLine("Whispers: |cffffff00" .. #TS.whisperHistory .. "|r", 1, 1, 1)
    GameTooltip:AddLine(" ")
    GameTooltip:AddDoubleLine("|cffffffffClique esquerdo|r", "Abrir janela", 1, 1, 1, 0.7, 0.7, 0.7)
    GameTooltip:AddDoubleLine("|cffffffffClique direito|r", "Iniciar/Parar", 1, 1, 1, 0.7, 0.7, 0.7)
    GameTooltip:AddDoubleLine("|cffffffffArrastar|r", "Mover botao", 1, 1, 1, 0.7, 0.7, 0.7)
    GameTooltip:Show()
end)

minimapBtn:SetScript("OnLeave", function(self)
    GameTooltip:Hide()
end)

-- ============================================================================
-- Atualizar ícone (verde = ativo, cinza = parado)
-- ============================================================================
function TS:UpdateMinimapIcon()
    if self.spamActive then
        minimapBtn.icon:SetVertexColor(0.2, 1, 0.2) -- verde brilhante
    else
        minimapBtn.icon:SetVertexColor(1, 1, 1) -- cor normal
    end
end

function TS:UpdateMinimapVisibility()
    if self:GetConfig("minimapHidden") then
        minimapBtn:Hide()
    else
        minimapBtn:Show()
    end
end

-- ============================================================================
-- Inicialização
-- ============================================================================
local initFrame = CreateFrame("Frame")
initFrame:RegisterEvent("PLAYER_LOGIN")
initFrame:SetScript("OnEvent", function()
    UpdateMinimapPosition()
    TS:UpdateMinimapIcon()
    TS:UpdateMinimapVisibility()
end)
