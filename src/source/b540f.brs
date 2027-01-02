function THEME_BG()          as String : return "0x06070BFF" : end function
function THEME_SURFACE()     as String : return "0x121624EB" : end function
function THEME_SURFACE2()    as String : return "0x1B2136F2" : end function
function THEME_LINE()        as String : return "0xFFFFFF30" : end function
function THEME_RAIL()        as String : return "0x101422E8" : end function
function THEME_TEXT()        as String : return "0xF8FAFCFF" : end function
function THEME_MUTED()       as String : return "0x9CA3B8FF" : end function
function THEME_MUTED2()      as String : return "0x6B7280FF" : end function
function THEME_ACCENT()      as String : return "0x4F01A3FF" : end function
function THEME_ACCENT_LT()   as String : return "0xD8B4FEFF" : end function
function THEME_ACCENT2()     as String : return "0x7E22CEFF" : end function
function THEME_LIVE()        as String : return "0xFF2E4CFF" : end function
function THEME_GREEN()       as String : return "0x34D399FF" : end function
function THEME_GOLD()        as String : return "0xFFC83DFF" : end function
function THEME_ERR_BG()      as String : return "0x261219FF" : end function
function THEME_ERR_LINE()    as String : return "0x4C1D2BFF" : end function
function THEME_ERR_ICON()    as String : return "0xFF5A6EFF" : end function
function ThemeScaledSize(size as Integer) as Integer
    if size <= 12 then return size + 2
    if size <= 32 then return size + 3
    return size + 2
end function
function ThemeFont(size as Integer, bold as Boolean) as Object
    if m.fontCache = invalid then m.fontCache = {}
    eff = ThemeScaledSize(size)
    key = eff.ToStr() + Tern(bold, "b", "r")
    if m.fontCache[key] <> invalid then return m.fontCache[key]
    f = CreateObject("roSGNode", "Font")
    if bold
        f.uri = "font:BoldSystemFontFile"
    else
        f.uri = "font:SystemFontFile"
    end if
    f.size = eff
    m.fontCache[key] = f
    return f
end function
function TextW(s as String, size as Integer) as Integer
    eff = ThemeScaledSize(size)
    return Int(Len(s) * eff * 0.56)
end function
function RAIL_W_COLLAPSED() as Integer : return 300 : end function
function RAIL_W_EXPANDED()  as Integer : return 300 : end function
function Tern(cond as Boolean, a as Dynamic, b as Dynamic) as Dynamic
    if cond then return a
    return b
end function
function PROXY_PORT() as Integer : return 8888 : end function
function GRID_COLS()     as Integer : return 5   : end function
function GRID_GAP()      as Integer : return 22  : end function
function TILE_W()        as Integer : return 282 : end function
function CH_TILE_H()     as Integer : return 158 : end function
function POSTER_TILE_H() as Integer : return 350 : end function
function TILE_LABEL_H()  as Integer : return 54  : end function
function VISIBLE_ROWS()  as Integer : return 2   : end function
