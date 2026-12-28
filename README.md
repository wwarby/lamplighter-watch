# lamplighter-watch

The part of Lamplighter that runs outside Cloudflare. It checks a few addresses from GitHub about every 15 minutes, so an outage that stops Lamplighter itself can't go unnoticed. When one fails three tries it emails the owner and opens an issue, and does the same in reverse when everything answers again.

- `addresses.txt`: what is checked
- Try it: run the Watch workflow by hand with "Pretend something is down". The next run closes the issue.
- Secrets: `RESEND_API_KEY` (a key that can only send) and `TO_EMAIL`
