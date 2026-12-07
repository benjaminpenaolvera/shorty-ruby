# Shorty Ruby

A lightweight, self-hosted URL shortener built with Ruby
and WEBrick, without Rails or other web frameworks.

Designed for personal use, simplicity, and minimal
infrastructure costs.

## Features

- Generate short URLs through a REST API.
- Redirect users to the original URL.
- Support URLs up to 16 KiB.
- Persistent JSON-based storage.
- Reuse existing shortened URLs.
- Bearer token authentication.
- Automated ngrok integration.
- Zsh command-line integration.
- Automatic clipboard copying.
- No external database required.

## Requirements

- Ruby
- Bundler
- ngrok (for public URLs)
- curl
- jq
- macOS and Zsh (for CLI integration)

## Installation

Clone the repository:

```bash
git clone https://github.com/benjaminpenaolvera/shorty-ruby.git
cd shorty-ruby
```

Install Ruby dependencies:

```bash
bundle install
```

Install additional dependencies on macOS:

```bash
brew install ngrok jq
```

## Environment configuration

Create a local environment file:

```bash
cp .env.example .env
chmod 600 .env
```

Generate a secure API token:

```bash
echo "API_TOKEN=$(ruby -rsecurerandom -e 'puts SecureRandom.hex(32)')" > .env
```

The `.env` file contains private credentials and must
never be committed to version control.

## Ngrok configuration

Ngrok exposes the local Ruby server to the internet
through a public HTTPS endpoint.

1. Create an account at [ngrok.com](https://ngrok.com/).
2. Obtain your authentication token from the
   [ngrok dashboard](https://dashboard.ngrok.com/).
3. Configure ngrok:

```bash
ngrok config add-authtoken YOUR_NGROK_TOKEN
```

For more information, visit the
[official ngrok documentation](https://ngrok.com/docs/).

## Starting the server

### Automated startup

Run the following command from the project directory:

```bash
./bin/start
```

The startup script automatically:

1. Loads environment variables from `.env`.
2. Validates the required dependencies.
3. Starts the ngrok tunnel.
4. Retrieves the public HTTPS URL.
5. Configures the server's `BASE_URL`.
6. Starts the Ruby HTTP server.

Press `Ctrl+C` to stop both services.

Ngrok logs are available at:

```text
/tmp/shorty-ngrok.log
```

### Local development

Ngrok is not required for local development.

```bash
set -a
source .env
set +a

bundle exec ruby server.rb
```

The server will be available at:

```text
http://localhost:4567
```

## CLI integration

Shorty includes a Zsh function that generates short
URLs directly from the terminal.

Open your Zsh configuration:

```bash
vim ~/.zshrc
```

Add the following line:

```bash
source "$HOME/shorty-ruby/bin/short.zsh"
```

Adjust the path if the repository is located elsewhere.

Reload your shell configuration:

```bash
source ~/.zshrc
```

### Shorten a URL

```bash
short "https://www.example.com/a-very-long-url"
```

The generated URL is automatically copied to the
macOS clipboard.

### Shorten a URL from the clipboard

Copy a URL from your browser and run:

```bash
short
```

The command reads the original URL from the clipboard
and replaces it with the shortened version.

The Ruby server must be running before using the
`short` command.

## API reference

### Health check

```http
GET /health
```

Example:

```bash
curl http://localhost:4567/health
```

Response:

```json
{
  "status": "ok"
}
```

### Create a short URL

```http
POST /links
```

Authentication is required.

```bash
source .env

curl -X POST http://localhost:4567/links \
  -H "Authorization: Bearer $API_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"url":"https://www.example.com"}'
```

Example response (`201 Created`):

```json
{
  "code": "aB3x9K2p",
  "short_url": "https://your-domain.ngrok-free.app/aB3x9K2p"
}
```

### Resolve a short URL

```http
GET /:code
```

Returns an HTTP `302` redirect to the original URL.

Authentication is not required for redirects.

### Response codes

| Status | Description |
|--------|-------------|
| 200 | Successful health check |
| 201 | Short URL generated |
| 302 | Redirect to original URL |
| 400 | Invalid JSON |
| 401 | Unauthorized |
| 404 | Resource not found |
| 413 | Request too large |
| 422 | Invalid or unsupported URL |

## Architecture

```mermaid
flowchart TD
    A[Zsh CLI] -->|POST /links| B[Ruby Server]
    B --> C[JSON Storage]
    B -->|Short URL| A
    A --> D[macOS Clipboard]
    E[Web Browser] --> F[Ngrok]
    F -->|GET /:code| B
    B -->|HTTP 302| G[Original URL]
```

## Project structure

```text
shorty-ruby/
├── bin/
│   ├── start
│   └── short.zsh
├── data/
│   └── links.json
├── lib/
│   └── link_store.rb
├── test/
│   └── link_store_test.rb
├── .env.example
├── .gitignore
├── Gemfile
├── Gemfile.lock
├── README.md
└── server.rb
```

## Data persistence

Shortened URLs are stored locally in:

```text
data/links.json
```

Example:

```json
{
  "aB3x9K2p": {
    "url": "https://www.example.com",
    "created_at": "2026-12-07T03:00:00Z"
  }
}
```

The server loads existing URLs into memory at startup
and persists new entries to disk.

Back up this file regularly to preserve existing links.

The storage file is excluded from version control.

## Running tests

```bash
bundle exec ruby test/link_store_test.rb
```

## Security

- Creating short URLs requires an API token.
- Only HTTP and HTTPS destination URLs are accepted.
- Credentials and stored URLs are excluded from Git.
- Public traffic is exposed through an HTTPS tunnel.
- The Ruby server listens on the local loopback interface.

Never commit your `.env` file or share your API token.

## Limitations

- The server and ngrok must remain running for public
  short URLs to work.
- The same public domain must be preserved to keep
  previously generated links accessible.
- The ngrok free plan may display a browser warning.
- JSON storage is intended for single-process operation
  and personal workloads.
- Browsers and intermediary servers may impose their
  own URL length limits.

## Roadmap

- [x] Ruby HTTP server
- [x] Persistent JSON storage
- [x] API authentication
- [x] Ngrok integration
- [x] Automated startup
- [x] Zsh CLI integration
- [x] Clipboard integration
- [ ] Safari Web Extension
- [ ] Apple Shortcuts integration
- [ ] Custom domain
- [ ] Cloud deployment
- [ ] Alternative backend implementations

## Project philosophy

Keep it simple.

Shorty is an experiment in building useful software
with minimal dependencies and infrastructure.

The HTTP API is designed to remain independent of
the underlying programming language, allowing future
implementations in Node.js, Go, Rust, and others.
