#!/usr/bin/env bash

SERVER_DIR="/opt/serverfiles"
SERVER_BIN="bin/DedicatedServer.exe"
STEAMCMD_DIR="/opt/steamcmd"

UMASK=000
USER="riftuser"

# steamcmd tries to write logs to the home directory
# useradd -d $STEAMCMD_DIR -s /bin/bash $USER

# echo "---Ensuring UID: ${UID} matches user---"
# usermod -u ${UID} ${USER}
# echo "---Ensuring GID: ${GID} matches user---"
# groupmod -g ${GID} ${USER} > /dev/null 2>&1 ||:
# usermod -g ${GID} ${USER}
# echo "---Setting umask to ${UMASK}---"
# umask ${UMASK}

groupadd -o -g "${GID}" ${USER}
useradd --create-home --no-log-init -o -u "${UID}" -g "${GID}" ${USER}

echo "---Taking ownership of files...---"
chown ${UID}:${GID} /opt/serverfiles/config.cfg
chmod 750 /opt/serverfiles/config.cfg
chown -R ${UID}:${GID} ${SERVER_DIR}
chown -R ${UID}:${GID} ${STEAMCMD_DIR}

su ${USER} -c "/opt/run.sh" 
