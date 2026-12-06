FROM rangermix/twitch-drops-miner:2.7.0

# Hostless assigns the listening port through $PORT, but TDM hardcodes 8080.
# Make TDM read $PORT (falls back to 8080).
RUN sed -i 's/port=8080/port=int(__import__("os").environ.get("PORT", "8080"))/' /app/src/__main__.py \
    && grep -n 'environ.get("PORT"' /app/src/__main__.py

# On Hostless, removing Chromium's temp profile races with dying child processes
# ("Directory not empty"), which TDM reports as HELPER_FAILED / BROWSER_FAILED.
# Ignore cleanup errors so a login that succeeded is not thrown away.
RUN sed -i 's/TemporaryDirectory(prefix="tdm-renew-")/TemporaryDirectory(prefix="tdm-renew-", ignore_cleanup_errors=True)/' /app/src/auth/server_renewal.py \
    && sed -i 's/shutil.rmtree, self.root)/shutil.rmtree, self.root, True)/; s/shutil.rmtree, self.profile)/shutil.rmtree, self.profile, True)/' /app/src/auth/container_login.py \
    && grep -c 'ignore_cleanup_errors=True' /app/src/auth/server_renewal.py \
    && grep -c 'rmtree, self.root, True' /app/src/auth/container_login.py \
    && grep -c 'rmtree, self.profile, True' /app/src/auth/container_login.py

# TEMP diagnostics for SDK_COOKIE (logs cookie names/flags/expiry only, never values).
RUN sed -i 's/^        if len(candidates) != 1:/        __import__("logging").getLogger("TwitchDrops").warning("SDKCOOKIE_DBG n=%s %s", len(candidates), [(c.get("name"), c.get("domain"), c.get("path"), c.get("secure"), c.get("httpOnly")) for c in cookies if isinstance(c, dict)])\n        if len(candidates) != 1:/' /app/src/auth/server_seed.py \
    && sed -i 's/^        if cookie.expires_at <= max(previous_cookie/        __import__("logging").getLogger("TwitchDrops").warning("SDKCOOKIE_EXP cookie_in=%.0f bundle_in=%.0f", cookie.expires_at - self.clock(), bundle.expires_at - self.clock())\n        if cookie.expires_at <= max(previous_cookie/' /app/src/auth/server_renewal.py \
    && grep -c SDKCOOKIE_DBG /app/src/auth/server_seed.py \
    && grep -c SDKCOOKIE_EXP /app/src/auth/server_renewal.py

# Hostless runs with a read-only root and no disk is attached:
# data and logs go to /tmp (writable, WIPED on every restart -> re-login to Twitch).
RUN rm -rf /app/logs /app/data && ln -s /tmp/logs /app/logs && ln -s /tmp/data /app/data

ENV TZ=Europe/Paris
