#!/bin/bash

SCRIPT_NAME="codedoc"
INSTALL_DIR="$HOME/.local/bin"

echo "Starting installation for 'codedoc'..."

# 1. Check if the 'codedoc' script exists
if [ ! -f "$SCRIPT_NAME" ]; then
    echo "Error: '$SCRIPT_NAME' file not found in this directory."
    echo "Please make sure both 'install.sh' and 'codedoc' are in the same folder."
    exit 1
fi

# 2. Create the installation directory
echo "Ensuring $INSTALL_DIR exists..."
mkdir -p "$INSTALL_DIR"

# 3. Make the 'codedoc' script executable
echo "Making '$SCRIPT_NAME' executable..."
chmod +x "$SCRIPT_NAME"

# 4. Move the script to the install directory
echo "Installing '$SCRIPT_NAME' to $INSTALL_DIR..."
cp "$SCRIPT_NAME" "$INSTALL_DIR/"

if [ $? -ne 0 ]; then
    echo "Error: Failed to move script. Do you have permissions?"
    exit 1
fi

# 5. Detect user's shell
CURRENT_SHELL=$(basename "$SHELL")
echo "Detected shell: $CURRENT_SHELL"

# 6. Configure based on detected shell
case "$CURRENT_SHELL" in
    fish)
        FISH_CONFIG="$HOME/.config/fish/config.fish"
        echo "Configuring fish shell..."
        mkdir -p "$(dirname "$FISH_CONFIG")"
        touch "$FISH_CONFIG"
        
        CONFIG_LINE="fish_add_path $INSTALL_DIR"
        
        if ! grep -qF "$CONFIG_LINE" "$FISH_CONFIG"; then
            echo "Adding $INSTALL_DIR to your fish path..."
            echo "" >> "$FISH_CONFIG"
            echo "# Add local bin to path for codedoc" >> "$FISH_CONFIG"
            echo "$CONFIG_LINE" >> "$FISH_CONFIG"
            echo "Please restart your terminal or run: source $FISH_CONFIG"
        else
            echo "Your fish path is already configured."
        fi
        ;;
    
    zsh)
        ZSH_CONFIG="$HOME/.zshrc"
        echo "Configuring zsh shell..."
        touch "$ZSH_CONFIG"
        
        CONFIG_LINE="export PATH=\"$INSTALL_DIR:\$PATH\""
        
        if ! grep -qF "$CONFIG_LINE" "$ZSH_CONFIG"; then
            echo "Adding $INSTALL_DIR to your zsh path..."
            echo "" >> "$ZSH_CONFIG"
            echo "# Add local bin to path for codedoc" >> "$ZSH_CONFIG"
            echo "$CONFIG_LINE" >> "$ZSH_CONFIG"
            echo "Please restart your terminal or run: source $ZSH_CONFIG"
        else
            echo "Your zsh path is already configured."
        fi
        ;;
    
    bash)
        BASH_CONFIG="$HOME/.bashrc"
        # On macOS, also check .bash_profile
        if [[ "$OSTYPE" == "darwin"* ]] && [ -f "$HOME/.bash_profile" ]; then
            BASH_CONFIG="$HOME/.bash_profile"
        fi
        
        echo "Configuring bash shell..."
        touch "$BASH_CONFIG"
        
        CONFIG_LINE="export PATH=\"$INSTALL_DIR:\$PATH\""
        
        if ! grep -qF "$CONFIG_LINE" "$BASH_CONFIG"; then
            echo "Adding $INSTALL_DIR to your bash path..."
            echo "" >> "$BASH_CONFIG"
            echo "# Add local bin to path for codedoc" >> "$BASH_CONFIG"
            echo "$CONFIG_LINE" >> "$BASH_CONFIG"
            echo "Please restart your terminal or run: source $BASH_CONFIG"
        else
            echo "Your bash path is already configured."
        fi
        ;;
    
    *)
        echo "Warning: Shell '$CURRENT_SHELL' not automatically supported."
        echo "Please manually add '$INSTALL_DIR' to your PATH."
        echo "You can do this by adding the following line to your shell config:"
        echo "export PATH=\"$INSTALL_DIR:\$PATH\""
        ;;
esac

echo ""
echo "Installation complete!"