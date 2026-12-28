# lamplighter-watch

The part of Lamplighter that runs outside Cloudflare. It checks a few addresses from GitHub about every 15 minutes, so an outage that stops Lamplighter itself can't go unnoticed. When one fails three tries it opens an issue, which emails the owner, and closes it when everything answers again.

- `addresses.txt`: what is checked
- Try it: run the Watch workflow by hand with "Pretend something is down". The next run closes the issue.
