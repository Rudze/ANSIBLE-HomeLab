# Image du serveur 7 Days to Die : SteamCMD + script de démarrage.
# Le jeu (environ 17 Go) n'est pas dans l'image : il est installé par SteamCMD dans le volume 7dtd-server.
FROM debian:trixie-slim

ARG UID=1000
ARG GID=1000
ARG STEAMCMD_URL=https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl lib32gcc-s1 lib32stdc++6 tini \
 && rm -rf /var/lib/apt/lists/*

RUN groupadd -g "$GID" sdtd \
 && useradd -m -u "$UID" -g "$GID" -d /home/sdtd -s /bin/bash sdtd

USER sdtd
WORKDIR /home/sdtd

# Les dossiers des volumes appartiennent à sdtd : Docker reprend ces droits à la création des volumes
RUN mkdir -p steamcmd server config .local/share/7DaysToDie \
 && curl -fsSL "$STEAMCMD_URL" | tar xz -C steamcmd \
 && (./steamcmd/steamcmd.sh +quit || true)

COPY --chmod=0755 entrypoint.sh /usr/local/bin/entrypoint.sh

ENTRYPOINT ["tini", "--", "/usr/local/bin/entrypoint.sh"]
CMD ["start"]
