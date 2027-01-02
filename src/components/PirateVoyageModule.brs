sub init()
    ' Audio nodes
    m.oceanA = m.top.findNode("oceanPlayerA")
    m.oceanB = m.top.findNode("oceanPlayerB")
    m.rainA = m.top.findNode("rainPlayerA")
    m.rainB = m.top.findNode("rainPlayerB")
    m.musicA = m.top.findNode("musicPlayerA")
    m.musicB = m.top.findNode("musicPlayerB")
    m.sfxBell = m.top.findNode("sfxBell")
    m.sfxThunder = m.top.findNode("sfxThunder")
    m.sfxClick = m.top.findNode("sfxClick")

    ' Visual layers
    m.skyPoster = m.top.findNode("skyPoster")
    m.starsPoster = m.top.findNode("starsPoster")
    m.lightningPoster = m.top.findNode("lightningPoster")
    m.cloudsPoster = m.top.findNode("cloudsPoster")
    m.shimmerPoster = m.top.findNode("shimmerPoster")
    m.waveFarPoster = m.top.findNode("waveFarPoster")
    m.shipGroup = m.top.findNode("shipGroup")
    m.shipPoster = m.top.findNode("shipPoster")
    m.flagPoster = m.top.findNode("flagPoster")
    m.lanternGlowPoster = m.top.findNode("lanternGlowPoster")
    m.waveMidPoster = m.top.findNode("waveMidPoster")
    m.waveFrontPoster = m.top.findNode("waveFrontPoster")
    m.rainGroup = m.top.findNode("rainGroup")
    m.rainPosterA = m.top.findNode("rainPosterA")
    m.rainPosterB = m.top.findNode("rainPosterB")
    m.flashOverlay = m.top.findNode("flashOverlay")

    ' Minimalist UI
    m.hudGroup = m.top.findNode("hudGroup")
    m.statusLabel = m.top.findNode("statusLabel")
    m.deskClockLabel = m.top.findNode("deskClockLabel")
    m.pomoBg = m.top.findNode("pomoBg")
    m.pomoLabel = m.top.findNode("pomoLabel")
    m.toastBg = m.top.findNode("toastBg")
    m.toastLabel = m.top.findNode("toastLabel")

    m.btnBgs = []
    m.btnLines = []
    m.btnLbls = []
    for i = 0 to 4
        m.btnBgs.Push(m.top.findNode("btnBg" + i.ToStr()))
        m.btnLines.Push(m.top.findNode("btnLine" + i.ToStr()))
        m.btnLbls.Push(m.top.findNode("btnLbl" + i.ToStr()))
    end for

    ' Runtime State
    m.menuIndex = 0
    m.zenMode = false
    m.tickCount = 0
    m.toastTicks = 0
    m.bgLoopTicks = 0
    m.bgUseB = false
    m.uriCache = {}
    m.lastStatusStr = ""

    ' Parallax positions
    m.cloudX = 0.0
    m.farX = 0.0
    m.midX = 0.0
    m.frontX = 0.0
    m.rainY = 0.0

    ' Lightning state
    m.nextLightningTicks = 45
    m.flashTicks = 0
    m.thunderDelayTicks = 0

    ' Pomodoro
    m.pomoActive = false
    m.pomoBreak = false
    m.pomoSecs = 1500

    ' Load persisted prefs
    loadPrefs()
    applySceneAtmosphere()
    updateDockLabels()
    updateMenuHighlight()

    m.animTimer = m.top.findNode("animTimer")
    m.animTimer.observeField("fire", "onTick")
end sub

sub StartPirate()
    startBgAudio()
    if m.animTimer <> invalid then m.animTimer.control = "start"
    m.top.setFocus(true)
end sub

sub StopPirate()
    if m.animTimer <> invalid then m.animTimer.control = "stop"
    for each snd in [m.oceanA, m.oceanB, m.rainA, m.rainB, m.musicA, m.musicB, m.sfxBell, m.sfxThunder, m.sfxClick]
        if snd <> invalid then snd.control = "stop"
    end for
end sub

sub onDeepLink()
    dl = m.top.deepLink
    if dl = invalid or type(dl) <> "roAssociativeArray" then return

    if dl.DoesExist("contentId") and (type(dl.contentId) = "roString" or type(dl.contentId) = "String")
        cid = LCase(dl.contentId)
        if cid = "ocean" or cid = "rain" or cid = "music" or cid = "off"
            m.prefs.audioMode = cid
            startBgAudio()
        else if cid = "calm" or cid = "storm"
            m.prefs.weather = cid
            if cid = "storm" then m.nextLightningTicks = 30
            applySceneAtmosphere()
        else if cid = "morning" or cid = "day" or cid = "sunset" or cid = "night" or cid = "auto"
            m.prefs.timeMode = cid
            applySceneAtmosphere()
        else if cid = "pomodoro"
            if not m.pomoActive then togglePomodoro()
        end if
        updateDockLabels()
        savePrefs()
    end if

    m.top.setFocus(true)
    m.top.signalBeacon("AppLaunchComplete")
end sub

sub setPosterUri(node as Object, key as String, uri as String)
    if node = invalid then return
    if m.uriCache[key] <> uri
        m.uriCache[key] = uri
        node.uri = uri
    end if
end sub

sub playSfx(node as Object)
    if node <> invalid
        node.control = "stop"
        node.control = "play"
    end if
end sub

sub loadPrefs()
    m.prefs = {
        audioMode: "ocean",
        timeMode: "auto",
        weather: "calm",
        showClock: false
    }
    reg = CreateObject("roRegistrySection", "CorsairDriftV1")
    raw = reg.Read("prefs_v1")
    if raw <> ""
        saved = ParseJson(raw)
        if type(saved) = "roAssociativeArray"
            for each k in m.prefs
                if saved.DoesExist(k) then m.prefs[k] = saved[k]
            end for
        end if
    end if
    m.deskClockLabel.visible = m.prefs.showClock
end sub

sub savePrefs()
    reg = CreateObject("roRegistrySection", "CorsairDriftV1")
    reg.Write("prefs_v1", FormatJson(m.prefs))
    reg.Flush()
end sub

sub showToast(msg as String)
    m.toastLabel.text = msg
    m.toastBg.visible = true
    m.toastLabel.visible = true
    m.toastTicks = 80
end sub

sub startBgAudio()
    for each n in [m.oceanA, m.oceanB, m.rainA, m.rainB, m.musicA, m.musicB]
        if n <> invalid then n.control = "stop"
    end for
    m.bgLoopTicks = 0
    m.bgUseB = false

    if m.prefs.audioMode = "ocean"
        if m.oceanA <> invalid then m.oceanA.control = "play"
    else if m.prefs.audioMode = "rain"
        if m.rainA <> invalid then m.rainA.control = "play"
    else if m.prefs.audioMode = "music"
        if m.musicA <> invalid then m.musicA.control = "play"
    end if
end sub

sub cycleAudio()
    if m.prefs.audioMode = "ocean"
        m.prefs.audioMode = "rain"
        msg = "Audio: Lluvia en cubierta"
    else if m.prefs.audioMode = "rain"
        m.prefs.audioMode = "music"
        msg = "Audio: Melodia nautica"
    else if m.prefs.audioMode = "music"
        m.prefs.audioMode = "off"
        msg = "Audio silenciado"
    else
        m.prefs.audioMode = "ocean"
        msg = "Audio: Oceano y madera"
    end if
    startBgAudio()
    updateDockLabels()
    showToast(msg)
    savePrefs()
end sub

sub cycleTimeMode()
    if m.prefs.timeMode = "auto"
        m.prefs.timeMode = "morning"
    else if m.prefs.timeMode = "morning"
        m.prefs.timeMode = "day"
    else if m.prefs.timeMode = "day"
        m.prefs.timeMode = "sunset"
    else if m.prefs.timeMode = "sunset"
        m.prefs.timeMode = "night"
    else
        m.prefs.timeMode = "auto"
    end if
    applySceneAtmosphere()
    updateDockLabels()
    savePrefs()
end sub

sub toggleWeather()
    if m.prefs.weather = "calm"
        m.prefs.weather = "rain"
        showToast("Clima: Lluvia suave en alta mar")
    else if m.prefs.weather = "rain"
        m.prefs.weather = "storm"
        m.nextLightningTicks = 30
        showToast("Clima: Tormenta con relampagos")
    else
        m.prefs.weather = "calm"
        m.lightningPoster.visible = false
        m.flashOverlay.opacity = 0.0
        m.flashTicks = 0
        m.thunderDelayTicks = 0
        showToast("Clima: Brisa en calma")
    end if
    applySceneAtmosphere()
    updateDockLabels()
    savePrefs()
end sub

sub toggleClock()
    m.prefs.showClock = not m.prefs.showClock
    m.deskClockLabel.visible = m.prefs.showClock
    updateDockLabels()
    savePrefs()
end sub

sub togglePomodoro()
    if not m.pomoActive
        m.pomoActive = true
        m.pomoBreak = false
        m.pomoSecs = 1500
        m.pomoBg.visible = true
        m.pomoLabel.visible = true
        updatePomoDisplay()
        playSfx(m.sfxBell)
        showToast("Pomodoro iniciado: 25 min")
    else
        m.pomoActive = false
        m.pomoBg.visible = false
        m.pomoLabel.visible = false
        playSfx(m.sfxClick)
        showToast("Pomodoro detenido")
    end if
    updateDockLabels()
end sub

sub updatePomoDisplay()
    mins = m.pomoSecs \ 60
    secs = m.pomoSecs mod 60
    mStr = mins.ToStr()
    if mins < 10 then mStr = "0" + mStr
    sStr = secs.ToStr()
    if secs < 10 then sStr = "0" + sStr
    if m.pomoBreak
        m.pomoLabel.text = "Descanso  " + mStr + ":" + sStr
        m.pomoLabel.color = "#a8f5e8ff"
    else
        m.pomoLabel.text = "Enfoque  " + mStr + ":" + sStr
        m.pomoLabel.color = "#ffe4a3ff"
    end if
end sub

sub applySceneAtmosphere()
    dt = CreateObject("roDateTime")
    dt.ToLocalTime()
    hr = dt.GetHours()
    mn = dt.GetMinutes()

    hrStr = hr.ToStr()
    if hr < 10 then hrStr = "0" + hrStr
    mnStr = mn.ToStr()
    if mn < 10 then mnStr = "0" + mnStr
    clockStr = hrStr + ":" + mnStr
    m.deskClockLabel.text = clockStr

    tKey = m.prefs.timeMode
    if tKey = "auto"
        if hr >= 6 and hr < 12
            tKey = "morning"
        else if hr >= 12 and hr < 17
            tKey = "day"
        else if hr >= 17 and hr < 20
            tKey = "sunset"
        else
            tKey = "night"
        end if
    end if

    periodLabel = "Atardecer"
    if tKey = "morning"
        periodLabel = "Amanecer"
    else if tKey = "day"
        periodLabel = "Dia"
    else if tKey = "sunset"
        periodLabel = "Atardecer"
    else
        periodLabel = "Noche"
    end if

    setPosterUri(m.skyPoster, "sky", "pkg:/images/pirate/sky_" + tKey + ".png")
    setPosterUri(m.shimmerPoster, "shim", "pkg:/images/pirate/shimmer_" + tKey + ".png")
    setPosterUri(m.waveFarPoster, "wfar", "pkg:/images/pirate/wave_far_" + tKey + ".png")
    setPosterUri(m.waveMidPoster, "wmid", "pkg:/images/pirate/wave_mid_" + tKey + ".png")
    setPosterUri(m.waveFrontPoster, "wfr", "pkg:/images/pirate/wave_front_" + tKey + ".png")
    setPosterUri(m.shipPoster, "ship", "pkg:/images/pirate/ship_" + tKey + ".png")

    isNightOrSunset = (tKey = "night" or tKey = "sunset")
    m.starsPoster.visible = (tKey = "night")
    m.lanternGlowPoster.visible = isNightOrSunset
    m.rainGroup.visible = (m.prefs.weather = "rain" or m.prefs.weather = "storm")

    wLabel = "Calma"
    if m.prefs.weather = "rain"
        wLabel = "Lluvia"
    else if m.prefs.weather = "storm"
        wLabel = "Tormenta"
    end if

    st = clockStr + "  ·  " + periodLabel + "  ·  " + wLabel
    if st <> m.lastStatusStr
        m.lastStatusStr = st
        m.statusLabel.text = st
    end if
end sub

sub updateDockLabels()
    if m.prefs.audioMode = "ocean"
        m.btnLbls[0].text = "Oceano"
    else if m.prefs.audioMode = "rain"
        m.btnLbls[0].text = "Lluvia"
    else if m.prefs.audioMode = "music"
        m.btnLbls[0].text = "Melodia"
    else
        m.btnLbls[0].text = "Silencio"
    end if

    if m.prefs.timeMode = "auto"
        m.btnLbls[1].text = "Hora: Auto"
    else if m.prefs.timeMode = "morning"
        m.btnLbls[1].text = "Amanecer"
    else if m.prefs.timeMode = "day"
        m.btnLbls[1].text = "Dia"
    else if m.prefs.timeMode = "sunset"
        m.btnLbls[1].text = "Atardecer"
    else
        m.btnLbls[1].text = "Noche"
    end if

    if m.prefs.weather = "rain"
        m.btnLbls[2].text = "Lluvia ON"
    else if m.prefs.weather = "storm"
        m.btnLbls[2].text = "Relampagos"
    else
        m.btnLbls[2].text = "Calma"
    end if

    if m.prefs.showClock
        m.btnLbls[3].text = "Reloj ON"
    else
        m.btnLbls[3].text = "Reloj OFF"
    end if

    if m.pomoActive
        m.btnLbls[4].text = "Parar Pomo"
    else
        m.btnLbls[4].text = "Pomodoro"
    end if
end sub

sub updateMenuHighlight()
    for i = 0 to 4
        if i = m.menuIndex
            m.btnBgs[i].color = "#ffffff18"
            m.btnLines[i].visible = true
            m.btnLbls[i].color = "#ffffffff"
        else
            m.btnBgs[i].color = "#ffffff00"
            m.btnLines[i].visible = false
            m.btnLbls[i].color = "#ffffff99"
        end if
    end for
end sub

sub onTick()
    m.tickCount = m.tickCount + 1

    ' Seamless A/B overlapping audio loop (12s tracks crossfaded at ~11.2s = 336 ticks)
    if m.prefs.audioMode <> "off"
        m.bgLoopTicks = m.bgLoopTicks + 1
        if m.bgLoopTicks >= 336
            m.bgLoopTicks = 0
            m.bgUseB = not m.bgUseB
            if m.prefs.audioMode = "ocean"
                if m.bgUseB and m.oceanB <> invalid then m.oceanB.control = "play"
                if not m.bgUseB and m.oceanA <> invalid then m.oceanA.control = "play"
            else if m.prefs.audioMode = "rain"
                if m.bgUseB and m.rainB <> invalid then m.rainB.control = "play"
                if not m.bgUseB and m.rainA <> invalid then m.rainA.control = "play"
            else if m.prefs.audioMode = "music"
                if m.bgUseB and m.musicB <> invalid then m.musicB.control = "play"
                if not m.bgUseB and m.musicA <> invalid then m.musicA.control = "play"
            end if
        end if
    end if

    ' Sync clock every 2s
    if m.tickCount mod 60 = 0
        applySceneAtmosphere()
    end if

    ' Toast auto-hide
    if m.toastTicks > 0
        m.toastTicks = m.toastTicks - 1
        if m.toastTicks = 0
            m.toastBg.visible = false
            m.toastLabel.visible = false
        end if
    end if

    ' Pomodoro 1s tick
    if m.pomoActive and m.tickCount mod 30 = 0
        m.pomoSecs = m.pomoSecs - 1
        if m.pomoSecs <= 0
            playSfx(m.sfxBell)
            if not m.pomoBreak
                m.pomoBreak = true
                m.pomoSecs = 300
                showToast("Campana! Descanso de 5 min")
            else
                m.pomoBreak = false
                m.pomoSecs = 1500
                showToast("Nuevo bloque de 25 min!")
            end if
        end if
        updatePomoDisplay()
    end if

    ' Parallax ocean & sky motion (smooth infinite loops, 2560px strips wrap at -1280)
    speedMult = 1.0
    if m.prefs.weather = "rain"
        speedMult = 1.3
    else if m.prefs.weather = "storm"
        speedMult = 1.5
    end if

    m.cloudX = m.cloudX - 0.16 * speedMult
    if m.cloudX <= -1280.0 then m.cloudX = m.cloudX + 1280.0
    m.cloudsPoster.translation = [m.cloudX, 26.0]

    m.farX = m.farX - 0.55 * speedMult
    if m.farX <= -1280.0 then m.farX = m.farX + 1280.0
    m.waveFarPoster.translation = [m.farX, 398.0 + Sin(m.tickCount * 0.025) * 2.0]

    m.midX = m.midX - 1.25 * speedMult
    if m.midX <= -1280.0 then m.midX = m.midX + 1280.0
    m.waveMidPoster.translation = [m.midX, 466.0 + Sin(m.tickCount * 0.04) * 3.5]

    m.frontX = m.frontX - 2.15 * speedMult
    if m.frontX <= -1280.0 then m.frontX = m.frontX + 1280.0
    m.waveFrontPoster.translation = [m.frontX, 542.0 + Sin(m.tickCount * 0.055 + 1.2) * 4.5]

    ' Realistic ship pitching & heave synced to wave swells
    pitchAmp = 0.036
    heaveAmp = 8.5
    if m.prefs.weather = "rain"
        pitchAmp = 0.048
        heaveAmp = 11.5
    else if m.prefs.weather = "storm"
        pitchAmp = 0.058
        heaveAmp = 13.5
    end if

    shipY = 184.0 + Sin(m.tickCount * 0.042) * heaveAmp + Sin(m.tickCount * 0.021) * 3.5
    shipRot = Sin(m.tickCount * 0.042 - 0.85) * pitchAmp
    m.shipGroup.translation = [350.0, shipY]
    m.shipGroup.rotation = shipRot

    ' Smooth organic flag flutter (zero URI swapping -> zero flicker)
    m.flagPoster.scale = [0.96 + Sin(m.tickCount * 0.13) * 0.07, 1.0]
    m.flagPoster.rotation = Sin(m.tickCount * 0.13 - 0.6) * 0.065

    ' Breathing lantern halo & water shimmer
    if m.lanternGlowPoster.visible
        m.lanternGlowPoster.opacity = 0.72 + Sin(m.tickCount * 0.08) * 0.18
    end if
    m.shimmerPoster.opacity = 0.65 + Sin(m.tickCount * 0.035) * 0.16

    ' Optional falling rain streaks
    if m.rainGroup.visible
        m.rainY = m.rainY + 14.0
        if m.rainY >= 720.0 then m.rainY = m.rainY - 720.0
        m.rainPosterA.translation = [0.0, m.rainY]
        m.rainPosterB.translation = [0.0, m.rainY - 720.0]
    end if

    ' Storm Lightning & Distant Thunder
    if m.prefs.weather = "storm"
        m.nextLightningTicks = m.nextLightningTicks - 1
        if m.nextLightningTicks <= 0
            m.nextLightningTicks = 170 + Rnd(190)
            boltIdx = Rnd(2) - 1
            setPosterUri(m.lightningPoster, "bolt", "pkg:/images/pirate/lightning_" + boltIdx.ToStr() + ".png")
            m.flashTicks = 16
            m.thunderDelayTicks = 12 + Rnd(12)
        end if
    end if

    if m.flashTicks > 0
        m.flashTicks = m.flashTicks - 1
        ' Realistic double-flicker flash curve
        if m.flashTicks = 15 or m.flashTicks = 14
            m.lightningPoster.visible = true
            m.flashOverlay.opacity = 0.34
        else if m.flashTicks = 13 or m.flashTicks = 12
            m.lightningPoster.visible = false
            m.flashOverlay.opacity = 0.08
        else if m.flashTicks = 11 or m.flashTicks = 10 or m.flashTicks = 9
            m.lightningPoster.visible = true
            m.flashOverlay.opacity = 0.42
        else
            m.lightningPoster.visible = false
            m.flashOverlay.opacity = (m.flashTicks / 9.0) * 0.22
        end if
        if m.flashTicks = 0
            m.lightningPoster.visible = false
            m.flashOverlay.opacity = 0.0
        end if
    end if

    if m.thunderDelayTicks > 0
        m.thunderDelayTicks = m.thunderDelayTicks - 1
        if m.thunderDelayTicks = 0
            if m.prefs.audioMode <> "off" then playSfx(m.sfxThunder)
        end if
    end if
end sub

sub executeMenuAction()
    if m.menuIndex = 0
        cycleAudio()
    else if m.menuIndex = 1
        playSfx(m.sfxClick)
        cycleTimeMode()
    else if m.menuIndex = 2
        playSfx(m.sfxClick)
        toggleWeather()
    else if m.menuIndex = 3
        playSfx(m.sfxClick)
        toggleClock()
    else if m.menuIndex = 4
        togglePomodoro()
    end if
end sub

function onKeyEvent(key as String, press as Boolean) as Boolean
    if not press then return false

    if key = "play"
        cycleAudio()
        return true
    end if

    if key = "fastforward"
        togglePomodoro()
        return true
    end if

    if key = "options"
        m.zenMode = not m.zenMode
        m.hudGroup.visible = not m.zenMode
        playSfx(m.sfxClick)
        if m.zenMode then showToast("Modo Zen  ·  * para mostrar menu")
        return true
    end if

    if m.zenMode
        if key = "back"
            m.zenMode = false
            m.hudGroup.visible = true
            return true
        end if
        return true
    end if

    if key = "left"
        m.menuIndex = (m.menuIndex + 4) mod 5
        playSfx(m.sfxClick)
        updateMenuHighlight()
        return true
    else if key = "right"
        m.menuIndex = (m.menuIndex + 1) mod 5
        playSfx(m.sfxClick)
        updateMenuHighlight()
        return true
    else if key = "OK"
        executeMenuAction()
        return true
    end if

    return false
end function
