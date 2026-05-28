local IGS_ModeFrame = nil

local function CreateModeSelector()
    if IsValid(IGS_ModeFrame) then
        IGS_ModeFrame:Close()
    end
    
    LocalPlayer().IGS_ModeSelectorActive = true
    
    IGS_ModeFrame = vgui.Create("ZFrame")
    local frame = IGS_ModeFrame
    frame:SetSize(400, 500)
    frame:Center()
    frame:SetTitle("Выбор режима")
    frame:MakePopup()
    
    local leftPanel = vgui.Create("DPanel", frame)
    leftPanel:SetSize(frame:GetWide() - 10, frame:GetTall() - 10)
    leftPanel:Dock(FILL)
    leftPanel:DockMargin(5, 5, 5, 5)
    leftPanel.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Color(30, 30, 30, 200))
    end
    
    local titleLabel = vgui.Create("DLabel", leftPanel)
    titleLabel:SetText("Выберите следующий режим")
    titleLabel:SetFont("DermaLarge")
    titleLabel:SetTextColor(Color(255, 200, 0))
    titleLabel:Dock(TOP)
    titleLabel:DockMargin(0, 5, 0, 5)
    titleLabel:SetContentAlignment(5)
    
    local searchBar = vgui.Create("DTextEntry", leftPanel)
    searchBar:SetPlaceholderText("Поиск режимов...")
    searchBar:Dock(TOP)
    searchBar:DockMargin(5, 5, 5, 5)
    searchBar:SetTall(25)
    
    local dscroll = vgui.Create("DScrollPanel", leftPanel)
    dscroll:Dock(FILL)
    dscroll:DockMargin(5, 5, 5, 5)
    
    local modeItems = {}
    
    local function UpdateSearch(filter)
        filter = filter:lower()
        
        for _, item in ipairs(modeItems) do
            local visible = filter == "" or string.find(item.ModeName:lower(), filter)
            item:SetVisible(visible)
        end
        
        dscroll:InvalidateLayout()
    end
    
    searchBar.OnChange = function(self)
        UpdateSearch(self:GetValue())
    end
    
    local function PopulateModes()
        dscroll:Clear()
        modeItems = {}
        
        if not zb or not zb.availableModes then
            local errorLabel = vgui.Create("DLabel", dscroll)
            errorLabel:SetText("Загрузка режимов...")
            errorLabel:SetFont("DermaDefault")
            errorLabel:SetTextColor(Color(255, 255, 255))
            errorLabel:Dock(TOP)
            errorLabel:DockMargin(10, 10, 10, 10)
            errorLabel:SetContentAlignment(5)
            return
        end
        
        for i, mode in ipairs(zb.availableModes) do
            if mode.key == "event" then continue end
            
            local modePanel = vgui.Create("DPanel", dscroll)
            modePanel:SetTall(50)
            modePanel:Dock(TOP)
            modePanel:DockMargin(5, 2, 5, 2)
            modePanel.ModeName = mode.name
            modePanel.Paint = function(self, w, h)
                draw.RoundedBox(6, 0, 0, w, h, Color(50, 50, 50, 200))
                
                if self:IsHovered() then
                    draw.RoundedBox(6, 1, 1, w-2, h-2, Color(60, 60, 60, 100))
                    surface.SetDrawColor(255, 165, 0, 150)
                    surface.DrawOutlinedRect(1, 1, w-2, h-2, 1)
                end
            end
            
            local title = vgui.Create("DLabel", modePanel)
            title:SetFont("DermaDefaultBold")
            title:SetText(mode.name)
            title:SetTextColor(Color(255, 255, 255))
            title:Dock(LEFT)
            title:DockMargin(10, 0, 0, 0)
            title:SizeToContents()
            
            local selectBtn = vgui.Create("DButton", modePanel)
            selectBtn:SetSize(100, 30)
            selectBtn:Dock(RIGHT)
            selectBtn:DockMargin(5, 10, 5, 10)
            selectBtn:SetText("Выбрать")
            selectBtn.DoClick = function()
                net.Start("IGS_SelectModeFromAdmin")
                net.WriteString(mode.key)
                net.SendToServer()
                
                LocalPlayer().IGS_ModeSelectorActive = false
                frame:Close()
                
                chat.AddText(Color(0, 255, 0), "Вы выбрали режим: ", Color(255, 255, 255), mode.name)
            end
            
            table.insert(modeItems, modePanel)
        end
    end
    
    PopulateModes()
    
    local oldReceive = net.Receivers["ZB_SendModesInfo"]
    net.Receive("ZB_SendModesInfo", function()
        if oldReceive then oldReceive() end
        
        if IsValid(frame) then
            PopulateModes()
        end
    end)
    
    frame.OnClose = function()
        LocalPlayer().IGS_ModeSelectorActive = false
        IGS_ModeFrame = nil
    end
end

net.Receive("IGS_OpenAdminModeMenu", function()
    CreateModeSelector()
end)
