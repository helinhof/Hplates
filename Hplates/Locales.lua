-- Hplates translations. The client language is picked up automatically;
-- anything missing falls back to English.
local L = setmetatable({}, { __index = function(t, k) return k end })
Hplates.L = L

local T = {}

T.ptBR = {
    ["nameplates  ·  your debuffs only"] = "placas de nome  ·  só seus debuffs",
    ["Appearance"] = "Aparência", ["Colours"] = "Cores",
    ["Hidden debuffs"] = "Debuffs ocultos", ["Hidden plates"] = "Placas ocultas",
    ["Bar texture"] = "Textura da barra", ["Font"] = "Fonte", ["Default (client)"] = "Padrão (cliente)",
    ["Health bar"] = "Barra de vida", ["Cast bar"] = "Barra de lançamento",
    ["Debuff icons"] = "Ícones de debuff", ["Threat"] = "Ameaça",
    ["Width"] = "Largura", ["Height"] = "Altura", ["Text size"] = "Tamanho do texto",
    ["Icon size"] = "Tamanho do ícone", ["Timer text"] = "Texto do tempo",
    ["Custom hostile / neutral"] = "Hostil / neutro personalizado",
    ["Hostile"] = "Hostil", ["Neutral"] = "Neutro",
    ["Colour mobs attacking you"] = "Colorir mobs que te atacam", ["Aggro"] = "Aggro",
    ["Kickable"] = "Interrompível", ["Not kickable"] = "Não interrompível",
    ["Reset colours"] = "Restaurar cores",
    ["Your debuffs with these names are never shown. Type a spell name or a spell ID."] =
        "Seus debuffs com estes nomes nunca aparecem. Digite o nome ou o ID do feitiço.",
    ["No hidden debuffs"] = "Nenhum debuff oculto",
    ["Mobs with these names or NPC IDs get no nameplate. Type a name or an NPC ID."] =
        "Mobs com estes nomes ou IDs de NPC ficam sem placa. Digite um nome ou um ID de NPC.",
    ["No hidden plates"] = "Nenhuma placa oculta",
    ["Add"] = "Adicionar", ["Add target"] = "Adicionar alvo",
    ["NPC ID %d"] = "ID de NPC %d", ["Unknown spell ID: %s"] = "ID de feitiço desconhecido: %s",
    ["PREVIEW"] = "PRÉVIA", ["Training Dummy"] = "Boneco de Treino",
    ["Click: settings"] = "Clique: configurações", ["Drag: move"] = "Arraste: mover",
}

T.ruRU = {
    ["nameplates  ·  your debuffs only"] = "индикаторы  ·  только ваши дебаффы",
    ["Appearance"] = "Вид", ["Colours"] = "Цвета",
    ["Hidden debuffs"] = "Скрытые дебаффы", ["Hidden plates"] = "Скрытые полосы",
    ["Bar texture"] = "Текстура полосы", ["Font"] = "Шрифт", ["Default (client)"] = "По умолчанию (клиент)",
    ["Health bar"] = "Полоса здоровья", ["Cast bar"] = "Полоса заклинаний",
    ["Debuff icons"] = "Иконки дебаффов", ["Threat"] = "Угроза",
    ["Width"] = "Ширина", ["Height"] = "Высота", ["Text size"] = "Размер текста",
    ["Icon size"] = "Размер иконок", ["Timer text"] = "Текст таймера",
    ["Custom hostile / neutral"] = "Свои цвета реакции",
    ["Hostile"] = "Враждебный", ["Neutral"] = "Нейтральный",
    ["Colour mobs attacking you"] = "Выделять атакующих вас", ["Aggro"] = "Агро",
    ["Kickable"] = "Можно прервать", ["Not kickable"] = "Нельзя прервать",
    ["Reset colours"] = "Сбросить цвета",
    ["Your debuffs with these names are never shown. Type a spell name or a spell ID."] =
        "Ваши дебаффы с этими названиями не показываются. Введите название или ID заклинания.",
    ["No hidden debuffs"] = "Нет скрытых дебаффов",
    ["Mobs with these names or NPC IDs get no nameplate. Type a name or an NPC ID."] =
        "Мобы с этими именами или ID НИП остаются без индикатора. Введите имя или ID НИП.",
    ["No hidden plates"] = "Нет скрытых индикаторов",
    ["Add"] = "Добавить", ["Add target"] = "Добавить цель",
    ["NPC ID %d"] = "ID НИП %d", ["Unknown spell ID: %s"] = "Неизвестный ID заклинания: %s",
    ["PREVIEW"] = "ПРЕДПРОСМОТР", ["Training Dummy"] = "Тренировочный манекен",
    ["Click: settings"] = "Клик: настройки", ["Drag: move"] = "Перетащить: переместить",
}

T.deDE = {
    ["nameplates  ·  your debuffs only"] = "Namensplaketten  ·  nur deine Debuffs",
    ["Appearance"] = "Aussehen", ["Colours"] = "Farben",
    ["Hidden debuffs"] = "Versteckte Debuffs", ["Hidden plates"] = "Versteckte Plaketten",
    ["Bar texture"] = "Leistentextur", ["Font"] = "Schriftart", ["Default (client)"] = "Standard (Client)",
    ["Health bar"] = "Gesundheitsleiste", ["Cast bar"] = "Zauberleiste",
    ["Debuff icons"] = "Debuff-Symbole", ["Threat"] = "Bedrohung",
    ["Width"] = "Breite", ["Height"] = "Höhe", ["Text size"] = "Textgröße",
    ["Icon size"] = "Symbolgröße", ["Timer text"] = "Timer-Text",
    ["Custom hostile / neutral"] = "Eigene Farben feindlich / neutral",
    ["Hostile"] = "Feindlich", ["Neutral"] = "Neutral",
    ["Colour mobs attacking you"] = "Mobs färben, die dich angreifen", ["Aggro"] = "Aggro",
    ["Kickable"] = "Unterbrechbar", ["Not kickable"] = "Nicht unterbrechbar",
    ["Reset colours"] = "Farben zurücksetzen",
    ["Your debuffs with these names are never shown. Type a spell name or a spell ID."] =
        "Deine Debuffs mit diesen Namen werden nie angezeigt. Zaubername oder Zauber-ID eingeben.",
    ["No hidden debuffs"] = "Keine versteckten Debuffs",
    ["Mobs with these names or NPC IDs get no nameplate. Type a name or an NPC ID."] =
        "Mobs mit diesen Namen oder NPC-IDs bekommen keine Plakette. Name oder NPC-ID eingeben.",
    ["No hidden plates"] = "Keine versteckten Plaketten",
    ["Add"] = "Hinzufügen", ["Add target"] = "Ziel hinzufügen",
    ["NPC ID %d"] = "NPC-ID %d", ["Unknown spell ID: %s"] = "Unbekannte Zauber-ID: %s",
    ["PREVIEW"] = "VORSCHAU", ["Training Dummy"] = "Trainingsattrappe",
    ["Click: settings"] = "Klick: Einstellungen", ["Drag: move"] = "Ziehen: verschieben",
}

T.frFR = {
    ["nameplates  ·  your debuffs only"] = "barres d'info  ·  vos affaiblissements seulement",
    ["Appearance"] = "Apparence", ["Colours"] = "Couleurs",
    ["Hidden debuffs"] = "Affaibl. masqués", ["Hidden plates"] = "Barres masquées",
    ["Bar texture"] = "Texture de barre", ["Font"] = "Police", ["Default (client)"] = "Par défaut (client)",
    ["Health bar"] = "Barre de vie", ["Cast bar"] = "Barre d'incantation",
    ["Debuff icons"] = "Icônes d'affaiblissement", ["Threat"] = "Menace",
    ["Width"] = "Largeur", ["Height"] = "Hauteur", ["Text size"] = "Taille du texte",
    ["Icon size"] = "Taille des icônes", ["Timer text"] = "Texte du minuteur",
    ["Custom hostile / neutral"] = "Couleurs hostile / neutre perso.",
    ["Hostile"] = "Hostile", ["Neutral"] = "Neutre",
    ["Colour mobs attacking you"] = "Colorer vos attaquants", ["Aggro"] = "Aggro",
    ["Kickable"] = "Interruptible", ["Not kickable"] = "Non interruptible",
    ["Reset colours"] = "Réinitialiser les couleurs",
    ["Your debuffs with these names are never shown. Type a spell name or a spell ID."] =
        "Vos affaiblissements portant ces noms ne sont jamais affichés. Entrez un nom ou un ID de sort.",
    ["No hidden debuffs"] = "Aucun affaiblissement masqué",
    ["Mobs with these names or NPC IDs get no nameplate. Type a name or an NPC ID."] =
        "Les monstres avec ces noms ou ID de PNJ n'ont pas de barre. Entrez un nom ou un ID de PNJ.",
    ["No hidden plates"] = "Aucune barre masquée",
    ["Add"] = "Ajouter", ["Add target"] = "Ajouter la cible",
    ["NPC ID %d"] = "ID de PNJ %d", ["Unknown spell ID: %s"] = "ID de sort inconnu : %s",
    ["PREVIEW"] = "APERÇU", ["Training Dummy"] = "Mannequin d'entraînement",
    ["Click: settings"] = "Clic : options", ["Drag: move"] = "Glisser : déplacer",
}

T.esES = {
    ["nameplates  ·  your debuffs only"] = "placas de nombre  ·  solo tus perjuicios",
    ["Appearance"] = "Apariencia", ["Colours"] = "Colores",
    ["Hidden debuffs"] = "Perjuicios ocultos", ["Hidden plates"] = "Placas ocultas",
    ["Bar texture"] = "Textura de barra", ["Font"] = "Fuente", ["Default (client)"] = "Predeterminada (cliente)",
    ["Health bar"] = "Barra de salud", ["Cast bar"] = "Barra de lanzamiento",
    ["Debuff icons"] = "Iconos de perjuicios", ["Threat"] = "Amenaza",
    ["Width"] = "Ancho", ["Height"] = "Alto", ["Text size"] = "Tamaño de texto",
    ["Icon size"] = "Tamaño de icono", ["Timer text"] = "Texto del temporizador",
    ["Custom hostile / neutral"] = "Colores propios hostil / neutral",
    ["Hostile"] = "Hostil", ["Neutral"] = "Neutral",
    ["Colour mobs attacking you"] = "Colorear enemigos que te atacan", ["Aggro"] = "Aggro",
    ["Kickable"] = "Interrumpible", ["Not kickable"] = "No interrumpible",
    ["Reset colours"] = "Restablecer colores",
    ["Your debuffs with these names are never shown. Type a spell name or a spell ID."] =
        "Tus perjuicios con estos nombres nunca se muestran. Escribe un nombre o ID de hechizo.",
    ["No hidden debuffs"] = "No hay perjuicios ocultos",
    ["Mobs with these names or NPC IDs get no nameplate. Type a name or an NPC ID."] =
        "Los enemigos con estos nombres o ID de PNJ no tienen placa. Escribe un nombre o ID de PNJ.",
    ["No hidden plates"] = "No hay placas ocultas",
    ["Add"] = "Añadir", ["Add target"] = "Añadir objetivo",
    ["NPC ID %d"] = "ID de PNJ %d", ["Unknown spell ID: %s"] = "ID de hechizo desconocido: %s",
    ["PREVIEW"] = "VISTA PREVIA", ["Training Dummy"] = "Muñeco de entrenamiento",
    ["Click: settings"] = "Clic: opciones", ["Drag: move"] = "Arrastrar: mover",
}
T.esMX = T.esES

T.zhCN = {
    ["nameplates  ·  your debuffs only"] = "姓名板  ·  仅显示你的减益",
    ["Appearance"] = "外观", ["Colours"] = "颜色",
    ["Hidden debuffs"] = "隐藏的减益", ["Hidden plates"] = "隐藏的姓名板",
    ["Bar texture"] = "条材质", ["Font"] = "字体", ["Default (client)"] = "默认（客户端）",
    ["Health bar"] = "生命条", ["Cast bar"] = "施法条",
    ["Debuff icons"] = "减益图标", ["Threat"] = "仇恨",
    ["Width"] = "宽度", ["Height"] = "高度", ["Text size"] = "文字大小",
    ["Icon size"] = "图标大小", ["Timer text"] = "计时文字",
    ["Custom hostile / neutral"] = "自定义敌对/中立颜色",
    ["Hostile"] = "敌对", ["Neutral"] = "中立",
    ["Colour mobs attacking you"] = "标记正在攻击你的怪物", ["Aggro"] = "仇恨",
    ["Kickable"] = "可打断", ["Not kickable"] = "不可打断",
    ["Reset colours"] = "重置颜色",
    ["Your debuffs with these names are never shown. Type a spell name or a spell ID."] =
        "不显示你施放的这些名称的减益。输入法术名称或法术ID。",
    ["No hidden debuffs"] = "没有隐藏的减益",
    ["Mobs with these names or NPC IDs get no nameplate. Type a name or an NPC ID."] =
        "这些名称或NPC ID的怪物不显示姓名板。输入名称或NPC ID。",
    ["No hidden plates"] = "没有隐藏的姓名板",
    ["Add"] = "添加", ["Add target"] = "添加目标",
    ["NPC ID %d"] = "NPC ID %d", ["Unknown spell ID: %s"] = "未知的法术ID：%s",
    ["PREVIEW"] = "预览", ["Training Dummy"] = "训练假人",
    ["Click: settings"] = "点击：设置", ["Drag: move"] = "拖动：移动",
}

T.zhTW = {
    ["nameplates  ·  your debuffs only"] = "名條  ·  僅顯示你的減益",
    ["Appearance"] = "外觀", ["Colours"] = "顏色",
    ["Hidden debuffs"] = "隱藏的減益", ["Hidden plates"] = "隱藏的名條",
    ["Bar texture"] = "條材質", ["Font"] = "字型", ["Default (client)"] = "預設（用戶端）",
    ["Health bar"] = "生命條", ["Cast bar"] = "施法條",
    ["Debuff icons"] = "減益圖示", ["Threat"] = "仇恨",
    ["Width"] = "寬度", ["Height"] = "高度", ["Text size"] = "文字大小",
    ["Icon size"] = "圖示大小", ["Timer text"] = "計時文字",
    ["Custom hostile / neutral"] = "自訂敵對/中立顏色",
    ["Hostile"] = "敵對", ["Neutral"] = "中立",
    ["Colour mobs attacking you"] = "標示正在攻擊你的怪物", ["Aggro"] = "仇恨",
    ["Kickable"] = "可打斷", ["Not kickable"] = "不可打斷",
    ["Reset colours"] = "重設顏色",
    ["Your debuffs with these names are never shown. Type a spell name or a spell ID."] =
        "不顯示你施放的這些名稱的減益。輸入法術名稱或法術ID。",
    ["No hidden debuffs"] = "沒有隱藏的減益",
    ["Mobs with these names or NPC IDs get no nameplate. Type a name or an NPC ID."] =
        "這些名稱或NPC ID的怪物不顯示名條。輸入名稱或NPC ID。",
    ["No hidden plates"] = "沒有隱藏的名條",
    ["Add"] = "新增", ["Add target"] = "新增目標",
    ["NPC ID %d"] = "NPC ID %d", ["Unknown spell ID: %s"] = "未知的法術ID：%s",
    ["PREVIEW"] = "預覽", ["Training Dummy"] = "訓練假人",
    ["Click: settings"] = "點擊：設定", ["Drag: move"] = "拖曳：移動",
}

T.koKR = {
    ["nameplates  ·  your debuffs only"] = "이름표  ·  내 약화 효과만",
    ["Appearance"] = "모양", ["Colours"] = "색상",
    ["Hidden debuffs"] = "숨긴 약화 효과", ["Hidden plates"] = "숨긴 이름표",
    ["Bar texture"] = "바 텍스처", ["Font"] = "글꼴", ["Default (client)"] = "기본값 (클라이언트)",
    ["Health bar"] = "생명력 바", ["Cast bar"] = "시전 바",
    ["Debuff icons"] = "약화 효과 아이콘", ["Threat"] = "위협",
    ["Width"] = "너비", ["Height"] = "높이", ["Text size"] = "글자 크기",
    ["Icon size"] = "아이콘 크기", ["Timer text"] = "타이머 글자",
    ["Custom hostile / neutral"] = "적대/중립 사용자 색상",
    ["Hostile"] = "적대", ["Neutral"] = "중립",
    ["Colour mobs attacking you"] = "나를 공격하는 몹 색상", ["Aggro"] = "어그로",
    ["Kickable"] = "차단 가능", ["Not kickable"] = "차단 불가",
    ["Reset colours"] = "색상 초기화",
    ["Your debuffs with these names are never shown. Type a spell name or a spell ID."] =
        "이 이름의 내 약화 효과는 표시하지 않습니다. 주문 이름이나 주문 ID를 입력하세요.",
    ["No hidden debuffs"] = "숨긴 약화 효과 없음",
    ["Mobs with these names or NPC IDs get no nameplate. Type a name or an NPC ID."] =
        "이 이름이나 NPC ID의 몹은 이름표가 없습니다. 이름이나 NPC ID를 입력하세요.",
    ["No hidden plates"] = "숨긴 이름표 없음",
    ["Add"] = "추가", ["Add target"] = "대상 추가",
    ["NPC ID %d"] = "NPC ID %d", ["Unknown spell ID: %s"] = "알 수 없는 주문 ID: %s",
    ["PREVIEW"] = "미리보기", ["Training Dummy"] = "훈련용 허수아비",
    ["Click: settings"] = "클릭: 설정", ["Drag: move"] = "드래그: 이동",
}

local t = T[GetLocale()]
if t then
    for k, v in pairs(t) do rawset(L, k, v) end
end
