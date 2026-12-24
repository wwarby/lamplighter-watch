# outside-watch

Checks a few addresses from GitHub about every 15 minutes, so an outage of the service that normally watches them can't go unnoticed. When one fails three tries it opens an issue, which emails the owner, and closes it when everything answers again.

- `addresses.txt`: what is checked
- Try it: run the Watch workflow by hand with "Pretend something is down". The next run closes the issue.
