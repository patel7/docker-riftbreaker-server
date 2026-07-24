FROM ubuntu:25.04
#FROM scottyhardy/docker-wine:latest

LABEL org.opencontainers.image.title="Riftbreaker Dedicated Server"
LABEL org.opencontainers.image.description="Docker image for The Riftbreaker dedicated game server (Wine)"
LABEL org.opencontainers.image.source="https://github.com/schwaboy/riftbreaker-dedicated-server"
LABEL org.opencontainers.image.licenses="MIT"
LABEL org.opencontainers.image.vendor="schwaboy"

ENV GAME_PORT="27015"
ENV QUERY_PORT="27016"
ENV WINEPREFIX="/opt/serverfiles/.wine"
ENV WINEDEBUG="-all"

ENV VALIDATE="true"

ENV UID=1000
ENV GID=1000

# Create directories
RUN mkdir -p /opt/serverfiles
RUN mkdir -p /opt/steamcmd

# SteamCMD Environment Vars
ENV BRANCH="public"

# Get prereq packages
RUN dpkg --add-architecture i386
RUN apt-get update
RUN apt-get install -y --no-install-recommends --no-install-suggests \
    ca-certificates \
    curl \
    lib32gcc-s1 \
    sudo \
    wine \
    wine64
RUN apt-get clean
RUN rm -rf /var/lib/apt/lists/*

# Needed?
#RUN ulimit -n 2048

# Copy entrypoint
COPY entrypoint.sh /opt/entrypoint.sh
COPY run.sh /opt/run.sh
RUN chmod +x /opt/entrypoint.sh /opt/run.sh

WORKDIR /opt/serverfiles

# Expose game ports
# EXPOSE 27015/udp 27016/udp

ENTRYPOINT ["/opt/entrypoint.sh"]
