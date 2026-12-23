sub init()
    m.top.functionName = "RunTranslate"
end sub

sub RunTranslate()
    txt = m.top.text
    if txt = invalid or txt.Trim() = ""
        m.top.translated = ""
        return
    end if
    snippet = Left(txt.Trim(), 900)
    ut = CreateObject("roUrlTransfer")
    if ut = invalid
        m.top.translated = ""
        return
    end if
    ut.SetCertificatesFile("common:/certs/ca-bundle.crt")
    ut.InitClientCertificates()
    url = "https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&tl=es&dt=t&q=" + ut.Escape(snippet)
    ut.SetUrl(url)
    port = CreateObject("roMessagePort")
    ut.SetMessagePort(port)
    if not ut.AsyncGetToString()
        m.top.translated = ""
        return
    end if
    ev = wait(5000, port)
    if type(ev) <> "roUrlEvent" or ev.GetResponseCode() <> 200
        ut.AsyncCancel()
        m.top.translated = ""
        return
    end if
    resp = ev.GetString()
    if resp = invalid or resp = ""
        m.top.translated = ""
        return
    end if
    arr = ParseJson(resp)
    if arr <> invalid and type(arr) = "roArray" and arr.Count() > 0 and type(arr[0]) = "roArray"
        out = ""
        for each seg in arr[0]
            if seg <> invalid and type(seg) = "roArray" and seg.Count() > 0 and seg[0] <> invalid
                out = out + seg[0].ToStr()
            end if
        end for
        m.top.translated = out.Trim()
        return
    end if
    m.top.translated = ""
end sub
