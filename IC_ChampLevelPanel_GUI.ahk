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

; Multiplicative Stacking Calculator
Gui, ICScriptHub:Font, w700
Gui, ICScriptHub:Add, Text, x15 y+15, Multiplicative Stacking Calculator
Gui, ICScriptHub:Font, w400
Gui, ICScriptHub:Font, s8
Gui, ICScriptHub:Add, Text, x15 y+5 w450, Calculate total bonus from stacking percentages (e.g., 5 stacks of 102.5`% each)
Gui, ICScriptHub:Font, s9

; Input fields
Gui, ICScriptHub:Add, Text, x15 y+10, Stacks:
GUIFunctions.UseThemeTextColor("InputBoxTextColor")
Gui, ICScriptHub:Add, Edit, x+10 yp-3 w60 vIC_ChampLevelPanel_CalcStacks, 
GUIFunctions.UseThemeTextColor("DefaultTextColor")
Gui, ICScriptHub:Add, Text, x+15 yp+3, Percentage per stack:
GUIFunctions.UseThemeTextColor("InputBoxTextColor")
Gui, ICScriptHub:Add, Edit, x+10 yp-3 w60 vIC_ChampLevelPanel_CalcPercent, 
GUIFunctions.UseThemeTextColor("DefaultTextColor")
Gui, ICScriptHub:Add, Text, x+5 yp+3, `%

; Calculate button
Gui, ICScriptHub:Add, Button, x15 y+10 w100 h25 gIC_ChampLevelPanel_Calculate, Calculate
Gui, ICScriptHub:Add, Button, x+10 w100 h25 gIC_ChampLevelPanel_ClearCalc, Clear History

; History display
Gui, ICScriptHub:Add, Text, x15 y+15 w450 h2 0x10
Gui, ICScriptHub:Font, s8
Gui, ICScriptHub:Add, Text, x15 y+10, Recent Calculations (highest marked with *, check to pin):
Gui, ICScriptHub:Font, s9

; History item 1 - built from multiple colored text controls
Gui, ICScriptHub:Add, Checkbox, x15 y+5 vIC_ChampLevelPanel_Pin1 gIC_ChampLevelPanel_PinChanged, 
GUIFunctions.UseThemeTextColor("DefaultTextColor")  ; Star in default color
Gui, ICScriptHub:Add, Text, x+5 yp+3 w20 vIC_ChampLevelPanel_Star1,
GUIFunctions.UseThemeTextColor("DefaultTextColor")  ; Number in default
Gui, ICScriptHub:Add, Text, x+0 w30 vIC_ChampLevelPanel_Num1,
GUIFunctions.UseThemeTextColor("SpecialTextColor1")  ; "stacks x" in green
Gui, ICScriptHub:Add, Text, x+0 w60 vIC_ChampLevelPanel_Label1a, stacks x
GUIFunctions.UseThemeTextColor("DefaultTextColor")  ; Percentage in default
Gui, ICScriptHub:Add, Text, x+0 w50 vIC_ChampLevelPanel_Pct1,
GUIFunctions.UseThemeTextColor("SpecialTextColor1")  ; "=" in green
Gui, ICScriptHub:Add, Text, x+0 w20 vIC_ChampLevelPanel_Label1b, =
GUIFunctions.UseThemeTextColor("DefaultTextColor")  ; Total in default
Gui, ICScriptHub:Add, Text, x+0 w80 vIC_ChampLevelPanel_Total1,
GUIFunctions.UseThemeTextColor("SpecialTextColor1")  ; "total" in green
Gui, ICScriptHub:Add, Text, x+0 w40 vIC_ChampLevelPanel_Label1c, total
GUIFunctions.UseThemeTextColor("DefaultTextColor")

; History item 2
Gui, ICScriptHub:Add, Checkbox, x15 y+5 vIC_ChampLevelPanel_Pin2 gIC_ChampLevelPanel_PinChanged, 
GUIFunctions.UseThemeTextColor("DefaultTextColor")
Gui, ICScriptHub:Add, Text, x+5 yp+3 w20 vIC_ChampLevelPanel_Star2,
GUIFunctions.UseThemeTextColor("DefaultTextColor")
Gui, ICScriptHub:Add, Text, x+0 w30 vIC_ChampLevelPanel_Num2,
GUIFunctions.UseThemeTextColor("SpecialTextColor1")
Gui, ICScriptHub:Add, Text, x+0 w60 vIC_ChampLevelPanel_Label2a, stacks x
GUIFunctions.UseThemeTextColor("DefaultTextColor")
Gui, ICScriptHub:Add, Text, x+0 w50 vIC_ChampLevelPanel_Pct2,
GUIFunctions.UseThemeTextColor("SpecialTextColor1")
Gui, ICScriptHub:Add, Text, x+0 w20 vIC_ChampLevelPanel_Label2b, =
GUIFunctions.UseThemeTextColor("DefaultTextColor")
Gui, ICScriptHub:Add, Text, x+0 w80 vIC_ChampLevelPanel_Total2,
GUIFunctions.UseThemeTextColor("SpecialTextColor1")
Gui, ICScriptHub:Add, Text, x+0 w40 vIC_ChampLevelPanel_Label2c, total
GUIFunctions.UseThemeTextColor("DefaultTextColor")

; History item 3
Gui, ICScriptHub:Add, Checkbox, x15 y+5 vIC_ChampLevelPanel_Pin3 gIC_ChampLevelPanel_PinChanged, 
GUIFunctions.UseThemeTextColor("DefaultTextColor")
Gui, ICScriptHub:Add, Text, x+5 yp+3 w20 vIC_ChampLevelPanel_Star3,
GUIFunctions.UseThemeTextColor("DefaultTextColor")
Gui, ICScriptHub:Add, Text, x+0 w30 vIC_ChampLevelPanel_Num3,
GUIFunctions.UseThemeTextColor("SpecialTextColor1")
Gui, ICScriptHub:Add, Text, x+0 w60 vIC_ChampLevelPanel_Label3a, stacks x
GUIFunctions.UseThemeTextColor("DefaultTextColor")
Gui, ICScriptHub:Add, Text, x+0 w50 vIC_ChampLevelPanel_Pct3,
GUIFunctions.UseThemeTextColor("SpecialTextColor1")
Gui, ICScriptHub:Add, Text, x+0 w20 vIC_ChampLevelPanel_Label3b, =
GUIFunctions.UseThemeTextColor("DefaultTextColor")
Gui, ICScriptHub:Add, Text, x+0 w80 vIC_ChampLevelPanel_Total3,
GUIFunctions.UseThemeTextColor("SpecialTextColor1")
Gui, ICScriptHub:Add, Text, x+0 w40 vIC_ChampLevelPanel_Label3c, total
GUIFunctions.UseThemeTextColor("DefaultTextColor")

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

; Calculate button
IC_ChampLevelPanel_Calculate:
    g_ChampLevelPanel.CalculateStacking()
return

; Clear calculator history
IC_ChampLevelPanel_ClearCalc:
    g_ChampLevelPanel.ClearCalculatorHistory()
return

; Pin checkbox changed - check if too many are pinned
IC_ChampLevelPanel_PinChanged:
    g_ChampLevelPanel.CheckPinLimits()
return

; ############################################################
;           Finish Initialization After GUI Ready
; ############################################################
; CRITICAL: This must be at the end of the GUI file
; Enables component functionality after all GUI elements are created
; This prevents spurious slider/button events during GUI construction
g_ChampLevelPanel.FinishInitialization()

