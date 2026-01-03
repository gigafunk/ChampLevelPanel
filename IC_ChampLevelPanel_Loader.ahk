; IC Champion Level Panel Addon Loader
; This file tells IC Script Hub how to load the addon

#Include %A_LineFile%\..\IC_ChampLevelPanel_Component.ahk

class IC_ChampLevelPanel_Loader
{
    static LoadAddon()
    {
        ; This function is called by IC Script Hub when loading addons
        ; The component file handles the actual GUI creation
        return true
    }
}

; Auto-load the addon
IC_ChampLevelPanel_Loader.LoadAddon()
