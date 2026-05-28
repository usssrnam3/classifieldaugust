concommand.Add("hg_gravity", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() and not ply:IsSuperAdmin() then return end
    if not args[1] then return end

    local state = tonumber(args[1]) == 1

    for _, p in ipairs(player.GetAll()) do
        if state then
            p:SetGravity(0.0001)
            p:SetMoveType(MOVETYPE_FLYGRAVITY)
        else
            p:SetGravity(1)
            p:SetMoveType(MOVETYPE_WALK)
        end
    end
end)