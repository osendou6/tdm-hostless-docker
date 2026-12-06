FROM rangermix/twitch-drops-miner:2.7.0

# Hostless assigns the listening port through $PORT, but TDM hardcodes 8080.
# Make TDM read $PORT (falls back to 8080).
RUN sed -i 's/port=8080/port=int(__import__("os").environ.get("PORT", "8080"))/' /app/src/__main__.py \
    && grep -n 'environ.get("PORT"' /app/src/__main__.py

# Hostless runs with a read-only root and no disk is attached:
# data and logs go to /tmp (writable, WIPED on every restart -> re-login to Twitch).
RUN rm -rf /app/logs /app/data && ln -s /tmp/logs /app/logs && ln -s /tmp/data /app/data

ENV TZ=Europe/Paris
