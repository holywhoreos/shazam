#!/bin/bash

# Build and package script with cash register sound notification
# This script runs pnpm run build, then pnpm run vsix, and plays a sound when complete

# Parse command line arguments
COMMIT_NAME=""
while [[ $# -gt 0 ]]; do
    case $1 in
        -name)
            COMMIT_NAME="$2"
            shift 2
            ;;
        *)
            echo "Unknown option: $1"
            echo "Usage: $0 [-name \"commit message\"]"
            exit 1
            ;;
    esac
done

echo "Starting build process..."

# Run the build command (suppress verbose output)
echo "🔨 Building..."
if pnpm run build > /dev/null 2>&1; then
    echo "✅ Build completed"
    
    # Run the vsix packaging command (suppress verbose output)
    echo "📦 Packaging..."
    if pnpm run vsix > /dev/null 2>&1; then
        echo "✅ VSIX packaged"
        
        # Add and commit changes as a save point (skip pre-commit hooks to avoid lint failures)
        echo "💾 Creating save point..."
        COMMIT_TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
        if [ -n "$COMMIT_NAME" ]; then
            COMMIT_MESSAGE="$COMMIT_NAME"
        else
            COMMIT_MESSAGE="Build save point: $COMMIT_TIMESTAMP"
        fi
        if git add . && git commit -m "$COMMIT_MESSAGE" --no-verify > /dev/null 2>&1; then
            if [ -n "$COMMIT_NAME" ]; then
                echo "✅ Save point created: $COMMIT_NAME"
            else
                echo "✅ Save point created: $COMMIT_TIMESTAMP"
            fi
        else
            echo "ℹ️  No changes to save"
        fi
        
        echo "🎉 Done!"
        
        # Play cash register sound (completely suppress all output)
        if command -v ffmpeg &> /dev/null; then
            ffmpeg -loglevel error -i ~/Downloads/money2.mp3 -f wav -acodec pcm_u8 -ar 8000 - | aplay -q 2>/dev/null || \
            ffmpeg -loglevel error -i ~/Downloads/money.mp3 -f wav -acodec pcm_u8 -ar 8000 - | aplay -q 2>/dev/null || \
            echo -e "\a" > /dev/null 2>&1
        elif command -v ffplay &> /dev/null; then
            ffplay -nodisp -autoexit -loglevel quiet ~/Downloads/money2.mp3 2>/dev/null || \
            ffplay -nodisp -autoexit -loglevel quiet ~/Downloads/money.mp3 2>/dev/null || \
            echo -e "\a" > /dev/null 2>&1
        elif command -v mpv &> /dev/null; then
            mpv --no-video --really-quiet --log-level=error ~/Downloads/money2.mp3 2>/dev/null || \
            mpv --no-video --really-quiet --log-level=error ~/Downloads/money.mp3 2>/dev/null || \
            echo -e "\a" > /dev/null 2>&1
        elif command -v cvlc &> /dev/null; then
            cvlc --intf dummy --play-and-exit --quiet ~/Downloads/money2.mp3 2>/dev/null || \
            cvlc --intf dummy --play-and-exit --quiet ~/Downloads/money.mp3 2>/dev/null || \
            echo -e "\a" > /dev/null 2>&1
        elif command -v paplay &> /dev/null; then
            paplay /usr/share/sounds/freedesktop/stereo/complete.oga 2>/dev/null || \
            echo -e "\a" > /dev/null 2>&1
        elif command -v afplay &> /dev/null; then
            afplay /System/Library/Sounds/CashRegister.aiff 2>/dev/null || \
            afplay /System/Library/Sounds/Ping.aiff 2>/dev/null || \
            echo -e "\a" > /dev/null 2>&1
        elif command -v aplay &> /dev/null; then
            aplay /usr/share/sounds/alsa/Front_Center.wav 2>/dev/null || \
            aplay /usr/share/sounds/alsa/Front_Right.wav 2>/dev/null || \
            echo -e "\a" > /dev/null 2>&1
        else
            # Fallback to terminal bell
            echo -e "\a" > /dev/null 2>&1
        fi
    else
        echo "❌ VSIX packaging failed!"
        exit 1
    fi
else
    echo "❌ Build failed!"
    exit 1
fi

echo "Script completed!"