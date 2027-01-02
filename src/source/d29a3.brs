function BuildQueryString(params as Object) as String
    parts = []
    for each key in params
        parts.push(key + "=" + EncodeUrl(params[key].toStr()))
    end for
    return parts.join("&")
end function
function EncodeUrl(str as String) as String
    encoded = ""
    for i = 0 to Len(str) - 1
        c = Mid(str, i + 1, 1)
        code = Asc(c)
        if (code >= 48 and code <= 57) or (code >= 65 and code <= 90) or (code >= 97 and code <= 122) or c = "-" or c = "_" or c = "." or c = "~"
            encoded += c
        else
            encoded += "%" + Right("0" + StrI(code, 16), 2).Upper()
        end if
    end for
    return encoded
end function
function GetDeviceId() as String
    devInfo = CreateObject("roDeviceInfo")
    return devInfo.GetChannelClientId()
end function
function GetAppVersion() as String
    return "1.0.0"
end function
function IsValidStr(s as Dynamic) as Boolean
    return s <> invalid and Type(s) = "String" and s <> ""
end function
function SafeStr(val as Dynamic) as String
    if val = invalid then return ""
    return val.ToStr()
end function
function FormatClock12h(dt = invalid as Dynamic) as String
    t = dt
    if t = invalid
        t = CreateObject("roDateTime")
        t.ToLocalTime()
    end if
    hr = t.GetHours()
    mn = t.GetMinutes()
    ampm = "AM"
    if hr >= 12 then ampm = "PM"
    h12 = hr mod 12
    if h12 = 0 then h12 = 12
    return h12.ToStr() + ":" + Right("0" + mn.ToStr(), 2) + " " + ampm
end function
function CanPlayVod() as Boolean
    m.hevcOk = true
    return true
end function
function HevcDetalle() as String
    di = CreateObject("roDeviceInfo")
    out = "codec="
    a = di.CanDecodeVideo({ "Codec": "hevc" })
    if a <> invalid and a.Result = true then out = out + "si" else out = out + "no"
    out = out + "  codec+ts="
    b = di.CanDecodeVideo({ "Codec": "hevc", "Container": "ts" })
    if b <> invalid and b.Result = true then out = out + "si" else out = out + "no"
    return out
end function
function StripLeadingZeros(s as String) as String
    res = SafeStr(s).Trim()
    if res = "" then return ""
    while Len(res) > 1 and Left(res, 1) = "0"
        res = Mid(res, 2)
    end while
    return res
end function
function ParseEpisodeCode(raw as String) as Object
    txt = SafeStr(raw).Trim()
    if txt = ""
        return { found: false, season: "", episode: "", prefix: "" }
    end if
    pats = [
        "(.*?)[\s\-\._]*[tT]\s*(\d{1,2})\s*[_\-\s]+\s*(\d{1,3})\b(.*)",
        "(.*?)[\s\-\._]*[sS]\s*(\d{1,2})\s*[eE]\s*(\d{1,3})\b(.*)",
        "(.*?)[\s\-\._]*(\d{1,2})[xX](\d{1,3})\b(.*)"
    ]
    for each pat in pats
        re = CreateObject("roRegex", pat, "i")
        if re <> invalid
            mArr = re.Match(txt)
            if mArr <> invalid and mArr.Count() >= 4
                pref = SafeStr(mArr[1]).Trim()
                while Len(pref) > 0
                    lastCh = Right(pref, 1)
                    if lastCh = "-" or lastCh = "_" or lastCh = "." or lastCh = ":" or lastCh = " "
                        pref = Left(pref, Len(pref) - 1)
                    else
                        exit while
                    end if
                end while
                sNum = StripLeadingZeros(SafeStr(mArr[2]))
                eNum = StripLeadingZeros(SafeStr(mArr[3]))
                return { found: true, season: sNum, episode: eNum, prefix: pref }
            end if
        end if
    end for
    return { found: false, season: "", episode: "", prefix: txt }
end function
function FormatVodEpisodeTitle(rawName as String, seasonHint = "" as String, epHint = "" as String, keepSeriesPrefix = false as Boolean) as String
    raw = SafeStr(rawName).Trim()
    parsed = ParseEpisodeCode(raw)
    sh = SafeStr(seasonHint).Trim()
    if sh <> ""
        sNum = StripLeadingZeros(sh)
    else
        sNum = parsed.season
    end if
    eh = SafeStr(epHint).Trim()
    if eh <> ""
        eNum = StripLeadingZeros(eh)
    else
        eNum = parsed.episode
    end if
    if sNum <> "" and eNum <> ""
        core = "Temporada " + sNum + ": Episodio " + eNum
        if keepSeriesPrefix and parsed.prefix <> ""
            return parsed.prefix + " · " + core
        end if
        return core
    end if
    if eNum <> ""
        reEpOnly = CreateObject("roRegex", "^(?:(?:e|ep|episodio)[\s\._\-]*)?\d{1,3}$", "i")
        if parsed.found or raw = "" or (reEpOnly <> invalid and reEpOnly.IsMatch(raw))
            return "Episodio " + eNum
        end if
    end if
    return raw
end function
