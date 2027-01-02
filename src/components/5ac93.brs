sub init()
    m.videoFrame  = m.top.FindNode("videoFrame")
    m.video       = m.top.FindNode("video")
    m.playerBg    = m.top.FindNode("playerBg")
    m.playerMenu  = m.top.FindNode("playerMenu")
    m.spinner     = m.top.FindNode("spinner")
    m.osd         = m.top.FindNode("osd")
    m.liveOsd     = m.top.FindNode("liveOsd")
    m.liveOsdLogo = m.top.FindNode("liveOsdLogo")
    m.liveOsdTitle = m.top.FindNode("liveOsdTitle")
    m.liveOsdCategory = m.top.FindNode("liveOsdCategory")
    m.liveStatus = m.top.FindNode("liveStatus")
    m.liveStatusLabel = m.top.FindNode("liveStatusLabel")
    m.osdTitle    = m.top.FindNode("osdTitle")
    m.osdProgram  = m.top.FindNode("osdProgram")
    m.osdLogo     = m.top.FindNode("osdLogo")
    m.osdCategory = m.top.FindNode("osdCategory")
    m.osdClock    = m.top.FindNode("osdClock")
    m.osdChNumber = m.top.FindNode("osdChNumber")
    m.liveBadge   = m.top.FindNode("liveBadge")
    m.liveBadgeLbl= m.top.FindNode("liveBadgeLbl")
    m.directoBadge= m.top.FindNode("directoBadge")
    m.directoLbl  = m.top.FindNode("directoLbl")
    m.progressFill= m.top.FindNode("progressFill")
    m.progressKnob= m.top.FindNode("progressKnob")
    m.progressKnobHalo = m.top.FindNode("progressKnobHalo")
    m.vodCoverPoster = m.top.FindNode("vodCoverPoster")
    m.vodTopQualLbl  = m.top.FindNode("vodTopQualLbl")
    m.vodAudioPillLbl= m.top.FindNode("vodAudioPillLbl")
    m.vodPlayIcon    = m.top.FindNode("vodPlayIcon")
    m.vodPauseIcon   = m.top.FindNode("vodPauseIcon")
    m.vodPlayRing    = m.top.FindNode("vodPlayRing")
    m.vodPlayPillBg  = m.top.FindNode("vodPlayPillBg")
    m.vodSettingsRing= m.top.FindNode("vodSettingsRing")
    m.vodSettingsBg  = m.top.FindNode("vodSettingsBg")
    m.vodBarFocus    = 0
    m.vodElapsedLbl  = m.top.FindNode("vodElapsedLbl")
    m.vodTotalLbl    = m.top.FindNode("vodTotalLbl")
    m.uiPaused       = false
    m.avInfo      = m.top.FindNode("avInfo")
    m.subGroup    = m.top.FindNode("subGroup")
    m.subLabel    = m.top.FindNode("subLabel")
    m.subShadow   = m.top.FindNode("subShadow")
    m.vodSubs     = []
    m.subTracks   = []
    m.subCues     = []
    m.subCache    = {}
    m.subLangIdx  = -1        ' -1 = apagado
    m.subCueIdx   = 0         ' cursor: última cue mostrada
    m.subOffset   = 0.0
    m.nativeSubTrack = ""
    m.srtTask     = invalid
    m.slbTask    = invalid
    m.licTask    = invalid
    m.streamTask = invalid
    m.probeTask  = invalid
    m.proxyTask  = invalid
    m.slbData    = invalid
    m.liveAddr   = invalid
    m.streamHeaders = invalid
    m.lastDirectUrl = ""
    m.osdMode = "live"
    m.playGeneration = 0
    m.playStartedAt = 0
    m.previousVideoState = "none"
    m.liveGen = 0
    m.vodGen = 0
    m.vodPlaybackState = "PLAYBACK_CANCELLED"
    m.top.vodPlaybackState = m.vodPlaybackState
    m.acceptLiveVideoEvents = true
    m.video.enableUI = false
    m.video.enableTrickPlay = false
    m.clockTimer = CreateObject("roSGNode", "Timer")
    m.clockTimer.duration = 15
    m.clockTimer.repeat   = true
    m.clockTimer.ObserveField("fire", "UpdateClock")
    m.clockTimer.control  = "start"
    m.playingVod   = false
    m.vodUrls      = invalid
    m.vodUrlIdx    = 0
    m.slbDataVod   = invalid
    m.vodLicense   = invalid
    m.vodMediaCode = ""
    m.vodVariants = []
    m.vodVariantIdx = 0
    m.prevVodVariantIdx = -1
    m.prevVodSeekSec = 0
    m.manualVariantSwitch = false
    m.isQualitySwitchSeek = false
    m.vodProbeAttempt = 0
    m.vodFallbackTimer = invalid
    m.vodIgnoreTerminal = false
    m.pendingVodSeek = 0
    m.preserveSubsOnPlay = false
    m.autoAudioPicked = false
    m.manualAudioSet = false
    m.menuOpen = false
    m.menuMode = "vod"
    m.menuCursor = 0
    m.menuSubMode = ""
    m.menuSubCursor = 0
    m.menuRows = []
    m.menuSubItems = []
    m.screenModeIdx = LoadPlayerPrefInt("screen_mode", 0, 0, 4)
    m.subSizeIdx    = LoadPlayerPrefInt("sub_size", 1, 0, 2)
    m.hardwareInfo = Hardware_Detect()
    m.video.ObserveField("state", "OnVideoState")
    m.video.ObserveField("position", "OnPosition")
    m.video.ObserveField("videoFormat", "OnVideoFormat")
    m.video.ObserveField("audioFormat", "OnAudioFormat")
    m.video.ObserveField("availableAudioTracks", "OnAvailableAudioTracks")
    m.top.ObserveField("channelCode",  "OnChannelCodeSet")
    m.top.ObserveField("channelLogo",  "OnChannelLogoChanged")
    m.top.ObserveField("vodPosterUrls","OnVodPosterUrlsChanged")
    if m.vodCoverPoster <> invalid
        m.vodCoverPoster.ObserveField("loadStatus", "OnVodCoverStatus")
    end if
    m.vodCoverUrls = []
    m.vodCoverIdx = 0
    m.top.ObserveField("vodContentId", "OnVodContentSet")
    m.top.ObserveField("vodUrl",       "OnVodUrlSet")
    m.top.ObserveField("control",      "OnControlChanged")
    m.top.ObserveField("poke",         "OnPoke")
    m.top.ObserveField("transport",    "OnTransport")
    m.top.ObserveField("displayMode",  "OnDisplayMode")
    m.liveOsdFavGroup = m.top.FindNode("liveOsdFavGroup")
    m.liveOsdInAnim   = m.top.FindNode("liveOsdInAnim")
    m.liveOsdOutAnim  = m.top.FindNode("liveOsdOutAnim")
    m.liveOsdHiding   = false
    if m.liveOsdOutAnim <> invalid then m.liveOsdOutAnim.ObserveField("state", "OnLiveOsdOutState")
    m.vodOsdInAnim    = m.top.FindNode("vodOsdInAnim")
    m.vodOsdOutAnim   = m.top.FindNode("vodOsdOutAnim")
    m.vodOsdHiding    = false
    if m.vodOsdOutAnim <> invalid then m.vodOsdOutAnim.ObserveField("state", "OnVodOsdOutState")
    m.menuInAnim      = m.top.FindNode("menuInAnim")
    m.top.ObserveField("statusMessage", "OnStatusMessage")
    m.top.ObserveField("isFavorite", "OnFavoriteChanged")
    m.vodDuration = 0
    savedProg = VodProg_Load(SafeStr(m.top.vodContentId))
    if savedProg <> invalid and savedProg.p >= 10
        m.pendingVodSeek = savedProg.p
        if savedProg.d > 60 then m.vodDuration = savedProg.d
        FlashAV("Reanudando en " + VodProg_FormatTime(savedProg.p))
    end if
    m.vodTotalBytes = 0&
    m.tsBaseSec = 0
    m.tsSeekGen = 0
    m.tsProxyUrl = ""
    m.tsNeedsBaseDetect = false
    m.seekTimer = invalid
    m.seekTargetSec = -1
    m.seekAccumDelta = 0
    m.isTsSeekRestart = false
    m.slbCacheData = invalid
    m.slbCacheAt = 0
    m.liveChannelCode = ""
    m.liveColumnId = 76182
    m.liveLicAttempt = 0
    m.liveBackupUrls = []
    m.liveBackupHeaders = []
    m.bridgeTask = invalid
    m.bridgeStopTask = invalid
    m.bridgeUsed = false
    m.playingBridge = false
    m.bestBridgeVariant = invalid
    m.tsProxyTask = invalid
    m.vodDurTask = invalid
    m.vodTargetAudioIdx = -1
    m.tsAudioTracks = invalid
    m.tsActiveAudioIdx = 0
    m.vodDirectUrl = ""
    m.vodDirectHeaders = invalid
    ApplySubSize()
    ApplyScreenFormat()
end sub
sub OnFavoriteChanged(event as Object)
    isFav = (event.GetData() = true)
    if m.liveOsdFavGroup <> invalid
        m.liveOsdFavGroup.visible = isFav
        if m.liveOsdCategory <> invalid
            m.liveOsdCategory.translation = Tern(isFav, [488, 920], [332, 920])
            m.liveOsdCategory.width = Tern(isFav, 518, 674)
        end if
    end if
    if m.menuOpen then RenderPlayerMenu()
end sub
sub OnStatusMessage(event as Object)
    msg = SafeStr(event.GetData())
    m.liveStatusLabel.text = msg
    m.liveStatus.visible = (msg <> "" and m.top.displayMode = "fullscreen")
end sub
sub OnVideoFormat(event as Object)
    raw = SafeStr(event.GetData())
    m.top.detectedVideoFormat = raw
    codec = Hardware_CodecLabel(raw)
    if codec <> "" and not m.bridgeUsed then m.top.detectedVideoCodec = codec
end sub
sub OnAudioFormat(event as Object)
    raw = SafeStr(event.GetData())
    if raw <> "" then m.top.detectedAudioFormat = raw
end sub
sub OnDisplayMode(event as Object)
    mode = SafeStr(event.GetData())
    if mode = "embedded"
        ClosePlayerMenu()
        m.playerBg.translation = [340, 146]
        m.playerBg.width = 1044
        m.playerBg.height = 588
        if m.videoFrame <> invalid then m.videoFrame.clippingRect = [340, 146, 1044, 588]
        m.video.translation = [340, 146]
        m.video.width = 1044
        m.video.height = 588
        m.osd.visible = false
        m.liveOsd.visible = false
        m.liveStatus.visible = false
        if m.subGroup <> invalid then m.subGroup.visible = false
        m.spinner.translation = [832, 410]
    else
        m.playerBg.translation = [0, 0]
        m.playerBg.width = 1920
        m.playerBg.height = 1080
        if m.videoFrame <> invalid then m.videoFrame.clippingRect = [0, 0, 1920, 1080]
        ApplyScreenFormat()
        m.liveStatus.visible = (SafeStr(m.top.statusMessage) <> "")
        m.spinner.translation = [920, 490]
    end if
end sub
sub OnTransport(event as Object)
    cmd = event.GetData()
    if cmd = "cyclesub"
        CycleSub()
    else if cmd = "playpause"
        if m.video.state = "paused"
            m.uiPaused = false
            m.video.control = "resume"
            FlashAV("Reproduciendo")
        else
            m.uiPaused = true
            m.video.control = "pause"
            FlashAV("Pausa")
        end if
    else if cmd = "seekfwd"
        SeekBy(15)
    else if cmd = "seekfwd30"
        SeekBy(30)
    else if cmd = "seekback"
        SeekBy(-15)
    else if cmd = "seekback30"
        SeekBy(-30)
    else if cmd = "sublater"
        NudgeSub(0.5)
    else if cmd = "subearlier"
        NudgeSub(-0.5)
    end if
    if not m.menuOpen then ShowOSD()
end sub
function FmtOffset(v as Float) as String
    tenth = Int(Abs(v) * 10.0 + 0.5)
    whole = tenth \ 10
    frac  = tenth mod 10
    sign = "+"
    if v < -0.05 then sign = "-"
    return sign + whole.ToStr() + "." + frac.ToStr() + "s"
end function
sub NudgeSub(delta as Float)
    m.subOffset = m.subOffset + delta
    m.subCueIdx = 0
    RenderSubAt(CurPos())
    FlashAV("Sub sync: " + FmtOffset(m.subOffset))
end sub
sub CancelPendingSeek()
    if m.seekTimer <> invalid
        m.seekTimer.UnobserveField("fire")
        m.seekTimer.control = "stop"
        m.seekTimer = invalid
    end if
    m.seekTargetSec = -1
    m.seekAccumDelta = 0
end sub
sub SeekBy(secs as Integer)
    if m.osdMode <> "vod" or m.video = invalid then return
    SyncVodDurationFromVideo()
    if m.seekTargetSec >= 0 and m.seekTimer <> invalid
        basePos = m.seekTargetSec
        m.seekAccumDelta = m.seekAccumDelta + secs
    else
        basePos = CurPos()
        m.seekAccumDelta = secs
    end if
    target = basePos + secs
    if target < 0 then target = 0
    if m.vodDuration > 0 and target > m.vodDuration - 5 then target = m.vodDuration - 5
    if target < 0 then target = 0
    m.seekTargetSec = target
    UpdateVodProgress(target)
    if m.seekAccumDelta >= 0
        FlashAV("Avance +" + m.seekAccumDelta.ToStr() + "s  (" + FmtTime(Int(target)) + ")")
    else
        FlashAV("Retroceso -" + Abs(m.seekAccumDelta).ToStr() + "s  (" + FmtTime(Int(target)) + ")")
    end if
    if m.seekTimer = invalid
        m.seekTimer = CreateObject("roSGNode", "Timer")
        m.seekTimer.duration = 0.35
        m.seekTimer.repeat = false
        m.seekTimer.ObserveField("fire", "OnSeekCommitFire")
    end if
    m.seekTimer.control = "stop"
    m.seekTimer.control = "start"
end sub
sub OnSeekCommitFire(event as Object)
    target = m.seekTargetSec
    delta = m.seekAccumDelta
    CancelPendingSeek()
    if target < 0 or m.osdMode <> "vod" or m.video = invalid then return
    CommitSeek(Int(target), delta)
end sub
sub CommitSeek(targetSec as Integer, delta as Integer)
    m.subCueIdx = 0
    useTsByteSeek = (m.tsProxyUrl <> "" and m.vodDuration > 0 and m.vodTotalBytes > 0&)
    print "[XuperSeek] commit delta="; delta; " target="; targetSec; " vodDur="; m.vodDuration; " totalBytes="; m.vodTotalBytes.ToStr().Trim(); " useTsByteSeek="; useTsByteSeek
    if useTsByteSeek
        startByte = ComputeTsByteForSec(targetSec, m.vodDuration, m.vodTotalBytes)
        m.tsSeekGen = m.tsSeekGen + 1
        m.tsBaseSec = targetSec
        m.tsNeedsBaseDetect = true
        m.preserveSubsOnPlay = true
        m.isTsSeekRestart = true
        m.spinner.visible = true
        seekUrl = m.tsProxyUrl + "?sb=" + startByte.ToStr().Trim() + "&g=" + m.tsSeekGen.ToStr()
        print "[XuperSeek] TS byte-seek url="; seekUrl; " baseSec="; m.tsBaseSec
        PlayUrl(seekUrl, invalid, false, "ts")
        UpdateVodProgress(targetSec)
    else
        if m.video.HasField("seekMode") then m.video.seekMode = "accurate"
        m.video.seek = targetSec
        UpdateVodProgress(targetSec)
    end if
end sub
function ComputeTsByteForSec(targetSec as Integer, durSec as Integer, totalBytes as LongInteger) as LongInteger
    if targetSec <= 0 or durSec <= 0 or totalBytes <= 0& then return 0&
    if targetSec >= durSec then targetSec = durSec - 5
    if targetSec < 0 then targetSec = 0
    t64 = 0& + targetSec
    d64 = 0& + durSec
    q = totalBytes \ d64
    r = totalBytes mod d64
    b = (q * t64) + ((r * t64) \ d64)
    b = b - (b mod 188&)
    if b < 0& then b = 0&
    return b
end function
function ParseBytesLong(s as String) as LongInteger
    res = 0&
    for i = 1 to Len(s)
        c = Asc(Mid(s, i, 1))
        if c >= 48 and c <= 57
            res = res * 10& + (c - 48)
        end if
    end for
    return res
end function
sub OnChannelLogoChanged(event as Object)
    u = SafeStr(event.GetData())
    if m.osdLogo <> invalid then m.osdLogo.uri = u
    if m.vodCoverPoster <> invalid and u <> ""
        if m.vodCoverUrls = invalid or m.vodCoverUrls.Count() = 0
            m.vodCoverPoster.uri = u
        end if
    end if
end sub
sub OnVodPosterUrlsChanged(event as Object)
    ApplyVodCoverUrls(event.GetData())
end sub
sub ApplyVodCoverUrls(urls as Dynamic)
    if m.vodCoverPoster = invalid then return
    if urls <> invalid and urls.Count() > 0
        m.vodCoverUrls = urls
        m.vodCoverIdx = 0
        print "[XuperCover] start uri="; SafeStr(urls[0]); " count="; urls.Count()
        m.vodCoverPoster.uri = SafeStr(urls[0])
    else
        m.vodCoverUrls = []
        m.vodCoverIdx = 0
        print "[XuperCover] empty urls fallback="; SafeStr(m.top.channelLogo)
        m.vodCoverPoster.uri = SafeStr(m.top.channelLogo)
    end if
end sub
function SameStringArray(a as Dynamic, b as Dynamic) as Boolean
    if a = invalid or b = invalid then return false
    if a.Count() <> b.Count() then return false
    for i = 0 to a.Count() - 1
        if SafeStr(a[i]) <> SafeStr(b[i]) then return false
    end for
    return true
end function
sub OnVodCoverStatus(event as Object)
    st = SafeStr(event.GetData())
    print "[XuperCover] status="; st; " uri="; SafeStr(m.vodCoverPoster.uri)
    if st <> "failed" then return
    if m.vodCoverUrls <> invalid and m.vodCoverUrls.Count() > 0
        nextIdx = m.vodCoverIdx + 1
        if nextIdx < m.vodCoverUrls.Count()
            m.vodCoverIdx = nextIdx
            u = SafeStr(m.vodCoverUrls[nextIdx])
            print "[XuperCover] fallback idx="; nextIdx; " uri="; u
            m.vodCoverPoster.uri = u
            return
        end if
    end if
    logoFallback = SafeStr(m.top.channelLogo).Trim()
    if logoFallback <> "" and logoFallback <> SafeStr(m.vodCoverPoster.uri)
        print "[XuperCover] fallback channelLogo="; logoFallback
        m.vodCoverPoster.uri = logoFallback
    end if
end sub
sub OnVodContentSet(event as Object)
    contentId = event.GetData()
    if contentId = "" then return
    ClosePlayerMenu()
    m.vodGen = m.vodGen + 1
    SetVodPlaybackState("PLAYBACK_LOADING")
    ClearPlaybackError()
    m.acceptLiveVideoEvents = false
    if m.video <> invalid
        m.video.control = "stop"
        m.video.content = invalid
    end if
    m.osdMode = "vod"
    m.pendingVodSeek = 0
    m.lastSavedProgSec = 0
    m.prevVodVariantIdx = -1
    m.prevVodSeekSec = 0
    m.manualVariantSwitch = false
    m.isQualitySwitchSeek = false
    m.preserveSubsOnPlay = false
    m.subOffset = 0.0
    m.autoAudioPicked = false
    m.manualAudioSet = false
    m.nativeSubTrack = ""
    m.top.detectedVideoCodec = ""
    m.liveOsd.visible = false
    m.spinner.visible = true
    m.osdTitle.text    = m.top.channelName
    catTxt = SafeStr(m.top.channelCategory).Trim()
    if catTxt = "" then catTxt = "VOD"
    m.osdCategory.text = UCase(catTxt)
    m.osdProgram.text  = catTxt
    m.osdChNumber.text = ""
    logoUri = SafeStr(m.top.channelLogo)
    m.osdLogo.uri      = logoUri
    if not SameStringArray(m.vodCoverUrls, m.top.vodPosterUrls)
        ApplyVodCoverUrls(m.top.vodPosterUrls)
    end if
    m.vodDuration = 0
    savedProg = VodProg_Load(SafeStr(m.top.vodContentId))
    if savedProg <> invalid and savedProg.p >= 10
        m.pendingVodSeek = savedProg.p
        if savedProg.d > 60 then m.vodDuration = savedProg.d
        FlashAV("Reanudando en " + VodProg_FormatTime(savedProg.p))
    end if
    m.vodTotalBytes = 0&
    m.tsBaseSec = 0
    m.tsSeekGen = 0
    m.tsProxyUrl = ""
    m.tsNeedsBaseDetect = false
    m.isTsSeekRestart = false
    CancelPendingSeek()
    m.liveBadge.visible = false
    m.liveBadgeLbl.visible = false
    m.directoBadge.visible = false
    m.directoLbl.visible = false
    m.progressFill.width = 0
    m.progressFill.visible = true
    if m.progressKnob <> invalid
        m.progressKnob.translation = [420, 935]
        m.progressKnob.visible = false
    end if
    if m.progressKnobHalo <> invalid
        m.progressKnobHalo.translation = [416, 931]
        m.progressKnobHalo.visible = false
    end if
    if m.vodElapsedLbl <> invalid then m.vodElapsedLbl.text = "0:00"
    if m.vodTotalLbl <> invalid then m.vodTotalLbl.text = "--:--"
    m.uiPaused = false
    backHint = m.top.FindNode("backHint")
    if backHint <> invalid then backHint.text = "OK Menú   ·   « Retroceder  ·  Adelantar »   ·   Play/Pausa   ·   Atrás Salir"
    m.vodUrls           = invalid
    m.vodUrlHeaders     = invalid
    m.slbDataVod        = invalid
    m.vodLicense        = invalid
    m.bridgeUsed        = false
    m.playingBridge     = false
    m.bestBridgeVariant = invalid
    m.vodTargetAudioIdx = -1
    m.tsAudioTracks     = invalid
    m.tsActiveAudioIdx  = 0
    m.vodDirectUrl      = ""
    m.vodDirectHeaders  = invalid
    StopTsProxy()
    StopVodDurTask()
    if m.bridgeTask <> invalid then m.bridgeTask.control = "STOP"
    columnId = m.top.columnId
    if columnId = invalid then columnId = 87026
    seriesContentId = SafeStr(m.top.vodSeriesContentId)   ' "" = película; <serie> = episodio
    op = "playVod"
    args = { contentId: contentId, columnId: columnId }
    if IsValidStr(seriesContentId)
        op = "playVodEp"
        args.seriesContentId = seriesContentId
    end if
    cachedSlb = GetCachedSlb()
    if cachedSlb <> invalid
        m.slbDataVod = cachedSlb
    else
        slb = Api_OpTask("slbInfo", {})
        if slb = invalid
            m.top.state = "error"
            return
        end if
        slb.generation = m.vodGen
        if m.slbTask <> invalid then m.slbTask.control = "STOP"
        m.slbTask = slb
        m.slbTask.ObserveField("rawResp", "OnVodSlbResp")
        m.slbTask.ObserveField("error",   "OnVodStreamError")
        m.slbTask.control = "RUN"
    end if
    lic = Api_OpTask(op, args)
    if lic = invalid
        m.top.state = "error"
        return
    end if
    lic.generation = m.vodGen
    if m.licTask <> invalid then m.licTask.control = "STOP"
    m.licTask = lic
    m.licTask.ObserveField("rawResp", "OnVodLicResp")
    m.licTask.ObserveField("error",   "OnVodStreamError")
    m.licTask.control = "RUN"
end sub
function GetCachedSlb() as Dynamic
    if m.slbCacheData = invalid then return invalid
    nowSec = CreateObject("roDateTime").AsSeconds()
    if nowSec - m.slbCacheAt > 300
        m.slbCacheData = invalid
        return invalid
    end if
    return m.slbCacheData
end function
sub SaveCachedSlb(data as Object)
    if data = invalid or data.cdn_list = invalid then return
    m.slbCacheData = data
    m.slbCacheAt = CreateObject("roDateTime").AsSeconds()
end sub
sub OnVodSlbResp(event as Object)
    src = event.GetRoSGNode()
    if src = invalid or src.generation <> m.vodGen then return
    data = Api_ParseOp(event.GetData())
    if data = invalid or data.cdn_list = invalid
        m.slbCacheData = invalid
        m.top.state = "error"
        return
    end if
    SaveCachedSlb(data)
    m.slbDataVod = data
    TryStartVod()
end sub
sub OnVodLicResp(event as Object)
    src = event.GetRoSGNode()
    if src = invalid or src.generation <> m.vodGen then return
    lic = ExtractVodLicense(Api_ParseOp(event.GetData()))
    if lic = invalid
        m.top.state = "error"
        return
    end if
    m.vodVariants  = lic.variants
    m.vodLicense   = lic.variants
    m.vodSubs      = lic.subs        ' [{lang, url}] subtítulos .srt externos
    if lic.duration <> invalid and lic.duration > 60 then m.vodDuration = lic.duration
    TryStartVod()
end sub
function ExtractVodLicense(data as Object) as Dynamic
    if data = invalid or data.episodeList = invalid or data.episodeList.Count() = 0 then return invalid
    ep = data.episodeList[0]
    if ep.totalMovieList = invalid or ep.totalMovieList.Count() = 0 then return invalid
    subs = []
    if ep.subtitleList <> invalid
        for each s in ep.subtitleList
            if s <> invalid and s.file <> invalid and s.file.Count() > 0
                subUrl = SafeStr(s.file[0].url).Trim()
                if subUrl <> ""
                    subs.Push({ lang: SafeStr(s.language), url: subUrl })
                end if
            end if
        end for
    end if
    variants = []
    seen = {}
    duration = 0
    for each tm in ep.totalMovieList
        if tm.movieList <> invalid
            for each mv in tm.movieList
                mediaCode = SafeStr(mv.contentId)
                license = ""
                if mv.licenseList <> invalid and mv.licenseList.Count() > 0
                    license = SafeStr(mv.licenseList[0].license)
                end if
                if mediaCode <> "" and license <> "" and seen[mediaCode] = invalid
                    seen[mediaCode] = true
                    codec = Hardware_CodecFromMetadata(mv)
                    if codec = "" then codec = Hardware_CodecFromMetadata(tm)
                    if codec = "" then codec = Hardware_CodecFromMetadata(ep)
                    itemDuration = VodDurationOf(mv, ep)
                    if duration = 0 and itemDuration > 0 then duration = itemDuration
                    rawEnc = LCase(SafeStr(mv.encodeFormat))
                    vfmt = LCase(SafeStr(mv.videoFormat))
                    audioInfo = VodFirstStr(mv, tm, ep, ["audioInfo", "audio", "language", "lang"])
                    qText = VodFirstStr(mv, tm, ep, ["quality", "resolution", "videoResolution", "definition", "clarity", "clarityName", "videoDefinition"])
                    variants.Push({
                        mediaCode: mediaCode,
                        license: license,
                        codec: codec,
                        rawEncode: rawEnc,
                        videoFormat: vfmt,
                        audioInfo: audioInfo,
                        quality: qText,
                        height: VodTrackHeight(mv, tm, qText),
                        bitrateKbps: VodTrackBitrate(mv),
                        frameRate: VodTrackNumber(mv, ["frameRate", "fps", "videoFps"]),
                        duration: itemDuration
                    })
                end if
            end for
        end if
    end for
    if variants.Count() = 0 then return invalid
    return { variants: variants, subs: subs, duration: duration }
end function
function VodFirstStr(mv as Object, tm as Object, ep as Object, keys as Object) as String
    for each src in [mv, tm, ep]
        if src <> invalid
            for each k in keys
                v = SafeStr(src[k]).Trim()
                if v <> "" then return v
            end for
        end if
    end for
    return ""
end function
function VodTrackNumber(src as Object, keys as Object) as Float
    if src = invalid then return 0.0
    for each k in keys
        s = SafeStr(src[k]).Trim()
        if s <> ""
            n = Val(s)
            if n > 0 then return n
        end if
    end for
    return 0.0
end function
function VodTrackBitrate(mv as Object) as Float
    if mv = invalid then return 0.0
    for each k in ["videoBitrate", "videoBitRate", "bitrate", "bitRate", "rate"]
        s = SafeStr(mv[k]).Trim()
        if s <> ""
            n = Val(s)
            if n > 0
                l = LCase(s)
                if Instr(1, l, "mbps") > 0 or Right(l, 1) = "m" then return n * 1000.0
                if n > 10000 then return n / 1000.0
                return n
            end if
        end if
    end for
    return 0.0
end function
function VodTrackHeight(mv as Object, tm as Object, qText as String) as Integer
    h = Int(VodTrackNumber(mv, ["videoHeight", "height", "pixelHeight"]))
    if h > 0 then return h
    h = Int(VodTrackNumber(tm, ["videoHeight", "height", "pixelHeight"]))
    if h > 0 then return h
    q = LCase(qText)
    if Instr(1, q, "2160") > 0 or Instr(1, q, "4k") > 0 or Instr(1, q, "uhd") > 0 then return 2160
    if Instr(1, q, "1440") > 0 or Instr(1, q, "2k") > 0 then return 1440
    if Instr(1, q, "1080") > 0 or Instr(1, q, "fhd") > 0 then return 1080
    if Instr(1, q, "720") > 0 or Instr(1, q, "hd") > 0 then return 720
    if Instr(1, q, "540") > 0 then return 540
    if Instr(1, q, "480") > 0 or Instr(1, q, "sd") > 0 then return 480
    if Instr(1, q, "360") > 0 then return 360
    return 0
end function
function VodDurationOf(mv as Object, ep as Object) as Integer
    for each src in [mv, ep]
        if src <> invalid
            for each k in ["duration", "timeLen", "totalTime", "time", "playTime", "length"]
                v = src[k]
                if v <> invalid
                    s = SafeStr(v).Trim()
                    if s <> ""
                        if Instr(1, s, ":") > 0
                            parts = s.Split(":")
                            if parts.Count() = 3
                                secs = Int(Val(parts[0])) * 3600 + Int(Val(parts[1])) * 60 + Int(Val(parts[2]))
                                if secs > 0 then return secs
                            else if parts.Count() = 2
                                secs = Int(Val(parts[0])) * 60 + Int(Val(parts[1]))
                                if secs > 0 then return secs
                            end if
                        end if
                        n = Val(s)
                        if n > 100000 then n = n / 1000
                        ni = Int(n)
                        if ni > 0 then return ni
                    end if
                end if
            end for
        end if
    end for
    return 0
end function
function VodCollectCdns(slbData as Object) as Object
    out = []
    seen = {}
    if slbData = invalid or slbData.cdn_list = invalid then return out
    for pass = 0 to 2
        for each entry in slbData.cdn_list
            if entry <> invalid and SafeStr(entry.tag) = "vod" and entry.url_list <> invalid and entry.url_list.Count() > 0
                authUrl = ""
                for each ul in entry.url_list
                    u = SafeStr(ul.url).Trim()
                    if u <> ""
                        isFree = (LCase(SafeStr(ul.tag)) = "free" or Instr(1, u, "tag=free") > 0)
                        isCfl  = (LCase(SafeStr(ul.sign_type)) = "cfl" or Instr(1, u, "sign_type=cfl") > 0)
                        if pass = 0 and isFree and isCfl
                            authUrl = u : exit for
                        else if pass = 1 and isFree
                            authUrl = u : exit for
                        else if pass = 2 and authUrl = ""
                            authUrl = u
                        end if
                    end if
                end for
                if authUrl <> ""
                    for each rawAddr in [SafeStr(entry.main_addr), SafeStr(entry.spared_addr)]
                        h = HostOf(rawAddr)
                        if h <> "" and seen[h] = invalid
                            seen[h] = true
                            out.Push({ host: h, auth: authUrl })
                        end if
                    end for
                end if
            end if
        end for
        if out.Count() > 0 and pass < 2 then exit for
    end for
    return out
end function
function AudioTokenPenalty(tok as String) as Integer
    t = LCase(tok).Trim()
    if t = "" then return 1000
    if Instr(1, t, "latino") > 0 or Instr(1, t, "latam") > 0 or Instr(1, t, "419") > 0 or Instr(1, t, "america") > 0 or t = "es-mx" or t = "es-la" or t = "es-419" then return 0
    if Instr(1, t, "castellano") > 0 or Instr(1, t, "espana") > 0 or Instr(1, t, "españa") > 0 or Instr(1, t, "es-es") > 0 then return 200
    if t = "es" or t = "spa" or t = "esp" or t = "esl" or Left(t, 3) = "es-" or Left(t, 3) = "spa" or Instr(1, t, "espa") > 0 or Instr(1, t, "spanish") > 0 or Instr(1, t, "espanol") > 0 then return 50
    if t = "en" or t = "eng" or Left(t, 3) = "en-" or Instr(1, t, "english") > 0 or Instr(1, t, "ingles") > 0 or Instr(1, t, "inglés") > 0 then return 800
    if t = "pt" or t = "por" or Left(t, 3) = "pt-" or Instr(1, t, "portug") > 0 or Instr(1, t, "brasil") > 0 or Instr(1, t, "brazil") > 0 then return 3000
    return 1000
end function
function VodVariantAudioTokens() as Object
    out = []
    if m.osdMode <> "vod" or m.vodVariants = invalid then return out
    if m.vodVariantIdx = invalid or m.vodVariantIdx < 0 or m.vodVariantIdx >= m.vodVariants.Count() then return out
    a = SafeStr(m.vodVariants[m.vodVariantIdx].audioInfo).Trim()
    if a = "" then return out
    norm = a.Replace("/", ",").Replace("|", ",").Replace(";", ",")
    for each tk in norm.Split(",")
        trimmed = tk.Trim()
        if trimmed <> "" then out.Push(trimmed)
    end for
    return out
end function
function VodAudioPenalty(audioText as String) as Integer
    a = LCase(audioText).Trim()
    if a = "" then return 0
    norm = a.Replace("/", ",").Replace("|", ",").Replace(";", ",")
    tokens = norm.Split(",")
    best = 9999
    for each tk in tokens
        p = AudioTokenPenalty(tk)
        if p < best then best = p
    end for
    if best = 9999 then return AudioTokenPenalty(a)
    return best
end function
function VodVariantScore(v as Object, hw as Object, containerPenalty as Integer) as Integer
    score = containerPenalty
    codecName = SafeStr(v.codec)
    rawEnc = SafeStr(v.rawEncode)
    supported = Hardware_CodecSupported(hw, codecName)
    hevcOk = (hw <> invalid and hw.hevc = true)
    bridgeReady = (PcBridge_LoadHost() <> "")
    if supported = false
        if (Instr(1, codecName, "HEVC") > 0 or Instr(1, codecName, "H.265") > 0) and bridgeReady
            score = score + 300
        else
            score = score + 20000
        end if
    else if Instr(1, codecName, "H.264") > 0 or Instr(1, codecName, "AVC") > 0
        score = score + 0
    else if Instr(1, codecName, "HEVC") > 0 or Instr(1, codecName, "H.265") > 0
        if hevcOk
            score = score + 80
        else if bridgeReady
            score = score + 300
        else
            score = score + 20000
        end if
    else
        score = score + 160
    end if
    if Instr(1, rawEnc, "av1") > 0 or Instr(1, rawEnc, "vp9") > 0 or Instr(1, rawEnc, "10bit") > 0 or Instr(1, rawEnc, "hdr") > 0
        score = score + 500
    end if
    score = score + VodAudioPenalty(SafeStr(v.audioInfo))
    h = 0
    if v.height <> invalid then h = v.height
    if hevcOk
        if h >= 2000 then score = score + 0 else if h >= 1000 then score = score + 120 else if h >= 700 then score = score + 240 else if h > 0 then score = score + 360
    else
        if h >= 1000 and h < 2000
            score = score + 0
        else if h >= 700 and h < 1000
            score = score + 150
        else if h > 0 and h < 700
            score = score + 300
        else if h >= 2000
            score = score + 800
        end if
    end if
    if v.frameRate <> invalid and v.frameRate > 30 then score = score + 300
    if v.bitrateKbps <> invalid and v.bitrateKbps > 9000 then score = score + 250
    return score
end function
sub TryStartVod()
    if m.slbDataVod = invalid or m.vodLicense = invalid then return
    k = v4a21()
    if k = invalid
        m.top.state = "error"
        return
    end if
    cdns = VodCollectCdns(m.slbDataVod)
    if cdns.Count() = 0
        m.slbCacheData = invalid
        m.top.state = "error"
        return
    end if
    playable = []
    for each variant in m.vodVariants
        exts = [{ ext: "ts", pen: 150 }]
        if SafeStr(variant.videoFormat) = "mp4"
            exts = [{ ext: "mp4", pen: 0 }, { ext: "ts", pen: 500 }]
        end if
        for each spec in exts
            urls = []
            urlHeaders = []
            format = ""
            for each proto in ["http://", "https://"]
                for each cdn in cdns
                    baseTpl = SafeStr(k.vodUrl)
                    if proto = "https://" then baseTpl = baseTpl.Replace("http://", "https://")
                    if spec.ext = "mp4" then baseTpl = baseTpl.Replace("_media.ts", "_media.mp4")
                    url = v4a28(baseTpl, { host: cdn.host, code: variant.mediaCode })
                    if format = "" then format = StreamFormatForUrl(url)
                    urls.Push(url)
                    urlHeaders.Push(StreamHeaders(k, cdn.auth, variant.license))
                end for
            end for
            if format <> "" and urls.Count() > 0
                score = VodVariantScore(variant, m.hardwareInfo, spec.pen)
                entry = {
                    mediaCode: variant.mediaCode,
                    codec: variant.codec,
                    duration: variant.duration,
                    audioInfo: variant.audioInfo,
                    quality: variant.quality,
                    height: variant.height,
                    rawEncode: variant.rawEncode,
                    urls: urls,
                    urlHeaders: urlHeaders,
                    headers: urlHeaders[0],
                    format: format,
                    score: score
                }
                playable.Push(entry)
                print "[XuperVOD] variant code="; variant.mediaCode; " codec="; variant.codec; " fmt="; format; " audio="; variant.audioInfo; " q="; variant.quality; " score="; score
            end if
        end for
    end for
    if playable.Count() = 0
        print "[XuperVOD] No playable variants found"
        m.top.state = "error"
        return
    end if
    ' Ordenar ascendente por score (menor = mas compatible y mejor pista)
    n = playable.Count()
    for i = 0 to n - 2
        for j = i + 1 to n - 1
            if playable[j].score < playable[i].score
                tmp = playable[i]
                playable[i] = playable[j]
                playable[j] = tmp
            end if
        end for
    end for
    m.vodVariants = playable
    m.vodVariantIdx = 0
    m.vodUrlIdx = 0
    m.bestBridgeVariant = playable[0]
    hevcOk = (m.hardwareInfo <> invalid and m.hardwareInfo.hevc = true)
    bestSupported = Hardware_CodecSupported(m.hardwareInfo, SafeStr(playable[0].codec))
    if not hevcOk and (playable[0].score >= 20000 or not bestSupported) and PcBridge_LoadHost() <> ""
        print "[XuperBridge] Sin pista H.264 nativa; usando Puente PC"
        TryStartVodViaBridge(playable[0])
        return
    end if
    PlayVodUrl()
end sub
sub TryStartVodViaBridge(variant as Object)
    host = PcBridge_LoadHost()
    if host = "" or variant = invalid
        SetVodPlaybackState("PLAYBACK_FAILED")
        m.top.state = "nocodec"
        return
    end if
    m.bridgeUsed = true
    m.playingVod = false
    m.playingBridge = false
    m.spinner.visible = true
    SetVodPlaybackState("PLAYBACK_LOADING")
    FlashAV("Conectando con Puente PC (" + host + ")...")
    if m.bridgeTask <> invalid then m.bridgeTask.control = "STOP"
    seekStart = 0
    if m.pendingVodSeek <> invalid and m.pendingVodSeek > 0
        seekStart = m.pendingVodSeek
        m.pendingVodSeek = 0
    end if
    t = CreateObject("roSGNode", "BridgeTask")
    t.generation = m.vodGen
    t.action = "session"
    t.bridgeHost = host
    t.payload = {
        urls: variant.urls,
        headerList: variant.urlHeaders,
        headers: variant.headers,
        title: SafeStr(m.top.channelName),
        audioInfo: SafeStr(variant.audioInfo),
        startSec: seekStart
    }
    t.ObserveField("result", "OnBridgeSessionResult")
    m.bridgeTask = t
    t.control = "RUN"
end sub
sub OnBridgeSessionResult(event as Object)
    res = event.GetData()
    if res = invalid or res.generation <> m.vodGen then return
    if res.ok = true and SafeStr(res.playUrl) <> ""
        m.spinner.visible = false
        m.playingBridge = true
        enc = SafeStr(res.encoder)
        if enc = "" then enc = "H.264"
        FlashAV("Puente PC activo (" + enc + ")")
        print "[XuperBridge] Playing HLS "; res.playUrl; " enc="; enc
        PlayUrl(SafeStr(res.playUrl), invalid, false, "hls")
        return
    end if
    print "[XuperBridge] Error: "; SafeStr(res.error)
    m.spinner.visible = false
    m.playingBridge = false
    SetVodPlaybackState("PLAYBACK_FAILED")
    m.top.lastErrorCode = -1005
    m.top.lastErrorMessage = "Puente PC no disponible (" + SafeStr(res.error) + ")"
    m.top.state = "nocodec"
end sub
sub StopPcBridge()
    host = PcBridge_LoadHost()
    if host = "" then return
    t = CreateObject("roSGNode", "BridgeTask")
    t.action = "stop"
    t.bridgeHost = host
    m.bridgeStopTask = t
    t.control = "RUN"
end sub
function StreamFormatForUrl(url as String) as String
    path = LCase(url)
    queryPos = Instr(1, path, "?")
    if queryPos > 0 then path = Left(path, queryPos - 1)
    if Right(path, 5) = ".m3u8" then return "hls"
    if Right(path, 4) = ".mpd" then return "dash"
    if Right(path, 4) = ".mp4" or Right(path, 4) = ".m4v" then return "mp4"
    if Right(path, 4) = ".mkv" then return "mkv"
    if Right(path, 3) = ".ts" then return "ts"
    if Right(path, 4) = ".ism" then return "smooth"
    return "hls"
end function
sub PlayVodUrl()
    if m.vodVariants = invalid or m.vodVariantIdx < 0 or m.vodVariantIdx >= m.vodVariants.Count()
        m.top.state = "error"
        return
    end if
    variant = m.vodVariants[m.vodVariantIdx]
    m.vodUrls = variant.urls
    m.vodUrlHeaders = variant.urlHeaders
    m.vodHeaders = variant.headers
    if variant.duration <> invalid and variant.duration > 0 then m.vodDuration = variant.duration
    if SafeStr(variant.codec) <> "" then m.top.detectedVideoCodec = SafeStr(variant.codec)
    if m.probeTask <> invalid then m.probeTask.control = "STOP"
    m.vodProbeAttempt = m.vodProbeAttempt + 1
    m.probeTask = createObject("roSGNode", "ProbeTask")
    m.probeTask.generation = m.vodGen
    m.probeTask.attempt = m.vodProbeAttempt
    m.probeTask.ObserveField("okUrl", "OnVodHostPicked")
    m.probeTask.urls       = m.vodUrls
    m.probeTask.headers    = m.vodHeaders
    m.probeTask.headerList = m.vodUrlHeaders
    m.probeTask.control = "RUN"
end sub
sub OnVodHostPicked(event as Object)
    src = event.GetRoSGNode()
    if src = invalid or src.generation <> m.vodGen or src.attempt <> m.vodProbeAttempt then return
    url = SafeStr(event.GetData())
    if url = ""
        m.top.state = "error"
        return
    end if
    m.vodUrlIdx = 0
    for i = 0 to m.vodUrls.Count() - 1
        if m.vodUrls[i] = url then m.vodUrlIdx = i
    end for
    h = m.vodHeaders
    if m.vodUrlHeaders <> invalid and m.vodUrlIdx < m.vodUrlHeaders.Count() and m.vodUrlHeaders[m.vodUrlIdx] <> invalid
        h = m.vodUrlHeaders[m.vodUrlIdx]
    end if
    m.spinner.visible = false
    m.playingVod = true
    LaunchVodStream(url, h, m.vodVariants[m.vodVariantIdx].format)
end sub
sub PlayVodUrlAt(idx as Integer)
    if m.vodUrls = invalid or idx < 0 or idx >= m.vodUrls.Count()
        m.top.state = "error"
        return
    end if
    h = m.vodHeaders
    if m.vodUrlHeaders <> invalid and idx < m.vodUrlHeaders.Count() and m.vodUrlHeaders[idx] <> invalid
        h = m.vodUrlHeaders[idx]
    end if
    m.playingVod = true
    LaunchVodStream(m.vodUrls[idx], h, m.vodVariants[m.vodVariantIdx].format)
end sub
sub LaunchVodStream(url as String, headers as Dynamic, fmt as String)
    m.vodDirectUrl = url
    m.vodDirectHeaders = headers
    m.tsAudioTracks = invalid
    useProxy = false
    if fmt = "ts" and Left(LCase(url), 7) = "http://"
        useProxy = true
    end if
    if useProxy
        audStr = ""
        if m.vodVariants <> invalid and m.vodVariantIdx >= 0 and m.vodVariantIdx < m.vodVariants.Count()
            audStr = SafeStr(m.vodVariants[m.vodVariantIdx].audioInfo)
        end if
        StartTsAudioProxy(url, headers, audStr, m.vodTargetAudioIdx)
    else
        StopTsProxy()
        PlayUrl(url, headers, false, fmt)
    end if
    if fmt = "ts" and (m.vodDuration = invalid or m.vodDuration <= 60)
        StartVodDurTask(url, headers)
    end if
end sub
sub StartVodDurTask(url as String, headers as Dynamic)
    StopVodDurTask()
    dt = CreateObject("roSGNode", "VodDurTask")
    if dt = invalid then return
    dt.generation = m.vodGen
    dt.url = url
    dt.headers = headers
    dt.ObserveField("duration", "OnVodDurDone")
    m.vodDurTask = dt
    dt.control = "RUN"
end sub
sub StopVodDurTask()
    if m.vodDurTask <> invalid
        m.vodDurTask.UnobserveField("duration")
        m.vodDurTask.control = "STOP"
        m.vodDurTask = invalid
    end if
end sub
sub OnVodDurDone(event as Object)
    src = event.GetRoSGNode()
    if src = invalid or src.generation <> m.vodGen then return
    tbStr = SafeStr(src.totalBytesStr).Trim()
    if tbStr <> ""
        tb = ParseBytesLong(tbStr)
        if tb > 0& then m.vodTotalBytes = tb
    end if
    dur = event.GetData()
    if dur <> invalid and dur > 60
        m.vodDuration = dur
        if m.osdMode = "vod"
            UpdateVodOsdMeta()
            UpdateVodProgress(CurPos())
        end if
    end if
    TryApplyPendingTsSeek()
end sub
sub OnTsProxyContentLength(event as Object)
    src = event.GetRoSGNode()
    if src = invalid or src.generation <> m.vodGen then return
    clStr = SafeStr(event.GetData()).Trim()
    if clStr <> "" and m.vodTotalBytes <= 0&
        cl = ParseBytesLong(clStr)
        if cl > 0& then m.vodTotalBytes = cl
    end if
    TryApplyPendingTsSeek()
end sub
function TryApplyPendingTsSeek() as Boolean
    if m.tsProxyUrl = "" then return false
    if m.pendingVodSeek = invalid or m.pendingVodSeek <= 3 then return false
    if m.vodDuration = invalid or m.vodDuration <= 0 then return false
    if m.vodTotalBytes = invalid or m.vodTotalBytes <= 0& then return false
    targetSec = Int(m.pendingVodSeek)
    m.pendingVodSeek = 0
    startByte = ComputeTsByteForSec(targetSec, m.vodDuration, m.vodTotalBytes)
    m.tsSeekGen = m.tsSeekGen + 1
    m.tsBaseSec = targetSec
    m.tsNeedsBaseDetect = true
    m.isTsSeekRestart = true
    m.isQualitySwitchSeek = true
    print "[XuperResume] TS byte seek target="; targetSec; " dur="; m.vodDuration; " byte="; startByte
    PlayUrl(m.tsProxyUrl + "?sb=" + startByte.ToStr().Trim() + "&g=" + m.tsSeekGen.ToStr(), invalid, false, "ts")
    return true
end function
sub StartTsAudioProxy(url as String, headers as Dynamic, audioInfo as String, targetIdx as Integer)
    StopTsProxy()
    t = CreateObject("roSGNode", "TsAudioProxy")
    if t = invalid
        PlayUrl(url, headers, false, "ts")
        return
    end if
    t.generation = m.vodGen
    t.srcUrl = url
    t.headers = headers
    t.audioInfo = audioInfo
    t.targetAudioIdx = targetIdx
    t.probeMeta = (m.pendingVodSeek <> invalid and m.pendingVodSeek > 3)
    t.ObserveField("ready", "OnTsProxyReady")
    t.ObserveField("error", "OnTsProxyError")
    t.ObserveField("detectedTracksJson", "OnTsProxyTracks")
    t.ObserveField("contentLengthStr", "OnTsProxyContentLength")
    t.ObserveField("landedPtsSec", "OnTsLandedPts")
    m.tsProxyTask = t
    t.control = "RUN"
end sub
sub StopTsProxy()
    m.tsProxyUrl = ""
    if m.tsProxyTask <> invalid
        m.tsProxyTask.UnobserveField("ready")
        m.tsProxyTask.UnobserveField("error")
        m.tsProxyTask.UnobserveField("detectedTracksJson")
        m.tsProxyTask.UnobserveField("contentLengthStr")
        m.tsProxyTask.UnobserveField("landedPtsSec")
        m.tsProxyTask.stopReq = true
        m.tsProxyTask.control = "STOP"
        m.tsProxyTask = invalid
    end if
end sub
sub OnTsLandedPts(event as Object)
    src = event.GetRoSGNode()
    if src = invalid or src.generation <> m.vodGen then return
    sec = event.GetData()
    if sec <> invalid and sec >= 0 and m.tsNeedsBaseDetect = true
        m.tsBaseSec = sec
        print "[XuperSeek] exact PTS baseSec="; m.tsBaseSec
        if m.osd.visible and m.seekTimer = invalid
            UpdateVodProgress(CurPos())
        end if
    end if
end sub
sub OnTsProxyReady(event as Object)
    src = event.GetRoSGNode()
    if src = invalid or src.generation <> m.vodGen or event.GetData() <> true then return
    pUrl = SafeStr(src.proxyUrl)
    if pUrl <> ""
        m.tsProxyUrl = pUrl
        clNow = SafeStr(src.contentLengthStr).Trim()
        if clNow <> "" and m.vodTotalBytes <= 0&
            clVal = ParseBytesLong(clNow)
            if clVal > 0& then m.vodTotalBytes = clVal
        end if
        if TryApplyPendingTsSeek() then return
        print "[XuperTsProxy] Play "; pUrl
        PlayUrl(pUrl, invalid, false, "ts")
    end if
end sub
sub OnTsProxyError(event as Object)
    src = event.GetRoSGNode()
    if src = invalid or src.generation <> m.vodGen then return
    print "[XuperTsProxy] Fallback directo error="; SafeStr(event.GetData())
    StopTsProxy()
    if SafeStr(m.vodDirectUrl) <> "" then PlayUrl(m.vodDirectUrl, m.vodDirectHeaders, false, "ts")
end sub
sub OnTsProxyTracks(event as Object)
    src = event.GetRoSGNode()
    if src = invalid or src.generation <> m.vodGen then return
    raw = SafeStr(event.GetData())
    if raw <> ""
        parsed = ParseJson(raw)
        if type(parsed) = "roArray" then m.tsAudioTracks = parsed
    end if
    selIdx = src.selectedAudioIdx
    if selIdx <> invalid and selIdx >= 0 then m.tsActiveAudioIdx = selIdx
    if m.menuOpen then RenderPlayerMenu()
end sub
function TryNextVodVariant(reason as String) as Boolean
    nextIdx = m.vodVariantIdx + 1
    if m.vodVariants = invalid then return false
    if nextIdx < m.vodVariants.Count()
        m.vodVariantIdx = nextIdx
        m.vodUrlIdx = 0
        m.vodIgnoreTerminal = true
        m.playingVod = false
        SetVodPlaybackState("PLAYBACK_LOADING")
        m.spinner.visible = true
        if m.vodFallbackTimer <> invalid then m.vodFallbackTimer.control = "stop"
        m.vodFallbackTimer = CreateObject("roSGNode", "Timer")
        m.vodFallbackTimer.duration = 0.25
        m.vodFallbackTimer.repeat = false
        m.vodFallbackTimer.ObserveField("fire", "OnVodFallbackTimer")
        m.vodFallbackTimer.control = "start"
        return true
    end if
    if not m.bridgeUsed and m.bestBridgeVariant <> invalid and PcBridge_LoadHost() <> ""
        print "[XuperBridge] Pistas directas fallaron ("; reason; "); intentando Puente PC"
        TryStartVodViaBridge(m.bestBridgeVariant)
        return true
    end if
    return false
end function
sub OnVodFallbackTimer(event as Object)
    if m.vodFallbackTimer <> invalid then m.vodFallbackTimer.control = "stop"
    m.vodFallbackTimer = invalid
    PlayVodUrl()
end sub
function SingleLangName(code as String) as String
    c = LCase(code).Trim()
    if Instr(1, c, "latino") > 0 or Instr(1, c, "latam") > 0 or c = "419" then return "Español Latino"
    if Instr(1, c, "castellano") > 0 then return "Español (Cast.)"
    if c = "es" or c = "spa" or c = "esp" or Instr(1, c, "espa") > 0 or Instr(1, c, "spanish") > 0 then return "Español"
    if c = "en" or c = "eng" or Instr(1, c, "english") > 0 then return "English"
    if c = "pt" or c = "por" or Instr(1, c, "portug") > 0 or Instr(1, c, "brasil") > 0 then return "Português"
    if c = "fr" or c = "fra" or c = "fre" then return "Français"
    if c = "ja" or c = "jpn" then return "Japonés"
    if c = "" then return "Idioma"
    return UCase(c)
end function
function LangName(code as String) as String
    s = SafeStr(code).Trim()
    if s = "" then return "Idioma"
    if Instr(1, s, ",") = 0 then return SingleLangName(s)
    parts = s.Split(",")
    out = ""
    seen = {}
    for each p in parts
        lbl = SingleLangName(p)
        if lbl <> "" and seen[lbl] = invalid
            seen[lbl] = true
            if out <> "" then out = out + " · "
            out = out + lbl
        end if
    end for
    if out = "" then return UCase(s)
    return out
end function
sub OnChannelCodeSet(event as Object)
    channelCode = event.GetData()
    if channelCode = "" then return
    ClosePlayerMenu()
    CancelPendingSeek()
    m.tsBaseSec = 0
    m.tsProxyUrl = ""
    m.vodTotalBytes = 0&
    m.tsNeedsBaseDetect = false
    m.pendingVodSeek = 0
    m.preserveSubsOnPlay = false
    m.autoAudioPicked = false
    m.manualAudioSet = false
    m.nativeSubTrack = ""
    m.liveGen = m.top.requestGeneration
    m.vodGen = m.vodGen + 1
    if m.probeTask <> invalid
        m.probeTask.control = "STOP"
        m.probeTask = invalid
    end if
    if m.vodFallbackTimer <> invalid
        m.vodFallbackTimer.control = "stop"
        m.vodFallbackTimer = invalid
    end if
    m.acceptLiveVideoEvents = false
    StopTsProxy()
    m.video.control = "stop"
    m.video.content = invalid
    m.playGeneration = m.playGeneration + 1
    m.playStartedAt = CreateObject("roDateTime").AsSeconds()
    m.osdMode = "live"
    m.top.detectedVideoCodec = ""
    m.osd.visible = false
    m.spinner.visible = true
    backHint = m.top.FindNode("backHint")
    if backHint <> invalid then backHint.text = "OK Menú   ·   Atrás salir"
    m.liveOsdTitle.text = m.top.channelName
    m.liveOsdCategory.text = ""
    m.liveOsdCategory.visible = false
    m.liveOsdLogo.uri = SafeStr(m.top.channelLogo)
    m.osdTitle.text    = m.top.channelName
    m.osdCategory.text = SafeStr(m.top.channelCategory)
    m.osdChNumber.text = "Canal " + SafeStr(m.top.channelNumber)
    m.osdLogo.uri       = SafeStr(m.top.channelLogo)
    m.liveBadge.visible = true
    m.liveBadgeLbl.visible = true
    m.directoBadge.visible = true
    m.directoLbl.visible = true
    m.progressFill.visible = true
    m.slbData  = invalid
    m.liveAddr = invalid
    m.liveChannelCode = channelCode
    columnId = m.top.columnId
    if columnId = invalid then columnId = 76182
    m.liveColumnId = columnId
    m.liveLicAttempt = 0
    cachedSlb = GetCachedSlb()
    if cachedSlb <> invalid
        m.slbData = cachedSlb
    else
        slb = Api_OpTask("slbInfo", {})
        if slb = invalid
            m.top.stateGeneration = m.liveGen
            m.top.state = "error"
            return
        end if
        slb.generation = m.liveGen
        if m.slbTask <> invalid then m.slbTask.control = "STOP"
        m.slbTask = slb
        m.slbTask.ObserveField("rawResp", "OnSlbResp")
        m.slbTask.ObserveField("error",   "OnStreamError")
        m.slbTask.control = "RUN"
    end if
    lic = Api_OpTask("startPlayLive", { channelCode: channelCode, columnId: columnId })
    if lic = invalid
        m.top.stateGeneration = m.liveGen
        m.top.state = "error"
        return
    end if
    lic.generation = m.liveGen
    if m.licTask <> invalid then m.licTask.control = "STOP"
    m.licTask = lic
    m.licTask.ObserveField("rawResp", "OnLicResp")
    m.licTask.ObserveField("error",   "OnStreamError")
    m.licTask.control = "RUN"
end sub
function RetryLiveLicenseFallback() as Boolean
    if m.liveLicAttempt >= 1 or SafeStr(m.liveChannelCode) = "" then return false
    if m.liveColumnId = 0 then return false
    m.liveLicAttempt = m.liveLicAttempt + 1
    lic = Api_OpTask("startPlayLive", { channelCode: m.liveChannelCode, columnId: 0 })
    if lic = invalid then return false
    lic.generation = m.liveGen
    if m.licTask <> invalid then m.licTask.control = "STOP"
    m.licTask = lic
    m.licTask.ObserveField("rawResp", "OnLicResp")
    m.licTask.ObserveField("error",   "OnStreamError")
    m.licTask.control = "RUN"
    return true
end function
function IsFormatError() as Boolean
    msg = LCase(SafeStr(m.video.errorMsg))
    if Instr(1, msg, "unsupported") > 0 then return true
    if Instr(1, msg, "format") > 0 then return true
    return false
end function
sub OnStreamError(event as Object)
    src = event.GetRoSGNode()
    if src = invalid then return
    if src.generation <> m.liveGen then return
    if m.licTask <> invalid and src.isSameNode(m.licTask) and RetryLiveLicenseFallback() then return
    m.spinner.visible = false
    m.top.stateGeneration = m.liveGen
    m.top.state = "error"
end sub
sub OnVodStreamError(event as Object)
    src = event.GetRoSGNode()
    if src = invalid or src.generation <> m.vodGen then return
    m.spinner.visible = false
    m.playingVod = false
    m.top.state = "error"
end sub
sub OnSlbResp(event as Object)
    src = event.GetRoSGNode()
    if src = invalid then return
    if src.generation <> m.liveGen then return
    data = Api_ParseOp(event.GetData())
    if data = invalid or data.cdn_list = invalid
        m.slbCacheData = invalid
        m.top.stateGeneration = m.liveGen
        m.top.state = "error"
        return
    end if
    SaveCachedSlb(data)
    m.slbData = data
    TryStartPlayback()
end sub
sub OnLicResp(event as Object)
    src = event.GetRoSGNode()
    if src = invalid then return
    if src.generation <> m.liveGen then return
    data = Api_ParseOp(event.GetData())
    if data = invalid or data.liveAddressList = invalid or data.liveAddressList.Count() = 0
        if RetryLiveLicenseFallback() then return
        m.top.stateGeneration = m.liveGen
        m.top.state = "error"
        return
    end if
    chosen = invalid
    for each la in data.liveAddressList
        if la <> invalid and IsValidStr(SafeStr(la.playCode)) and IsValidStr(SafeStr(la.license))
            chosen = la
            exit for
        end if
    end for
    if chosen = invalid then chosen = data.liveAddressList[0]
    m.liveAddr = chosen
    TryStartPlayback()
end sub
sub TryStartPlayback()
    if m.slbData = invalid or m.liveAddr = invalid then return
    reqs = BuildStreamRequests(m.slbData, m.liveAddr)
    m.spinner.visible = false
    if reqs = invalid or reqs.Count() = 0
        m.slbCacheData = invalid
        m.top.stateGeneration = m.liveGen
        m.top.state = "error"
        return
    end if
    fbUrls = []
    fbHeaders = []
    for i = 1 to reqs.Count() - 1
        fbUrls.Push(reqs[i].url)
        fbHeaders.Push(reqs[i].headers)
    end for
    m.liveBackupUrls = fbUrls
    m.liveBackupHeaders = fbHeaders
    StartLive(reqs[0].url, reqs[0].headers, fbUrls, fbHeaders)
end sub
sub StartLive(url as String, headers as Object, fbUrls = invalid as Dynamic, fbHeaders = invalid as Dynamic)
    m.lastDirectUrl = url
    m.streamHeaders = headers
    if m.proxyTask <> invalid then m.proxyTask.control = "STOP"
    m.proxyTask = createObject("roSGNode", "ManifestProxy")
    m.proxyTask.generation = m.liveGen
    m.proxyTask.ObserveField("ready", "OnProxyReady")
    m.proxyTask.ObserveField("error", "OnProxyError")
    m.proxyTask.srcUrl  = url
    m.proxyTask.headers = headers
    if fbUrls <> invalid then m.proxyTask.fallbackUrls = fbUrls
    if fbHeaders <> invalid then m.proxyTask.fallbackHeaders = fbHeaders
    m.proxyTask.control = "RUN"
end sub
sub OnProxyReady(event as Object)
    src = event.GetRoSGNode()
    if src = invalid then return
    if src.generation <> m.liveGen then return
    if event.GetData() <> true then return
    url = "http://127.0.0.1:" + PROXY_PORT().ToStr() + "/live.m3u8"
    PlayUrl(url, m.streamHeaders)
end sub
sub OnProxyError(event as Object)
    src = event.GetRoSGNode()
    if src = invalid then return
    if src.generation <> m.liveGen then return
    if m.lastDirectUrl <> invalid and m.lastDirectUrl <> ""
        PlayUrl(m.lastDirectUrl, m.streamHeaders)
    end if
end sub
function BuildStreamRequests(slbData as Object, liveAddr as Object) as Object
    out = []
    k = v4a21()
    if k = invalid or slbData.cdn_list = invalid or liveAddr = invalid then return out
    mediaCode = SafeStr(liveAddr.playCode)
    license = SafeStr(liveAddr.license)
    if mediaCode = "" or license = "" then return out
    seen = {}

    ' 1) Prioridad: cdn_type = "4" (comportamiento nativo Roku + spared_addr)
    for each entry in slbData.cdn_list
        if entry <> invalid and SafeStr(entry.tag) = "live" and SafeStr(entry.cdn_type) = "4" and entry.url_list <> invalid and entry.url_list.Count() > 0
            authUrl = SafeStr(entry.url_list[0].url).Trim()
            if authUrl <> ""
                for each rawAddr in [SafeStr(entry.main_addr), SafeStr(entry.spared_addr)]
                    h = HostOf(rawAddr)
                    if h <> "" and seen[h] = invalid
                        seen[h] = true
                        hdrs = StreamHeaders(k, authUrl, license)
                        hdrs["X-Buffer"] = "0"
                        out.Push({
                            url: v4a28(k.liveUrl, { host: h, code: mediaCode }),
                            headers: hdrs
                        })
                    end if
                end for
            end if
        end if
    end for

    ' 2) Respaldo: entradas tag="live" con sign_type=cfl / token= y firma sign_o3
    for pass = 0 to 1
        for each entry in slbData.cdn_list
            if entry <> invalid and SafeStr(entry.tag) = "live" and entry.url_list <> invalid
                for each ul in entry.url_list
                    authBase = SafeStr(ul.url).Trim()
                    if authBase <> ""
                        isCfl = (LCase(SafeStr(ul.sign_type)) = "cfl" or Instr(1, authBase, "sign_type=cfl") > 0)
                        hasTok = (Instr(1, authBase, "token=") > 0)
                        if (pass = 0 and isCfl) or (pass = 1 and hasTok)
                            signedAuth = SignLiveAuthO3(authBase)
                            for each rawAddr in [SafeStr(entry.main_addr), SafeStr(entry.spared_addr)]
                                h = HostOf(rawAddr)
                                if h <> "" and seen[h] = invalid
                                    seen[h] = true
                                    hdrs = StreamHeaders(k, signedAuth, license)
                                    hdrs["X-Buffer"] = "0"
                                    out.Push({
                                        url: v4a28(k.liveUrl, { host: h, code: mediaCode }),
                                        headers: hdrs
                                    })
                                end if
                            end for
                        end if
                    end if
                end for
            end if
        end for
    end for
    return out
end function
function SignLiveAuthO3(authBase as String) as String
    if authBase = "" or Instr(1, authBase, "sign2=") > 0 then return authBase
    rx = CreateObject("roRegex", "token=([0-9a-fA-F]{32})", "")
    mm = rx.Match(authBase)
    if mm.Count() < 2 then return authBase
    tok = mm[1]
    dt = CreateObject("roDateTime")
    tsMs = dt.AsSeconds().ToStr() + Right("00" + dt.GetMilliseconds().ToStr(), 3)
    sig = LiveSignO3(tok, tsMs)
    if sig = "" then return authBase
    return authBase + "&sign2_method=sign_o3&instance=0&start_moment=" + tsMs + "&sign2=" + sig
end function
function LivePairAdd(a as Object, b as Object) as Object
    lo = a[0] + b[0]
    hi = a[1] + b[1] + Int(lo / 65536)
    return [lo and &hFFFF, hi and &hFFFF]
end function
function LiveRotl(a as Object, s as Integer, pow2 as Object) as Object
    lo = a[0]
    hi = a[1]
    if s >= 16
        t = lo : lo = hi : hi = t
        s = s - 16
    end if
    if s = 0 then return [lo, hi]
    p1 = pow2[s]
    p2 = pow2[16 - s]
    nlo = ((lo * p1) or Int(hi / p2)) and &hFFFF
    nhi = ((hi * p1) or Int(lo / p2)) and &hFFFF
    return [nlo, nhi]
end function
function LiveBitXor(a as Integer, b as Integer) as Integer
    return ((a or b) and (not (a and b))) and &hFFFF
end function
function LiveSignO3(token as String, tsMs as String) as String
    ba = CreateObject("roByteArray")
    ba.FromAsciiString("token=" + token + "&sign2_method=sign_o3&instance=0&start_moment=" + tsMs)
    salt = [115,97,108,116,51,51,51,51,61,52,152,13,10,21,50,201,195,130,23,8,192]
    for each b in salt
        ba.Push(b)
    end for
    t = ba.Count()
    padZero = (56 - ((t + 1) mod 64) + 64) mod 64
    ba.Push(128)
    for pi = 1 to padZero
        ba.Push(0)
    end for
    bitLen = t * 8
    ba.Push(bitLen and 255)
    ba.Push(Int(bitLen / 256) and 255)
    ba.Push(Int(bitLen / 65536) and 255)
    ba.Push(Int(bitLen / 16777216) and 255)
    for pi = 1 to 4
        ba.Push(0)
    end for

    kLo = [42104,46934,28891,52974,4015,50730,17939,38145,39128,63407,23473,55230,4386,29075,17294,2081,9570,45888,23121,51114,4189,5203,59009,64456,52710,2006,3463,5357,59653,41976,729,19594,14658,63105,24866,14348,59972,53161,19296,48240,32454,10234,12421,7429,53305,39397,31992,22117,8772,65431,9127,41017,22979,52370,50301,24017,32335,59104,17172,4513,32386,62005,53947,54161]
    kHi = [55146,59591,9248,49597,62844,18311,43056,64838,27008,35652,65535,35164,27536,64920,42617,18868,63006,49216,9822,59830,54831,580,55457,59347,8673,49975,62677,17754,43491,64751,26479,36138,65530,34673,28061,64997,42174,19422,63163,48831,10395,60065,54383,1160,55764,59069,8098,50348,62505,17194,43924,64659,25947,36620,65516,34180,28584,65068,41729,19976,63315,48442,11687,60294]
    sArr = [7,12,17,22,7,12,17,22,7,12,17,22,7,12,17,22,5,9,14,20,5,9,14,20,5,9,14,20,5,9,14,20,4,11,16,23,4,11,16,23,4,11,16,23,4,11,16,23,6,10,15,21,6,10,15,21,6,10,15,21,6,10,15,21]
    gArr = [10,11,12,13,14,15,6,7,8,9,0,1,2,3,4,5, 1,6,11,0,5,10,15,4,9,14,3,8,13,2,7,12, 5,8,11,14,1,4,7,10,13,0,3,6,9,12,15,2, 0,7,14,5,12,3,10,1,8,15,6,13,4,11,2,9]
    pow2 = [1,2,4,8,16,32,64,128,256,512,1024,2048,4096,8192,16384,32768,65536]

    r = [[9089, 26437], [60889, 61389], [56574, 39098], [21622, 4146]]
    totalBytes = ba.Count()
    off = 0
    while off < totalBytes
        mArr = []
        for wi = 0 to 15
            bOff = off + (wi * 4)
            mArr.Push([ba[bOff] + ba[bOff + 1] * 256, ba[bOff + 2] + ba[bOff + 3] * 256])
        end for
        o = [r[0][0], r[0][1]]
        i = [r[1][0], r[1][1]]
        ll = [r[2][0], r[2][1]]
        u = [r[3][0], r[3][1]]
        for d = 0 to 63
            if d < 16
                f0 = ((i[0] and ll[0]) or (((not i[0]) and &hFFFF) and u[0])) and &hFFFF
                f1 = ((i[1] and ll[1]) or (((not i[1]) and &hFFFF) and u[1])) and &hFFFF
            else if d < 32
                f0 = ((u[0] and i[0]) or (((not u[0]) and &hFFFF) and ll[0])) and &hFFFF
                f1 = ((u[1] and i[1]) or (((not u[1]) and &hFFFF) and ll[1])) and &hFFFF
            else if d < 48
                f0 = LiveBitXor(LiveBitXor(i[0], ll[0]), u[0])
                f1 = LiveBitXor(LiveBitXor(i[1], ll[1]), u[1])
            else
                f0 = LiveBitXor(ll[0], (i[0] or ((not u[0]) and &hFFFF)) and &hFFFF)
                f1 = LiveBitXor(ll[1], (i[1] or ((not u[1]) and &hFFFF)) and &hFFFF)
            end if
            km = LivePairAdd([kLo[d], kHi[d]], mArr[gArr[d]])
            c = LivePairAdd(LivePairAdd([f0, f1], o), km)
            rot = LiveRotl(c, sArr[d], pow2)
            nxt = LivePairAdd(i, rot)
            o = u
            u = ll
            ll = i
            i = nxt
        end for
        r[0] = LivePairAdd(r[0], o)
        r[1] = LivePairAdd(r[1], i)
        r[2] = LivePairAdd(r[2], ll)
        r[3] = LivePairAdd(r[3], u)
        off = off + 64
    end while
    hex = ""
    for wi = 0 to 3
        lo = r[wi][0] : hi = r[wi][1]
        for each bv in [lo and 255, Int(lo / 256) and 255, hi and 255, Int(hi / 256) and 255]
            hex = hex + LCase(Right("0" + StrI(bv, 16), 2))
        end for
    end for
    return hex
end function
function StreamHeaders(k as Object, contentAuth as String, license as String) as Object
    h = {}
    if k.streamHeaders <> invalid
        for each name in k.streamHeaders
            h[name] = k.streamHeaders[name]
        end for
    end if
    h["Content-Auth"]    = contentAuth
    h["Content-License"] = license
    return h
end function
function HostOf(mainAddr as String) as String
    h = mainAddr.Replace("https://", "").Replace("http://", "")
    sp = Instr(1, h, "/")
    if sp > 0 then h = Left(h, sp - 1)
    return h
end function
sub OnVodUrlSet(event as Object)
    url = event.GetData()
    if url = "" or url = invalid then return
    ClosePlayerMenu()
    m.vodGen = m.vodGen + 1
    StopTsProxy()
    m.subOffset = 0.0
    m.autoAudioPicked = false
    m.manualAudioSet = false
    SetVodPlaybackState("PLAYBACK_LOADING")
    ClearPlaybackError()
    m.osdMode = "vod"
    m.liveOsd.visible = false
    vTitle = SafeStr(m.top.vodTitle)
    if vTitle = "" then vTitle = SafeStr(m.top.channelName)
    m.osdTitle.text = vTitle
    m.osdCategory.text = "VOD"
    m.osdProgram.text = "Reproduciendo"
    m.osdChNumber.text = ""
    if m.vodCoverPoster <> invalid then m.vodCoverPoster.uri = SafeStr(m.top.channelLogo)
    m.liveBadge.visible = false
    m.liveBadgeLbl.visible = false
    PlayUrl(url, invalid, false)
end sub
sub PlayUrl(url as String, headers = invalid as Dynamic, isLive = true as Boolean, fmt = "hls" as String)
    isSeekRestart = (m.isTsSeekRestart = true)
    m.isTsSeekRestart = false
    if isSeekRestart
        m.vodIgnoreTerminal = true
        m.video.control = "stop"
    else if m.video.state = "error" or m.video.state = "finished"
        m.video.control = "stop"
    end if
    if headers <> invalid
        agent = CreateObject("roHttpAgent")
        agent.SetCertificatesFile("common:/certs/ca-bundle.crt")
        agent.InitClientCertificates()
        agent.SetHeaders(headers)
        m.video.SetHttpAgent(agent)
    end if
    content = CreateObject("roSGNode", "ContentNode")
    content.url          = url
    content.streamformat = fmt
    content.live = isLive
    print "[XuperPlay] isLive="; isLive; " fmt="; fmt; " codec="; m.top.detectedVideoCodec; " url="; url
    if isLive
        content.playStart = 0
        m.video.enableTrickPlay = false
    else
        m.video.enableTrickPlay = false
        if m.video.HasField("seekMode") then m.video.seekMode = "accurate"
        m.video.notificationInterval = 0.2
        if m.vodDuration > 0 then content.length = m.vodDuration
    end if
    if not isLive and not m.preserveSubsOnPlay
        SubOff()
        m.subLangIdx = -1      ' -1 = subtítulos apagados
    end if
    m.preserveSubsOnPlay = false
    if not isSeekRestart
        m.autoAudioPicked = false
        m.audioDebugCount = -1
        m.audioDebugLogged = false
        m.audioIdx = 0
        m.tsBaseSec = 0
        m.tsNeedsBaseDetect = false
    end if
    if m.isQualitySwitchSeek = true
        m.isQualitySwitchSeek = false
        m.autoAudioPicked = false
    end if
    if not isLive
        if isSeekRestart
            UpdateVodProgress(m.tsBaseSec)
        else
            m.progressFill.width = 0
            m.progressFill.visible = true
            UpdateVodProgress(0)
        end if
    end if
    if isLive then m.acceptLiveVideoEvents = true
    if m.top.displayMode = "fullscreen" then ApplyScreenFormat()
    m.video.content = content
    m.video.control = "play"
    if not m.menuOpen then ShowOSD()
end sub
sub CycleSub()
    n = 0
    if m.vodSubs <> invalid then n = m.vodSubs.Count()
    if n = 0
        FlashAV("Sin subtítulos")
        return
    end if
    m.subLangIdx = m.subLangIdx + 1
    if m.subLangIdx >= n
        m.subLangIdx = -1
        SubOff()
        FlashAV("Subtítulos: Off")
    else
        sub_ = m.vodSubs[m.subLangIdx]
        lang = SafeStr(sub_.lang)
        FlashAV("Subtítulos: " + LangName(lang))
        LoadSub(SafeStr(sub_.url))
    end if
end sub
sub StopSrtTask()
    if m.srtTask <> invalid
        m.srtTask.UnobserveField("cues")
        m.srtTask.control = "STOP"
        m.srtTask = invalid
    end if
end sub
sub SubOff()
    StopSrtTask()
    m.subCues = []
    m.subCueIdx = 0
    m.subLabel.text = ""
    m.subShadow.text = ""
    m.subGroup.visible = false
end sub
sub LoadSub(url as String)
    if url = "" then return
    StopSrtTask()
    m.subCueIdx = 0
    m.subLabel.text = ""
    m.subShadow.text = ""
    cached = m.subCache[url]
    if cached <> invalid
        m.subCues = cached
        m.subGroup.visible = true
        RenderSubAt(CurPos())
        return
    end if
    m.subPendingUrl = url
    m.srtTask = CreateObject("roSGNode", "SrtTask")
    m.srtTask.ObserveField("cues", "OnSrtParsed")
    m.srtTask.url = url
    m.srtTask.control = "RUN"
end sub
sub OnSrtParsed(event as Object)
    if m.subLangIdx < 0 then return
    cues = event.GetData()
    if cues = invalid then cues = []
    if m.subPendingUrl <> invalid then m.subCache[m.subPendingUrl] = cues
    m.subCues = cues
    m.subCueIdx = 0
    if cues.Count() = 0
        FlashAV("Subtítulo vacío")
        m.subGroup.visible = false
        return
    end if
    m.subGroup.visible = true
    RenderSubAt(CurPos())
end sub
function CurPos() as Float
    p = m.video.position
    if p = invalid then p = 0.0
    return m.tsBaseSec + p
end function
sub RenderSubAt(posn as Float)
    if m.subLangIdx < 0 or m.subCues.Count() = 0 then return
    look = posn - m.subOffset
    if look < 0 then look = 0
    if m.subCueIdx >= m.subCues.Count() then m.subCueIdx = 0
    if m.subCues[m.subCueIdx].s > look then m.subCueIdx = 0
    txt = ""
    firstActive = -1
    i = m.subCueIdx
    while i < m.subCues.Count()
        c = m.subCues[i]
        if look < c.s
            exit while
        else if look <= c.e
            if firstActive < 0 then firstActive = i
            if txt <> "" then txt = txt + Chr(10)
            txt = txt + c.t
        end if
        i = i + 1
    end while
    if firstActive >= 0 then m.subCueIdx = firstActive
    if m.subLabel.text <> txt
        m.subLabel.text = txt
        m.subShadow.text = txt
    end if
end sub
sub FlashAV(msg as String)
    m.avInfo.text = msg
    m.avInfo.visible = true
    if not m.menuOpen then ShowOSD()
    m.avTimer = CreateObject("roSGNode", "Timer")
    m.avTimer.duration = 3
    m.avTimer.repeat = false
    m.avTimer.ObserveField("fire", "HideAV")
    m.avTimer.control = "start"
end sub
sub HideAV(event as Object)
    m.avInfo.visible = false
end sub
sub ShowOSD()
    if m.top.displayMode = "embedded"
        m.osd.visible = false
        m.liveOsd.visible = false
        return
    end if
    if m.osdMode = "live"
        m.osd.visible = false
        wasHidden = (not m.liveOsd.visible) or (m.liveOsdHiding = true)
        m.liveOsdHiding = false
        if m.liveOsdOutAnim <> invalid then m.liveOsdOutAnim.control = "stop"
        m.liveOsd.visible = true
        if wasHidden and m.liveOsdInAnim <> invalid
            m.liveOsd.translation = [0, 64]
            m.liveOsd.opacity = 0.0
            m.liveOsdInAnim.control = "stop"
            m.liveOsdInAnim.control = "start"
        else if wasHidden
            m.liveOsd.translation = [0, 0]
            m.liveOsd.opacity = 1.0
        end if
    else
        m.liveOsd.visible = false
        UpdateClock(invalid)
        UpdateVodOsdMeta()
        if m.seekTimer <> invalid
            UpdateVodProgress(m.seekTargetSec)
        else
            UpdateVodProgress(CurPos())
        end if
        UpdateVodBarFocus()
        wasVodHidden = (not m.osd.visible) or (m.vodOsdHiding = true)
        m.vodOsdHiding = false
        if m.vodOsdOutAnim <> invalid then m.vodOsdOutAnim.control = "stop"
        m.osd.visible = true
        if wasVodHidden and m.vodOsdInAnim <> invalid
            m.osd.translation = [0, 36]
            m.osd.opacity = 0.0
            m.vodOsdInAnim.control = "stop"
            m.vodOsdInAnim.control = "start"
        else if wasVodHidden
            m.osd.translation = [0, 0]
            m.osd.opacity = 1.0
        end if
        vdLog = 0
        if m.video <> invalid and m.video.duration <> invalid then vdLog = m.video.duration
        print "[XuperOSD] pos="; CurPos(); " vodDur="; m.vodDuration; " videoDur="; vdLog; " cover="; SafeStr(m.vodCoverPoster.uri)
    end if
    if m.osdTimer <> invalid then m.osdTimer.control = "stop"
    if m.osdMode = "vod" and m.video <> invalid and m.video.state = "paused"
        return
    end if
    m.osdTimer = CreateObject("roSGNode", "Timer")
    m.osdTimer.duration = 4.5
    m.osdTimer.repeat   = false
    m.osdTimer.ObserveField("fire", "HideOSD")
    m.osdTimer.control  = "start"
end sub
sub UpdateClock(event as Object)
    t = CreateObject("roDateTime")
    t.ToLocalTime()
    m.osdClock.text = FormatClock12h(t)
end sub
sub SyncVodDurationFromVideo()
    if m.osdMode <> "vod" or m.video = invalid then return
    st = SafeStr(m.video.state)
    if st <> "playing" and st <> "paused" then return
    vd = m.video.duration
    if vd <> invalid and vd > 60 then m.vodDuration = Int(vd)
end sub
sub UpdateVodOsdMeta()
    if m.vodCoverPoster <> invalid and SafeStr(m.vodCoverPoster.uri) = ""
        ApplyVodCoverUrls(m.top.vodPosterUrls)
    end if
    catTxt = SafeStr(m.top.channelCategory).Trim()
    if catTxt = "" then catTxt = "Películas"
    m.osdCategory.text = UCase(catTxt)

    codecTxt = SafeStr(m.top.detectedVideoCodec).Trim()
    qTxt = ""
    audTxt = ""
    if m.vodVariants <> invalid and m.vodVariantIdx >= 0 and m.vodVariantIdx < m.vodVariants.Count()
        v = m.vodVariants[m.vodVariantIdx]
        if codecTxt = "" then codecTxt = SafeStr(v.codec).Trim()
        qTxt = SafeStr(v.quality).Trim()
        if qTxt = "" and v.height <> invalid and v.height > 0 then qTxt = v.height.ToStr() + "p"
        if m.tsAudioTracks <> invalid and m.tsActiveAudioIdx >= 0 and m.tsActiveAudioIdx < m.tsAudioTracks.Count()
            audTxt = SingleLangName(SafeStr(m.tsAudioTracks[m.tsActiveAudioIdx].lang))
        else if SafeStr(v.audioInfo) <> ""
            audItems = GetAudioChoices()
            audTxt = ActiveLabelOf(audItems, LangName(SafeStr(v.audioInfo)))
        end if
    end if
    if audTxt = "" then audTxt = "Audio"

    topQual = ""
    if codecTxt <> ""
        shortCodec = codecTxt.Replace("H.265/", "").Replace("H.264/", "")
        topQual = shortCodec
    end if
    if topQual = "" then topQual = "VOD"
    if m.vodTopQualLbl <> invalid then m.vodTopQualLbl.text = UCase(topQual)

    if m.vodAudioPillLbl <> invalid then m.vodAudioPillLbl.text = audTxt

    SyncVodDurationFromVideo()
    metaSub = catTxt
    if m.vodDuration > 0
        hrs = m.vodDuration \ 3600
        mins = (m.vodDuration mod 3600) \ 60
        durNice = ""
        if hrs > 0 then durNice = hrs.ToStr() + "h " + mins.ToStr() + "m" else durNice = mins.ToStr() + " min"
        metaSub = metaSub + "  ·  " + durNice
    end if
    if codecTxt <> "" then metaSub = metaSub + "  ·  " + codecTxt
    m.osdProgram.text = metaSub
end sub
sub UpdateVodProgress(posn as Dynamic)
    if m.osdMode <> "vod" then return
    p = posn
    if p = invalid or p < 0 then p = 0
    SyncVodDurationFromVideo()
    isPaused = (m.uiPaused = true)
    if m.video <> invalid
        vst = SafeStr(m.video.state)
        if vst = "paused"
            isPaused = true
        else if vst = "playing"
            isPaused = false
        end if
    end if
    if m.vodPlayIcon <> invalid then m.vodPlayIcon.visible = isPaused
    if m.vodPauseIcon <> invalid then m.vodPauseIcon.visible = not isPaused
    if m.vodElapsedLbl <> invalid then m.vodElapsedLbl.text = FmtTime(Int(p))
    if m.vodDuration <> invalid and m.vodDuration > 0
        frac = p / m.vodDuration
        if frac < 0 then frac = 0
        if frac > 1 then frac = 1
        fillW = Int(1056 * frac)
        if fillW < 6 and p > 0 then fillW = 6
        m.progressFill.width = fillW
        m.progressFill.visible = true
        if m.progressKnobHalo <> invalid
            m.progressKnobHalo.translation = [428 + fillW - 12, 931]
            m.progressKnobHalo.visible = true
        end if
        if m.progressKnob <> invalid
            m.progressKnob.translation = [428 + fillW - 8, 935]
            m.progressKnob.visible = true
        end if
        if m.vodTotalLbl <> invalid then m.vodTotalLbl.text = FmtTime(m.vodDuration)
    else
        m.progressFill.width = 0
        m.progressFill.visible = true
        if m.progressKnobHalo <> invalid then m.progressKnobHalo.visible = false
        if m.progressKnob <> invalid then m.progressKnob.visible = false
        if m.vodTotalLbl <> invalid then m.vodTotalLbl.text = "--:--"
    end if
end sub
sub HideOSD(event as Object)
    if m.osd.visible and m.vodOsdOutAnim <> invalid and m.vodOsdHiding <> true
        if m.vodOsdInAnim <> invalid then m.vodOsdInAnim.control = "stop"
        m.vodOsdHiding = true
        m.vodOsdOutAnim.control = "stop"
        m.vodOsdOutAnim.control = "start"
    else
        m.vodOsdHiding = false
        m.osd.visible = false
    end if
    if m.liveOsd.visible and m.liveOsdOutAnim <> invalid and m.liveOsdHiding <> true
        if m.liveOsdInAnim <> invalid then m.liveOsdInAnim.control = "stop"
        m.liveOsdHiding = true
        m.liveOsdOutAnim.control = "stop"
        m.liveOsdOutAnim.control = "start"
    else
        m.liveOsdHiding = false
        m.liveOsd.visible = false
    end if
end sub
sub OnVodOsdOutState(event as Object)
    if SafeStr(event.GetData()) = "stopped" and m.vodOsdHiding = true
        m.vodOsdHiding = false
        m.osd.visible = false
        m.osd.translation = [0, 0]
        m.osd.opacity = 1.0
    end if
end sub
sub OnLiveOsdOutState(event as Object)
    if SafeStr(event.GetData()) = "stopped" and m.liveOsdHiding = true
        m.liveOsdHiding = false
        m.liveOsd.visible = false
        m.liveOsd.translation = [0, 0]
        m.liveOsd.opacity = 1.0
    end if
end sub
sub OnVideoState(event as Object)
    state = event.GetData()
    if state = "error"
        print "[XuperVideo] state=error mode="; m.osdMode; " errCode="; m.video.errorCode; " errMsg="; m.video.errorMsg
    else if state = "playing"
        print "[XuperVideo] state=playing mode="; m.osdMode; " videoFormat="; m.video.videoFormat; " audioFormat="; m.video.audioFormat
    end if
    if m.osdMode = "live" and not m.acceptLiveVideoEvents then return
    elapsed = 0
    if m.playStartedAt > 0 then elapsed = CreateObject("roDateTime").AsSeconds() - m.playStartedAt
    opLabel = "LIVE"
    opGen = m.liveGen
    if m.osdMode = "vod"
        opLabel = "VOD"
        opGen = m.vodGen
    end if
    m.previousVideoState = state
    if m.osdMode = "vod" and m.vodIgnoreTerminal
        if state = "error" or state = "finished" or state = "stopped" or state = "closed"
            return
        end if
    end if
    if m.osdMode = "vod" and (state = "buffering" or state = "playing") then m.vodIgnoreTerminal = false
    if m.osdMode = "vod" and m.vodPlaybackState = "PLAYBACK_FAILED"
        if state = "finished" or state = "stopped" or state = "closed"
            return
        end if
    end if
    if state = "error" and m.osdMode = "vod" and m.manualVariantSwitch = true and m.prevVodVariantIdx >= 0 and m.prevVodVariantIdx <> m.vodVariantIdx
        revIdx = m.prevVodVariantIdx
        revSeek = m.prevVodSeekSec
        m.manualVariantSwitch = false
        m.prevVodVariantIdx = -1
        m.prevVodSeekSec = 0
        m.pendingVodSeek = revSeek
        FlashAV("Calidad no disponible, volviendo a la anterior")
        SwitchVodVariantByIndex(revIdx)
        m.manualVariantSwitch = false
        return
    end if
    if state = "error" and m.playingVod = true and IsFormatError()
        CapturePlaybackError()
        m.playingVod = false
        if TryNextVodVariant("format") then return
        SetVodPlaybackState("PLAYBACK_FAILED")
        m.top.state = "nocodec"
        return
    end if
    if state = "error" and m.playingVod = true and m.vodUrls <> invalid
        m.vodUrlIdx = m.vodUrlIdx + 1
        if m.vodUrlIdx < m.vodUrls.Count()
            m.spinner.visible = true
            PlayVodUrlAt(m.vodUrlIdx)
            return
        end if
        if TryNextVodVariant("hosts_agotados") then return
    end if
    if state = "error" and m.osdMode = "live" and m.liveBackupUrls <> invalid and m.liveBackupUrls.Count() > 0
        nextLiveUrl = m.liveBackupUrls.Shift()
        nextLiveHeaders = m.streamHeaders
        if m.liveBackupHeaders <> invalid and m.liveBackupHeaders.Count() > 0
            nextLiveHeaders = m.liveBackupHeaders.Shift()
        end if
        if nextLiveUrl <> invalid and nextLiveUrl <> ""
            m.spinner.visible = true
            PlayUrl(nextLiveUrl, nextLiveHeaders)
            return
        end if
    end if
    if state = "playing" or state = "error" or state = "closed" then m.playingVod = false
    if m.osdMode = "vod"
        if state = "playing"
            SetVodPlaybackState("PLAYBACK_PLAYING")
        else if state = "error"
            CapturePlaybackError()
            SetVodPlaybackState("PLAYBACK_FAILED")
        else if state = "finished"
            SetVodPlaybackState("PLAYBACK_FINISHED")
            if m.osdMode = "vod" and SafeStr(m.top.vodContentId) <> ""
                VodProg_Clear(SafeStr(m.top.vodContentId))
            end if
        end if
    end if
    if state = "playing"
        m.uiPaused = false
        m.manualVariantSwitch = false
        AutoSelectSpanishAudio()
        if m.osdMode = "vod" and m.tsProxyUrl = "" and m.pendingVodSeek <> invalid and m.pendingVodSeek > 0
            seekTarget = m.pendingVodSeek
            m.pendingVodSeek = 0
            m.video.seek = seekTarget
        end if
        if m.osdMode = "vod" and m.osd.visible
            UpdateVodOsdMeta()
            UpdateVodProgress(CurPos())
            if m.osdTimer <> invalid
                m.osdTimer.control = "stop"
                m.osdTimer.control = "start"
            end if
        end if
        if m.menuOpen then RenderPlayerMenu()
    else if state = "paused" and m.osdMode = "vod"
        m.uiPaused = true
        if not m.menuOpen then ShowOSD()
    end if
    m.top.stateGeneration = m.liveGen
    m.top.state = state
    if state = "playing"
        m.spinner.visible = false
    else if state = "buffering"
        m.spinner.visible = true
    end if
end sub
sub OnAvailableAudioTracks(event as Object)
    AutoSelectSpanishAudio()
    if m.menuOpen then RenderPlayerMenu()
end sub
sub AutoSelectSpanishAudio()
    if m.manualAudioSet = true or m.autoAudioPicked = true then return
    if m.video = invalid then return
    at = m.video.availableAudioTracks
    if at = invalid or at.Count() = 0
        if m.audioDebugCount <> 0
            m.audioDebugCount = 0
            print "[XuperAudio] tracks=0 mode="; m.osdMode; " audioFmt="; SafeStr(m.video.audioFormat)
        end if
        return
    end if
    if at.Count() = 1
        if m.audioDebugCount <> 1
            m.audioDebugCount = 1
            print "[XuperAudio] tracks=1 (esperando posibles pistas): "; FormatJson(at)
        end if
        return
    end if
    bestTid = ""
    bestRank = 999
    hasExplicitRank = false
    curTid = GetActiveAudioTrackId()
    varTokens = VodVariantAudioTokens()
    for i = 0 to at.Count() - 1
        t = at[i]
        tid = SafeStr(t.Track)
        if tid = "" then tid = SafeStr(t.TrackName)
        if tid = "" then tid = SafeStr(t.Id)
        lang = SafeStr(t.Language)
        tName = SafeStr(t.Name)
        desc = SafeStr(t.Description)
        r1 = AudioTokenPenalty(lang)
        r2 = AudioTokenPenalty(tName)
        r3 = AudioTokenPenalty(desc)
        rank = r1
        if r2 < rank then rank = r2
        if r3 < rank then rank = r3
        if rank = 1000 and i < varTokens.Count()
            rVar = AudioTokenPenalty(varTokens[i])
            if rVar < rank then rank = rVar
        end if
        if rank <> 1000 then hasExplicitRank = true
        ' Solo auto-seleccionar si la pista es español/latino/castellano (<= 200)
        if tid <> "" and rank <= 200 and rank < bestRank
            bestRank = rank
            bestTid = tid
        end if
    end for
    if m.audioDebugCount <> at.Count() or m.audioDebugLogged <> true
        m.audioDebugCount = at.Count()
        m.audioDebugLogged = true
        print "[XuperAudio] tracks="; at.Count(); " cur="; curTid; " best="; bestTid; " rank="; bestRank; " json="; FormatJson(at)
    end if
    if bestTid <> ""
        m.autoAudioPicked = true
        if bestTid <> curTid
            m.video.audioTrack = bestTid
            print "[XuperAudio] Auto-seleccionado Español track="; bestTid
        else
            print "[XuperAudio] Pista activa ya es Español track="; bestTid
        end if
    else if hasExplicitRank
        m.autoAudioPicked = true
        print "[XuperAudio] Sin pista Español en tracks"
    end if
end sub
sub OnPosition(event as Object)
    posn = event.GetData()
    if posn = invalid then posn = 0
    if m.tsNeedsBaseDetect = true and posn > 0.2
        if m.tsBaseSec > 5 and posn >= (m.tsBaseSec * 0.65)
            m.tsBaseSec = 0
        end if
        m.tsNeedsBaseDetect = false
        print "[XuperSeek] landed rawPos="; posn; " tsBaseSec="; m.tsBaseSec; " realPos="; (m.tsBaseSec + posn)
    end if
    realPos = m.tsBaseSec + posn
    if m.osdMode = "vod" and realPos >= 10 and SafeStr(m.top.vodContentId) <> ""
        if m.lastSavedProgSec = invalid then m.lastSavedProgSec = 0
        if Abs(Int(realPos) - m.lastSavedProgSec) >= 5
            m.lastSavedProgSec = Int(realPos)
            isSer = (SafeStr(m.top.vodSeriesContentId) <> "")
            VodProg_Save(SafeStr(m.top.vodContentId), m.lastSavedProgSec, Int(m.vodDuration), isSer)
        end if
    end if
    if m.autoAudioPicked <> true and m.manualAudioSet <> true and realPos < 15
        AutoSelectSpanishAudio()
    end if
    RenderSubAt(realPos)
    if m.seekTimer <> invalid then return
    if not m.osd.visible or m.osdMode <> "vod" then return
    UpdateVodProgress(realPos)
end sub
function FmtTime(s as Integer) as String
    if s < 0 then s = 0
    h = s \ 3600
    mn = (s mod 3600) \ 60
    sec = s mod 60
    ss = Right("0" + sec.ToStr(), 2)
    if h > 0
        return h.ToStr() + ":" + Right("0" + mn.ToStr(), 2) + ":" + ss
    end if
    return mn.ToStr() + ":" + ss
end function
sub OnControlChanged(event as Object)
    if event.GetData() = "stop"
        if m.osdMode = "vod" and SafeStr(m.top.vodContentId) <> ""
            stopPos = Int(CurPos())
            if stopPos >= 10
                isSer = (SafeStr(m.top.vodSeriesContentId) <> "")
                VodProg_Save(SafeStr(m.top.vodContentId), stopPos, Int(m.vodDuration), isSer)
            end if
        end if
        ClosePlayerMenu()
        CancelPendingSeek()
        m.tsBaseSec = 0
        m.tsProxyUrl = ""
        m.vodTotalBytes = 0&
        m.tsNeedsBaseDetect = false
        m.pendingVodSeek = 0
        m.prevVodVariantIdx = -1
        m.prevVodSeekSec = 0
        m.manualVariantSwitch = false
        m.isQualitySwitchSeek = false
        m.preserveSubsOnPlay = false
        m.vodGen = m.vodGen + 1
        m.liveGen = m.liveGen + 1
        m.acceptLiveVideoEvents = false
        if m.vodPlaybackState <> "PLAYBACK_FAILED" then SetVodPlaybackState("PLAYBACK_CANCELLED")
        if m.slbTask <> invalid then m.slbTask.control = "STOP"
        if m.licTask <> invalid then m.licTask.control = "STOP"
        if m.probeTask <> invalid then m.probeTask.control = "STOP"
        if m.bridgeTask <> invalid then m.bridgeTask.control = "STOP"
        StopTsProxy()
        StopVodDurTask()
        if m.vodFallbackTimer <> invalid then m.vodFallbackTimer.control = "stop"
        m.slbTask = invalid
        m.licTask = invalid
        m.probeTask = invalid
        m.bridgeTask = invalid
        m.vodFallbackTimer = invalid
        m.vodIgnoreTerminal = false
        m.video.control = "stop"
        m.video.content = invalid
        SubOff()
        m.subLangIdx = -1
        m.subOffset = 0.0
        m.nativeSubTrack = ""
        if m.bridgeUsed
            m.bridgeUsed = false
            m.playingBridge = false
            StopPcBridge()
        end if
        if m.proxyTask <> invalid
            m.proxyTask.control = "STOP"
            m.proxyTask = invalid
        end if
    end if
end sub
sub SetVodPlaybackState(value as String)
    m.vodPlaybackState = value
    m.top.vodPlaybackState = value
end sub
sub ClearPlaybackError()
    m.top.lastErrorCode = 0
    m.top.lastErrorMessage = ""
    m.top.lastErrorDetail = ""
end sub
sub CapturePlaybackError()
    m.top.lastErrorCode = m.video.errorCode
    m.top.lastErrorMessage = SafeStr(m.video.errorMsg)
    detail = ""
    if m.video.HasField("errorStr") then detail = SafeStr(m.video.GetField("errorStr"))
    if detail = "" and m.video.HasField("errorInfo") then detail = SafeStr(m.video.GetField("errorInfo"))
    m.top.lastErrorDetail = detail
end sub
sub OnPoke(event as Object)
    if not m.menuOpen then ShowOSD()
end sub

function LoadPlayerPrefInt(key as String, defVal as Integer, minVal as Integer, maxVal as Integer) as Integer
    reg = CreateObject("roRegistrySection", "xuper_prefs")
    raw = SafeStr(reg.Read(key)).Trim()
    if raw = "" then return defVal
    v = AsInt(raw)
    if v < minVal or v > maxVal then return defVal
    return v
end function

sub SavePlayerPrefInt(key as String, value as Integer)
    reg = CreateObject("roRegistrySection", "xuper_prefs")
    reg.Write(key, value.ToStr())
    reg.Flush()
end sub

function ScreenFormats() as Object
    return [
        { name: "Original (Auto)", x: 0,    y: 0,    w: 1920, h: 1080 },
        { name: "Zoom Cine (115%)", x: -144, y: -81,  w: 2208, h: 1242 },
        { name: "Llenar Pantalla (134%)", x: -326, y: -184, w: 2572, h: 1448 },
        { name: "Zoom Máximo (150%)", x: -480, y: -270, w: 2880, h: 1620 },
        { name: "Compacto (92%)", x: 77,   y: 43,   w: 1766, h: 994 }
    ]
end function

sub ApplyScreenFormat()
    if m.video = invalid then return
    if SafeStr(m.top.displayMode) = "embedded" then return
    fmts = ScreenFormats()
    if m.screenModeIdx = invalid or m.screenModeIdx < 0 or m.screenModeIdx >= fmts.Count() then m.screenModeIdx = 0
    f = fmts[m.screenModeIdx]
    if m.videoFrame <> invalid then m.videoFrame.clippingRect = [0, 0, 1920, 1080]
    m.video.translation = [f.x, f.y]
    m.video.width = f.w
    m.video.height = f.h
end sub

function SubSizeConfigs() as Object
    return [
        { name: "Normal",     px: 38 },
        { name: "Grande",     px: 46 },
        { name: "Muy grande", px: 54 }
    ]
end function

sub ApplySubSize()
    if m.subLabel = invalid or m.subShadow = invalid then return
    cfgs = SubSizeConfigs()
    if m.subSizeIdx = invalid or m.subSizeIdx < 0 or m.subSizeIdx >= cfgs.Count() then m.subSizeIdx = 1
    px = cfgs[m.subSizeIdx].px
    f = CreateObject("roSGNode", "Font")
    f.uri = "font:BoldSystemFontFile"
    f.size = px
    m.subLabel.font = f
    m.subShadow.font = f
end sub

function OpenPlayerMenu(mode = "" as String) as Boolean
    if SafeStr(m.top.displayMode) = "embedded" then return false
    if mode <> ""
        m.menuMode = mode
    else
        m.menuMode = Tern(m.osdMode = "live", "live", "vod")
    end if
    m.menuOpen = true
    m.menuSubMode = ""
    m.menuCursor = 0
    m.menuSubCursor = 0
    m.top.menuOpen = true
    m.osd.visible = false
    m.liveOsd.visible = false
    if m.osdTimer <> invalid then m.osdTimer.control = "stop"
    RenderPlayerMenu()
    return true
end function

function ClosePlayerMenu(dummy = "" as Dynamic) as Boolean
    if m.playerMenu <> invalid
        m.playerMenu.visible = false
        m.playerMenu.RemoveChildren(m.playerMenu.GetChildren(-1, 0))
    end if
    m.menuOpen = false
    m.menuSubMode = ""
    m.top.menuOpen = false
    return true
end function

function FormatMenuText(s as String, px as Integer, bold as Boolean) as Object
    f = CreateObject("roSGNode", "Font")
    f.uri = Tern(bold, "font:BoldSystemFontFile", "font:SystemFontFile")
    f.size = px
    return f
end function

function GetActiveAudioTrackId() as String
    if m.video = invalid then return ""
    if m.video.HasField("audioTrack")
        atId = SafeStr(m.video.audioTrack)
        if atId <> "" then return atId
    end if
    if m.video.HasField("currentAudioTrack")
        cat = m.video.currentAudioTrack
        if type(cat) = "roString" or type(cat) = "String"
            if cat <> "" then return cat
        else if type(cat) = "roAssociativeArray"
            tid = SafeStr(cat.Track)
            if tid = "" then tid = SafeStr(cat.TrackName)
            if tid = "" then tid = SafeStr(cat.Id)
            if tid <> "" then return tid
        end if
    end if
    return ""
end function

function VodQualityShort(v as Object) as String
    if v = invalid then return "Automática"
    h = 0
    if v.height <> invalid then h = Int(v.height)
    if h >= 2000 then return "2160p (4K)"
    if h >= 1400 then return "1440p (QHD)"
    if h >= 1000 then return "1080p (Full HD)"
    if h >= 700 then return "720p (HD)"
    if h >= 450 then return "480p (SD)"
    if h > 0 then return h.ToStr() + "p"
    q = SafeStr(v.quality).Trim()
    if q <> "" then return q
    return "Automática"
end function

function VodQualityOptionLabel(v as Object, includeAudio = false as Boolean, includeBitrate = false as Boolean) as String
    parts = [VodQualityShort(v)]
    c = SafeStr(v.codec).Trim()
    if c <> "" then parts.Push(c)
    h = 0
    if v.height <> invalid then h = Int(v.height)
    if (includeBitrate or h = 0) and v.bitrateKbps <> invalid and v.bitrateKbps > 0
        if v.bitrateKbps >= 1000
            mbps = Int(v.bitrateKbps / 100) / 10.0
            parts.Push(Str(mbps).Trim() + " Mbps")
        else
            parts.Push(Int(v.bitrateKbps).ToStr() + " kbps")
        end if
    end if
    if includeAudio
        aud = SafeStr(v.audioInfo).Trim()
        if aud <> "" then parts.Push(LangName(aud))
    end if
    out = ""
    for each p in parts
        if out <> "" then out = out + " · "
        out = out + p
    end for
    return out
end function

function VodVariantLabel(v as Object) as String
    parts = []
    aud = SafeStr(v.audioInfo).Trim()
    if aud <> "" then parts.Push(LangName(aud))
    parts.Push(VodQualityShort(v))
    c = SafeStr(v.codec).Trim()
    if c <> "" then parts.Push(c)
    if parts.Count() = 0 then return "Pista principal"
    out = ""
    for each p in parts
        if out <> "" then out = out + " · "
        out = out + p
    end for
    return out
end function

function GetAudioChoices() as Object
    items = []
    at = invalid
    if m.video <> invalid then at = m.video.availableAudioTracks
    curTrack = GetActiveAudioTrackId()
    if at <> invalid and at.Count() > 0
        varTokens = VodVariantAudioTokens()
        matchedAny = false
        for each t in at
            tid = SafeStr(t.Track)
            if tid = "" then tid = SafeStr(t.TrackName)
            if tid = "" then tid = SafeStr(t.Id)
            if tid <> "" and tid = curTrack then matchedAny = true
        end for
        idx = 0
        for each t in at
            tid = SafeStr(t.Track)
            if tid = "" then tid = SafeStr(t.TrackName)
            if tid = "" then tid = SafeStr(t.Id)
            lang = SafeStr(t.Language)
            tName = SafeStr(t.Name)
            if (lang = "" or LCase(lang) = "und") and idx < varTokens.Count() and SafeStr(varTokens[idx]) <> ""
                lang = SafeStr(varTokens[idx])
            end if
            lbl = ""
            if lang <> "" and LCase(lang) <> "und" then lbl = LangName(lang)
            if tName <> "" and LCase(tName) <> LCase(lbl)
                if lbl <> "" then lbl = lbl + " (" + tName + ")" else lbl = tName
            end if
            if lbl = "" then lbl = "Audio " + (idx + 1).ToStr()
            isAct = (tid <> "" and tid = curTrack)
            if not matchedAny and idx = 0 then isAct = true
            items.Push({ kind: "native", trackId: tid, label: lbl, active: isAct })
            idx = idx + 1
        end for
    end if
    if items.Count() <= 1 and m.osdMode = "vod"
        tsList = m.tsAudioTracks
        if tsList = invalid or tsList.Count() <= 1
            vt = VodVariantAudioTokens()
            if vt.Count() > 1
                tsList = []
                for vi = 0 to vt.Count() - 1
                    tsList.Push({ idx: vi, lang: vt[vi] })
                end for
            end if
        end if
        if tsList <> invalid and tsList.Count() > 1
            curTsIdx = m.tsActiveAudioIdx
            if m.vodTargetAudioIdx >= 0 then curTsIdx = m.vodTargetAudioIdx
            tsItems = []
            for ti = 0 to tsList.Count() - 1
                tk = tsList[ti]
                tLang = SafeStr(tk.lang)
                tLbl = SingleLangName(tLang)
                if tLbl = "" or tLbl = "Idioma" then tLbl = "Audio " + (ti + 1).ToStr()
                tsItems.Push({
                    kind: "tsidx",
                    idx: ti,
                    label: tLbl + " (Pista " + (ti + 1).ToStr() + ")",
                    active: (ti = curTsIdx)
                })
            end for
            return tsItems
        end if
    end if
    if items.Count() <= 1 and m.osdMode = "vod" and m.vodVariants <> invalid and m.vodVariants.Count() > 1
        seenMc = {}
        curMc = ""
        if m.vodVariantIdx >= 0 and m.vodVariantIdx < m.vodVariants.Count()
            curMc = SafeStr(m.vodVariants[m.vodVariantIdx].mediaCode)
        end if
        vodItems = []
        for i = 0 to m.vodVariants.Count() - 1
            v = m.vodVariants[i]
            mc = SafeStr(v.mediaCode)
            if mc <> "" and seenMc[mc] = invalid
                seenMc[mc] = true
                vodItems.Push({
                    kind: "variant",
                    varIdx: i,
                    mediaCode: mc,
                    label: VodVariantLabel(v),
                    active: (mc = curMc)
                })
            end if
        end for
        if vodItems.Count() > 1
            return vodItems
        end if
    end if
    if items.Count() = 0
        lblDef = "Por defecto"
        if SafeStr(m.video.audioFormat) <> "" then lblDef = "Por defecto (" + UCase(SafeStr(m.video.audioFormat)) + ")"
        items.Push({ kind: "none", trackId: "", label: lblDef, active: true })
    end if
    return items
end function

function GetSubChoices() as Object
    items = []
    offActive = (m.subLangIdx < 0 and SafeStr(m.nativeSubTrack) = "")
    items.Push({ kind: "off", label: "Apagados (Off)", active: offActive })
    if m.vodSubs <> invalid and m.vodSubs.Count() > 0
        for i = 0 to m.vodSubs.Count() - 1
            s = m.vodSubs[i]
            items.Push({
                kind: "srt",
                idx: i,
                url: SafeStr(s.url),
                label: LangName(SafeStr(s.lang)) + " (SRT)",
                active: (m.subLangIdx = i)
            })
        end for
    end if
    st = invalid
    if m.video <> invalid then st = m.video.availableSubtitleTracks
    if st <> invalid and st.Count() > 0
        nIdx = 0
        for each t in st
            tid = SafeStr(t.TrackName)
            if tid = "" then tid = SafeStr(t.Track)
            if tid <> ""
                desc = SafeStr(t.Description)
                if desc = "" then desc = SafeStr(t.Name)
                lang = SafeStr(t.Language)
                lbl = ""
                if lang <> "" then lbl = LangName(lang)
                if desc <> "" and LCase(desc) <> LCase(lbl)
                    if lbl <> "" then lbl = lbl + " (" + desc + ")" else lbl = desc
                end if
                if lbl = "" then lbl = "CC " + (nIdx + 1).ToStr()
                items.Push({
                    kind: "native",
                    trackId: tid,
                    label: lbl + " (CC)",
                    active: (m.nativeSubTrack = tid)
                })
                nIdx = nIdx + 1
            end if
        end for
    end if
    return items
end function

function GetQualityChoices() as Object
    items = []
    if m.osdMode = "vod" and m.vodVariants <> invalid and m.vodVariants.Count() > 0
        seenMc = {}
        audSeen = {}
        curMc = ""
        if m.vodVariantIdx >= 0 and m.vodVariantIdx < m.vodVariants.Count()
            curMc = SafeStr(m.vodVariants[m.vodVariantIdx].mediaCode)
        end if
        for each vAud in m.vodVariants
            aKey = SafeStr(vAud.audioInfo).Trim()
            if aKey <> "" then audSeen[aKey] = true
        end for
        includeAudio = (audSeen.Count() > 1)
        uniqueEntries = []
        baseLabelCount = {}
        for i = 0 to m.vodVariants.Count() - 1
            v = m.vodVariants[i]
            mc = SafeStr(v.mediaCode)
            if mc <> "" and seenMc[mc] = invalid
                seenMc[mc] = true
                useIdx = i
                if mc = curMc and m.vodVariantIdx >= 0 and m.vodVariantIdx < m.vodVariants.Count()
                    useIdx = m.vodVariantIdx
                    v = m.vodVariants[useIdx]
                end if
                bKey = VodQualityShort(v) + "|" + SafeStr(v.codec).Trim()
                if baseLabelCount[bKey] = invalid
                    baseLabelCount[bKey] = 1
                else
                    baseLabelCount[bKey] = baseLabelCount[bKey] + 1
                end if
                uniqueEntries.Push({ varIdx: useIdx, v: v, mc: mc })
            end if
        end for
        includeBitrate = false
        for each bk in baseLabelCount
            if baseLabelCount[bk] > 1
                includeBitrate = true
                exit for
            end if
        end for
        hevcOk = (m.hardwareInfo <> invalid and m.hardwareInfo.hevc = true)
        hasBridge = (PcBridge_LoadHost() <> "")
        for each ue in uniqueEntries
            v = ue.v
            mc = ue.mc
            h = 0
            if v.height <> invalid then h = Int(v.height)
            sc = 0
            if v.score <> invalid then sc = Int(v.score)
            lbl = VodQualityOptionLabel(v, includeAudio, includeBitrate)
            unsup = (not hevcOk and not Hardware_CodecSupported(m.hardwareInfo, SafeStr(v.codec)) and not hasBridge)
            if unsup then lbl = lbl + " (Solo 4K / Puente)"
            items.Push({
                kind: "variant",
                varIdx: ue.varIdx,
                height: h,
                score: sc,
                shortLabel: VodQualityShort(v),
                label: lbl,
                active: (mc = curMc),
                unsupported: unsup
            })
        end for
        n = items.Count()
        if n > 1
            for a = 0 to n - 2
                for b = a + 1 to n - 1
                    swap = false
                    if items[b].height > items[a].height
                        swap = true
                    else if items[b].height = items[a].height and items[b].score < items[a].score
                        swap = true
                    end if
                    if swap
                        tmp = items[a]
                        items[a] = items[b]
                        items[b] = tmp
                    end if
                end for
            end for
        end if
    end if
    if items.Count() = 0
        fmtInfo = SafeStr(m.video.videoFormat)
        audInfo = SafeStr(m.video.audioFormat)
        lbl = "Automática"
        if fmtInfo <> "" then lbl = Hardware_CodecLabel(fmtInfo)
        if lbl = "" then lbl = fmtInfo
        if audInfo <> "" then lbl = lbl + " · " + UCase(audInfo)
        items.Push({ kind: "none", height: 0, shortLabel: lbl, label: lbl + " (Única disponible)", active: true })
    else if items.Count() = 1
        items[0].label = SafeStr(items[0].label) + " (Única disponible)"
    end if
    return items
end function

function GetSubCfgChoices() as Object
    cfgs = SubSizeConfigs()
    curSizeName = cfgs[m.subSizeIdx].name
    items = [
        { kind: "sync", delta: -5.0, label: "Adelantar subtítulos (-5.0s)", active: false },
        { kind: "sync", delta: -1.0, label: "Adelantar subtítulos (-1.0s)", active: false },
        { kind: "sync", delta: -0.5, label: "Adelantar subtítulos (-0.5s)", active: false },
        { kind: "sync", delta:  0.5, label: "Retrasar subtítulos (+0.5s)", active: false },
        { kind: "sync", delta:  1.0, label: "Retrasar subtítulos (+1.0s)", active: false },
        { kind: "sync", delta:  5.0, label: "Retrasar subtítulos (+5.0s)", active: false },
        { kind: "syncReset", label: "Reiniciar sync (0.0s)", active: (Abs(m.subOffset) < 0.05) },
        { kind: "subsizeCycle", label: "Tamaño: " + curSizeName + " (OK cambia)", active: false }
    ]
    return items
end function

function GetSubListForMode(subMode as String) as Object
    if subMode = "audio" then return GetAudioChoices()
    if subMode = "subs" then return GetSubChoices()
    if subMode = "quality" then return GetQualityChoices()
    if subMode = "subcfg" then return GetSubCfgChoices()
    if subMode = "screen"
        fmts = ScreenFormats()
        out = []
        for i = 0 to fmts.Count() - 1
            out.Push({ kind: "screen", idx: i, label: fmts[i].name, active: (i = m.screenModeIdx) })
        end for
        return out
    end if
    return []
end function

function ActiveLabelOf(items as Object, fallback as String) as String
    for each it in items
        if it.active = true then return SafeStr(it.label)
    end for
    return fallback
end function

function BuildPlayerMenuRows() as Object
    audioItems = GetAudioChoices()
    subItems = GetSubChoices()
    fmts = ScreenFormats()
    screenVal = fmts[m.screenModeIdx].name
    audioVal = ActiveLabelOf(audioItems, "Por defecto")
    if audioItems.Count() > 1 then audioVal = audioVal + " (" + audioItems.Count().ToStr() + ")"
    subVal = ActiveLabelOf(subItems, "Apagados")
    if subItems.Count() > 1 and m.subLangIdx < 0 and SafeStr(m.nativeSubTrack) = ""
        subVal = "Apagados (" + (subItems.Count() - 1).ToStr() + " disp.)"
    end if

    rows = []
    if m.menuMode = "live"
        favVal = Tern(m.top.isFavorite = true, "En Favoritos", "Agregar")
        favIcon = Tern(m.top.isFavorite = true, "pkg:/images/ui/star_gold.png", "pkg:/images/ui/star_outline.png")
        rows.Push({ id: "guide",  icon: "pkg:/images/ui/categories.png", label: "Lista de canales",     val: "Abrir guía",     hasSub: false })
        rows.Push({ id: "audio",  icon: "pkg:/images/ui/audio.png",      label: "Idioma / Audio",       val: audioVal,         hasSub: true })
        rows.Push({ id: "subs",   icon: "pkg:/images/ui/subtitles.png",  label: "Subtítulos (CC)",      val: subVal,           hasSub: true })
        rows.Push({ id: "screen", icon: "pkg:/images/ui/fullscreen.png", label: "Formato de pantalla",  val: screenVal,        hasSub: true })
        rows.Push({ id: "fav",    icon: favIcon,                         label: "Favorito",             val: favVal,           hasSub: false })
        rows.Push({ id: "exit",   icon: "pkg:/images/ui/exit.png",       label: "Salir de TV en vivo",  val: "Inicio",         hasSub: false })
    else
        isPaused = (m.video <> invalid and m.video.state = "paused")
        playVal = Tern(isPaused, "Reanudar", "Pausar")
        playIcon = Tern(isPaused, "pkg:/images/ui/play.png", "pkg:/images/ui/pause.png")
        cfgs = SubSizeConfigs()
        subCfgVal = FmtOffset(m.subOffset) + " · " + cfgs[m.subSizeIdx].name
        qItems = GetQualityChoices()
        qVal = ActiveLabelOf(qItems, "Automática")
        if qItems.Count() > 1
            for each qi in qItems
                if qi.active = true and SafeStr(qi.shortLabel) <> ""
                    qVal = SafeStr(qi.shortLabel) + " (" + qItems.Count().ToStr() + " disp.)"
                    exit for
                end if
            end for
        end if
        rows.Push({ id: "playpause", icon: playIcon,                        label: "Reproducción",        val: playVal,   hasSub: false })
        rows.Push({ id: "audio",     icon: "pkg:/images/ui/audio.png",      label: "Idioma / Audio",      val: audioVal,  hasSub: true })
        rows.Push({ id: "subs",      icon: "pkg:/images/ui/subtitles.png",  label: "Subtítulos",          val: subVal,    hasSub: true })
        rows.Push({ id: "subcfg",    icon: "pkg:/images/ui/sliders.png",    label: "Sync y tamaño sub.",  val: subCfgVal, hasSub: true })
        rows.Push({ id: "screen",    icon: "pkg:/images/ui/fullscreen.png", label: "Formato de pantalla", val: screenVal, hasSub: true })
        rows.Push({ id: "exit",      icon: "pkg:/images/ui/exit.png",       label: "Salir del video",     val: "Volver",  hasSub: false })
    end if
    return rows
end function

sub SwitchVodVariantByIndex(targetIdx as Integer)
    if m.vodVariants = invalid or targetIdx < 0 or targetIdx >= m.vodVariants.Count() then return
    if targetIdx = m.vodVariantIdx then return
    hevcOk = (m.hardwareInfo <> invalid and m.hardwareInfo.hevc = true)
    vSel = m.vodVariants[targetIdx]
    if not hevcOk and not Hardware_CodecSupported(m.hardwareInfo, SafeStr(vSel.codec)) and PcBridge_LoadHost() = ""
        FlashAV("Tu Roku no soporta " + SafeStr(vSel.codec) + " (usa Puente PC)")
        return
    end if
    cur = CurPos()
    m.prevVodVariantIdx = m.vodVariantIdx
    m.prevVodSeekSec = cur
    m.manualVariantSwitch = true
    if cur > 3 then m.pendingVodSeek = cur
    m.preserveSubsOnPlay = (m.subLangIdx >= 0)
    m.vodVariantIdx = targetIdx
    m.vodUrlIdx = 0
    m.vodTotalBytes = 0&
    m.tsBaseSec = 0
    m.tsNeedsBaseDetect = false
    m.tsActiveAudioIdx = 0
    m.vodTargetAudioIdx = -1
    m.manualAudioSet = false
    m.autoAudioPicked = false
    m.vodIgnoreTerminal = true
    m.playingVod = false
    StopVodDurTask()
    StopTsProxy()
    m.tsAudioTracks = invalid
    if m.video <> invalid then m.video.control = "stop"
    SetVodPlaybackState("PLAYBACK_LOADING")
    m.spinner.visible = true
    if SafeStr(vSel.codec) <> "" then m.top.detectedVideoCodec = SafeStr(vSel.codec)
    UpdateVodOsdMeta()
    if not hevcOk and (vSel.score >= 20000 or not Hardware_CodecSupported(m.hardwareInfo, SafeStr(vSel.codec))) and PcBridge_LoadHost() <> ""
        TryStartVodViaBridge(vSel)
    else
        if m.bridgeUsed
            m.bridgeUsed = false
            m.playingBridge = false
            StopPcBridge()
        end if
        PlayVodUrl()
    end if
end sub

sub ApplyAudioChoice(it as Object)
    if it = invalid then return
    if it.kind = "native" and SafeStr(it.trackId) <> ""
        m.manualAudioSet = true
        m.video.audioTrack = SafeStr(it.trackId)
        FlashAV("Audio: " + SafeStr(it.label))
    else if it.kind = "tsidx" and it.idx <> invalid
        m.manualAudioSet = true
        m.vodTargetAudioIdx = it.idx
        m.tsActiveAudioIdx = it.idx
        curPos = CurPos()
        if curPos > 3 then m.pendingVodSeek = curPos
        m.preserveSubsOnPlay = true
        FlashAV("Audio: " + SafeStr(it.label))
        PlayVodUrlAt(m.vodUrlIdx)
    else if it.kind = "variant" and it.varIdx <> invalid
        m.manualAudioSet = true
        FlashAV("Cambiando audio: " + SafeStr(it.label))
        SwitchVodVariantByIndex(it.varIdx)
    else
        FlashAV("Audio único disponible")
    end if
end sub

sub ApplySubChoice(it as Object)
    if it = invalid then return
    if it.kind = "off"
        m.subLangIdx = -1
        m.nativeSubTrack = ""
        SubOff()
        if m.video.HasField("globalCaptionMode") then m.video.globalCaptionMode = "Off"
        if m.video.HasField("subtitleTrack") then m.video.subtitleTrack = ""
        FlashAV("Subtítulos: Apagados")
    else if it.kind = "srt"
        m.nativeSubTrack = ""
        if m.video.HasField("globalCaptionMode") then m.video.globalCaptionMode = "Off"
        m.subLangIdx = it.idx
        FlashAV("Subtítulos: " + SafeStr(it.label))
        LoadSub(SafeStr(it.url))
    else if it.kind = "native" and SafeStr(it.trackId) <> ""
        SubOff()
        m.subLangIdx = -1
        m.nativeSubTrack = SafeStr(it.trackId)
        if m.video.HasField("globalCaptionMode") then m.video.globalCaptionMode = "On"
        if m.video.HasField("subtitleTrack") then m.video.subtitleTrack = m.nativeSubTrack
        FlashAV("Subtítulos: " + SafeStr(it.label))
    end if
end sub

sub ApplySubItemChoice(subMode as String, it as Object)
    if it = invalid then return
    if subMode = "audio"
        ApplyAudioChoice(it)
    else if subMode = "subs"
        ApplySubChoice(it)
    else if subMode = "quality"
        if it.kind = "variant" and it.varIdx <> invalid
            FlashAV("Calidad: " + SafeStr(it.shortLabel))
            SwitchVodVariantByIndex(it.varIdx)
        else
            FlashAV(SafeStr(it.label))
        end if
    else if subMode = "screen"
        m.screenModeIdx = it.idx
        SavePlayerPrefInt("screen_mode", m.screenModeIdx)
        ApplyScreenFormat()
        FlashAV("Pantalla: " + SafeStr(it.label))
    else if subMode = "subcfg"
        if it.kind = "sync"
            NudgeSub(it.delta)
        else if it.kind = "syncReset"
            m.subOffset = 0.0
            m.subCueIdx = 0
            RenderSubAt(CurPos())
            FlashAV("Sub sync: 0.0s")
        else if it.kind = "subsizeCycle"
            cfgs = SubSizeConfigs()
            m.subSizeIdx = (m.subSizeIdx + 1) mod cfgs.Count()
            SavePlayerPrefInt("sub_size", m.subSizeIdx)
            ApplySubSize()
            FlashAV("Tamaño subtítulos: " + cfgs[m.subSizeIdx].name)
        else if it.kind = "subsize"
            m.subSizeIdx = it.idx
            SavePlayerPrefInt("sub_size", m.subSizeIdx)
            ApplySubSize()
            cfgs = SubSizeConfigs()
            FlashAV("Tamaño subtítulos: " + cfgs[m.subSizeIdx].name)
        end if
    end if
end sub

sub QuickCycleRow(rowId as String, stepDir as Integer)
    if rowId = "screen"
        fmts = ScreenFormats()
        m.screenModeIdx = (m.screenModeIdx + stepDir + fmts.Count()) mod fmts.Count()
        SavePlayerPrefInt("screen_mode", m.screenModeIdx)
        ApplyScreenFormat()
        FlashAV("Pantalla: " + fmts[m.screenModeIdx].name)
    else if rowId = "subcfg"
        NudgeSub(stepDir * 0.5)
    else if rowId = "audio" or rowId = "subs" or rowId = "quality"
        items = GetSubListForMode(rowId)
        if items.Count() <= 1
            if rowId = "quality" then FlashAV("Solo " + ActiveLabelOf(items, "esta calidad") + " en este título")
            return
        end if
        curIdx = 0
        for i = 0 to items.Count() - 1
            if items[i].active = true then curIdx = i : exit for
        end for
        nxtIdx = (curIdx + stepDir + items.Count()) mod items.Count()
        ApplySubItemChoice(rowId, items[nxtIdx])
    end if
end sub

sub UpdateVodBarFocus()
    if m.vodBarFocus = invalid then m.vodBarFocus = 0
    playFoc = (m.vodBarFocus = 0)
    setFoc  = (m.vodBarFocus = 1)
    if m.vodPlayRing <> invalid then m.vodPlayRing.blendColor = Tern(playFoc, "0xFFFFFFFF", "0xFFFFFF38")
    if m.vodPlayPillBg <> invalid then m.vodPlayPillBg.blendColor = Tern(playFoc, "0x4F01A3FF", "0x1E2438E6")
    if m.vodSettingsRing <> invalid then m.vodSettingsRing.blendColor = Tern(setFoc, "0xFFFFFFFF", "0xFFFFFF38")
    if m.vodSettingsBg <> invalid then m.vodSettingsBg.blendColor = Tern(setFoc, "0x4F01A3FF", "0x1E2438E6")
end sub

function HandleVodBarKey(key as String) as Boolean
    if key = "options" then return false
    if m.osdMode <> "vod" then return false
    if key = "left"
        m.vodBarFocus = 0
        ShowOSD()
        return true
    else if key = "right"
        m.vodBarFocus = 1
        ShowOSD()
        return true
    else if key = "up" or key = "down"
        ShowOSD()
        return true
    else if key = "OK"
        if m.osd.visible = true and m.vodBarFocus = 0
            if m.video.state = "paused"
                m.uiPaused = false
                m.video.control = "resume"
            else
                m.uiPaused = true
                m.video.control = "pause"
            end if
            ShowOSD()
        else
            OpenPlayerMenu("vod")
        end if
        return true
    end if
    return false
end function

function HandleMenuKey(key as String) as Boolean
    if not m.menuOpen then return false
    if key = "options" then return false
    m.menuRows = BuildPlayerMenuRows()
    if m.menuRows.Count() = 0 then return true
    if m.menuCursor >= m.menuRows.Count() then m.menuCursor = m.menuRows.Count() - 1
    if m.menuCursor < 0 then m.menuCursor = 0

    if m.menuSubMode <> ""
        m.menuSubItems = GetSubListForMode(m.menuSubMode)
        if m.menuSubItems.Count() = 0
            m.menuSubMode = ""
            RenderPlayerMenu()
            return true
        end if
        if m.menuSubCursor >= m.menuSubItems.Count() then m.menuSubCursor = m.menuSubItems.Count() - 1
        if m.menuSubCursor < 0 then m.menuSubCursor = 0

        if key = "back" or key = "left"
            m.menuSubMode = ""
            RenderPlayerMenu()
            return true
        else if key = "up"
            m.menuSubCursor = (m.menuSubCursor - 1 + m.menuSubItems.Count()) mod m.menuSubItems.Count()
            RenderPlayerMenu()
            return true
        else if key = "down"
            m.menuSubCursor = (m.menuSubCursor + 1) mod m.menuSubItems.Count()
            RenderPlayerMenu()
            return true
        else if key = "play"
            if m.osdMode = "vod"
                if m.video.state = "paused"
                    m.video.control = "resume"
                else
                    m.video.control = "pause"
                end if
                RenderPlayerMenu()
            end if
            return true
        else if key = "OK"
            chosen = m.menuSubItems[m.menuSubCursor]
            subMode = m.menuSubMode
            ApplySubItemChoice(subMode, chosen)
            if subMode = "quality" and chosen <> invalid and chosen.kind = "variant" and chosen.unsupported <> true
                ClosePlayerMenu()
                return true
            end if
            if subMode <> "subcfg"
                m.menuSubMode = ""
            end if
            RenderPlayerMenu()
            return true
        end if
        return true
    end if

    curRow = m.menuRows[m.menuCursor]
    if key = "back"
        ClosePlayerMenu()
        return true
    else if key = "up"
        m.menuCursor = (m.menuCursor - 1 + m.menuRows.Count()) mod m.menuRows.Count()
        RenderPlayerMenu()
        return true
    else if key = "down"
        m.menuCursor = (m.menuCursor + 1) mod m.menuRows.Count()
        RenderPlayerMenu()
        return true
    else if key = "left"
        QuickCycleRow(curRow.id, -1)
        RenderPlayerMenu()
        return true
    else if key = "right"
        QuickCycleRow(curRow.id, 1)
        RenderPlayerMenu()
        return true
    else if key = "play"
        if m.osdMode = "vod"
            if m.video.state = "paused"
                m.video.control = "resume"
            else
                m.video.control = "pause"
            end if
            RenderPlayerMenu()
        end if
        return true
    else if key = "OK"
        if curRow.id = "playpause"
            if m.video.state = "paused"
                m.video.control = "resume"
            else
                m.video.control = "pause"
            end if
            RenderPlayerMenu()
        else if curRow.id = "guide"
            ClosePlayerMenu()
            m.top.menuAction = "openGuide"
        else if curRow.id = "fav"
            m.top.menuAction = "toggleFav"
        else if curRow.id = "exit"
            ClosePlayerMenu()
            m.top.menuAction = "exitPlayer"
        else if curRow.hasSub = true
            m.menuSubMode = curRow.id
            m.menuSubItems = GetSubListForMode(m.menuSubMode)
            m.menuSubCursor = 0
            for i = 0 to m.menuSubItems.Count() - 1
                if m.menuSubItems[i].active = true then m.menuSubCursor = i : exit for
            end for
            RenderPlayerMenu()
        end if
        return true
    end if
    return true
end function

sub RenderPlayerMenu()
    if m.playerMenu = invalid then return
    m.playerMenu.RemoveChildren(m.playerMenu.GetChildren(-1, 0))
    if not m.menuOpen
        m.playerMenu.visible = false
        return
    end if
    wasMenuHidden = (not m.playerMenu.visible)
    m.playerMenu.visible = true
    if wasMenuHidden and m.menuInAnim <> invalid
        m.playerMenu.translation = [0, 28]
        m.playerMenu.opacity = 0.0
        m.menuInAnim.control = "stop"
        m.menuInAnim.control = "start"
    end if
    m.menuRows = BuildPlayerMenuRows()

    isSubCfg = (m.menuSubMode = "subcfg")
    scrim = m.playerMenu.CreateChild("Rectangle")
    scrim.width = 1920 : scrim.height = 1080 : scrim.color = Tern(isSubCfg, "0x05060C55", "0x05060C99")

    hasSub = (m.menuSubMode <> "")
    MAIN_W = 810
    SUB_W  = 590
    GAP_X  = 24
    TOTAL_W = Tern(hasSub, MAIN_W + GAP_X + SUB_W, MAIN_W)
    PANEL_X = Int((1920 - TOTAL_W) / 2)
    ROW_H = Tern(isSubCfg, 52, 66)
    ROW_STEP = Tern(isSubCfg, 58, 74)
    PANEL_H = 176 + m.menuRows.Count() * ROW_STEP
    if PANEL_H < 480 then PANEL_H = 480
    PANEL_Y = Tern(isSubCfg, 48, Int((1080 - PANEL_H) / 2))

    panelBorder = m.playerMenu.CreateChild("Poster")
    panelBorder.uri = "pkg:/images/ui/card_white.9.png"
    panelBorder.translation = [PANEL_X - 2, PANEL_Y - 2]
    panelBorder.width = MAIN_W + 4 : panelBorder.height = PANEL_H + 4
    panelBorder.blendColor = "0xFFFFFF38"

    panel = m.playerMenu.CreateChild("Poster")
    panel.uri = "pkg:/images/ui/card_white.9.png"
    panel.translation = [PANEL_X, PANEL_Y]
    panel.width = MAIN_W : panel.height = PANEL_H
    panel.blendColor = "0x121624EE"

    accent = m.playerMenu.CreateChild("Rectangle")
    accent.translation = [PANEL_X + 18, PANEL_Y + 28] : accent.width = 5 : accent.height = 68 : accent.color = THEME_ACCENT()

    hdrIcon = m.playerMenu.CreateChild("Poster")
    hdrIcon.uri = "pkg:/images/ui/gear.png"
    hdrIcon.translation = [PANEL_X + 36, PANEL_Y + 32]
    hdrIcon.width = 26 : hdrIcon.height = 26
    hdrIcon.loadWidth = 32 : hdrIcon.loadHeight = 32
    hdrIcon.loadDisplayMode = "scaleToFit"
    hdrIcon.blendColor = THEME_ACCENT_LT()

    hdrTitle = m.playerMenu.CreateChild("Label")
    hdrTitle.translation = [PANEL_X + 72, PANEL_Y + 26]
    hdrTitle.width = MAIN_W - 108 : hdrTitle.height = 38
    hdrTitle.text = "MENÚ DE REPRODUCCIÓN"
    hdrTitle.font = FormatMenuText("", 26, true)
    hdrTitle.color = THEME_ACCENT_LT()

    hdrSub = m.playerMenu.CreateChild("Label")
    hdrSub.translation = [PANEL_X + 36, PANEL_Y + 66]
    hdrSub.width = MAIN_W - 72 : hdrSub.height = 32
    hdrSub.text = SafeStr(m.top.channelName)
    hdrSub.font = FormatMenuText("", 21, false)
    hdrSub.color = THEME_MUTED()
    hdrSub.ellipsisText = "..."

    for i = 0 to m.menuRows.Count() - 1
        r = m.menuRows[i]
        ry = PANEL_Y + 114 + i * ROW_STEP
        foc = (i = m.menuCursor)
        if foc and not hasSub
            rRing = m.playerMenu.CreateChild("Poster")
            rRing.uri = "pkg:/images/ui/pill_white.9.png"
            rRing.translation = [PANEL_X + 24, ry - 2]
            rRing.width = MAIN_W - 48 : rRing.height = ROW_H + 4
            rRing.blendColor = "0xFFFFFF66"
        end if
        rbg = m.playerMenu.CreateChild("Poster")
        rbg.uri = "pkg:/images/ui/pill_white.9.png"
        rbg.translation = [PANEL_X + 26, ry]
        rbg.width = MAIN_W - 52 : rbg.height = ROW_H
        rbg.blendColor = Tern(foc, Tern(hasSub, "0x2E1065EA", THEME_ACCENT()), "0x1A2033D8")

        if foc
            rbar = m.playerMenu.CreateChild("Rectangle")
            rbar.translation = [PANEL_X + 34, ry + 14] : rbar.width = 4 : rbar.height = ROW_H - 28 : rbar.color = "0xFFFFFFFF"
        end if

        iconUri = SafeStr(r.icon)
        if iconUri <> ""
            rico = m.playerMenu.CreateChild("Poster")
            rico.uri = iconUri
            rico.translation = [PANEL_X + 48, ry + Int((ROW_H - 26) / 2)]
            rico.width = 26 : rico.height = 26
            rico.loadWidth = 32 : rico.loadHeight = 32
            rico.loadDisplayMode = "scaleToFit"
            if iconUri <> "pkg:/images/ui/star_gold.png"
                rico.blendColor = Tern(foc, "0xFFFFFFFF", "0xCBD5E1FF")
            end if
        end if

        rlbl = m.playerMenu.CreateChild("Label")
        rlbl.translation = [PANEL_X + 86, ry]
        rlbl.width = 290 : rlbl.height = ROW_H : rlbl.vertAlign = "center"
        rlbl.text = r.label
        rlbl.font = FormatMenuText("", 22, true)
        rlbl.color = "0xFFFFFFFF"

        valTxt = SafeStr(r.val)
        rval = m.playerMenu.CreateChild("Label")
        rval.translation = [PANEL_X + 382, ry]
        rval.width = Tern(r.hasSub = true, MAIN_W - 448, MAIN_W - 424)
        rval.height = ROW_H
        rval.vertAlign = "center" : rval.horizAlign = "right" : rval.ellipsisText = "..."
        rval.text = valTxt
        rval.font = FormatMenuText("", 20, foc)
        rval.color = Tern(foc, "0xFFFFFFFF", THEME_ACCENT_LT())

        if r.hasSub = true
            rchev = m.playerMenu.CreateChild("Poster")
            rchev.uri = "pkg:/images/ui/chevron_right.png"
            rchev.translation = [PANEL_X + MAIN_W - 58, ry + Int((ROW_H - 18) / 2)]
            rchev.width = 18 : rchev.height = 18
            rchev.loadWidth = 24 : rchev.loadHeight = 24
            rchev.loadDisplayMode = "scaleToFit"
            rchev.blendColor = Tern(foc, "0xFFFFFFFF", THEME_ACCENT_LT())
        end if
    end for

    hint = m.playerMenu.CreateChild("Label")
    hint.translation = [PANEL_X + 34, PANEL_Y + PANEL_H - 44]
    hint.width = MAIN_W - 68 : hint.height = 28
    hint.text = Tern(hasSub, "Arriba/Abajo Elegir   ·   OK Aplicar   ·   Izq / Atrás Volver", "Arriba/Abajo Elegir   ·   Izq/Der Cambiar   ·   OK Lista   ·   Atrás Cerrar")
    hint.font = FormatMenuText("", 18, false)
    hint.color = THEME_MUTED()

    if hasSub
        m.menuSubItems = GetSubListForMode(m.menuSubMode)
        SUB_X = PANEL_X + MAIN_W + GAP_X
        VISIBLE_SUB = Tern(isSubCfg, 8, 7)
        if m.menuSubCursor >= m.menuSubItems.Count() then m.menuSubCursor = m.menuSubItems.Count() - 1
        if m.menuSubCursor < 0 then m.menuSubCursor = 0
        startS = m.menuSubCursor - Int(VISIBLE_SUB / 2)
        if startS < 0 then startS = 0
        maxS = m.menuSubItems.Count() - VISIBLE_SUB
        if maxS < 0 then maxS = 0
        if startS > maxS then startS = maxS
        lastS = startS + VISIBLE_SUB - 1
        if lastS >= m.menuSubItems.Count() then lastS = m.menuSubItems.Count() - 1

        spanH = 148 + (lastS - startS + 1) * ROW_STEP
        if spanH < PANEL_H then spanH = PANEL_H

        sBorder = m.playerMenu.CreateChild("Poster")
        sBorder.uri = "pkg:/images/ui/card_white.9.png"
        sBorder.translation = [SUB_X - 2, PANEL_Y - 2]
        sBorder.width = SUB_W + 4 : sBorder.height = spanH + 4
        sBorder.blendColor = "0xFFFFFF38"

        spanel = m.playerMenu.CreateChild("Poster")
        spanel.uri = "pkg:/images/ui/card_white.9.png"
        spanel.translation = [SUB_X, PANEL_Y]
        spanel.width = SUB_W : spanel.height = spanH
        spanel.blendColor = "0x121624F2"

        sacc = m.playerMenu.CreateChild("Rectangle")
        sacc.translation = [SUB_X + 16, PANEL_Y + 34] : sacc.width = 4 : sacc.height = 40 : sacc.color = THEME_ACCENT_LT()

        subTitleMap = {
            audio: "IDIOMA / AUDIO",
            subs: "SUBTÍTULOS",
            subcfg: "SYNC SUBS (Actual: " + FmtOffset(m.subOffset) + ")",
            screen: "FORMATO DE PANTALLA",
            quality: "CALIDAD DE VIDEO"
        }
        sTitle = m.playerMenu.CreateChild("Label")
        sTitle.translation = [SUB_X + 32, PANEL_Y + 34]
        sTitle.width = SUB_W - 64 : sTitle.height = 40
        sTitle.text = SafeStr(subTitleMap[m.menuSubMode])
        sTitle.font = FormatMenuText("", 24, true)
        sTitle.color = THEME_ACCENT_LT()

        for j = startS to lastS
            si = m.menuSubItems[j]
            sy = PANEL_Y + 114 + (j - startS) * ROW_STEP
            sfoc = (j = m.menuSubCursor)
            sact = (si.active = true)
            if sfoc
                srRing = m.playerMenu.CreateChild("Poster")
                srRing.uri = "pkg:/images/ui/pill_white.9.png"
                srRing.translation = [SUB_X + 22, sy - 2]
                srRing.width = SUB_W - 44 : srRing.height = ROW_H + 4
                srRing.blendColor = "0xFFFFFF66"
            end if
            sbg = m.playerMenu.CreateChild("Poster")
            sbg.uri = "pkg:/images/ui/pill_white.9.png"
            sbg.translation = [SUB_X + 24, sy]
            sbg.width = SUB_W - 48 : sbg.height = ROW_H
            sbg.blendColor = Tern(sfoc, THEME_ACCENT(), Tern(sact, "0x2E1065E8", "0x1A2033D8"))

            if sact
                schk = m.playerMenu.CreateChild("Poster")
                schk.uri = "pkg:/images/ui/check.png"
                schk.translation = [SUB_X + 40, sy + Int((ROW_H - 20) / 2)]
                schk.width = 20 : schk.height = 20
                schk.loadWidth = 24 : schk.loadHeight = 24
                schk.loadDisplayMode = "scaleToFit"
                schk.blendColor = Tern(sfoc, "0xFFFFFFFF", THEME_ACCENT_LT())
            end if
            slbl = m.playerMenu.CreateChild("Label")
            slbl.translation = [SUB_X + 72, sy]
            slbl.width = SUB_W - 104 : slbl.height = ROW_H
            slbl.vertAlign = "center" : slbl.ellipsisText = "..."
            slbl.text = SafeStr(si.label)
            slbl.font = FormatMenuText("", 21, sfoc or sact)
            slbl.color = Tern(sfoc, "0xFFFFFFFF", Tern(sact, THEME_ACCENT_LT(), "0xE2E8F0FF"))
        end for
    end if
end sub

