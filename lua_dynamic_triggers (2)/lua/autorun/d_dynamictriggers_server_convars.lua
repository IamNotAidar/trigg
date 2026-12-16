
--Server/ shared convars

CreateConVar("dragon_dynamictriggers_allowphysgunpickup", "0", {FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED}, D_DTrigs_T("Могут ли админы поднимать динамические триггеры физганом"))

CreateConVar("dragon_dynamictriggers_constantlyupdateentitydata", "0", {FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED}, D_DTrigs_T("Команды с энтити постоянно обновляют позицию, модель и класс в своих Entity_Data, а не только при выборе энтити. ОСТОРОЖНО: при большом числе триггеров на карте может снизить производительность."))

CreateConVar("dragon_dynamictriggers_onlyadminscanusetriggertools", "1", {FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED}, D_DTrigs_T("0 - инструментами аддона Dragonred: Dynamic Triggers смогут пользоваться и игроки без прав админа."))

CreateConVar("dragon_dynamictriggers_useservertables", "0", {FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED}, D_DTrigs_T("У некоторых игроков список NPC с сервера был недоступен, поэтому команды вроде выдачи оружия и спавна NPC берут локальный список игрока; это может вызвать проблемы, если выбранного NPC нет на сервере. 1 - использовать исходную систему ( списки сервера )."))


--Textbox Variables

CreateConVar("dragon_dynamictriggers_textbox_allowquickread", "1", {FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED}, D_DTrigs_T("Текстовые окна: могут ли игроки удерживать G для быстрого чтения."))

CreateConVar("dragon_dynamictriggers_textbox_allowskip", "1", {FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED}, D_DTrigs_T("Текстовые окна: могут ли игроки пропустить весь текст нажатием H"))