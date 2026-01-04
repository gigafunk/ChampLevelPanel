# IC Champion Level Panel - Development Changelog

## Version 0.1.0 - Initial Release

### Overview
Professional-quality addon for IC Script Hub providing intelligent champion leveling controls with multiplicative stacking calculator.

---

## Major Features Implemented

### 1. Champion Leveling System
- **One-Time Burst Mode**: Press selected F-keys multiple times to spend available gold
- **Continuous Auto-Leveling**: Rotates through selected champions at configurable intervals
- **Smart Formation Detection**: Auto-detect deployed vs benched champions
- **Unconditional Key Sending**: Simplified logic - game client handles invalid inputs

### 2. Multiplicative Stacking Calculator
- **3 Independent Calculation Slots**: Compare different stacking combinations side-by-side
- **Real-Time Calculation**: Click Calculate button to update all slots instantly
- **Highest Value Marking**: Automatically marks the highest result with a star (*)
- **Clean Group Box Layout**: Matches BrivGemFarm visual style

### 3. Formation Controls
- **12 Seat Checkboxes**: Select which formation seats to level (F1-F12)
- **Quick Select Buttons**: All / None for rapid selection
- **Refresh Formation**: Auto-detect and check only deployed champions

---

## Bug Fixes & Technical Improvements

### Critical Fixes

#### Issue #1: Level 1 Champions Being Skipped
**Root Cause**: `ReadChampBenchedByID()` incorrectly reports level 1 champions as benched due to game memory quirk.

**Solution**: Switched to `GetCurrentFormation()` + `IsChampInFormation()` pattern (proven approach from BrivGemFarm).
```autohotkey
; OLD: isBenched := g_SF.Memory.ReadChampBenchedByID(champID)
; NEW:
currentFormation := g_SF.Memory.GetCurrentFormation()
isInFormation := g_SF.IsChampInFormation(champID, currentFormation)
```

**Impact**: All champions now correctly detected regardless of level.

---

#### Issue #2: AutoHotkey v1 Auto-Execute Section
**Root Cause**: In AHK v1, the auto-execute section ends at the first label (`:`) definition. Code after button handlers never executed.

**Solution**: Moved `FinishInitialization()` call to BEFORE button handler definitions.

**Impact**: Component now properly initializes, enabling all functionality.

---

#### Issue #3: Slider Range Too Limited
**Original**: 1-5 seconds in 1-second increments
**Updated**: 0.5-5 seconds in 0.5-second increments

**Implementation**:
- Slider range: 5-50 (internal units in tenths)
- Conversion: `intervalSeconds := rawInterval / 10.0`
- Display: "0.5 sec", "1 sec", "1.5 sec", etc.

**Impact**: More granular control for advanced users.

---

### Code Quality Improvements

#### Unconditional Key Sending
Removed complex `_ShouldLevelSeat()` validation logic. Now sends F-keys unconditionally.

**Rationale**:
- F-keys are local client operations (no server load)
- 1+ second delays make this server-friendly
- Simpler code = fewer failure modes
- Game client ignores invalid presses (no harm)

**Pattern Source**: BrivGemFarm addon (line 247)

---

#### Initialization Guards
Implemented two-stage initialization to prevent spurious events during GUI construction:

1. Constructor sets `IsInitialized = false`
2. GUI file calls `FinishInitialization()` after all elements created
3. All event handlers check `!IsInitialized` guard
4. One-time burst leveling uses `StartupCallSkipped` mechanism

**Execution Order**:
```
Component loaded → g_ChampLevelPanel created (IsInitialized=false)
GUI loaded → Controls created → Handlers blocked by guard
FinishInitialization() called → IsInitialized=true → Handlers enabled
```

---

### Calculator Redesign

#### Original Approach (Complex)
- Input fields at top with Calculate button
- History system with 3 slots
- Pin checkboxes for preserving results
- FIFO unpinning logic for exceeding 2 pins
- Round-robin rotation for unpinned slots

**Problems**:
- Complex state management
- Unintuitive pin behavior
- Extra clicks required

#### New Approach (Simple)
- 3 independent calculation slots in group boxes
- Each slot: `[stacks] stacks x [percent]% = result total [*]`
- Real-time calculation (Calculate button)
- Highest result gets automatic star
- User edits whichever slot they want

**Benefits**:
- Zero state management
- Instantly clear purpose
- Visual layout matches BrivGemFarm style
- No pins, no history, no rotation logic

---

## Code Architecture

### File Structure
```
IC_ChampLevelPanel/
├── Addon.json                      # Addon metadata
├── IC_ChampLevelPanel_Includes.ahk # Include orchestrator
├── IC_ChampLevelPanel_Component.ahk # Main component class
├── IC_ChampLevelPanel_Functions.ahk # Leveling logic
└── IC_ChampLevelPanel_GUI.ahk      # GUI definition
```

### Design Patterns Used

#### Two-Stage Initialization
Prevents spurious events during GUI construction while maintaining clean separation of concerns.

#### Bound Method Timers
Uses `ObjBindMethod()` for timer callbacks, ensuring proper `this` context in class methods.

#### DirectedInput Integration
Leverages IC Script Hub's proven input system with proper key map initialization.

#### Memory-Safe Reads
Defensive programming around game memory reads with validation for empty/invalid values.

---

## Testing Notes

### Validated Scenarios
✅ Level 1 champions detected correctly
✅ Benched champions excluded from Refresh Formation
✅ Empty formation slots handled gracefully
✅ Slider changes during initialization don't trigger events
✅ Calculate button works after initialization complete
✅ Auto-leveling starts/stops cleanly
✅ Interval changes apply to running auto-leveler

### Edge Cases Handled
- Game not running: Graceful error messages
- No seats selected: Validation prompts
- Invalid calculator inputs: "Invalid" display
- Empty calculator slots: Blank display (no errors)
- Division by zero: Prevented by validation

---

## Performance Characteristics

### Memory Impact
- Minimal: Single component instance + small state arrays
- No memory leaks: Clean timer cleanup on stop

### CPU Impact
- Idle when not active
- Auto-leveling: 1 key press per 0.5-5 seconds
- Calculator: On-demand calculation only

### Server Friendliness
- Local F-key operations only
- No server calls from this addon
- Configurable delays prevent input congestion

---

## Known Limitations

1. **Formation Detection**: Reads current game state, doesn't predict future changes
2. **Calculator Precision**: 2 decimal places (sufficient for game mechanics)
3. **AutoHotkey v1 Constraints**: 1-based arrays, quirky modulo arithmetic
4. **No Persistence**: Calculator values don't save between sessions

---

## Future Enhancement Possibilities

### Potential Features
- [ ] Save/load calculator presets
- [ ] Export calculator results to clipboard
- [ ] Integration with BrivGemFarm for stack calculations
- [ ] Hotkey support for Calculate button
- [ ] Visual feedback during auto-leveling (highlight current seat)

### Technical Improvements
- [ ] Add unit tests for calculator logic
- [ ] Performance profiling of memory reads
- [ ] Automated integration testing

---

## Credits

**Development**: AI-assisted (Claude) with Trevor
**Framework**: IC Script Hub by mikebaldi and contributors
**Inspiration**: BrivGemFarm addon patterns and visual design
**Testing**: Trevor

---

## License

MIT License (consistent with IC Script Hub ecosystem)

---

## Changelog Summary

**v0.1.0 - 2026-01-04**
- Initial release
- Champion leveling with burst and continuous modes
- Formation detection and auto-selection
- Multiplicative stacking calculator with 3 slots
- Professional code quality and documentation
- Full integration with IC Script Hub addon system

---

**Total Development Time**: ~4 hours (including debugging, testing, and documentation)
**Lines of Code**: ~600 (across 3 core files)
**Documentation**: Comprehensive inline comments + this changelog
