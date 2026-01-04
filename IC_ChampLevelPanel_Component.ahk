; ============================================================================
; IC Champion Level Panel - Component
; ============================================================================
; Description:
;   Main component class for the Champion Level Panel addon. Provides smart
;   controls for leveling champions using formation hotkeys (F1-F12) with
;   both burst and continuous auto-leveling modes.
;
; Features:
;   - One-time burst leveling (spend all available gold)
;   - Continuous auto-leveling (rotate through selected champions)
;   - Smart formation detection (auto-detect deployed vs benched)
;   - Multiplicative stacking calculator with history tracking
;   - Pin/unpin calculation results for comparison
;
; Dependencies:
;   - IC_ChampLevelPanel_Functions.ahk
;   - IC Script Hub framework
;
; Author: AI-assisted development
; License: MIT (adjust as needed for your project)
; Version: 0.1.0
; ============================================================================

#include *i %A_LineFile%\..\IC_ChampLevelPanel_Functions.ahk

; ============================================================================
; Global Initialization
; ============================================================================

; Global controller class instance
global g_ChampLevelPanel := new IC_ChampLevelPanel_Component

; ============================================================================
; Class: IC_ChampLevelPanel_Component
; ============================================================================
; Main component class that manages all champion leveling functionality
; and calculator features.
; ============================================================================

class IC_ChampLevelPanel_Component
{
    ; ========================================================================
    ; Class Properties
    ; ========================================================================
    
    ; Auto-leveling state
    AutoLevelActive := false        ; Whether auto-leveling is currently running
    AutoLevelInterval := 1000       ; Interval between key presses (milliseconds)
    CurrentSeatIndex := 1           ; Current position in rotation
    SelectedSeats := []             ; Array of selected F-keys
    TimerFunction := ""             ; Bound method reference for timer
    IsInitialized := false          ; Prevents auto-start during load
    
    ; Constants
    static MAX_CALC_SLOTS := 3      ; Number of calculator slots
    
    ; ========================================================================
    ; Constructor
    ; ========================================================================
    ; Initializes the component.
    ; Note: IsInitialized remains false until FinishInitialization() is called
    ; ========================================================================
    __New()
    {
        ; Create a bound method for the timer to call
        ; This ensures 'this' refers to the class instance when timer fires
        this.TimerFunction := ObjBindMethod(this, "DoNextLevel")
        
        ; NOTE: IsInitialized stays false until GUI is fully constructed
        ; This prevents spurious slider change events during GUI creation
    }
    
    ; ========================================================================
    ; Post-Construction Initialization
    ; ========================================================================
    ; Called after GUI is fully constructed to enable functionality.
    ; This prevents spurious events during GUI creation.
    ; ========================================================================
    FinishInitialization()
    {
        this.IsInitialized := true
    }
    
    ; ========================================================================
    ; Auto-Leveling Methods
    ; ========================================================================
    
    ; ------------------------------------------------------------------------
    ; Method: StartAutoLevel
    ; ------------------------------------------------------------------------
    ; Starts continuous auto-leveling mode. Rotates through selected seats
    ; at the configured interval.
    ; ------------------------------------------------------------------------
    StartAutoLevel()
    {
        ; Safety check: Don't start if not properly initialized
        if (!this.IsInitialized)
            return
        
        ; Only start if not already active
        if (!this.AutoLevelActive)
        {
            ; Initialize key maps and process connection
            IC_ChampLevelPanel_Functions.InitializeKeyMaps()
            IC_ChampLevelPanel_Functions.InitializeProcess()
            
            ; Get interval from GUI slider (in tenths: 5-50 = 0.5-5.0 seconds)
            GuiControlGet, rawInterval, ICScriptHub:, IC_ChampLevelPanel_Interval
            intervalSeconds := rawInterval / 10.0
            this.AutoLevelInterval := intervalSeconds * 1000
            
            ; Get the list of selected formation seats
            this.SelectedSeats := IC_ChampLevelPanel_Functions.GetSelectedSeats()
            
            ; Validate that at least one seat is selected
            if (this.SelectedSeats.MaxIndex() == "" || this.SelectedSeats.MaxIndex() == 0)
            {
                MsgBox, No seats selected! Please check at least one formation seat.
                return
            }
            
            ; Reset rotation to first seat
            this.CurrentSeatIndex := 1
            
            ; Update state and UI
            this.AutoLevelActive := true
            GuiControl, ICScriptHub:, IC_ChampLevelPanel_StatusText, Status: Running
            
            ; Start the timer using bound method
            ; This pattern matches the IC Script Hub Coms system
            timerFnc := this.TimerFunction
            SetTimer, %timerFnc%, % this.AutoLevelInterval
        }
    }
    
    ; ------------------------------------------------------------------------
    ; Method: StopAutoLevel
    ; ------------------------------------------------------------------------
    ; Stops continuous auto-leveling mode.
    ; ------------------------------------------------------------------------
    StopAutoLevel()
    {
        this.AutoLevelActive := false
        GuiControl, ICScriptHub:, IC_ChampLevelPanel_StatusText, Status: Stopped
        
        ; Stop the timer
        timerFnc := this.TimerFunction
        SetTimer, %timerFnc%, Off
    }
    
    ; ------------------------------------------------------------------------
    ; Method: UpdateInterval
    ; ------------------------------------------------------------------------
    ; Updates the auto-leveling interval from the GUI slider.
    ; If auto-leveling is active, restarts the timer with the new interval.
    ; 
    ; Note: Slider range is 5-50 (representing 0.5-5.0 seconds in tenths)
    ; ------------------------------------------------------------------------
    UpdateInterval()
    {
        ; Safety: Don't process during initial GUI construction
        if (!this.IsInitialized)
            return
        
        ; Get raw value from slider (in tenths: 5 = 0.5 sec, 50 = 5.0 sec)
        GuiControlGet, rawInterval, ICScriptHub:, IC_ChampLevelPanel_Interval
        
        ; Convert to seconds
        intervalSeconds := rawInterval / 10.0
        
        ; Update display text
        GuiControl, ICScriptHub:, IC_ChampLevelPanel_IntervalText, %intervalSeconds% sec
        
        ; Update stored interval value (convert seconds to milliseconds)
        this.AutoLevelInterval := intervalSeconds * 1000
        
        ; If auto-leveling is active, restart timer with new interval
        if (this.AutoLevelActive)
        {
            timerFnc := this.TimerFunction
            SetTimer, %timerFnc%, Off
            SetTimer, %timerFnc%, % this.AutoLevelInterval
        }
    }
    
    ; ------------------------------------------------------------------------
    ; Method: DoNextLevel (PRIVATE)
    ; ------------------------------------------------------------------------
    ; Called by the timer to level the next champion in rotation.
    ; This is the core loop for continuous auto-leveling.
    ; ------------------------------------------------------------------------
    DoNextLevel()
    {
        ; Safety check: only run if auto-leveling is active
        if (!this.AutoLevelActive)
            return
        
        ; Refresh selected seats in case user changed checkboxes
        this.SelectedSeats := IC_ChampLevelPanel_Functions.GetSelectedSeats()
        
        ; Get current seat count
        maxIndex := this.SelectedSeats.MaxIndex()
        
        ; If no seats selected, stop auto-leveling
        if (maxIndex == "" || maxIndex == 0)
        {
            this.StopAutoLevel()
            return
        }
        
        ; Bounds check: wrap to first seat if needed
        if (this.CurrentSeatIndex > maxIndex)
        {
            this.CurrentSeatIndex := 1
        }
        
        ; Get the F-key for current seat
        currentKey := this.SelectedSeats[this.CurrentSeatIndex]
        
        ; Send the key press to the game
        IC_ChampLevelPanel_Functions.SendSingleKeyPress(currentKey)
        
        ; Advance to next seat (with wraparound)
        this.CurrentSeatIndex++
        if (this.CurrentSeatIndex > maxIndex)
        {
            this.CurrentSeatIndex := 1
        }
    }
    
    ; ========================================================================
    ; Calculator Methods
    ; ========================================================================
    
    ; ------------------------------------------------------------------------
    ; Method: RecalculateAllSlots
    ; ------------------------------------------------------------------------
    ; Recalculates all 3 calculator slots and updates the display with star
    ; marking for the highest result.
    ; Called whenever any input field changes.
    ; ------------------------------------------------------------------------
    RecalculateAllSlots()
    {
        ; Safety: Don't process during initial GUI construction
        if (!this.IsInitialized)
            return
        
        maxBonus := 0
        maxSlot := 0
        
        ; Calculate each slot and track the highest
        Loop, % this.MAX_CALC_SLOTS
        {
            slotNum := A_Index
            
            ; Get input values from GUI
            GuiControlGet, stacks, ICScriptHub:, IC_ChampLevelPanel_CalcStacks%slotNum%
            GuiControlGet, percent, ICScriptHub:, IC_ChampLevelPanel_CalcPercent%slotNum%
            
            ; Validate inputs
            if (stacks == "" || percent == "")
            {
                ; Empty slot - clear result
                GuiControl, ICScriptHub:, IC_ChampLevelPanel_CalcResult%slotNum%,
                continue
            }
            
            ; Validate that inputs are numbers
            if stacks is not number
            {
                GuiControl, ICScriptHub:, IC_ChampLevelPanel_CalcResult%slotNum%, Invalid
                continue
            }
            
            if percent is not number
            {
                GuiControl, ICScriptHub:, IC_ChampLevelPanel_CalcResult%slotNum%, Invalid
                continue
            }
            
            ; Calculate multiplicative stacking
            ; Formula: (1 + percent/100) ^ stacks - 1, converted to percentage
            multiplier := (1 + (percent / 100)) ** stacks
            totalBonus := (multiplier - 1) * 100
            totalBonus := Round(totalBonus, 2)
            
            ; Update result display
            resultText := totalBonus . "%"
            GuiControl, ICScriptHub:, IC_ChampLevelPanel_CalcResult%slotNum%, %resultText%
            
            ; Track highest for star marking
            if (totalBonus > maxBonus)
            {
                maxBonus := totalBonus
                maxSlot := slotNum
            }
        }
        
        ; Update star indicators (only highest gets a star)
        Loop, % this.MAX_CALC_SLOTS
        {
            slotNum := A_Index
            star := (slotNum == maxSlot && maxBonus > 0) ? "*" : ""
            GuiControl, ICScriptHub:, IC_ChampLevelPanel_CalcStar%slotNum%, %star%
        }
    }
    
    ; ------------------------------------------------------------------------
    ; Method: ClearAllSlots
    ; ------------------------------------------------------------------------
    ; Clears all calculator input fields and results.
    ; Called when Clear button is clicked.
    ; ------------------------------------------------------------------------
    ClearAllSlots()
    {
        ; Safety: Don't process during initial GUI construction
        if (!this.IsInitialized)
            return
        
        ; Clear all input fields and results
        Loop, % this.MAX_CALC_SLOTS
        {
            slotNum := A_Index
            GuiControl, ICScriptHub:, IC_ChampLevelPanel_CalcStacks%slotNum%,
            GuiControl, ICScriptHub:, IC_ChampLevelPanel_CalcPercent%slotNum%,
            GuiControl, ICScriptHub:, IC_ChampLevelPanel_CalcResult%slotNum%,
            GuiControl, ICScriptHub:, IC_ChampLevelPanel_CalcStar%slotNum%,
        }
    }
}
