do
    local msgPrefix = "Z-City • "

    local msgIndex = 1
    local msgColor = Color(150, 0 ,0)

    local msgTable = {
        "Для вызова администратора используйте: @ адекватная и главное короткая причина вызова.",
        "Аккуратнее при стрельбе! Не убей своего!",
        "Если вы нашли баг/эксплоит - обратитесь к Руководству проекта или, оставьте заявку в Discord: https://discord.gg/JD3H3sKw8t",
        "Если вы хотите поддержать проект деньгами: F2 - Донат меню",
        "Нашему сообществу регулярно требуются новые администраторы. Возможно именно ВЫ нужны нам! Не стесняйтесь писать, рассматриваем все заявки. Оставляйте вашу заявку в Discord!",
    }

    timer.Create("AutoChatMessages", 150, 0, function()
        local msgText = msgTable[msgIndex]

        chat.AddText(msgColor, msgPrefix, color_white, " ", msgText)

        if msgIndex >= #msgTable then
            msgIndex = 0
        end

        msgIndex = msgIndex + 1
    end)
end