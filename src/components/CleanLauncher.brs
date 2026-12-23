sub init()
    print "[CleanOS-Super] launcher init"
    m.bgBase       = m.top.FindNode("bgBase")
    m.bgAmbientTop = m.top.FindNode("bgAmbientTop")
    m.brandAccent  = m.top.FindNode("brandAccent")
    m.clockLbl     = m.top.FindNode("clockLbl")
    m.spotTitle    = m.top.FindNode("spotTitle")
    m.spotSub      = m.top.FindNode("spotSub")
    m.countLbl     = m.top.FindNode("countLbl")
    m.appGrid      = m.top.FindNode("appGrid")
    m.toastLbl     = m.top.FindNode("toastLbl")
    m.menuOverlay  = m.top.FindNode("menuOverlay")

    m.themes = [
        { name: "Morado Cristal", bg: "0x16082EFF", amb: "0xA855F7A8", acc: "0xC084FCFF" },
        { name: "Obsidiana",      bg: "0x090B14FF", amb: "0x6D28D970", acc: "0x8B5CF6FF" },
        { name: "Cine Rojo",      bg: "0x22070CFF", amb: "0xDC2626A8", acc: "0xF87171FF" },
        { name: "Azul Noche",     bg: "0x06162EFF", amb: "0x0284C7B0", acc: "0x38BDF8FF" },
        { name: "Esmeralda",      bg: "0x051F18FF", amb: "0x059669A8", acc: "0x34D399FF" },
        { name: "Oro Ambar",      bg: "0x211505FF", amb: "0xD97706A8", acc: "0xFBBF24FF" },
        { name: "Cyber Rosa",     bg: "0x24071EFF", amb: "0xDB2777B0", acc: "0xF472B6FF" },
        { name: "Blanco Polar",   bg: "0x151B26FF", amb: "0x94A3B890", acc: "0xF1F5F9FF" }
    ]

    allBuiltIn = {
        xupertv:  { id: "mod:xupertv",  modKey: "xupertv",  name: "XuperTV",      cat: "TV en Vivo · Películas · Series",      iconUrl: "pkg:/images/cleanos/apps/app_xupertv.png",  isModule: true },
        rokutube: { id: "mod:rokutube", modKey: "rokutube", name: "RokuTube",     cat: "YouTube Sin Anuncios by wastrike",     iconUrl: "pkg:/images/cleanos/apps/app_rokutube.png", isModule: true },
        pirate:   { id: "mod:pirate",   modKey: "pirate",   name: "Barco Pirata", cat: "Sonidos Relajantes · Océano y Lluvia", iconUrl: "pkg:/images/cleanos/apps/app_pirate.png",   isModule: true }
    }
    m.builtInModules = []
    rawCfg = ReadAsciiFile("pkg:/source/custom_modules.json")
    cfg = invalid
    if rawCfg <> "" then cfg = ParseJson(rawCfg)
    if cfg <> invalid and cfg.modules <> invalid and type(cfg.modules) = "roArray"
        for each mk in cfg.modules
            if allBuiltIn[mk] <> invalid then m.builtInModules.Push(allBuiltIn[mk])
        end for
    else
        m.builtInModules.Push(allBuiltIn.xupertv)
        m.builtInModules.Push(allBuiltIn.rokutube)
        m.builtInModules.Push(allBuiltIn.pirate)
    end if
    if cfg <> invalid and cfg.extra <> invalid and type(cfg.extra) = "roArray"
        for each ex in cfg.extra
            if ex <> invalid and ex.comp <> invalid and ex.name <> invalid
                m.builtInModules.Push({
                    id: "ext:" + ex.comp,
                    modKey: "ext:" + ex.comp,
                    name: ex.name,
                    cat: "App Anexada (CleanOS Studio)",
                    iconUrl: ex.iconUrl,
                    isModule: true
                })
            end if
        end for
    end if

    m.visibleApps = []
    m.menuOpen    = false
    m.menuIdx     = 0
    m.toastTimer  = invalid

    LoadPrefs()
    ApplyTheme()

    m.appGrid.ObserveField("itemFocused", "OnAppFocused")
    m.appGrid.ObserveField("itemSelected", "OnAppSelected")

    UpdateClock(invalid)
    m.clockTimer = CreateObject("roSGNode", "Timer")
    m.clockTimer.duration = 20
    m.clockTimer.repeat = true
    m.clockTimer.ObserveField("fire", "UpdateClock")
    m.clockTimer.control = "start"

    RebuildGrid()
end sub

sub FocusGrid()
    if m.appGrid <> invalid then m.appGrid.SetFocus(true)
end sub

sub LoadPrefs()
    reg = CreateObject("roRegistrySection", "cleanos_prefs")
    m.themeIdx = 0
    m.favIds = {}
    if reg = invalid then return
    if reg.Exists("theme")
        v = Val(reg.Read("theme"))
        if v >= 0 and v < m.themes.Count() then m.themeIdx = Int(v)
    end if
    if reg.Exists("favs")
        arr = ParseJson(reg.Read("favs"))
        if arr <> invalid and type(arr) = "roArray"
            for each fid in arr
                m.favIds[fid] = true
            end for
        end if
    end if
end sub

sub SavePrefs()
    reg = CreateObject("roRegistrySection", "cleanos_prefs")
    if reg = invalid then return
    reg.Write("theme", m.themeIdx.ToStr())
    fArr = []
    for each k in m.favIds
        if m.favIds[k] = true then fArr.Push(k)
    end for
    reg.Write("favs", FormatJson(fArr))
    reg.Flush()
end sub

sub ApplyTheme()
    t = m.themes[m.themeIdx]
    m.bgBase.color = t.bg
    m.bgAmbientTop.blendColor = t.amb
    m.brandAccent.color = t.acc
end sub

sub UpdateClock(event as Dynamic)
    dt = CreateObject("roDateTime")
    dt.ToLocalTime()
    hr = dt.GetHours() : mn = dt.GetMinutes()
    ampm = "AM" : if hr >= 12 then ampm = "PM"
    h12 = hr mod 12 : if h12 = 0 then h12 = 12
    mStr = Right("0" + mn.ToStr(), 2)
    daysEs = ["Dom", "Lun", "Mar", "Mie", "Jue", "Vie", "Sab"]
    monsEs = ["", "Ene", "Feb", "Mar", "Abr", "May", "Jun", "Jul", "Ago", "Sep", "Oct", "Nov", "Dic"]
    wIdx = dt.GetDayOfWeek() : if wIdx < 0 or wIdx > 6 then wIdx = 0
    monIdx = dt.GetMonth() : if monIdx < 1 or monIdx > 12 then monIdx = 1
    m.clockLbl.text = h12.ToStr() + ":" + mStr + " " + ampm + "  ·  " + daysEs[wIdx] + " " + dt.GetDayOfMonth().ToStr() + " " + monsEs[monIdx]
end sub

sub RebuildGrid()
    favList = []
    otherList = []
    for each md in m.builtInModules
        if m.favIds[md.id] = true
            favList.Push(md)
        else
            otherList.Push(md)
        end if
    end for

    m.visibleApps = []
    for each a in favList
        m.visibleApps.Push(a)
    end for
    for each a in otherList
        m.visibleApps.Push(a)
    end for

    t = m.themes[m.themeIdx]
    root = CreateObject("roSGNode", "ContentNode")
    for each app in m.visibleApps
        node = root.CreateChild("ContentNode")
        node.title = app.name
        node.HDPosterUrl = app.iconUrl
        node.AddField("accentHex", "string", false)
        node.AddField("isFav", "boolean", false)
        node.AddField("isModule", "boolean", false)
        node.accentHex = t.acc
        node.isFav = (m.favIds[app.id] = true)
        node.isModule = true
    end for

    if m.visibleApps.Count() > 3
        m.appGrid.numRows = 2
        m.appGrid.translation = [246, 286]
    else
        m.appGrid.numRows = 1
        m.appGrid.translation = [246, 356]
    end if
    m.appGrid.content = root
    m.countLbl.text = m.visibleApps.Count().ToStr() + " apps integradas"
    OnAppFocused(invalid)
end sub

sub OnAppFocused(event as Dynamic)
    idx = m.appGrid.itemFocused
    if idx = invalid or idx < 0 or idx >= m.visibleApps.Count() then idx = 0
    if m.visibleApps.Count() = 0 then return
    app = m.visibleApps[idx]
    m.spotTitle.text = app.name
    m.spotSub.text = app.cat + "   ·   OK Abrir   ·   * Temas"
end sub

sub OnAppSelected(event as Object)
    idx = event.GetData()
    if idx = invalid or idx < 0 or idx >= m.visibleApps.Count() then return
    app = m.visibleApps[idx]
    m.top.openModule = app.modKey
end sub

function BuildMenuRows() as Object
    idx = m.appGrid.itemFocused
    if idx = invalid or idx < 0 or idx >= m.visibleApps.Count() then idx = 0
    curApp = invalid
    if m.visibleApps.Count() > 0 then curApp = m.visibleApps[idx]
    favTxt = "Fijar primero"
    if curApp <> invalid and m.favIds[curApp.id] = true then favTxt = "Quitar de primero"
    rows = []
    if curApp <> invalid
        rows.Push({ id: "fav", label: favTxt, val: curApp.name })
    end if
    rows.Push({ id: "theme", label: "Tema visual", val: m.themes[m.themeIdx].name })
    rows.Push({ id: "close", label: "Cerrar", val: "" })
    return rows
end function

sub RenderMenu(animateIn = false as Boolean)
    m.menuOverlay.RemoveChildren(m.menuOverlay.GetChildren(-1, 0))
    if not m.menuOpen
        m.menuOverlay.visible = false
        return
    end if
    m.menuOverlay.visible = true
    rows = BuildMenuRows()
    if m.menuIdx >= rows.Count() then m.menuIdx = rows.Count() - 1
    if m.menuIdx < 0 then m.menuIdx = 0
    t = m.themes[m.themeIdx]

    idx = m.appGrid.itemFocused
    if idx = invalid or idx < 0 or idx >= m.visibleApps.Count() then idx = 0
    curApp = invalid
    if m.visibleApps.Count() > 0 then curApp = m.visibleApps[idx]
    isFavCur = (curApp <> invalid and m.favIds[curApp.id] = true)

    ' Scrim oscuro suave
    scrim = m.menuOverlay.CreateChild("Rectangle")
    scrim.width = 1920 : scrim.height = 1080 : scrim.color = "0x02040AB0"

    ' Panel lateral flotante estilo tvOS / iOS Control Center
    sheet = m.menuOverlay.CreateChild("Group")
    sheet.id = "iosSheet"
    px = 1236 : py = 56 : pw = 628 : ph = 968
    sheet.translation = [px, py]

    ' Sombra exterior + borde cristal + cuerpo frosted glass
    sh = sheet.CreateChild("Poster")
    sh.uri = "pkg:/images/cleanos/card_white.9.png"
    sh.translation = [-8, 10] : sh.width = pw + 16 : sh.height = ph + 10 : sh.blendColor = "0x00000088"

    pb = sheet.CreateChild("Poster")
    pb.uri = "pkg:/images/cleanos/card_white.9.png"
    pb.translation = [-2, -2] : pb.width = pw + 4 : pb.height = ph + 4 : pb.blendColor = "0xFFFFFF42"

    bg = sheet.CreateChild("Poster")
    bg.uri = "pkg:/images/cleanos/card_white.9.png"
    bg.translation = [0, 0] : bg.width = pw : bg.height = ph : bg.blendColor = "0x101422F4"

    ' Brillo superior sutil tipo vidrio iOS
    topGlow = sheet.CreateChild("Rectangle")
    topGlow.translation = [24, 2] : topGlow.width = pw - 48 : topGlow.height = 3 : topGlow.color = t.acc

    ' Header con icono en píldora circular + título
    icoRing = sheet.CreateChild("Poster")
    icoRing.uri = "pkg:/images/cleanos/pill_white.9.png"
    icoRing.translation = [34, 34] : icoRing.width = 58 : icoRing.height = 58 : icoRing.blendColor = t.acc

    ico = sheet.CreateChild("Poster")
    ico.uri = "pkg:/images/cleanos/gear.png"
    ico.translation = [49, 49] : ico.width = 28 : ico.height = 28 : ico.loadDisplayMode = "scaleToFit" : ico.blendColor = "0xFFFFFFFF"

    hdr = sheet.CreateChild("Label")
    hdr.translation = [110, 32] : hdr.width = pw - 144 : hdr.height = 36
    hdr.text = "Centro de Control" : hdr.color = "0xFFFFFFFF"
    fHdr = CreateObject("roSGNode", "Font") : fHdr.uri = "font:BoldSystemFontFile" : fHdr.size = 28 : hdr.font = fHdr

    subHdr = sheet.CreateChild("Label")
    subHdr.translation = [110, 68] : subHdr.width = pw - 144 : subHdr.height = 26
    subHdr.text = "CleanOS  ·  Multi Dev Apps" : subHdr.color = "0x94A3B8FF"
    fSub = CreateObject("roSGNode", "Font") : fSub.uri = "font:SystemFontFile" : fSub.size = 18 : subHdr.font = fSub

    ' Divisor sutil
    div1 = sheet.CreateChild("Rectangle")
    div1.translation = [34, 114] : div1.width = pw - 68 : div1.height = 1 : div1.color = "0xFFFFFF1C"

    ' SECCION 1: APLICACION SELECCIONADA (Toggle iOS real)
    sec1 = sheet.CreateChild("Label")
    sec1.translation = [40, 134] : sec1.width = pw - 80 : sec1.height = 24
    sec1.text = "APLICACION ACTUAL" : sec1.color = "0x94A3B8FF"
    fSec = CreateObject("roSGNode", "Font") : fSec.uri = "font:BoldSystemFontFile" : fSec.size = 15 : sec1.font = fSec

    focFav = (rows[m.menuIdx].id = "fav")
    if focFav
        r0Ring = sheet.CreateChild("Poster")
        r0Ring.uri = "pkg:/images/cleanos/card_white.9.png"
        r0Ring.translation = [30, 166] : r0Ring.width = pw - 60 : r0Ring.height = 98 : r0Ring.blendColor = "0xFFFFFF88"
    end if
    r0Bg = sheet.CreateChild("Poster")
    r0Bg.uri = "pkg:/images/cleanos/card_white.9.png"
    r0Bg.translation = [32, 168] : r0Bg.width = pw - 64 : r0Bg.height = 94
    if focFav then r0Bg.blendColor = t.acc else r0Bg.blendColor = "0x192034E8"

    starIco = sheet.CreateChild("Poster")
    starIco.uri = "pkg:/images/cleanos/star_gold.png"
    starIco.translation = [54, 200] : starIco.width = 28 : starIco.height = 28 : starIco.loadDisplayMode = "scaleToFit"

    r0Title = sheet.CreateChild("Label")
    r0Title.translation = [96, 184] : r0Title.width = 360 : r0Title.height = 32
    r0Title.text = "Fijar al inicio" : r0Title.color = "0xFFFFFFFF"
    fRow = CreateObject("roSGNode", "Font") : fRow.uri = "font:BoldSystemFontFile" : fRow.size = 21 : r0Title.font = fRow

    r0Sub = sheet.CreateChild("Label")
    r0Sub.translation = [96, 218] : r0Sub.width = 360 : r0Sub.height = 26
    if curApp <> invalid then r0Sub.text = curApp.name else r0Sub.text = ""
    r0Sub.color = "0xCBD5E1FF"
    fRowSub = CreateObject("roSGNode", "Font") : fRowSub.uri = "font:SystemFontFile" : fRowSub.size = 17 : r0Sub.font = fRowSub

    ' Switch iOS (píldora verde/gris + bolita blanca)
    swTrack = sheet.CreateChild("Poster")
    swTrack.uri = "pkg:/images/cleanos/pill_white.9.png"
    swTrack.translation = [pw - 116, 198] : swTrack.width = 64 : swTrack.height = 34
    if isFavCur then swTrack.blendColor = "0x22C55EFF" else swTrack.blendColor = "0x334155FF"

    swThumb = sheet.CreateChild("Poster")
    swThumb.uri = "pkg:/images/cleanos/pill_white.9.png"
    if isFavCur then swThumb.translation = [pw - 84, 201] else swThumb.translation = [pw - 113, 201]
    swThumb.width = 28 : swThumb.height = 28 : swThumb.blendColor = "0xFFFFFFFF"

    ' SECCION 2: APARIENCIA Y TEMAS (con 8 bolitas de color en vivo)
    sec2 = sheet.CreateChild("Label")
    sec2.translation = [40, 294] : sec2.width = pw - 80 : sec2.height = 24
    sec2.text = "APARIENCIA Y TEMAS" : sec2.color = "0x94A3B8FF" : sec2.font = fSec

    focTheme = (rows[m.menuIdx].id = "theme")
    if focTheme
        r1Ring = sheet.CreateChild("Poster")
        r1Ring.uri = "pkg:/images/cleanos/card_white.9.png"
        r1Ring.translation = [30, 326] : r1Ring.width = pw - 60 : r1Ring.height = 174 : r1Ring.blendColor = "0xFFFFFF88"
    end if
    r1Bg = sheet.CreateChild("Poster")
    r1Bg.uri = "pkg:/images/cleanos/card_white.9.png"
    r1Bg.translation = [32, 328] : r1Bg.width = pw - 64 : r1Bg.height = 170
    if focTheme then r1Bg.blendColor = "0x222B45F6" else r1Bg.blendColor = "0x192034E8"

    r1Title = sheet.CreateChild("Label")
    r1Title.translation = [54, 346] : r1Title.width = 260 : r1Title.height = 34
    r1Title.text = "Tema visual" : r1Title.color = "0xFFFFFFFF" : r1Title.font = fRow

    r1Val = sheet.CreateChild("Label")
    r1Val.translation = [280, 346] : r1Val.width = pw - 334 : r1Val.height = 34
    r1Val.horizAlign = "right" : r1Val.text = "<  " + t.name + "  >" : r1Val.color = t.acc
    fVal = CreateObject("roSGNode", "Font") : fVal.uri = "font:BoldSystemFontFile" : fVal.size = 20 : r1Val.font = fVal

    ' Fila de 8 swatches circulares con anillo en el activo
    swStartX = 56
    swStep = 66
    for ti = 0 to m.themes.Count() - 1
        th = m.themes[ti]
        sx = swStartX + ti * swStep
        sy = 414
        if ti = m.themeIdx
            sRing = sheet.CreateChild("Poster")
            sRing.uri = "pkg:/images/cleanos/pill_white.9.png"
            sRing.translation = [sx - 5, sy - 5] : sRing.width = 50 : sRing.height = 50 : sRing.blendColor = "0xFFFFFFFF"
        end if
        sDot = sheet.CreateChild("Poster")
        sDot.uri = "pkg:/images/cleanos/pill_white.9.png"
        sDot.translation = [sx, sy] : sDot.width = 40 : sDot.height = 40 : sDot.blendColor = th.acc
    end for

    ' SECCION 3: RESUMEN DEL SISTEMA
    sec3 = sheet.CreateChild("Label")
    sec3.translation = [40, 532] : sec3.width = pw - 80 : sec3.height = 24
    sec3.text = "MODULOS INTEGRADOS" : sec3.color = "0x94A3B8FF" : sec3.font = fSec

    infoBg = sheet.CreateChild("Poster")
    infoBg.uri = "pkg:/images/cleanos/card_white.9.png"
    infoBg.translation = [32, 564] : infoBg.width = pw - 64 : infoBg.height = 144 : infoBg.blendColor = "0x151B2CE0"

    i1 = sheet.CreateChild("Label")
    i1.translation = [54, 582] : i1.width = pw - 108 : i1.height = 32
    i1.text = "XuperTV  ·  RokuTube  ·  Barco Pirata" : i1.color = "0xF8FAFCFF"
    fInfoB = CreateObject("roSGNode", "Font") : fInfoB.uri = "font:BoldSystemFontFile" : fInfoB.size = 19 : i1.font = fInfoB

    i2 = sheet.CreateChild("Label")
    i2.translation = [54, 620] : i2.width = pw - 108 : i2.height = 68 : i2.wrap = true
    i2.text = "Todas las apps se abren dentro de CleanOS sin reinstalar ni depender de un PC. Pulsa Atras para volver aqui."
    i2.color = "0x94A3B8FF" : i2.font = fRowSub

    ' BOTON CERRAR ESTILO iOS PILL
    focClose = (rows[m.menuIdx].id = "close")
    if focClose
        cRing = sheet.CreateChild("Poster")
        cRing.uri = "pkg:/images/cleanos/pill_white.9.png"
        cRing.translation = [30, 774] : cRing.width = pw - 60 : cRing.height = 68 : cRing.blendColor = "0xFFFFFF88"
    end if
    cBg = sheet.CreateChild("Poster")
    cBg.uri = "pkg:/images/cleanos/pill_white.9.png"
    cBg.translation = [32, 776] : cBg.width = pw - 64 : cBg.height = 64
    if focClose then cBg.blendColor = t.acc else cBg.blendColor = "0x1E263CE8"

    cLbl = sheet.CreateChild("Label")
    cLbl.translation = [32, 776] : cLbl.width = pw - 64 : cLbl.height = 64
    cLbl.horizAlign = "center" : cLbl.vertAlign = "center"
    cLbl.text = "Listo" : cLbl.color = "0xFFFFFFFF" : cLbl.font = fRow

    ' Ayuda inferior discreta
    hint = sheet.CreateChild("Label")
    hint.translation = [32, 886] : hint.width = pw - 64 : hint.height = 48 : hint.wrap = true : hint.horizAlign = "center"
    hint.text = "Arriba/Abajo Elegir  ·  Izq/Der Cambiar tema  ·  OK Aplicar  ·  Atras Cerrar"
    hint.color = "0x64748BFF" : hint.font = fRowSub

    ' Animacion suave de entrada estilo tvOS (slide-in outCubic)
    if animateIn
        anim = m.menuOverlay.CreateChild("Animation")
        anim.duration = 0.24
        anim.easeFunction = "outCubic"
        interp = anim.CreateChild("Vector2DFieldInterpolator")
        interp.key = [0.0, 1.0]
        interp.keyValue = [[1920, py], [px, py]]
        interp.fieldToInterp = "iosSheet.translation"
        anim.control = "start"
    end if
end sub

sub ExecuteMenuRow(rowId as String, stepDir = 1 as Integer)
    idx = m.appGrid.itemFocused
    if idx = invalid or idx < 0 or idx >= m.visibleApps.Count() then idx = 0
    curApp = invalid
    if m.visibleApps.Count() > 0 then curApp = m.visibleApps[idx]
    if rowId = "fav" and curApp <> invalid
        if m.favIds[curApp.id] = true then m.favIds.Delete(curApp.id) else m.favIds[curApp.id] = true
        SavePrefs() : RebuildGrid() : RenderMenu(false)
    else if rowId = "theme"
        m.themeIdx = (m.themeIdx + stepDir + m.themes.Count()) mod m.themes.Count()
        SavePrefs() : ApplyTheme() : RebuildGrid() : RenderMenu(false)
    else if rowId = "close"
        CloseMenu()
    end if
end sub

sub OpenMenu()
    m.menuOpen = true
    m.menuIdx = 0
    RenderMenu(true)
    m.menuOverlay.SetFocus(true)
end sub

sub CloseMenu()
    m.menuOpen = false
    RenderMenu(false)
    m.appGrid.SetFocus(true)
end sub

function onKeyEvent(key as String, press as Boolean) as Boolean
    if not press then return false
    if m.menuOpen
        rows = BuildMenuRows()
        if key = "back" or key = "options"
            CloseMenu() : return true
        else if key = "up"
            m.menuIdx = (m.menuIdx - 1 + rows.Count()) mod rows.Count() : RenderMenu() : return true
        else if key = "down"
            m.menuIdx = (m.menuIdx + 1) mod rows.Count() : RenderMenu() : return true
        else if key = "left"
            if rows[m.menuIdx].id = "theme" then ExecuteMenuRow("theme", -1)
            return true
        else if key = "OK" or key = "right"
            ExecuteMenuRow(rows[m.menuIdx].id, 1) : return true
        end if
        return true
    end if
    if key = "options"
        OpenMenu() : return true
    end if
    return false
end function
