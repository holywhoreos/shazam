# Mode Switching Files - Simple Explanation

This file tells you exactly where the mode switching code is located and what each part does.

## File Locations (Like Street Addresses for Code)

### 1. Message Handler - Passes Your Clicks to the System
**File Location:** `src/core/webview/webviewMessageHandler.ts`
**What it does:** When you click a mode button, this file catches your click and passes it to the system.

**Key Lines:**
- **Line ~100:** `case "mode":` - This is where your click is caught
- **Line ~101:** `await provider.handleModeSwitch(message.text as Mode)` - This passes your click to the mode switcher

### 2. Mode Manager - Loads and Saves Mode Settings
**File Location:** `src/core/config/CustomModesManager.ts`
**What it does:** This file is like a librarian that keeps track of all your mode settings.

**Key Lines:**
- **Line ~50:** `getCustomModes()` - This gets all your mode settings
- **Line ~150:** `updateCustomMode()` - This saves changes to a mode
- **Line ~200:** `deleteCustomMode()` - This removes a mode

### 3. Switch Tool - Makes the Actual Mode Change
**File Location:** `src/core/tools/switchModeTool.ts`
**What it does:** This is the worker that actually changes the mode.

**Key Lines:**
- **Line ~20:** `export const switchModeTool =` - This is the main switch tool
- **Line ~25:** `await cline.providerRef.deref()?.handleModeSwitch(mode_slug)` - This calls the mode switcher

### 4. Main Switcher - The Boss That Coordinates Everything
**File Location:** `src/core/webview/ClineProvider.ts`
**What it does:** This is the main coordinator that makes everything happen.

**Key Lines:**
- **Line ~1087:** `public async handleModeSwitch(newMode: Mode)` - This is the main mode switching function
- **Line ~1120:** `await this.updateGlobalState("mode", newMode)` - This saves the new mode
- **Line ~1149:** `await this.postStateToWebview()` - This updates the screen to show the new mode

### 5. Mode Helper - Tells You About Different Modes
**File Location:** `src/shared/modes.ts`
**What it does:** This file helps the system understand what modes are and how they work.

**Key Lines:**
- **Line ~30:** `export function getModeBySlug` - This finds a mode by its name
- **Line ~50:** `export function getAllModes()` - This gets all available modes

## How It All Works Together

1. **You click a mode button** in the Shazam interface
2. **Message Handler** (`webviewMessageHandler.ts`) catches your click
3. **Switch Tool** (`switchModeTool.ts`) gets told to make the change
4. **Main Switcher** (`ClineProvider.ts`) does the actual work:
   - Saves your current work
   - Loads the new mode's settings
   - Updates the screen to show the new mode
5. **Mode Manager** (`CustomModesManager.ts`) makes sure all the settings are correct

## Where Mode Settings Are Stored

- **In your project:** Look for a file called `.roomodes` in your project folder
- **On your computer:** Global settings are stored in your user settings directory
- **From online:** Marketplace modes are downloaded and stored in the above locations

## Simple Analogy

Think of it like changing TV channels:
- **You press the channel button** (your click)
- **The remote sends the signal** (message handler)
- **The TV changes the channel** (main switcher)
- **The TV shows the new channel** (screen updates)

Each "channel" (mode) has different content (settings) and behaves differently, but the remote and TV work the same way every time.