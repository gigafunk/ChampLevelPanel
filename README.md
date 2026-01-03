# IC Champion Level Panel

A smart addon for IC Script Hub that provides intelligent controls for leveling champions using formation hotkeys (F1-F12).

![Champion Level Panel](ChampLevelPanel.png)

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
> Random Champion ability gives 102.5% bonus damage per stack.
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


## Credits

- **Created with**: AI assistance (Claude by Anthropic)
- **Framework**: IC Script Hub by mikebaldi and contributors
- **Community**: Idle Champions scripting community
- **Inspiration**: Existing IC addons (BrivGemFarm, LevelUp)

## License

MIT License



## Changelog

### v0.1.0 (Initial Release)
- One-time burst leveling
- Continuous auto-leveling
- Smart formation detection
- Multiplicative stacking calculator
- Pin/unpin history tracking
- Auto-detect deployed champions
