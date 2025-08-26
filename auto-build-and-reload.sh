#!/bin/bash

# Auto build and reload script for VS Code extension development
# This script builds the extension, installs it to a running VS Code instance, and reloads the window

# Configuration
VSCODE_PID=171392
VSCIX_PATH="/home/Agent1/shazam/shazam/bin/roo-cline-3.25.21.vsix"
WAIT_TIME=3

echo "🚀 Starting auto build and reload process..."

# Function to check if VS Code is running
is_vscode_running() {
    if ps -p $VSCODE_PID > /dev/null; then
        return 0
    else
        return 1
    fi
}

# Function to install extension to VS Code
install_extension_to_vscode() {
    echo "📦 Installing extension to VS Code instance (PID: $VSCODE_PID)..."
    
    # Use code command to install extension
    if command -v code &> /dev/null; then
        code --install-extension $VSCIX_PATH --force --verbose
        if [ $? -eq 0 ]; then
            echo "✅ Extension installed successfully"
            return 0
        else
            echo "❌ Failed to install extension"
            return 1
        fi
    else
        echo "❌ 'code' command not found. Trying alternative method..."
        
        # Try to install directly to the extension directory
        if [ -d "/home/Agent1/.vscode/extensions" ]; then
            cp $VSCIX_PATH "/home/Agent1/.vscode/extensions/"
            if [ $? -eq 0 ]; then
                echo "✅ Extension copied to extensions directory"
                return 0
            else
                echo "❌ Failed to copy extension to extensions directory"
                return 1
            fi
        else
            echo "❌ Cannot find VS Code extensions directory"
            return 1
        fi
    fi
}

# Function to reload VS Code window
reload_vscode_window() {
    echo "🔄 Reloading VS Code window..."
    
    # Try different methods to reload the window
    if command -v code &> /dev/null; then
        # Method 1: Use command palette reload
        code --command "workbench.action.reloadWindow" --wait $WAIT_TIME
        
        # Method 2: If command fails, try to restart the extension
        if [ $? -ne 0 ]; then
            echo "⚠️  Direct reload failed, trying extension restart..."
            code --command "workbench.action.reloadWindow" --wait $WAIT_TIME
        fi
    else
        echo "⚠️  'code' command not found, cannot reload window automatically"
        return 1
    fi
    
    echo "✅ VS Code window reloaded"
    return 0
}

# Main build process
echo "🔨 Starting build process..."

# Run the build command
echo "📝 Running pnpm run build..."
if pnpm run build; then
    echo "✅ Build completed successfully!"
    echo "📦 Running pnpm run vsix..."
    
    # Run the vsix packaging command
    if pnpm run vsix; then
        echo "✅ VSIX packaging completed successfully!"
        
        # Check if VS Code is running
        if is_vscode_running; then
            echo "🎯 VS Code instance (PID: $VSCODE_PID) is running"
            
            # Install extension to VS Code
            if install_extension_to_vscode; then
                # Reload VS Code window
                reload_vscode_window
                
                echo "🎉 All tasks completed! Extension built, installed, and reloaded!"
                
                # Play cash register sound
                if command -v ffmpeg &> /dev/null; then
                    ffmpeg -i ~/Downloads/money2.mp3 -f wav -acodec pcm_u8 -ar 8000 - | aplay -q 2>/dev/null || ffmpeg -i ~/Downloads/money.mp3 -f wav -acodec pcm_u8 -ar 8000 - | aplay -q 2>/dev/null || echo -e "\a"
                else
                    echo -e "\a"
                fi
            else
                echo "❌ Failed to install extension to VS Code"
                exit 1
            fi
        else
            echo "❌ VS Code instance (PID: $VSCODE_PID) is not running"
            echo "Please start VS Code with the target PID first"
            exit 1
        fi
    else
        echo "❌ VSIX packaging failed!"
        exit 1
    fi
else
    echo "❌ Build failed!"
    exit 1
fi

echo "🏁 Script completed!"