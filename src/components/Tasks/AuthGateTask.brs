sub init()
    m.top.functionName = "RunAuthGateTask"
end sub

sub RunAuthGateTask()
    BASE_URL = "https://xupertv-auth.hgar-fb.workers.dev"

    act = m.top.action
    if act = invalid then act = "pair"
    devId = m.top.deviceId
    if devId = invalid then devId = ""
    mdl = m.top.model
    if mdl = invalid then mdl = ""
    dname = m.top.deviceName
    if dname = invalid then dname = ""

    ut = CreateObject("roUrlTransfer")
    port = CreateObject("roMessagePort")
    if ut = invalid or port = invalid
        m.top.resultJson = "{""status"":""net_error""}"
        return
    end if

    ut.SetMessagePort(port)
    ut.SetCertificatesFile("common:/certs/ca-bundle.crt")
    ut.InitClientCertificates()
    ut.AddHeader("User-Agent", "XuperTV-Roku/51")
    ut.RetainBodyOnError(true)

    ok = false
    if act = "status"
        ut.SetUrl(BASE_URL + "/api/status?deviceId=" + ut.Escape(devId))
        ok = ut.AsyncGetToString()
    else if act = "trial"
        ut.SetUrl(BASE_URL + "/api/trial")
        ut.AddHeader("Content-Type", "application/json")
        body = FormatJson({ "deviceId": devId, "model": mdl, "name": dname })
        ok = ut.AsyncPostFromString(body)
    else
        ut.SetUrl(BASE_URL + "/api/pair")
        ut.AddHeader("Content-Type", "application/json")
        body = FormatJson({ "deviceId": devId, "model": mdl, "name": dname })
        ok = ut.AsyncPostFromString(body)
    end if

    if ok
        msg = wait(7000, port)
        if type(msg) = "roUrlEvent"
            httpCode = msg.GetResponseCode()
            resp = msg.GetString()
            if resp = invalid then resp = ""
            print "[XuperAuthGate] act="; act; " http="; httpCode; " resp="; Left(resp, 160)
            if httpCode = 200 and resp.Trim() <> ""
                m.top.resultJson = resp
                return
            end if
        else
            print "[XuperAuthGate] timeout act="; act
        end if
    else
        print "[XuperAuthGate] async failed act="; act
    end if

    m.top.resultJson = "{""status"":""net_error""}"
end sub
