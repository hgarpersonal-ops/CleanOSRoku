sub init()
    m.setupScreen = m.top.FindNode("setupScreen")
    m.homeScreen  = m.top.FindNode("homeScreen")
    m.debugScreen = m.top.FindNode("debugScreen")
    m.introAudio  = m.top.FindNode("introAudio")
    m.debugScreen.ObserveField("action", "OnDebugAction")
    m.top.ObserveField("showDebug", "OnShowDebug")
    m.settingsScreen = m.top.FindNode("settingsScreen")
    m.settingsScreen.ObserveField("action", "OnSettingsAction")
    m.top.ObserveField("showSettings", "OnShowSettings")
    m.top.ObserveField("sessionStale", "OnSessionStale")

    m.introDone    = false
    m.enteredHome  = false
    m.introTimer   = invalid
    m.otaChecking  = false
    m.lastOtaAt    = 0
    m.otaTask      = invalid
    m.deviceApproved = false
    m.canTrial       = false
    m.trialRequesting = false
    m.pairTask       = invalid
    m.pairPollTimer  = invalid
    m.nextAuthAction = "status"

    di = CreateObject("roDeviceInfo")
    m.deviceId    = ""
    m.deviceModel = ""
    m.deviceName  = ""
    if di <> invalid
        m.deviceId    = SafeStr(di.GetChannelClientId()).Trim()
        m.deviceModel = SafeStr(di.GetModelDisplayName()).Trim()
        if m.deviceModel = "" then m.deviceModel = SafeStr(di.GetModel()).Trim()
        m.deviceName  = SafeStr(di.GetFriendlyName()).Trim()
    end if
    if m.deviceId = ""
        sec = CreateObject("roRegistrySection", "xuper_auth")
        if sec <> invalid
            if sec.Exists("dev_id")
                m.deviceId = SafeStr(sec.Read("dev_id")).Trim()
            end if
            if m.deviceId = ""
                dt = CreateObject("roDateTime")
                m.deviceId = "RK" + dt.AsSeconds().ToStr() + Rnd(999999).ToStr()
                sec.Write("dev_id", m.deviceId)
                sec.Flush()
            end if
        else
            dt = CreateObject("roDateTime")
            m.deviceId = "RK" + dt.AsSeconds().ToStr() + Rnd(999999).ToStr()
        end if
    end if

    m.authDone     = v4a26()
    m.homeScreen.visible  = false
    m.setupScreen.visible = true
    m.setupScreen.SetFocus(true)
    m.setupScreen.busy   = true
    m.setupScreen.status = ""
    m.setupScreen.pairDeviceInfo = m.deviceModel + "  ·  ID: " + Left(m.deviceId, 10)
    if not m.authDone
        m.renewing = false
        m.retryDelay = 0
        RegisterAccount()
    end if
    RunAuthGate("pair")
    PlayStartupIntro()
    CheckOtaKit(false)
end sub
sub PlayStartupIntro()
    if m.introTimer <> invalid then m.introTimer.control = "stop"
    m.introTimer = CreateObject("roSGNode", "Timer")
    m.introTimer.duration = 0.5
    m.introTimer.repeat   = false
    m.introTimer.ObserveField("fire", "OnIntroTimeout")
    m.introTimer.control  = "start"
end sub
sub OnIntroAudioState(event as Object)
    st = SafeStr(event.GetData())
    print "[XuperIntro] audio state="; st
    if st = "finished" or st = "error"
        FinishIntro()
    end if
end sub
sub OnIntroTimeout(event as Object)
    FinishIntro()
end sub
sub FinishIntro()
    if m.introDone then return
    m.introDone = true
    if m.introTimer <> invalid
        m.introTimer.control = "stop"
        m.introTimer = invalid
    end if
    if m.introAudio <> invalid
        m.introAudio.UnobserveField("state")
        m.introAudio.control = "stop"
        m.introAudio.content = invalid
    end if
    TryEnterHome()
end sub
sub TryEnterHome()
    if m.introDone and m.authDone and m.deviceApproved and not m.enteredHome
        m.enteredHome = true
        ShowHome()
    end if
end sub
sub RunAuthGate(action as String)
    if m.pairTask <> invalid
        m.pairTask.UnobserveField("resultJson")
        m.pairTask.control = "STOP"
        m.pairTask = invalid
    end if
    t = CreateObject("roSGNode", "AuthGateTask")
    t.action     = action
    t.deviceId   = m.deviceId
    t.model      = m.deviceModel
    t.deviceName = m.deviceName
    t.ObserveField("resultJson", "OnAuthGateResult")
    m.pairTask = t
    t.control = "RUN"
end sub
sub ScheduleAuthPoll(secs as Float, nextAction = "status" as String)
    if m.pairPollTimer <> invalid
        m.pairPollTimer.UnobserveField("fire")
        m.pairPollTimer.control = "stop"
        m.pairPollTimer = invalid
    end if
    m.nextAuthAction = nextAction
    tm = CreateObject("roSGNode", "Timer")
    tm.duration = secs
    tm.repeat   = false
    tm.ObserveField("fire", "OnAuthPollFire")
    m.pairPollTimer = tm
    tm.control = "start"
end sub
sub OnAuthPollFire(event as Object)
    if m.deviceApproved then return
    RunAuthGate(m.nextAuthAction)
end sub
sub UpdateHomePlanBadge(res as Object)
    if m.homeScreen = invalid then return
    lbl = "Plan Ilimitado"
    warn = false
    if res <> invalid and res.expiresAt <> invalid
        expSec = Int(res.expiresAt / 1000.0)
        nowSec = CreateObject("roDateTime").AsSeconds()
        leftSec = expSec - nowSec
        if leftSec <= 0
            lbl = "Plan vencido"
            warn = true
        else if leftSec < 3600
            mins = Int((leftSec + 59) / 60)
            if mins < 1 then mins = 1
            lbl = "Quedan " + mins.ToStr() + " min"
            warn = true
        else if leftSec < 86400
            hrs = Int((leftSec + 3599) / 3600)
            if hrs < 1 then hrs = 1
            lbl = "Quedan " + hrs.ToStr() + " h"
            warn = true
        else
            daysLeft = Int((leftSec + 43200) / 86400)
            if daysLeft < 1 then daysLeft = 1
            if daysLeft = 1
                lbl = "Queda 1 día"
            else
                lbl = "Quedan " + daysLeft.ToStr() + " días"
            end if
            if daysLeft <= 3 then warn = true
        end if
    end if
    m.homeScreen.planBadgeWarn = warn
    m.homeScreen.planBadgeText = lbl
end sub
sub OnAuthGateResult(event as Object)
    res = ParseJson(SafeStr(event.GetData()))
    if res = invalid or SafeStr(res.status) = "net_error"
        ScheduleAuthPoll(4.0, "pair")
        return
    end if
    st = SafeStr(res.status)
    if st = "approved"
        m.deviceApproved = true
        if m.pairPollTimer <> invalid
            m.pairPollTimer.UnobserveField("fire")
            m.pairPollTimer.control = "stop"
            m.pairPollTimer = invalid
        end if
        UpdateHomePlanBadge(res)
        if res.notice <> invalid
            m.homeScreen.remoteNotice = {
                id: SafeStr(res.notice.id).Trim(),
                text: SafeStr(res.notice.text).Trim(),
                latestBuild: AsInt(res.notice.latestBuild)
            }
        end if
        m.canTrial = false
        m.trialRequesting = false
        m.setupScreen.canTrial  = false
        m.setupScreen.trialBusy = false
        m.setupScreen.pairState = ""
        m.setupScreen.pairCode  = ""
        TryEnterHome()
    else if st = "unregistered"
        m.trialRequesting = false
        m.setupScreen.trialBusy = false
        ScheduleAuthPoll(2.0, "pair")
    else
        m.deviceApproved = false
        m.trialRequesting = false
        m.setupScreen.trialBusy = false
        canT = (res.trialUsed <> true and st <> "revoked")
        m.canTrial = canT
        m.setupScreen.canTrial = canT
        code = SafeStr(res.code).Trim()
        if code = ""
            ScheduleAuthPoll(2.0, "pair")
            return
        end if
        m.setupScreen.pairCode  = code
        m.setupScreen.pairState = st
        ScheduleAuthPoll(3.0, "status")
    end if
end sub
function onKeyEvent(key as String, press as Boolean) as Boolean
    if not press then return false
    if m.setupScreen <> invalid and m.setupScreen.visible and not m.deviceApproved and m.canTrial = true and not m.trialRequesting
        if key = "OK" or key = "select"
            m.trialRequesting = true
            m.setupScreen.trialBusy = true
            RunAuthGate("trial")
            return true
        end if
    end if
    if not m.introDone and (key = "OK" or key = "play" or key = "select")
        FinishIntro()
        return true
    end if
    return false
end function
sub OnShowSettings(event as Object)
    if event.GetData() <> true then return
    m.top.showSettings = false
    m.homeScreen.halt = true
    m.settingsScreen.visible = true
    m.settingsScreen.SetFocus(true)
end sub
sub OnSettingsAction(event as Object)
    action = SafeStr(event.GetData())
    if action = "historyCleared"
        m.homeScreen.CallFunc("ClearHistoryMemory")
    else if action = "favoritesCleared"
        m.homeScreen.CallFunc("ClearFavoritesMemory")
    else if action = "close"
        m.settingsScreen.visible = false
        m.homeScreen.visible = true
        m.homeScreen.SetFocus(true)
    end if
end sub
sub ShowSetup()
    m.enteredHome = false
    m.authDone    = false
    m.introDone   = true
    m.homeScreen.visible  = false
    m.setupScreen.visible = true
    m.setupScreen.busy    = true
    m.setupScreen.SetFocus(true)
    m.setupScreen.status  = ""
    m.renewing = false
    m.retryDelay = 0
    RegisterAccount()
end sub
sub ShowHome()
    m.enteredHome = true
    m.setupScreen.busy    = false
    m.setupScreen.status  = ""
    m.setupScreen.visible = false
    m.homeScreen.visible  = true
    m.homeScreen.SetFocus(true)
    m.homeScreen.start = true
end sub
sub OnShowDebug(event as Object)
    if event.GetData() <> true then return
    m.top.showDebug = false
    m.homeScreen.halt = true          ' que no siga sonando nada de fondo
    m.debugScreen.visible = true
    m.debugScreen.SetFocus(true)
end sub
sub OnDebugAction(event as Object)
    action = SafeStr(event.GetData())
    if action = "renew"
        CloseDebug()
        m.top.sessionStale = true      ' re-registra y recarga el Home
    else if action = "wipe"
        v4a24()
        CloseDebug()
        ShowSetup()
    else if action = "close"
        CloseDebug()
        ShowHome()
    end if
end sub
sub CloseDebug()
    m.debugScreen.visible = false
end sub
sub OnSessionStale(event as Object)
    if event.GetData() <> true then return
    m.top.sessionStale = false
    CheckOtaKit(true)
    if m.renewing = true then return
    if not v4a26() then return
    RegisterAccount()
end sub
sub RegisterAccount()
    m.renewing = true
    v4a27()
    m.fp = v4a34()
    t = Api_OpTask("snToken", m.fp)
    if t = invalid
        RenewFailed("sin plantilla de alta")
        return
    end if
    if m.regTask <> invalid then m.regTask.control = "STOP"
    m.regTask = t
    m.regTask.ObserveField("rawResp", "OnRenewSnToken")
    m.regTask.ObserveField("error",   "OnRenewError")
    m.regTask.control = "RUN"
end sub
sub OnRenewSnToken(event as Object)
    data = Api_ParseOp(event.GetData())
    if data = invalid or not IsValidStr(data.snToken)
        RenewFailed("snToken sin token")
        return
    end if
    if IsValidStr(data.sn)
        m.newSn = data.sn
    else
        k = v4a21()
        m.newSn = v4a16(data.snToken + SafeStr(k.snSecret))
    end if
    m.newSnToken = data.snToken
    t = Api_OpTask("active", { snToken: m.newSnToken, sn: m.newSn })
    if t = invalid
        RenewFailed("sin plantilla de activacion")
        return
    end if
    if m.actTask <> invalid then m.actTask.control = "STOP"
    m.actTask = t
    m.actTask.ObserveField("rawResp", "OnRenewActive")
    m.actTask.ObserveField("error",   "OnRenewError")
    m.actTask.control = "RUN"
end sub
sub OnRenewActive(event as Object)
    data = Api_ParseOp(event.GetData())
    if data = invalid or not IsValidStr(data.userId)
        RenewFailed("active sin userId")
        return
    end if
    portalCode = "masnew"
    if data.portalCodeList <> invalid and data.portalCodeList.Count() > 0
        portalCode = data.portalCodeList[0].portalCode
    else if IsValidStr(data.portalCode)
        portalCode = data.portalCode
    end if
    id = v4a27()
    v4a23({
        sn:         m.newSn,
        snToken:    m.newSnToken,
        drmId:      id.drmId,
        reserve1:   id.reserve1,
        userId:     data.userId,
        userToken:  SafeStr(data.userToken),
        portalCode: portalCode,
        kv:         v4a21_activeKv()
    })
    m.renewing = false
    if m.retryTimer <> invalid then m.retryTimer.control = "stop"
    m.authDone = true
    if m.enteredHome
        ShowHome()
    else
        TryEnterHome()
    end if
end sub
sub OnRenewError(event as Object)
    RenewFailed(SafeStr(event.GetData()))
end sub
sub RenewFailed(why as String)
    m.renewing = false
    CheckOtaKit(true)
    if v4a26() then return
    if m.retryDelay = invalid or m.retryDelay < 5
        m.retryDelay = 5
    else
        m.retryDelay = m.retryDelay * 2
        if m.retryDelay > 60 then m.retryDelay = 60
    end if
    m.setupScreen.status = "Sin conexion. Reintentando en " + m.retryDelay.ToStr() + " s..."
    if m.retryTimer = invalid
        m.retryTimer = CreateObject("roSGNode", "Timer")
        m.retryTimer.repeat = false
        m.retryTimer.ObserveField("fire", "OnRetryTick")
    end if
    m.retryTimer.control = "stop"
    m.retryTimer.duration = m.retryDelay
    m.retryTimer.control = "start"
end sub
sub OnRetryTick(event as Object)
    if v4a26() then return
    m.setupScreen.status = ""
    RegisterAccount()
end sub
sub CheckOtaKit(forceRenew as Boolean)
    nowSec = CreateObject("roDateTime").AsSeconds()
    if m.otaChecking = true then return
    if m.lastOtaAt <> invalid and m.lastOtaAt > 0 and (nowSec - m.lastOtaAt) < 60 then return
    m.lastOtaAt = nowSec
    m.otaChecking = true
    t = CreateObject("roSGNode", "OtaKitTask")
    t.forceRenew = forceRenew
    t.ObserveField("done", "OnOtaDone")
    m.otaTask = t
    t.control = "RUN"
end sub
sub OnOtaDone(event as Object)
    m.otaChecking = false
    t = m.otaTask
    if t = invalid then return
    st = SafeStr(t.status)
    updated = (t.kitUpdated = true)
    needsRenew = (t.needsRenew = true)
    rBuild = AsInt(t.remoteBuild)
    lBuild = AsInt(CreateObject("roAppInfo").GetValue("build_version"))
    print "[XuperOTA] status="; st; " updated="; updated; " needsRenew="; needsRenew; " kitVer="; t.kitVer; " remoteBuild="; rBuild
    v4a21_resetCache()
    msg = "al dia"
    if updated
        Api_ClearPreferredPortalHost()
        msg = "actualizado v" + AsInt(t.kitVer).ToStr()
    else if st = "error_red"
        msg = "sin red"
    end if
    if rBuild > lBuild
        msg = msg + " · ZIP v" + rBuild.ToStr() + " disponible en GitHub"
        curN = m.homeScreen.remoteNotice
        if curN = invalid then curN = { id: "", text: "", latestBuild: 0 }
        if rBuild > AsInt(curN.latestBuild)
            m.homeScreen.remoteNotice = {
                id: SafeStr(curN.id),
                text: SafeStr(curN.text),
                latestBuild: rBuild
            }
        end if
    end if
    m.top.otaInfo = msg
    if updated and (needsRenew or not v4a26()) and not m.renewing
        RegisterAccount()
    end if
end sub
