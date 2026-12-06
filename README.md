# TwitchDropsMiner on Hostless

Thin wrapper around the published image `rangermix/twitch-drops-miner`.

## Deploy
1. Push this folder to a new GitHub repo.
2. Hostless dashboard: create an **App** (not a Worker) from that repo. Build system: Docker.
3. Storage > Disks: create a disk, attach it to the app at `/app/data`.
4. Settings > Health check: Redeploy order = "Stop the old copy first".
5. Environment variables: `PUBLIC_BASE_URL=https://<your-app-url>` (exact root URL).
6. Deploy, open the URL, sign in to Twitch, then set a dashboard password in Settings.
