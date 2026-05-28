if CLIENT then
    local COL_RED   = Color(180, 20, 20, 255)
    local COL_WHITE = Color(240, 240, 240, 255)
    local COL_GRAY  = Color(120, 120, 120, 255)

    concommand.Add("igs_checkinv_client_test", function()
        chat.AddText(Color(0, 255, 0), "ng loaded")
    end)

    local function BlurBG(panel)
        local x, y = panel:LocalToScreen(0, 0)
        local mat = Material("pp/blurscreen")
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(mat)
        for i = 1, 5 do
            mat:SetFloat("$blur", i * 2)
            mat:Recompute()
            render.UpdateScreenEffectTexture()
            surface.DrawTexturedRect(-x, -y, ScrW(), ScrH())
        end
        surface.SetDrawColor(0, 0, 0, 220)
        surface.DrawRect(0, 0, panel:GetWide(), panel:GetTall())
    end

    net.Receive("IGS_CheckInv_Open", function()
        chat.AddText(Color(0, 255, 0), "get it")
        
        local targetNick = net.ReadString()
        local targetUID  = net.ReadUInt(16)
        local count      = net.ReadUInt(16)

        local items = {}
        for i = 1, count do
            table.insert(items, {
                dbID = net.ReadUInt(16),
                uid  = net.ReadString(),
                name = net.ReadString(),
            })
        end

        if IsValid(igs_checkinv_frame) then
            igs_checkinv_frame:Close()
        end

        local frame = vgui.Create("DFrame")
        igs_checkinv_frame = frame
        frame:SetTitle("Инвентарь: " .. targetNick)
        frame:SetSize(500, 500)
        frame:Center()
        frame:MakePopup()
        frame.OnClose = function()
            igs_checkinv_frame = nil
        end

        local scroll = vgui.Create("DScrollPanel", frame)
        scroll:Dock(FILL)
        scroll:DockMargin(5, 5, 5, 5)

        local function Rebuild()
            scroll:Clear()
            for _, item in ipairs(items) do
                local row = vgui.Create("DPanel", scroll)
                row:SetSize(scroll:GetWide(), 36)
                row:Dock(TOP)
                row:DockMargin(0, 2, 0, 0)

                row.Paint = function(s, w, h)
                    draw.RoundedBox(4, 0, 0, w, h, Color(30, 15, 15))
                    draw.SimpleText(item.name .. " [" .. item.uid .. "] #" .. item.dbID, "DermaDefault", 8, h/2, COL_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end

                local btnDel = vgui.Create("DButton", row)
                btnDel:SetSize(70, 26)
                btnDel:SetPos(row:GetWide() - 80, 5)
                btnDel:SetText("Удалить")
                btnDel:SetTextColor(COL_WHITE)
                btnDel.Paint = function(s, w, h)
                    draw.RoundedBox(4, 0, 0, w, h, s:IsHovered() and COL_RED or Color(80, 10, 10))
                end
                btnDel.DoClick = function()
                    Derma_Query(
                        "Удалить предмет " .. item.name .. "?",
                        "Подтверждение",
                        "Да", function()
                            net.Start("IGS_CheckInv_Delete")
                                net.WriteUInt(targetUID, 16)
                                net.WriteUInt(item.dbID, 16)
                            net.SendToServer()
                            for i, v in ipairs(items) do
                                if v.dbID == item.dbID then table.remove(items, i) break end
                            end
                            Rebuild()
                        end,
                        "Нет", function() end
                    )
                end
            end
        end

        Rebuild()
    end)
end
