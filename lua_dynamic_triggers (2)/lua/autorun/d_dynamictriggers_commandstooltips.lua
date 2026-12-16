
--This will include the tool tips for each command type that will show on my custom combobox for each command type

D_Dtrigs_CommandsToolTip = {}

D_Dtrigs_CommandsToolTip["Create An Explosion"] = D_DTrigs_T("Создаёт взрыв в любой позиции с заданной силой ( радиус и урон )")

D_Dtrigs_CommandsToolTip["Yield"] = D_DTrigs_T("Приостанавливает выполнение ветки на заданное число секунд и потом продолжает")

D_Dtrigs_CommandsToolTip["Yield Until Activator Leaves"] = D_DTrigs_T("Приостанавливает выполнение, пока активатор не выйдет из зоны триггера.")

D_Dtrigs_CommandsToolTip["Third Party Toggle Trigger"] = D_DTrigs_T("Включает или выключает триггер, не меняя его настоящие настройки: изменение не сохранится в сохранениях и дубликатах.")

D_Dtrigs_CommandsToolTip["Toggle Trigger"] = D_DTrigs_T("Включает или выключает триггер. Меняет настоящие настройки: изменение сохранится в дубликатах и сохранениях")

D_Dtrigs_CommandsToolTip["Third Party Set Trigger Branch"] = D_DTrigs_T("Меняет начальную ветку триггера, не трогая его настоящие настройки: изменение не сохранится в дубликатах и сохранениях.")

D_Dtrigs_CommandsToolTip["Set Trigger Branch"] = D_DTrigs_T("Меняет начальную ветку триггера вместе с настоящими настройками: изменение сохранится в дубликатах и сохранениях")

D_Dtrigs_CommandsToolTip["Go To Branch"] = D_DTrigs_T("Переводит выполнение команд на другую ветку этого триггера")

D_Dtrigs_CommandsToolTip["Teleport Players"] = D_DTrigs_T("Телепортирует выбранных игроков: экран плавно темнеет, игроки переносятся, экран возвращается")

D_Dtrigs_CommandsToolTip["Teleport To Entity"] = D_DTrigs_T("Как «Телепортировать игроков», но по позиции и углу энтити: точка телепорта меняется вместе с положением энтити.")

D_Dtrigs_CommandsToolTip["Approach To Position By Velocity"] = D_DTrigs_T("Плавно двигает энтити к позиции за счёт скорости.")

D_Dtrigs_CommandsToolTip["Show Text Box"] = D_DTrigs_T("Показывает выбранным игрокам текстовое окно с множеством возможностей. Можно ждать, пока все закроют окно ( дочитают )")

D_Dtrigs_CommandsToolTip["Text Box with Options"] = D_DTrigs_T("Как «Показать текстовое окно», но с вариантами выбора, которые переводят выполнение на любую ветку. Работает только для активатора.")

D_Dtrigs_CommandsToolTip["Set/Change Match Variable"] = D_DTrigs_T("Задаёт/изменяет переменную матча на энтити. Переменные матча не сохраняются в дубликатах и сохранениях карты.")

D_Dtrigs_CommandsToolTip["Set/Change Save Variable"] = D_DTrigs_T("Задаёт/изменяет сохраняемую переменную на энтити. Она сохраняется в дубликатах энтити и сохранениях карты.")

D_Dtrigs_CommandsToolTip["Conditional Branch"] = D_DTrigs_T("Проверяет значение пользовательской переменной и, если условие выполнено, меняет выполняемую ветку.")

D_Dtrigs_CommandsToolTip["Repeat Branch"] = D_DTrigs_T("Запускает текущую ветку заново с начала. Осторожно! Цикл прерывается удалением триггера или командой «Остановить команды триггера» с выбором этого триггера.")

D_Dtrigs_CommandsToolTip["Stop Trigger Commands Execution"] = D_DTrigs_T("Останавливает выполнение команд выбранного триггера. Удобно для остановки зацикленных веток.")

D_Dtrigs_CommandsToolTip["Fade Entity's Alpha"] = D_DTrigs_T("Плавно меняет прозрачность энтити до нужного значения с заданной скоростью ( шаг каждые 0.05 сек ).")

D_Dtrigs_CommandsToolTip["Remove Entity"] = D_DTrigs_T("Удаляет выбранный энтити")

D_Dtrigs_CommandsToolTip["Give Players Weapon"] = D_DTrigs_T("Выдаёт игрокам оружие: можно выбрать, будет ли оно с патронами и брать ли его сразу в руки")

D_Dtrigs_CommandsToolTip["Give Players Ammo"] = D_DTrigs_T("Выдаёт игрокам патроны выбранного типа в заданном количестве")

D_Dtrigs_CommandsToolTip["Strip Players Weapon"] = D_DTrigs_T("Забирает у выбранных игроков конкретное оружие")

D_Dtrigs_CommandsToolTip["Strip Players Ammo"] = D_DTrigs_T("Забирает у выбранных игроков заданное количество патронов выбранного типа")

D_Dtrigs_CommandsToolTip["Strip Players All Ammo/Weapons"] = D_DTrigs_T("Забирает у игроков всё оружие и все патроны.")

D_Dtrigs_CommandsToolTip["Deal Damage"] = D_DTrigs_T("Наносит выбранным игрокам урон заданного количества и типа")

D_Dtrigs_CommandsToolTip["Deal Damage To Entity"] = D_DTrigs_T("Наносит урон конкретному энтити с выбором типа и количества.")

D_Dtrigs_CommandsToolTip["Kill Players"] = D_DTrigs_T("Как и следует из названия, убивает игроков.")

--Regular sounds
D_Dtrigs_CommandsToolTip["Players Emit Sound"] = D_DTrigs_T("Проигрывает выбранный звуковой файл на игроках с заданными высотой тона, громкостью и уровнем звука.")

D_Dtrigs_CommandsToolTip["Entity Emit Sound"] = D_DTrigs_T("Проигрывает выбранный звуковой файл на энтити с заданными высотой тона, громкостью и уровнем звука.")

D_Dtrigs_CommandsToolTip["Players Stop Sound"] = D_DTrigs_T("Останавливает конкретный звук на игроках. Нужна для звука от команды «Звук от игроков».")

D_Dtrigs_CommandsToolTip["Entity Stop Sound"] = D_DTrigs_T("Останавливает конкретный звук на энтити. Нужна для звука от команды «Звук от энтити».")

D_Dtrigs_CommandsToolTip["Play URL Sound At Position"] = D_DTrigs_T("Проигрывает звук по URL-ссылке. Звук объёмный ( 3D ), для него задаётся позиция.")

--Regular ambience

D_Dtrigs_CommandsToolTip["Play Ambience Sound"] = D_DTrigs_T("Проигрывает звук на стороне клиента игроков. Удобно для музыки.") 

D_Dtrigs_CommandsToolTip["Stop Ambience Sound"] = D_DTrigs_T("Останавливает фоновый звук у выбранных игроков.") 

D_Dtrigs_CommandsToolTip["Fade-Out Ambience Sound"] = D_DTrigs_T("Плавно заглушает фоновый звук у выбранных игроков.") 

--url Ambience

D_Dtrigs_CommandsToolTip["Play URL Ambience"] = D_DTrigs_T("Включает фоновую музыку по URL-ссылке на аудиофайл. Её тоже можно останавливать и плавно заглушать") 

D_Dtrigs_CommandsToolTip["Stop URL Ambience"] = D_DTrigs_T("Резко останавливает фоновый URL-звук у выбранных игроков") 

D_Dtrigs_CommandsToolTip["Fade-Out URL Ambience"] = D_DTrigs_T("Плавно убавляет громкость фонового URL-звука и убирает его, когда громкость дойдёт до 0") 

--Objective markers
D_Dtrigs_CommandsToolTip["Add Objective Marker"] = D_DTrigs_T("Маркеры целей: показывают цель на экране игрока. Много настроек.")

D_Dtrigs_CommandsToolTip["Remove Objective Marker by Name"] = D_DTrigs_T("Удаляет у выбранных игроков маркер цели по уникальному имени.")

D_Dtrigs_CommandsToolTip["Remove All Objective Markers"] = D_DTrigs_T("Удаляет у выбранных игроков все маркеры целей")

D_Dtrigs_CommandsToolTip["Spawn NPCS"] = D_DTrigs_T("Список NPC для спавна с дополнительными настройками для каждого.")

D_Dtrigs_CommandsToolTip["Spawn Enemies"] = D_DTrigs_T("Как «Заспавнить NPC», но все враждебны; можно ждать, пока они умрут.")

D_Dtrigs_CommandsToolTip["Create Bosses"] = D_DTrigs_T("Как «Заспавнить врагов», но с полоской здоровья босса и своим именем босса. Тоже можно ждать их смерти.")

D_Dtrigs_CommandsToolTip["Create Light"] = D_DTrigs_T("Создаёт источник света в заданной позиции.")

D_Dtrigs_CommandsToolTip["Create Light On Entity"] = D_DTrigs_T("Создаёт свет, привязанный к энтити: он следует за ним и светит из его центра.")

D_Dtrigs_CommandsToolTip["Remove Light"] = D_DTrigs_T("Удаляет конкретный свет, созданный командами, по его уникальному ID.")

D_Dtrigs_CommandsToolTip["Remove All Lights"] = D_DTrigs_T("Удаляет весь свет, созданный командами.")

D_Dtrigs_CommandsToolTip["Set Entity Position"] = D_DTrigs_T("Ставит энтити в позицию")

D_Dtrigs_CommandsToolTip["Set Entity Angle"] = D_DTrigs_T("Задаёт энтити новый угол")

D_Dtrigs_CommandsToolTip["Set Entity Color"] = D_DTrigs_T("Задаёт энтити новый цвет")

D_Dtrigs_CommandsToolTip["Set Entity Material"] = D_DTrigs_T("Задаёт энтити новый материал")

D_Dtrigs_CommandsToolTip["Throw Players By Velocity"] = D_DTrigs_T("Толкает выбранных игроков вверх, вправо и вперёд с заданной скоростью.")

D_Dtrigs_CommandsToolTip["Throw Entity By Velocity"] = D_DTrigs_T("Толкает энтити вверх, вправо и вперёд с заданной скоростью.")

D_Dtrigs_CommandsToolTip["Toggle Entity Collision"] = D_DTrigs_T("Переключает коллизию энтити, как в контекстном меню")

D_Dtrigs_CommandsToolTip["Toggle Entity Motion"] = D_DTrigs_T("Переключает движение энтити, как правый клик физганом по объекту в руках.")

D_Dtrigs_CommandsToolTip["Give Players Health"] = D_DTrigs_T("Лечит игроков или даёт здоровье сверх максимума.")

D_Dtrigs_CommandsToolTip["Give Players Armor"] = D_DTrigs_T("Даёт игрокам броню, в том числе сверх максимума")

D_Dtrigs_CommandsToolTip["Set Players Health"] = D_DTrigs_T("Ставит игрокам точное значение здоровья")

D_Dtrigs_CommandsToolTip["Set Players Armor"] = D_DTrigs_T("Ставит игрокам точное значение брони")

D_Dtrigs_CommandsToolTip["Set Players Max-Health"] = D_DTrigs_T("Меняет максимальное здоровье игроков")

D_Dtrigs_CommandsToolTip["Set Players Max-Armor"] = D_DTrigs_T("Меняет максимальную броню игроков")

function D_DTrigs_GetCommandToolTip(command_name)

    if ( D_Dtrigs_CommandsToolTip[command_name] != nil ) then
        return D_Dtrigs_CommandsToolTip[command_name]
    end

    return nil
end