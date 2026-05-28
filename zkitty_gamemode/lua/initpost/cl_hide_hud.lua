local hg_hide_hud = CreateClientConVar("hg_hide_hud", "0", true, false, "Hide all HUD and chat", 0, 1)

hook.Add("HUDShouldDraw", "hg_hide_hud_hook", function(name)
    if hg_hide_hud:GetBool() then
        return false
    end
    if name == "CHudMessage" then
        return false
    end
end)

hook.Add("StartChat", "hg_hide_chat_open", function()
    if hg_hide_hud:GetBool() then
        return true
    end
end)

hook.Add("Think", "hg_hide_chat_panel", function()
    if not IsValid(hg.chat) then return end

    if hg_hide_hud:GetBool() then
        hg.chat:SetAlpha(0)
        hg.chat:SetMouseInputEnabled(false)
        hg.chat:SetKeyboardInputEnabled(false)
    else
        hg.chat:SetAlpha(255)
    end
end)
