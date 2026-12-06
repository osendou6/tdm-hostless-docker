FROM rangermix/twitch-drops-miner:2.7.0

# Hostless runs with a read-only root: send logs to /tmp (writable, wiped on restart).
# Persistent data lives on the Hostless disk mounted at /app/data.
RUN rm -rf /app/logs && ln -s /tmp/logs /app/logs

ENV PORT=8080 \
    TZ=Europe/Paris

EXPOSE 8080
