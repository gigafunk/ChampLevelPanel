# IC Champion Level Panel

A smart addon for IC Script Hub that provides intelligent controls for leveling champions using formation hotkeys (F1-F12).

> **Note:** This addon was created with AI assistance as a community contribution to the Idle Champions scripting ecosystem.

## Features

### Champion Leveling
- **One-Time Burst Mode**: Press selected F-keys multiple times to spend all available gold
- **Continuous Auto-Leveling**: Automatically rotate through selected champions at configurable intervals
- **Smart Upgrade Detection**: Only levels champions that have upgrades available (skips maxed champions)
- **Formation Awareness**: Automatically skips benched champions, only levels deployed ones

### Formation Detection
- **Auto-Detect Formation**: "Refresh Formation" button automatically selects only deployed champions
- **Manual Selection**: Check/uncheck individual formation seats (F1-F12)
- **Quick Select Buttons**: Select all or clear all with one click

### Multiplicative Stacking Calculator
- **Calculate Stacking Bonuses**: Compute total effect from multiplicative stacks (e.g., 5 stacks of 102.5% each)
- **History Tracking**: Stores last 3 calculations for comparison
- **Pin/Unpin Results**: Pin important calculations to prevent them from being replaced
- **Highest Indicator**: Automatically marks the highest bonus with a star (*)

## Installation

1. Extract the `IC_ChampLevelPanel` folder to your IC Script Hub's `AddOns` directory
   ```
   [ICScriptHub]/AddOns/IC_ChampLevelPanel/
   ```

2. Restart IC Script Hub

3. Enable the addon in Addons management dialog

4. The "Champ Leveler" tab will appear in IC Script Hub

## Usage

### Quick Start

1. **Load your formation** in Idle Champions
2. Click **"Refresh Formation"** to auto-select deployed champions
3. Choose your leveling mode:
   - **Burst Mode**: Click "Level Selected Champions Now"
   - **Auto Mode**: Click "Start Auto-Leveling"

### One-Time Burst Mode

Best for spending accumulated gold quickly.

1. Select which formation seats to upgrade:
   - Use checkboxes (F1-F12), OR
   - Click "Refresh Formation" for auto-detection

2. Adjust burst rounds slider (1-10 rounds)
   - Default: 5 rounds
   - More rounds = more gold spent

3. Click **"Level Selected Champions Now"**

The addon will:
- Press each selected F-key 5 times (default)
- Only level champions that:
  - Are not benched (actively in formation)
  - Have upgrades available (green upgrade button)

### Continuous Auto-Leveling Mode

Best for ongoing leveling while farming/progressing.

1. Select formation seats (same as burst mode)

2. Adjust interval slider (1-5 seconds)
   - Default: 1 second between key presses
   - Longer intervals = lower CPU usage

3. Click **"Start Auto-Leveling"**

The addon will rotate through selected seats:
```
F1 → pause → F2 → pause → F4 → pause → F1 → pause → F2...
```

4. Click **"Stop Auto-Leveling"** to halt

### Multiplicative Stacking Calculator

Useful for comparing champion abilities that stack multiplicatively.

**Example Use Case:**
> Krull's Traitor ability gives 102.5% bonus damage per stack.
> How much total bonus does 5 stacks give?

1. Enter number of stacks: `5`
2. Enter percentage per stack: `102.5`
3. Click **"Calculate"**

Result: `13.14% total bonus`

**Formula:** `(1 + percent/100)^stacks - 1`

#### Calculator History

- Stores last 3 calculations
- **Star (*)** marks the highest result
- **Pin checkbox** prevents a result from being replaced
  - Maximum 2 pins at once
  - Oldest pin auto-unpins if you try to pin a 3rd
- **Clear History** button resets everything

## How It Works

### Smart Formation Detection

The addon reads the live game state using memory reading:

1. **Reads which champion is "up" in each slot** (F1-F12)
2. **Detects if they're in formation** (deployed) or benched
3. **Checks upgrade availability** (green button = has upgrades)

When you click "Refresh Formation", it automatically checks boxes only for champions that are:
- Deployed in the formation (not benched)
- Have their upgrade button available

### Why This Matters

In Idle Champions:
- Each of the 12 formation slots can have **multiple champions**
- Only **one champion per slot is "up"** (visible with upgrade button)
- Champions can be **in play** (deployed in formation) or **benched** (not in play)
- Upgrade buttons are **green when gold available**, **grey when maxed**

The Refresh Formation button reads all of this and auto-checks only the champions you'd actually want to level!

### Technical Details

- Uses **IC Script Hub's memory reading** for game state detection
- Sends inputs via **DirectedInput** for reliable key presses
- Works with **any formation** (Q/W/E/custom formations)
- Respects **game's upgrade state** (won't spam maxed champions)
- **Independent operation** - no need to run gem farm first

## Configuration

### Burst Rounds (1-10)
- Default: 5 rounds
- Each round presses all selected F-keys once
- More rounds = more gold spent per click

### Auto-Level Interval (1-5 seconds)
- Default: 1 second
- Time between individual key presses
- Adjust based on:
  - CPU usage concerns
  - How fast you want leveling to occur

## Troubleshooting

### Addon doesn't appear
- Check folder is in correct AddOns directory:
  ```
  [ICScriptHub]/AddOns/IC_ChampLevelPanel/
  ```
- Restart IC Script Hub completely
- Verify all `.ahk` files are present:
  - `IC_ChampLevelPanel_Component.ahk`
  - `IC_ChampLevelPanel_Functions.ahk`
  - `IC_ChampLevelPanel_GUI.ahk`
  - `IC_ChampLevelPanel_Includes.ahk`
  - `IC_ChampLevelPanel_Loader.ahk`
  - `Addon.json`

### Upgrades not happening
- Ensure Idle Champions is running
- Check that IC Script Hub can read memory
  - Test with other addons (e.g., Briv Gem Farm stats)
- Verify champions have upgrades available
  - Upgrade buttons should be green, not grey

### Refresh Formation shows nothing checked
- All champions might be benched
  - Check in-game formation (Q/W/E)
- Formation might be empty
  - Load a favorite formation in-game first
- Gem farm might be loading a different formation
  - Click Refresh Formation after formation stabilizes

### Auto-leveling stops unexpectedly
- Check that at least one seat remains checked
- Verify game hasn't closed
- Try restarting IC Script Hub

## Code Quality Notes

This addon follows open-source best practices:

- **Comprehensive Documentation**: Every method has detailed JSDoc-style comments
- **Clear Naming Conventions**: Descriptive variable and method names
- **Separation of Concerns**: UI logic separate from game logic
- **Error Handling**: Validates inputs and game state
- **Memory Safety**: Initializes once, checks before every operation
- **No Global Pollution**: Uses class-based organization
- **Commented Algorithms**: Complex logic is explained inline

## Architecture

```
IC_ChampLevelPanel/
├── Addon.json                          # Addon metadata
├── IC_ChampLevelPanel_Includes.ahk     # Include coordinator
├── IC_ChampLevelPanel_Loader.ahk       # Addon loader
├── IC_ChampLevelPanel_Component.ahk    # Main component class
│   ├── Auto-leveling logic
│   ├── Calculator logic
│   └── State management
├── IC_ChampLevelPanel_Functions.ahk    # Core functions
│   ├── Memory reading
│   ├── Input sending
│   └── Formation detection
└── IC_ChampLevelPanel_GUI.ahk          # GUI definition
    ├── Layout
    ├── Controls
    └── Event handlers
```

## Contributing

This is an AI-assisted community project. Contributions welcome!

**Areas for Enhancement:**
- Additional calculator modes (additive, hybrid)
- Preset formation profiles
- Leveling priorities (champion-specific rules)
- Statistics tracking
- Configuration persistence

## Credits

- **Created with**: AI assistance (Claude by Anthropic)
- **Framework**: IC Script Hub by mikebaldi and contributors
- **Community**: Idle Champions scripting community
- **Inspiration**: Existing IC addons (BrivGemFarm, LevelUp)

## License

MIT License (or adjust to match your project's license)

## Support

For issues or questions:
1. Check the Troubleshooting section above
2. Review IC Script Hub documentation
3. Ask in the Idle Champions scripting community

## Changelog

### v0.1.0 (Initial Release)
- One-time burst leveling
- Continuous auto-leveling
- Smart formation detection
- Multiplicative stacking calculator
- Pin/unpin history tracking
- Auto-detect deployed champions
