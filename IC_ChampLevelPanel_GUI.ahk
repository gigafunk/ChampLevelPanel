; ############################################################
;                    Add tab to the GUI
; ############################################################
GUIFunctions.AddTab("Champ Leveler")

; ############################################################
;               Create the Gui of the tab here
; ############################################################
; Select the tab created above
Gui, ICScriptHub:Tab, Champ Leveler
GUIFunctions.UseThemeTextColor()

; Title section
Gui, ICScriptHub:Font, w700
Gui, ICScriptHub:Add, Text, x15 y+15, Champion Level Panel
Gui, ICScriptHub:Font, w400
Gui, ICScriptHub:Font, s8
Gui, ICScriptHub:Add, Text, x15 y+5 w450, Quick controls for spending gold on champion upgrades
Gui, ICScriptHub:Font, s9

; Separator
Gui, ICScriptHub:Add, Text, x15 y+10 w450 h2 0x10

; Formation Seat Selection
Gui, ICScriptHub:Font, w700
Gui, ICScriptHub:Add, Text, x15 y+15, Formation Seats to Level
Gui, ICScriptHub:Font, w400
Gui, ICScriptHub:Font, s8
Gui, ICScriptHub:Add, Text, x15 y+5 w450, Select which formation seats to upgrade (F1-F12):
Gui, ICScriptHub:Font, s9

; Row 1: Seats 1-6
Gui, ICScriptHub:Add, Checkbox, x15 y+10 vIC_ChampLevelPanel_Seat1 Checked1, F1
Gui, ICScriptHub:Add, Checkbox, x+15 vIC_ChampLevelPanel_Seat2 Checked1, F2
Gui, ICScriptHub:Add, Checkbox, x+15 vIC_ChampLevelPanel_Seat3 Checked1, F3
Gui, ICScriptHub:Add, Checkbox, x+15 vIC_ChampLevelPanel_Seat4 Checked1, F4
Gui, ICScriptHub:Add, Checkbox, x+15 vIC_ChampLevelPanel_Seat5 Checked1, F5
Gui, ICScriptHub:Add, Checkbox, x+15 vIC_ChampLevelPanel_Seat6 Checked1, F6

; Row 2: Seats 7-12
Gui, ICScriptHub:Add, Checkbox, x15 y+10 vIC_ChampLevelPanel_Seat7 Checked1, F7
Gui, ICScriptHub:Add, Checkbox, x+15 vIC_ChampLevelPanel_Seat8 Checked1, F8
Gui, ICScriptHub:Add, Checkbox, x+15 vIC_ChampLevelPanel_Seat9 Checked1, F9
Gui, ICScriptHub:Add, Checkbox, x+15 vIC_ChampLevelPanel_Seat10 Checked1, F10
Gui, ICScriptHub:Add, Checkbox, x+15 vIC_ChampLevelPanel_Seat11 Checked1, F11
Gui, ICScriptHub:Add, Checkbox, x+15 vIC_ChampLevelPanel_Seat12 Checked1, F12

; Quick select buttons
Gui, ICScriptHub:Add, Button, x15 y+10 w80 h25 gIC_ChampLevelPanel_SelectAll, All
Gui, ICScriptHub:Add, Button, x+10 w80 h25 gIC_ChampLevelPanel_SelectNone, None
Gui, ICScriptHub:Add, Button, x+10 w140 h25 gIC_ChampLevelPanel_RefreshFormation, Refresh Formation

; Separator
Gui, ICScriptHub:Add, Text, x15 y+15 w450 h2 0x10

; One-time leveling section
Gui, ICScriptHub:Font, w700
Gui, ICScriptHub:Add, Text, x15 y+15, One-Time Leveling
Gui, ICScriptHub:Font, w400
Gui, ICScriptHub:Add, Button, x15 y+10 w200 h35 gIC_ChampLevelPanel_LevelAllNow, Level Selected Champions Now
Gui, ICScriptHub:Font, s8
Gui, ICScriptHub:Add, Text, x+15 yp+8 w230, Spend all available gold (burst mode)
Gui, ICScriptHub:Font, s9

; Burst rounds control
Gui, ICScriptHub:Add, Text, x15 y+15, Number of rounds per burst:
Gui, ICScriptHub:Add, Slider, x15 y+5 w180 h30 vIC_ChampLevelPanel_BurstRounds Range1-10 TickInterval1 ToolTip gIC_ChampLevelPanel_BurstRoundsChanged, 5
Gui, ICScriptHub:Add, Text, x+10 yp+5 w60 vIC_ChampLevelPanel_BurstRoundsText Center, 5 rounds

; Separator
Gui, ICScriptHub:Add, Text, x15 y+15 w450 h2 0x10

; Continuous auto-level section
Gui, ICScriptHub:Font, w700
Gui, ICScriptHub:Add, Text, x15 y+15, Continuous Auto-Leveling
Gui, ICScriptHub:Font, w400
Gui, ICScriptHub:Add, Button, x15 y+10 w120 h35 gIC_ChampLevelPanel_StartAuto, Start Auto-Leveling
Gui, ICScriptHub:Add, Button, x+10 w120 h35 gIC_ChampLevelPanel_StopAuto, Stop Auto-Leveling
Gui, ICScriptHub:Add, Text, x+15 yp+8 w180 vIC_ChampLevelPanel_StatusText, Status: Stopped

; Update interval controls
Gui, ICScriptHub:Add, Text, x15 y+20, Interval between key presses (seconds):
Gui, ICScriptHub:Add, Slider, x15 y+5 w180 h30 vIC_ChampLevelPanel_Interval Range5-50 TickInterval5 ToolTip gIC_ChampLevelPanel_IntervalChanged, 10
Gui, ICScriptHub:Add, Text, x+10 yp+5 w60 vIC_ChampLevelPanel_IntervalText Center, 1 sec

; Tooltips
GUIFunctions.AddToolTip("IC_ChampLevelPanel_RefreshFormation", "Auto-select only deployed champions")

; Separator
Gui, ICScriptHub:Add, Text, x15 y+15 w450 h2 0x10

; Calculator Slot 1 (no title needed - layout is self-explanatory)
Gui, ICScriptHub:Add, GroupBox, x15 y+10 w450 h50, Calculation 1
GUIFunctions.UseThemeTextColor("InputBoxTextColor")
Gui, ICScriptHub:Add, Edit, xp+10 yp+20 w50 vIC_ChampLevelPanel_CalcStacks1, 
GUIFunctions.UseThemeTextColor("DefaultTextColor")
Gui, ICScriptHub:Add, Text, x+5 yp+3, stacks of
GUIFunctions.UseThemeTextColor("InputBoxTextColor")
Gui, ICScriptHub:Add, Edit, x+5 yp-3 w50 vIC_ChampLevelPanel_CalcPercent1, 
GUIFunctions.UseThemeTextColor("DefaultTextColor")
Gui, ICScriptHub:Add, Text, x+5 yp+3, `% =
Gui, ICScriptHub:Add, Text, x+10 w80 vIC_ChampLevelPanel_CalcResult1,
Gui, ICScriptHub:Add, Text, x+5 w40, total
Gui, ICScriptHub:Add, Text, x+10 w20 vIC_ChampLevelPanel_CalcStar1,

; Calculator Slot 2
Gui, ICScriptHub:Add, GroupBox, x15 y+5 w450 h50, Calculation 2
GUIFunctions.UseThemeTextColor("InputBoxTextColor")
Gui, ICScriptHub:Add, Edit, xp+10 yp+20 w50 vIC_ChampLevelPanel_CalcStacks2, 
GUIFunctions.UseThemeTextColor("DefaultTextColor")
Gui, ICScriptHub:Add, Text, x+5 yp+3, stacks of
GUIFunctions.UseThemeTextColor("InputBoxTextColor")
Gui, ICScriptHub:Add, Edit, x+5 yp-3 w50 vIC_ChampLevelPanel_CalcPercent2, 
GUIFunctions.UseThemeTextColor("DefaultTextColor")
Gui, ICScriptHub:Add, Text, x+5 yp+3, `% =
Gui, ICScriptHub:Add, Text, x+10 w80 vIC_ChampLevelPanel_CalcResult2,
Gui, ICScriptHub:Add, Text, x+5 w40, total
Gui, ICScriptHub:Add, Text, x+10 w20 vIC_ChampLevelPanel_CalcStar2,

; Calculator Slot 3
Gui, ICScriptHub:Add, GroupBox, x15 y+5 w450 h50, Calculation 3
GUIFunctions.UseThemeTextColor("InputBoxTextColor")
Gui, ICScriptHub:Add, Edit, xp+10 yp+20 w50 vIC_ChampLevelPanel_CalcStacks3, 
GUIFunctions.UseThemeTextColor("DefaultTextColor")
Gui, ICScriptHub:Add, Text, x+5 yp+3, stacks of
GUIFunctions.UseThemeTextColor("InputBoxTextColor")
Gui, ICScriptHub:Add, Edit, x+5 yp-3 w50 vIC_ChampLevelPanel_CalcPercent3, 
GUIFunctions.UseThemeTextColor("DefaultTextColor")
Gui, ICScriptHub:Add, Text, x+5 yp+3, `% =
Gui, ICScriptHub:Add, Text, x+10 w80 vIC_ChampLevelPanel_CalcResult3,
Gui, ICScriptHub:Add, Text, x+5 w40, total
Gui, ICScriptHub:Add, Text, x+10 w20 vIC_ChampLevelPanel_CalcStar3,


Gui, ICScriptHub:Add, Text, x15 y+15 w450 h2 0x10

; Calculate and Clear buttons side by side
Gui, ICScriptHub:Add, Button, x15 y+10 w100 h25 gIC_ChampLevelPanel_CalcChanged, Calculate
Gui, ICScriptHub:Add, Button, x+10 w100 h25 gIC_ChampLevelPanel_ClearCalc, Clear

; ############################################################
;           Finish Initialization After GUI Ready
; ############################################################
; CRITICAL: This must happen BEFORE any label handlers (label:)
; In AHK v1, the auto-execute section ends at the first label
; So this MUST come before the button handlers!

g_ChampLevelPanel.FinishInitialization()

; ############################################################
;                    Button Handlers
; ############################################################

; Button handler for one-time level up
IC_ChampLevelPanel_LevelAllNow:
    IC_ChampLevelPanel_Functions.LevelUpSelectedChampions()
return

; Button handler for start auto-leveling
IC_ChampLevelPanel_StartAuto:
    g_ChampLevelPanel.StartAutoLevel()
return

; Button handler for stop auto-leveling
IC_ChampLevelPanel_StopAuto:
    g_ChampLevelPanel.StopAutoLevel()
return

; Slider change handler
IC_ChampLevelPanel_IntervalChanged:
    GuiControlGet, rawInterval, ICScriptHub:, IC_ChampLevelPanel_Interval
    ; Slider is in tenths (5-50), convert to seconds (0.5-5.0)
    intervalSeconds := rawInterval / 10.0
    GuiControl, ICScriptHub:, IC_ChampLevelPanel_IntervalText, %intervalSeconds% sec
    g_ChampLevelPanel.UpdateInterval()
return

; Burst rounds slider handler
IC_ChampLevelPanel_BurstRoundsChanged:
    GuiControlGet, rounds, ICScriptHub:, IC_ChampLevelPanel_BurstRounds
    GuiControl, ICScriptHub:, IC_ChampLevelPanel_BurstRoundsText, %rounds% rounds
return

; Select All button
IC_ChampLevelPanel_SelectAll:
    Loop, 12
    {
        GuiControl, ICScriptHub:, IC_ChampLevelPanel_Seat%A_Index%, 1
    }
return

; Select None button
IC_ChampLevelPanel_SelectNone:
    Loop, 12
    {
        GuiControl, ICScriptHub:, IC_ChampLevelPanel_Seat%A_Index%, 0
    }
return

; Refresh Formation button - auto-detect deployed champions
IC_ChampLevelPanel_RefreshFormation:
    IC_ChampLevelPanel_Functions.RefreshFormationCheckboxes()
return

; Calculator change handler - recalculates all slots when any input changes
IC_ChampLevelPanel_CalcChanged:
    g_ChampLevelPanel.RecalculateAllSlots()
return

; Clear calculator - clears all input fields and results
IC_ChampLevelPanel_ClearCalc:
    g_ChampLevelPanel.ClearAllSlots()
return

