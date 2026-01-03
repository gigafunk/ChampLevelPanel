; ============================================================================
; IC Champion Level Panel - Functions
; ============================================================================
; Description:
;   Core logic functions for leveling champions. Handles game integration,
;   memory reading, formation detection, and input sending.
;
; Features:
;   - Smart champion upgrade detection (only levels if upgrades available)
;   - Formation-aware leveling (skips benched champions)
;   - Memory-safe initialization (prevents startup call bugs)
;   - DirectedInput integration for reliable key sending
;
; Dependencies:
;   - IC Script Hub framework (g_SF, g_UserSettings)
;   - KeyHelper (for virtual key mapping)
;
; Author: AI-assisted development
; License: MIT (adjust as needed for your project)
; Version: 0.1.0
; ============================================================================

; ============================================================================
; Class: IC_ChampLevelPanel_Functions
; ============================================================================
; Static class providing champion leveling functionality.
; All methods are called as class methods (e.g., IC_ChampLevelPanel_Functions.LevelUpSelectedChampions())
; ============================================================================

class IC_ChampLevelPanel_Functions
{
    ; ========================================================================
    ; Static Properties
    ; ========================================================================
    
    static KeyMapsInitialized := false      ; Whether DirectedInput keys are initialized
    static ProcessInitialized := false      ; Whether game process connection is initialized
    static StartupCallSkipped := false      ; Prevents spurious call during addon loading
    
    ; Constants
    static SLEEP_BETWEEN_KEYS := 50         ; Milliseconds to wait between key presses
    static BURST_ROUNDS_DEFAULT := 5        ; Default number of burst rounds if not set
    
    ; ========================================================================
    ; Initialization Methods
    ; ========================================================================
    
    ; ------------------------------------------------------------------------
    ; Method: InitializeKeyMaps
    ; ------------------------------------------------------------------------
    ; Initializes the virtual key maps required for DirectedInput.
    ; This is a one-time operation - subsequent calls are no-ops.
    ;
    ; Side Effects:
    ;   - Creates/populates g_KeyMap and g_SCKeyMap globals
    ;   - Sets KeyMapsInitialized flag to true
    ; ------------------------------------------------------------------------
    InitializeKeyMaps()
    {
        if (!this.KeyMapsInitialized)
        {
            ; These globals are required for DirectedInput to function
            global g_KeyMap
            global g_SCKeyMap
            
            ; Initialize maps if they don't exist
            if (!IsObject(g_KeyMap))
                g_KeyMap := {}
            if (!IsObject(g_SCKeyMap))
                g_SCKeyMap := {}
            
            ; Build the virtual keys map using KeyHelper utility
            ; This maps keyboard keys to their virtual key codes
            KeyHelper.BuildVirtualKeysMap(g_KeyMap, g_SCKeyMap)
            
            ; Mark as initialized to prevent re-initialization
            this.KeyMapsInitialized := true
        }
    }
    
    ; ------------------------------------------------------------------------
    ; Method: InitializeProcess
    ; ------------------------------------------------------------------------
    ; Initializes the connection to the game process for memory reading.
    ; This is a one-time operation - subsequent calls are no-ops.
    ;
    ; Side Effects:
    ;   - Sets g_SF.Hwnd to the game window handle
    ;   - Opens memory reader connections
    ;   - Sets ProcessInitialized flag to true
    ;
    ; Notes:
    ;   The order of operations is critical:
    ;   1. Get window handle first
    ;   2. Then open process reader
    ;   This matches the pattern used in BrivGemFarm addon
    ; ------------------------------------------------------------------------
    InitializeProcess()
    {
        if (!this.ProcessInitialized)
        {
            ; Get the game executable name from settings
            gameExe := g_UserSettings["ExeName"]
            
            ; Find and store the game window handle
            ; This MUST be done before opening the process reader
            g_SF.Hwnd := WinExist("ahk_exe " . gameExe)
            
            ; Open process reader for memory access
            ; Both methods are called for compatibility with BrivGemFarm
            g_SF.Memory.OpenProcessReader()
            g_SF.OpenProcessReader()
            
            ; Mark as initialized to prevent re-initialization
            this.ProcessInitialized := true
        }
    }
    
    ; ========================================================================
    ; Champion Leveling Methods
    ; ========================================================================
    
    ; ------------------------------------------------------------------------
    ; Method: LevelUpSelectedChampions
    ; ------------------------------------------------------------------------
    ; Main entry point for one-time burst leveling.
    ; Levels all selected champions by pressing their F-keys multiple times.
    ;
    ; Algorithm:
    ;   1. Skip if this is the spurious startup call
    ;   2. Initialize key maps and process connection
    ;   3. Validate game is running and seats are selected
    ;   4. For each burst round:
    ;      a. Refresh memory to get current game state
    ;      b. For each selected seat:
    ;         - Extract seat number from F-key
    ;         - Check if champion exists and has upgrades
    ;         - Send F-key if champion is deployed and upgradeable
    ;
    ; Notes:
    ;   - Only levels champions that are:
    ;     * Not benched (actively in formation)
    ;     * Have upgrades available (green upgrade button)
    ;   - Uses DirectedInput for reliable key sending
    ;   - Includes delays to prevent input congestion
    ; ------------------------------------------------------------------------
    LevelUpSelectedChampions()
    {
        ; CRITICAL: Prevent execution during addon loading
        ; IC Script Hub calls this function once during initialization
        ; We need to skip that first call to avoid errors
        if (!this.StartupCallSkipped)
        {
            this.StartupCallSkipped := true
            return
        }
        
        ; Initialize key maps and game process connection
        this.InitializeKeyMaps()
        this.InitializeProcess()
        
        ; Validate that game is running
        if (g_SF.IsGameClosed())
        {
            MsgBox, Game is not running!
            return
        }
        
        ; Get list of selected formation seats
        selectedSeats := this.GetSelectedSeats()
        
        ; Count selected seats (handle empty array case)
        seatCount := selectedSeats.MaxIndex()
        if (seatCount == "")
            seatCount := 0
        
        ; Validate that at least one seat is selected
        if (seatCount == 0)
        {
            MsgBox, No seats selected! Please check at least one formation seat.
            return
        }
        
        ; Get number of burst rounds from GUI slider
        GuiControlGet, burstRounds, ICScriptHub:, IC_ChampLevelPanel_BurstRounds
        if (burstRounds == "")
            burstRounds := this.BURST_ROUNDS_DEFAULT
        
        ; Execute burst rounds
        ; Each round sends all selected F-keys once
        Loop, %burstRounds%
        {
            ; Refresh memory data at the start of each round
            ; This ensures we have current champion states
            g_SF.Memory.OpenProcessReader()
            
            ; Process each selected seat
            for index, key in selectedSeats
            {
                ; Extract seat number from F-key string
                ; Converts "{F1}" -> "1", "{F10}" -> "10", "{F12}" -> "12"
                seatNum := this._ExtractSeatNumber(key)
                
                ; Check if this seat should be leveled
                if (this._ShouldLevelSeat(seatNum))
                {
                    ; Send the F-key using DirectedInput
                    ; Syntax: DirectedInput(hold, release, keys)
                    ; Empty params for hold/release = normal key press
                    g_SF.DirectedInput(,,key)
                    
                    ; Brief delay between key presses to prevent input congestion
                    Sleep, % this.SLEEP_BETWEEN_KEYS
                }
            }
        }
    }
    
    ; ------------------------------------------------------------------------
    ; Method: _ExtractSeatNumber (PRIVATE)
    ; ------------------------------------------------------------------------
    ; Extracts the seat number from an F-key string.
    ;
    ; Parameters:
    ;   key - F-key string in format "{F#}" where # is 1-12
    ;
    ; Returns:
    ;   Integer - Seat number (1-12)
    ;
    ; Examples:
    ;   "{F1}"  -> 1
    ;   "{F10}" -> 10
    ;   "{F12}" -> 12
    ; ------------------------------------------------------------------------
    _ExtractSeatNumber(key)
    {
        ; Remove "{F" prefix
        seatNum := StrReplace(key, "{F", "")
        ; Remove "}" suffix
        seatNum := StrReplace(seatNum, "}", "")
        return seatNum
    }
    
    ; ------------------------------------------------------------------------
    ; Method: _ShouldLevelSeat (PRIVATE)
    ; ------------------------------------------------------------------------
    ; Determines if a seat should be leveled based on champion state.
    ;
    ; Parameters:
    ;   seatNum - Formation seat number (1-12)
    ;
    ; Returns:
    ;   Boolean - True if seat should be leveled, false otherwise
    ;
    ; Leveling Requirements:
    ;   1. Champion exists in seat (champID > 0)
    ;   2. Champion is not benched (actively in formation)
    ;   3. Champion has upgrades available (not fully upgraded)
    ; ------------------------------------------------------------------------
    _ShouldLevelSeat(seatNum)
    {
        ; Get champion ID for this seat
        champID := g_SF.Memory.ReadSelectedChampIDBySeat(seatNum)
        
        ; If no champion in seat, don't level
        if (champID <= 0)
            return false
        
        ; Check if champion is benched (not in active formation)
        isBenched := g_SF.Memory.ReadChampBenchedByID(champID)
        
        ; Check if champion has bought their last available upgrade
        boughtLastUpgrade := g_SF.Memory.ReadBoughtLastUpgradeBySeat(seatNum)
        
        ; Level if champion is deployed and has upgrades available
        return (!isBenched && !boughtLastUpgrade)
    }
    
    ; ========================================================================
    ; Formation Detection Methods
    ; ========================================================================
    
    ; ------------------------------------------------------------------------
    ; Method: GetSelectedSeats
    ; ------------------------------------------------------------------------
    ; Reads the GUI checkboxes to determine which seats are selected.
    ;
    ; Returns:
    ;   Array - List of F-key strings for checked seats (e.g., ["{F1}", "{F2}"])
    ;
    ; Notes:
    ;   - Only includes seats with checked checkboxes
    ;   - Returns empty array if no seats are selected
    ;   - F-keys are in curly brace format for DirectedInput compatibility
    ; ------------------------------------------------------------------------
    GetSelectedSeats()
    {
        selectedSeats := []
        
        ; Check all 12 formation seat checkboxes
        Loop, 12
        {
            seatNum := A_Index
            
            ; Read checkbox state from GUI
            GuiControlGet, isChecked, ICScriptHub:, IC_ChampLevelPanel_Seat%seatNum%
            
            ; If checked, add F-key to selection list
            if (isChecked)
            {
                ; Format as "{F#}" for DirectedInput compatibility
                selectedSeats.Push("{F" . seatNum . "}")
            }
        }
        
        return selectedSeats
    }
    
    ; ------------------------------------------------------------------------
    ; Method: RefreshFormationCheckboxes
    ; ------------------------------------------------------------------------
    ; Auto-detects the current formation and updates checkboxes accordingly.
    ; Only checks boxes for champions that are actively deployed (not benched).
    ;
    ; Algorithm:
    ;   For each seat (1-12):
    ;     1. Read which champion occupies the seat
    ;     2. Check if champion is deployed or benched
    ;     3. Check checkbox if deployed, uncheck if benched/empty
    ;
    ; Use Cases:
    ;   - After gem farm loads a favorite formation
    ;   - When switching between different champion setups
    ;   - To quickly select only active champions
    ;
    ; Notes:
    ;   - Requires game to be running
    ;   - Reads directly from game memory for accuracy
    ; ------------------------------------------------------------------------
    RefreshFormationCheckboxes()
    {
        ; Initialize if needed
        this.InitializeKeyMaps()
        this.InitializeProcess()
        
        ; Refresh memory data to get latest game state
        g_SF.Memory.OpenProcessReader()
        
        ; Validate that game is running
        if (g_SF.IsGameClosed())
        {
            MsgBox, Game is not running!
            return
        }
        
        ; Process all 12 formation seats
        Loop, 12
        {
            seatNum := A_Index
            
            ; Read which champion occupies this seat
            champID := g_SF.Memory.ReadSelectedChampIDBySeat(seatNum)
            
            if (champID > 0)
            {
                ; Champion exists - check if deployed or benched
                isBenched := g_SF.Memory.ReadChampBenchedByID(champID)
                
                ; Update checkbox based on bench status
                if (!isBenched)
                {
                    ; Champion is actively deployed - check the box
                    GuiControl, ICScriptHub:, IC_ChampLevelPanel_Seat%seatNum%, 1
                }
                else
                {
                    ; Champion is benched - uncheck the box
                    GuiControl, ICScriptHub:, IC_ChampLevelPanel_Seat%seatNum%, 0
                }
            }
            else
            {
                ; No champion in this seat - uncheck the box
                GuiControl, ICScriptHub:, IC_ChampLevelPanel_Seat%seatNum%, 0
            }
        }
    }
    
    ; ========================================================================
    ; Continuous Auto-Leveling Methods
    ; ========================================================================
    
    ; ------------------------------------------------------------------------
    ; Method: SendSingleKeyPress
    ; ------------------------------------------------------------------------
    ; Sends a single F-key press for continuous auto-leveling mode.
    ; This is called by the timer in the Component class.
    ;
    ; Parameters:
    ;   key - F-key string to send (e.g., "{F1}")
    ;
    ; Notes:
    ;   - Initializes connection if needed
    ;   - Fails silently if game is closed
    ;   - Uses DirectedInput for reliable key sending
    ; ------------------------------------------------------------------------
    SendSingleKeyPress(key)
    {
        ; Initialize connection if needed
        this.InitializeKeyMaps()
        this.InitializeProcess()
        
        ; Safety check: don't send keys if game is closed
        if (g_SF.IsGameClosed())
        {
            return
        }
        
        ; Send the key using DirectedInput
        g_SF.DirectedInput(,,key)
    }
}

; ============================================================================
; Global Instance
; ============================================================================
; Create global instance for convenient access
; This allows calling methods without needing to instantiate the class
global IC_ChampLevelPanel_Functions := new IC_ChampLevelPanel_Functions()
