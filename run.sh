#!/usr/bin/env bash

SERVER_DIR="/opt/serverfiles"
SERVER_BIN="bin/DedicatedServer.exe"
STEAMCMD_DIR="/opt/steamcmd"

export WINEPREFIX=/opt/serverfiles/.wine
export WINEARCH=win64
export WINEPATH=/opt/serverfiles

if [ ! -f ${STEAMCMD_DIR}/steamcmd.sh ]; then
    echo "SteamCMD not found! Downloading..."
    curl -s http://media.steampowered.com/installer/steamcmd_linux.tar.gz | tar -v -C ${STEAMCMD_DIR} -zx
    # wget -q -O ${STEAMCMD_DIR}/steamcmd_linux.tar.gz http://media.steampowered.com/client/steamcmd_linux.tar.gz 
    # tar --directory ${STEAMCMD_DIR} -xvzf ${STEAMCMD_DIR}/steamcmd_linux.tar.gz
    # rm ${STEAMCMD_DIR}/steamcmd_linux.tar.gz
fi

# chown -R ${UID}:${GID} /opt/steamcmd

# Avoids "ERROR! Failed to install app '4114030' (Missing configuration)" without rerunning container
echo "---Update SteamCMD---"
${STEAMCMD_DIR}/steamcmd.sh \
    +login anonymous \
    +quit

echo "---Update Server---"
if [ "${VALIDATE}" == "true" ]; then
    echo "---Validating installation---"
    ${STEAMCMD_DIR}/steamcmd.sh \
        +@sSteamCmdForcePlatformType windows \
        +force_install_dir ${SERVER_DIR} \
        +login anonymous \
        +app_update 4114030 validate \
        +quit
else
    ${STEAMCMD_DIR}/steamcmd.sh \
        +@sSteamCmdForcePlatformType windows \
        +force_install_dir ${SERVER_DIR} \
        +login anonymous \
        +app_update 4114030 \
        +quit
fi

echo "============================================="
echo "  Riftbreaker Dedicated Server (Wine)"
echo "============================================="
echo "Game Port:   ${GAME_PORT}"
echo "Query Port:  ${QUERY_PORT}"
echo "============================================="

# Check if server files exist
if [[ ! -f "${SERVER_DIR}/${SERVER_BIN}" ]]; then
    echo ""
    echo "============================================="
    echo "ERROR: Server files not found!"
    echo ""
    echo "Expected: ${SERVER_DIR}/${SERVER_BIN}"
    echo "Current directory contents:"
    ls -la "${SERVER_DIR}/" 2>/dev/null || echo "(empty or does not exist)"
    echo "============================================="
    echo ""
    exit 1
fi

cd "${SERVER_DIR}"

echo ""
echo "Server files found. Starting via Wine..."
echo ""

# Initialize Wine prefix if needed (suppress output)
if [[ ! -d "/opt/serverfiles/.wine" ]]; then
    echo "Initializing Wine prefix..."
    wineboot --init 2>/dev/null || true
else
    echo "Existing Wine prefix found, using..."
fi

# Run the dedicated server through Wine
exec wine "${SERVER_BIN}" \
    cli=1 \
    config=config.cfg \
    -port "${GAME_PORT}" \
    -queryport "${QUERY_PORT}"

# sleep infinity
