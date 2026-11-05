
#!/data/data/com.termux/files/usr/bin/bash

# =============== COLORS ===============

B="\033[1m"
G="\033[1;32m"
DG="\033[0;32m"
W="\033[1;37m"
Y="\033[1;33m"
RED="\033[1;31m"
R="\033[0m"

WIDTH=50

# =============== FUNCTIONS ===============

line() {
    printf "${G}"
    printf '━%.0s' $(seq 1 "$WIDTH")
    printf "${R}\n"
}

success() {
    echo -e "${G}[ ✔ ]${R} ${DG}$1${R}"
}

warn() {
    echo -e "${Y}[ ! ]${R} ${W}$1${R}"
}

error() {
    echo -e "${RED}[ ✘ ]${R} ${W}$1${R}"
}

center() {
    local text="$1"
    local width
    width=$(tput cols 2>/dev/null || echo 50)
    local pad=$(( (width - ${#text}) / 2 ))
    (( pad < 0 )) && pad=0
    printf "%*s%s\n" "$pad" "" "$text"
}

# =============== SPINNER ===============

run_with_spinner() {
    local msg="$1"
    shift

    "$@" >/dev/null 2>&1 &
    local pid=$!

    local spin='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏'

    while kill -0 "$pid" 2>/dev/null; do
        for i in $(seq 0 9); do
            kill -0 "$pid" 2>/dev/null || break

            printf "\r${G}[ ${spin:$i:1} ]${R} ${W}%s...${R}" "$msg"

            sleep 0.1
        done
    done

    wait "$pid"
    local status=$?

    printf "\r\033[K"

    return "$status"
}

# =============== HEADER ===============

clear

line

echo -e "${G}${B}"
center "W I P W N"
echo -e "${R}${W}"
center "TERMUX WIFI AUDITING TOOL"
echo -e "${DG}"
center "INSTALLATION & SETUP"
echo -e "${R}"

line

echo ""

# =============== UPDATE PACKAGES ===============

if run_with_spinner "Updating packages" pkg update -y; then
    success "Package repositories updated."
else
    warn "Package update encountered an issue."
fi

if run_with_spinner "Upgrading packages" pkg upgrade -y; then
    success "Packages upgraded successfully."
else
    warn "Package upgrade encountered an issue."
fi

echo ""

# =============== INSTALL PACKAGES ===============

if run_with_spinner "Installing root repository" pkg install root-repo -y; then
    success "Root repository installed."
else
    warn "Root repository installation failed."
fi

if run_with_spinner "Installing required packages" \
    pkg install git tsu python wpa-supplicant pixiewps iw -y; then

    success "Required packages installed."

else

    error "Package installation failed."

fi

echo ""

# =============== CLONE REPOSITORY ===============

if [ ! -d "WIPWN" ] && [ ! -f "main.py" ]; then

    echo -e "${G}[+]${R} ${W}Cloning repository...${R}"

    if git clone https://github.com/ALAMIN2K7/WIPWN; then
        cd WIPWN || exit 1
        success "Repository cloned successfully."
    else
        error "Repository not found."
        exit 1
    fi

elif [ -d "WIPWN" ]; then

    cd WIPWN || exit 1
    success "Existing WIPWN directory found."

elif [ -f "main.py" ]; then

    success "Project files found."

fi

echo ""

# =============== PYTHON DEPENDENCIES ===============

echo -e "${G}[+]${R} ${W}Installing Python dependencies...${R}"

if pip install -r requirements.txt --break-system-packages; then

    success "Python dependencies installed."

else

    error "Python dependency installation failed."
    warn "Check the error above and try again."

    exit 1

fi

chmod +x main.py

echo ""

# =============== COMMAND SETUP ===============

echo -e "${G}[+]${R} ${W}Setting up WIPWN command...${R}"

BIN_DIR="$PREFIX/bin"
WIPWN_BIN="$BIN_DIR/wipwn"
SCRIPT_DIR="$(pwd)"

cat > "$WIPWN_BIN" <<EOF
#!/data/data/com.termux/files/usr/bin/bash

cd "$SCRIPT_DIR" || exit 1

# ROOT FIX COMMAND

if [ "\$1" = "fix" ]; then

    bash fix.sh
    exit \$?

fi

# MAIN TOOL COMMAND

if [ -z "\$1" ]; then

    sudo python main.py -i wlan0 -K

else

    sudo python main.py "\$@"

fi

EOF

chmod +x "$WIPWN_BIN"

success "WIPWN command configured."

echo ""

# =============== FINAL OUTPUT ===============

line

echo -e "${G}${B}"
center "SETUP COMPLETED"
echo -e "${R}"

success "Installation process finished."
success "WIPWN command is ready."
success "Terminal setup completed."

echo ""

line

echo -e "${G}${B} AVAILABLE COMMANDS ${R}"

echo ""

echo -e "${G}[+]${R} ${W}wipwn${R}      ${DG}Run main tool${R}"
echo -e "${G}[+]${R} ${W}wipwn fix${R}  ${DG}Termux Root fix${R}"

echo ""

line

echo -e "${G}${B}"
center "ALL DONE!"
echo -e "${R}"

echo -e "${G}[ ✔ ]${R} ${W}Type ${G}wipwn${W} to get started.${R}"

line

echo ""
