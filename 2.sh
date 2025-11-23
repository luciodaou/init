## 2
# Install Oh My Zsh, Starship, and plugins
# Ensure the script is not run as root
if [ "$(id -u)" -eq 0 ]; then
    echo "This script must be run as a non-root user." >&2
    exit 1
fi

# Change to the user's home directory
cd ~

#2.1 Install Oh My Zsh, Starship, and plugins
sh -c "$(curl -fsSL https://raw.github.com/ohmyzsh/ohmyzsh/master/tools/install.sh) --unattended"

wget https://starship.rs/install.sh
sudo sh install.sh -y
rm install.sh
echo 'eval "$(starship init zsh)"' >> ~/.zshrc

# Auto Suggestions
git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
# add zsh-autosuggestions to .zshrc plugins section
sed -i '/plugins=(/{:a;N;/)/{s/)/ zsh-autosuggestions)/;b;};ba;}' ~/.zshrc

# Syntax Highlighting 
git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting
# add zsh-syntax-highlighting to .zshrc plugins section
sed -i '/plugins=(/{:a;N;/)/{s/)/ zsh-syntax-highlighting)/;b;};ba;}' ~/.zshrc

#2.2 Oh My Zsh Plugins: systemd and direnv
sed -i '/plugins=(/{:a;N;/)/{s/)/ systemd direnv)/;b;};ba;}' ~/.zshrc

#2.3 Change default shell to zsh
sudo chsh -s $(which zsh) $(whoami)

#2.4 Changes to .zshrc
echo 'alias suna="sudo nano"' >> ~/.zshrc
echo 'export EDITOR=$(which nano)' >> ~/.zshrc

if grep -q '^# export PATH' ~/.zshrc; then
  # Uncomment the existing export PATH line
  sed -i '/^# export PATH/s/^# //' ~/.zshrc
else
  # Add the export PATH line if it doesn't exist
  echo 'export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH' >> ~/.zshrc
fi


#2.5 Starship Configuration
cd
mkdir -p ~/.config
tee ~/.config/starship.toml << EOF
# Get editor completions based on the config schema
"\$schema" = 'https://starship.rs/config-schema.json'

# Inserts a blank line between shell prompts
add_newline = false

# Replace the '❯' symbol in the prompt with '➜'
#[character] # The name of the module we are configuring is 'character'
#success_symbol" = '[➜](bold green)' # The 'success_symbol' segment is being set to '➜' with the color 'bold green'

# This is the default symbols table.
[os.symbols]
Alpine = "🏔️ "
Amazon = "🙂 "
Android = "🤖 "
Arch = "🎗️ "
CentOS = "💠 "
Debian = "🌀 "
DragonFly = "🐉 "
Emscripten = "🔗 "
EndeavourOS = "🚀 "
Fedora = "🎩 "
FreeBSD = "😈 "
Garuda = "🦅 "
Gentoo = "🗜️ "
HardenedBSD = "🛡️ "
Illumos = "🐦 "
Linux = "🐧 "
Macos = "🍎 "
Manjaro = "🥭 "
Mariner = "🌊 "
MidnightBSD = "🌘 "
Mint = "🌿 "
NetBSD = "🚩 "
NixOS = "❄️ "
OpenBSD = "🐡 "
openSUSE = "🦎 "
OracleLinux = "🦴 "
Pop = "🍭 "
Raspbian = "🍓 "
Redhat = "🎩 "
RedHatEnterprise = "🎩 "
Redox = "🧪 "
Solus = "⛵ "
SUSE = "🦎 "
Ubuntu = "🎯 "
Unknown = "❓ "
Windows = "🪟 "

[os]
format = "[\$symbol](\$style)"
style = "bold blue"
disabled = false
EOF
