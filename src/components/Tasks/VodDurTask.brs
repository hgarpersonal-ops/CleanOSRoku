sub init()
    m.top.functionName = "RunVodDur"
end sub

sub RunVodDur()
    url = SafeStr(m.top.url).Trim()
    if url = "" then return
    headers = m.top.headers

    headPath = "tmp:/vd_h.ts"
    tailPath = "tmp:/vd_t.ts"

    res1 = FetchRangeToFile(url, headers, "bytes=0-65535", headPath)
    if res1 = invalid or res1.totalBytes <= 0&
        DeleteFile(headPath)
        return
    end if

    ba1 = CreateObject("roByteArray")
    if not ba1.ReadFile(headPath) or ba1.Count() < 564
        DeleteFile(headPath)
        return
    end if
    DeleteFile(headPath)

    p1 = ExtractPtsFromTs(ba1, true)
    if p1 < 0& then return

    totalBytes = res1.totalBytes
    tailStart = totalBytes - 131072&
    if tailStart < 0& then tailStart = 0&
    tailEnd = totalBytes - 1&
    rangeTail = "bytes=" + tailStart.ToStr().Trim() + "-" + tailEnd.ToStr().Trim()

    res2 = FetchRangeToFile(url, headers, rangeTail, tailPath)
    if res2 = invalid
        DeleteFile(tailPath)
        return
    end if

    ba2 = CreateObject("roByteArray")
    if not ba2.ReadFile(tailPath) or ba2.Count() < 564
        DeleteFile(tailPath)
        return
    end if
    DeleteFile(tailPath)

    p2 = ExtractPtsFromTs(ba2, false)
    if p2 < 0& then return

    diffPts = p2 - p1
    if diffPts < 0& then return
    durSec = Int(Val((diffPts \ 90000&).ToStr()))
    if durSec > 30 and durSec < 43200
        print "[XuperVOD] TS dur exact="; durSec; "s totalBytes="; totalBytes.ToStr().Trim()
        m.top.totalBytesStr = totalBytes.ToStr().Trim()
        m.top.duration = durSec
    end if
end sub

function FetchRangeToFile(url as String, headers as Object, rangeVal as String, outPath as String) as Dynamic
    ut = CreateObject("roUrlTransfer")
    ut.SetUrl(url)
    ut.SetCertificatesFile("common:/certs/ca-bundle.crt")
    ut.InitClientCertificates()
    if headers <> invalid
        for each k in headers
            if LCase(SafeStr(k)) <> "range"
                ut.AddHeader(SafeStr(k), SafeStr(headers[k]))
            end if
        end for
    end if
    ut.AddHeader("Range", rangeVal)
    port = CreateObject("roMessagePort")
    ut.SetMessagePort(port)
    if not ut.AsyncGetToFile(outPath) then return invalid
    msg = wait(6000, port)
    if msg = invalid
        ut.AsyncCancel()
        return invalid
    end if
    if type(msg) <> "roUrlEvent" then return invalid
    code = msg.GetResponseCode()
    if code <> 200 and code <> 206 then return invalid

    totalBytes = 0&
    hdrs = msg.GetResponseHeaders()
    if hdrs <> invalid
        for each hk in hdrs
            if LCase(SafeStr(hk)) = "content-range"
                cr = SafeStr(hdrs[hk]).Trim()
                sl = Instr(1, cr, "/")
                if sl > 0
                    totStr = Mid(cr, sl + 1).Trim()
                    totalBytes = ParseDurLong(totStr)
                end if
                exit for
            end if
        end for
    end if
    return { code: code, totalBytes: totalBytes }
end function

function ExtractPtsFromTs(ba as Object, wantFirst as Boolean) as LongInteger
    n = ba.Count()
    if n < 564 then return -1&
    off0 = -1
    maxOff = 187
    if maxOff > n - 377 then maxOff = n - 377
    for o = 0 to maxOff
        if ba[o] = &h47 and ba[o + 188] = &h47 and ba[o + 376] = &h47
            off0 = o
            exit for
        end if
    end for
    if off0 < 0 then return -1&

    best = -1&
    i = off0
    while i <= n - 188
        if ba[i] = &h47 and (ba[i + 1] and &h40) <> 0
            afc = (ba[i + 3] \ 16) and 3
            p = 4
            if afc = 3 then p = 5 + ba[i + 4]
            if afc <> 0 and afc <> 2 and p + 14 <= 188
                if ba[i + p] = 0 and ba[i + p + 1] = 0 and ba[i + p + 2] = 1
                    flags = ba[i + p + 7]
                    if (flags and &h80) <> 0
                        b0 = ba[i + p + 9]
                        b1 = ba[i + p + 10]
                        b2 = ba[i + p + 11]
                        b3 = ba[i + p + 12]
                        b4 = ba[i + p + 13]
                        if (b2 and 1) = 1 and (b4 and 1) = 1 and (b0 and 1) = 1
                            pts = (0& + (b0 and &h0E)) * 536870912&
                            pts = pts + (0& + b1) * 4194304&
                            pts = pts + (0& + (b2 and &hFE)) * 16384&
                            pts = pts + (0& + b3) * 128&
                            pts = pts + ((0& + b4) \ 2&)
                            if wantFirst then return pts
                            best = pts
                        end if
                    end if
                end if
            end if
        end if
        i = i + 188
    end while
    return best
end function

function ParseDurLong(s as String) as LongInteger
    res = 0&
    for i = 1 to Len(s)
        c = Asc(Mid(s, i, 1))
        if c >= 48 and c <= 57
            res = res * 10& + (c - 48)
        end if
    end for
    return res
end function
