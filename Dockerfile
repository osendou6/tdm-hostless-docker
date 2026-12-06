FROM rangermix/twitch-drops-miner:2.7.0

# Hostless runs with a read-only root and no disk is attached:
# data and logs go to /tmp (writable, WIPED on every restart -> re-login to Twitch).
# With a Hostless disk, mount it at /app/data instead and drop the data symlink.
RUN rm -rf /app/logs /app/data && ln -s /tmp/logs /app/logs && ln -s /tmp/data /app/data

ENV PORT=8080 \
    TZ=Europe/Paris

EXPOSE 8080
