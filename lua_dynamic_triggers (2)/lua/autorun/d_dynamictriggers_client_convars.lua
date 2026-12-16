
if CLIENT then

    CreateClientConVar( "dragon_dynamictriggers_tooltip_enabled", "1", true, true, D_DTrigs_T("Включает всплывающие подсказки в редакторе триггеров."), 0, 1 )

    CreateClientConVar( "dragon_dynamictriggers_tooltip_allowrightside", "1", true, true, D_DTrigs_T("Разрешает показывать подсказки справа от элемента. Если 0 - подсказки рисуются только над курсором."), 0, 1 )

    CreateClientConVar( "dragon_dynamictriggers_tooltip_backgroundalpha", "255", true, true, D_DTrigs_T("Прозрачность тёмного фона подсказки: 0 - прозрачный, 255 - полностью непрозрачный."), 0, 255 )

end