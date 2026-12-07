# Shorty — Ruby

Minimal personal URL shortener. Ruby 3.3+, WEBrick, JSON persistence. No framework.

## Run

```sh
bundle install
export API_TOKEN=$(ruby -rsecurerandom -e 'puts SecureRandom.hex(32)')
bundle exec ruby server.rb
```

In another terminal, use the same API_TOKEN value:

```sh
curl -X POST http://localhost:4567/links \
  -H "Authorization: Bearer $API_TOKEN" \
  -H 'Content-Type: application/json' \
  -d '{"url":"https://example.com/?q=hello"}'
```

Open the returned short_url or inspect it with `curl -i SHORT_URL` (GET).

## ngrok

Run `ngrok http 4567` in another terminal. Restart Ruby with `BASE_URL=https://YOUR-NGROK-HOST` and the same API_TOKEN. Use a stable hostname to keep links working. The server binds only to loopback. Keep the token private.

## Contract

- POST /links: authenticated JSON {url}; returns 201 with code and short_url. Duplicate URLs reuse the same code.
- GET /:code: public 302 redirect, or 404.
- GET /health: public 200.

## Tests

`ruby test/link_store_test.rb` (requires minitest, normally available with Ruby 3.3).

## Limits

16 KiB original URL limit; upstream HTTP header limits and browsers may impose smaller limits. JSON file is rewritten atomically for each new link; use a single server process and back up data/links.json. No URL cleaning, expiry, history endpoint, or Safari extension yet. Do not shorten sensitive/private URLs: anyone with a short link can access its destination. The body size check occurs after WEBrick reads the body; use upstream request limits if publicly deploying. No production load testing performed.
