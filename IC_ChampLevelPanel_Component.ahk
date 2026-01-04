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
    
    ; Calculator state
    CalcHistory := []               ; Last 3 calculations
    PinCounter := 0                 ; Track pinning order for FIFO unpinning
    NextSlotToReplace := 1          ; Rotation cursor for unpinned mode
    
    ; Constants
    static MAX_HISTORY_SLOTS := 3   ; Number of calculator history slots
    static MAX_PINNED_SLOTS := 2    ; Maximum number of pinnable slots
    
    ; ========================================================================
    ; Constructor
    ; ========================================================================
    ; Initializes the component and sets up calculator history.
    ; Note: IsInitialized remains false until FinishInitialization() is called
    ; ========================================================================
    __New()
    {
        ; Create a bound method for the timer to call
        ; This ensures 'this' refers to the class instance when timer fires
        this.TimerFunction := ObjBindMethod(this, "DoNextLevel")
        
        ; NOTE: IsInitialized stays false until GUI is fully constructed
        ; This prevents spurious slider change events during GUI creation
        
        ; Initialize empty history slots
        ; Each slot stores: {stacks, percent, total, pinned, pinnedOrder}
        Loop, % this.MAX_HISTORY_SLOTS
        {
            this.CalcHistory.Push({stacks: "", percent: "", total: "", pinned: false, pinnedOrder: 0})
        }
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
    ; Method: CalculateStacking
    ; ------------------------------------------------------------------------
    ; Calculates multiplicative stacking bonus and adds result to history.
    ; Formula: (1 + percent/100) ^ stacks - 1, converted to percentage
    ; ------------------------------------------------------------------------
    CalculateStacking()
    {
        ; Get input values from GUI
        GuiControlGet, stacks, ICScriptHub:, IC_ChampLevelPanel_CalcStacks
        GuiControlGet, percent, ICScriptHub:, IC_ChampLevelPanel_CalcPercent
        
        ; Validate that both fields have values
        if (stacks == "" || percent == "")
        {
            MsgBox, Please enter both stacks and percentage values.
            return
        }
        
        ; Validate that stacks is a number
        if stacks is not number
        {
            MsgBox, Stacks must be a number.
            return
        }
        
        ; Validate that percent is a number
        if percent is not number
        {
            MsgBox, Percentage must be a number.
            return
        }
        
        ; Calculate multiplicative stacking
        ; Example: 5 stacks of 102.5% = (1.025)^5 = 1.1314 = 13.14% total bonus
        multiplier := (1 + (percent / 100)) ** stacks
        totalBonus := (multiplier - 1) * 100
        
        ; Round to 2 decimal places for display
        totalBonus := Round(totalBonus, 2)
        
        ; Create result object
        newResult := {stacks: stacks, percent: percent, total: totalBonus, pinned: false, pinnedOrder: 0}
        
        ; Determine which slot to replace
        slotToReplace := this._FindSlotToReplace()
        
        ; If all slots are pinned, show error and abort
        if (slotToReplace == 0)
        {
            MsgBox, All history slots are pinned! Unpin at least one slot to add new calculations.
            return
        }
        
        ; Replace the selected slot
        this.CalcHistory[slotToReplace] := newResult
        
        ; Update the display
        this.UpdateCalculatorDisplay()
    }
    
    ; ------------------------------------------------------------------------
    ; Method: _FindSlotToReplace (PRIVATE)
    ; ------------------------------------------------------------------------
    ; Determines which history slot should be replaced with a new calculation.
    ; Uses different logic depending on whether any slots are pinned.
    ;
    ; Returns:
    ;   Integer - Slot number to replace (1-3), or 0 if all slots are pinned
    ; ------------------------------------------------------------------------
    _FindSlotToReplace()
    {
        ; Check if any slots are currently pinned
        anyPinned := false
        Loop, % this.MAX_HISTORY_SLOTS
        {
            if (this.CalcHistory[A_Index].pinned)
            {
                anyPinned := true
                break
            }
        }
        
        if (anyPinned)
        {
            ; Pinning mode: Find first unpinned slot
            Loop, % this.MAX_HISTORY_SLOTS
            {
                if (!this.CalcHistory[A_Index].pinned)
                {
                    return A_Index
                }
            }
            
            ; All slots are pinned
            return 0
        }
        else
        {
            ; Normal rotation mode: Use round-robin replacement
            slotToReplace := this.NextSlotToReplace
            
            ; Advance rotation cursor with wraparound
            this.NextSlotToReplace++
            if (this.NextSlotToReplace > this.MAX_HISTORY_SLOTS)
                this.NextSlotToReplace := 1
            
            return slotToReplace
        }
    }
    
    ; ------------------------------------------------------------------------
    ; Method: UpdateCalculatorDisplay
    ; ------------------------------------------------------------------------
    ; Updates the GUI to reflect current calculator history state.
    ; Highlights the highest bonus with a star (*) indicator.
    ; ------------------------------------------------------------------------
    UpdateCalculatorDisplay()
    {
        ; Find the highest bonus among non-empty slots
        maxBonus := 0
        for index, result in this.CalcHistory
        {
            if (result.total != "" && result.total > maxBonus)
                maxBonus := result.total
        }
        
        ; Update each history slot in the GUI
        Loop, % this.MAX_HISTORY_SLOTS
        {
            slotNum := A_Index
            result := this.CalcHistory[slotNum]
            
            if (result.total == "")
            {
                ; Empty slot - clear all display elements
                GuiControl, ICScriptHub:, IC_ChampLevelPanel_Star%slotNum%,
                GuiControl, ICScriptHub:, IC_ChampLevelPanel_Num%slotNum%,
                GuiControl, ICScriptHub:, IC_ChampLevelPanel_Pct%slotNum%,
                GuiControl, ICScriptHub:, IC_ChampLevelPanel_Total%slotNum%,
            }
            else
            {
                ; Populated slot - display all values
                
                ; Star indicator (shows * for highest bonus)
                star := (result.total == maxBonus) ? "*" : ""
                GuiControl, ICScriptHub:, IC_ChampLevelPanel_Star%slotNum%, %star%
                
                ; Number of stacks
                num := result.stacks
                GuiControl, ICScriptHub:, IC_ChampLevelPanel_Num%slotNum%, %num%
                
                ; Percentage per stack
                pct := result.percent . "%"
                GuiControl, ICScriptHub:, IC_ChampLevelPanel_Pct%slotNum%, %pct%
                
                ; Total bonus
                total := result.total . "%"
                GuiControl, ICScriptHub:, IC_ChampLevelPanel_Total%slotNum%, %total%
            }
            
            ; Update pin checkbox state
            pinState := result.pinned ? 1 : 0
            GuiControl, ICScriptHub:, IC_ChampLevelPanel_Pin%slotNum%, %pinState%
        }
    }
    
    ; ------------------------------------------------------------------------
    ; Method: CheckPinLimits
    ; ------------------------------------------------------------------------
    ; Enforces the maximum pin limit (2 slots).
    ; If 3 slots become pinned, unpins the oldest one (FIFO order).
    ; Called when any pin checkbox changes state.
    ; ------------------------------------------------------------------------
    CheckPinLimits()
    {
        pinnedCount := 0
        
        ; Sync checkbox states with internal state and count pins
        Loop, % this.MAX_HISTORY_SLOTS
        {
            slotNum := A_Index
            GuiControlGet, isPinned, ICScriptHub:, IC_ChampLevelPanel_Pin%slotNum%
            
            ; Handle newly pinned slot
            if (isPinned && !this.CalcHistory[slotNum].pinned)
            {
                this.PinCounter++
                this.CalcHistory[slotNum].pinned := true
                this.CalcHistory[slotNum].pinnedOrder := this.PinCounter
            }
            ; Handle newly unpinned slot
            else if (!isPinned && this.CalcHistory[slotNum].pinned)
            {
                this.CalcHistory[slotNum].pinned := false
                this.CalcHistory[slotNum].pinnedOrder := 0
            }
            
            ; Count total pins
            if (this.CalcHistory[slotNum].pinned)
                pinnedCount++
        }
        
        ; Enforce maximum pin limit
        if (pinnedCount > this.MAX_PINNED_SLOTS)
        {
            ; Find the oldest pinned slot (lowest pinnedOrder value)
            oldestPinned := 0
            oldestOrder := 999999
            
            Loop, % this.MAX_HISTORY_SLOTS
            {
                if (this.CalcHistory[A_Index].pinned 
                    && this.CalcHistory[A_Index].pinnedOrder < oldestOrder)
                {
                    oldestOrder := this.CalcHistory[A_Index].pinnedOrder
                    oldestPinned := A_Index
                }
            }
            
            ; Unpin the oldest slot
            if (oldestPinned > 0)
            {
                this.CalcHistory[oldestPinned].pinned := false
                this.CalcHistory[oldestPinned].pinnedOrder := 0
                GuiControl, ICScriptHub:, IC_ChampLevelPanel_Pin%oldestPinned%, 0
                
                MsgBox, Maximum %MAX_PINNED_SLOTS% items can be pinned. Unpinned oldest pinned item.
            }
        }
    }
    
    ; ------------------------------------------------------------------------
    ; Method: ClearCalculatorHistory
    ; ------------------------------------------------------------------------
    ; Resets calculator history to empty state.
    ; Clears all slots, unpins everything, and resets input fields.
    ; ------------------------------------------------------------------------
    ClearCalculatorHistory()
    {
        ; Reset history array
        this.CalcHistory := []
        Loop, % this.MAX_HISTORY_SLOTS
        {
            this.CalcHistory.Push({stacks: "", percent: "", total: "", pinned: false, pinnedOrder: 0})
        }
        
        ; Reset pin tracking
        this.PinCounter := 0
        this.NextSlotToReplace := 1
        
        ; Clear all display elements
        Loop, % this.MAX_HISTORY_SLOTS
        {
            slotNum := A_Index
            GuiControl, ICScriptHub:, IC_ChampLevelPanel_Star%slotNum%,
            GuiControl, ICScriptHub:, IC_ChampLevelPanel_Num%slotNum%,
            GuiControl, ICScriptHub:, IC_ChampLevelPanel_Pct%slotNum%,
            GuiControl, ICScriptHub:, IC_ChampLevelPanel_Total%slotNum%,
            GuiControl, ICScriptHub:, IC_ChampLevelPanel_Pin%slotNum%, 0
        }
        
        ; Clear input fields
        GuiControl, ICScriptHub:, IC_ChampLevelPanel_CalcStacks,
        GuiControl, ICScriptHub:, IC_ChampLevelPanel_CalcPercent,
    }
}
