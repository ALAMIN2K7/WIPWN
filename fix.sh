
#!/bin/bash

# ================= COLORS =================

B="\e[1m"
R="\e[0m"
G="\e[1;32m"
DG="\e[0;32m"
W="\e[1;37m"
Y="\e[1;33m"
RED="\e[1;31m"
CY="\e[1;36m"

WIDTH=50

# ================= FUNCTIONS =================

center() {
    local text="$1"
    local len=${#text}
    local pad=$(( (WIDTH - len) / 2 ))
    printf "%*s%s\n" "$pad" "" "$text"
}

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

# ================= INTERRUPT =================

trap 'echo -e "\n${Y}[ ! ] Script interrupted. Exiting...${R}"; exit 1' SIGINT

# ================= HEADER =================

clear

line
echo -e "${G}${B}"
center "F I X   T E R M U X   R O O T"
echo -e "${R}${W}"
center "ADVANCED ROOT ENVIRONMENT"
echo -e "${DG}"
center "SYSTEM MAINTENANCE TOOL"
echo -e "${R}"
line

echo ""

# ================= SPINNER =================

run_with_spinner() {

    local msg="$1"
    shift

    "$@" >/dev/null 2>&1 &
    local pid=$!

    local spinstr='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏'

    while kill -0 "$pid" 2>/dev/null; do

        for i in $(seq 0 9); do

            kill -0 "$pid" 2>/dev/null || break

            printf "\r${G}[ ${spinstr:$i:1} ]${R} ${W}%s...${R}" "$msg"

            sleep 0.1
        done

    done

    wait "$pid"
    local status=$?

    printf "\r\033[K"

    return $status
}

# ================= REMOVE TSU =================

if run_with_spinner "Purging conflicting binaries (tsu)" pkg uninstall tsu -y; then

    success "TSU completely removed from system."

else

    warn "No conflicting TSU found. Bypassing."

fi

echo ""

# ================= UPDATE SYSTEM =================

if run_with_spinner "Syncing repositories & upgrading core" bash -c "pkg update -y && pkg upgrade -y"; then

    success "Core packages are up to date."

else

    warn "Minor sync issues detected, continuing operation."

fi

echo ""

# ================= INSTALL SUDO =================

if run_with_spinner "Injecting sudo environment" pkg install sudo -y; then

    success "Sudo framework successfully installed."

else

    error "Sudo installation failed. Manual intervention required."

fi

echo ""

# ================= ROOT MATRIX =================

echo -e "${G}${B}[ * ]${R} ${W}Initiating Root Matrix Scan...${R}"

SU_PATHS=(

    /system/bin/su
    /debug_ramdisk/su
    /system/xbin/su
    /sbin/su
    /sbin/bin/su
    /system/sbin/su
    /su/xbin/su
    /su/bin/su
    /magisk/.core/bin/su
    /system/product/bin/su

)

root_matrix() {

    if [ "$(id -u 2>/dev/null)" = "0" ]; then

        success "System is already running as ROOT (uid 0)."
        return 0

    fi

    if command -v sudo >/dev/null 2>&1 && sudo -n true 2>/dev/null; then

        whoami_out="$(sudo whoami 2>/dev/null || true)"

        success "Sudo access granted. Identity: ${whoami_out}"

        return 0

    fi

    echo ""
    echo -e "${CY}       Scanning known root directories...${R}"

    sleep 0.5

    for path in "${SU_PATHS[@]}"; do

        if [ -x "$path" ]; then

            echo -e "${Y}       Target acquired: ${path}${R}"

            if "$path" -c "id -u" >/dev/null 2>&1; then

                success "Valid root binary verified."

                echo ""

                echo -ne "${G}[?] Initialize root terminal now? [y/N]: ${R}"

                read -r ans

                ans="${ans:-n}"

                if [[ "$ans" =~ ^[Yy]$ ]]; then

                    echo -e "${G}Entering root matrix...${R}"

                    exec "$path" -c "sh"

                else

                    warn "Root access not initialized."

                    echo -e "${DG}Use: ${W}${path} -c sh${R}"

                fi

                return 0

            fi

        fi

    done

    error "Root binary not found in matrix."

    warn "Verify if Magisk/KernelSU is actively running."

    return 1

}

root_matrix

echo ""

# ================= FINAL OUTPUT =================

line

echo -e "${G}${B}"
center "PROTOCOL COMPLETE"
echo -e "${R}"

echo -e "${DG} [ ✔ ] ${W}System Maintenance Finished${R}"
echo -e "${DG} [ ✔ ] ${W}Root Matrix Scan Completed${R}"
echo -e "${DG} [ ✔ ] ${W}Terminal Environment Checked${R}"

line

echo ""
