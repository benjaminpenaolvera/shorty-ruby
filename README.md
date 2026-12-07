## Exposing the server with ngrok

To generate publicly accessible short URLs, you need to expose
your local server to the internet. We use ngrok for this purpose.

### Installing ngrok

1. Create a free account at [ngrok.com](https://ngrok.com/).

2. Install ngrok using Homebrew:

   ```bash
   brew install ngrok
   ```

3. Configure your authentication token, available in the
   [ngrok dashboard](https://dashboard.ngrok.com/):

   ```bash
   ngrok config add-authtoken YOUR_NGROK_TOKEN
   ```

### Starting the tunnel

Expose the local server on port 4567:

```bash
ngrok http 4567
```

Ngrok will provide a public HTTPS URL, for example:

```text
https://your-domain.ngrok-free.app
```

### Starting the Ruby server

Set the public URL provided by ngrok as the `BASE_URL`
environment variable:

```bash
export BASE_URL="https://your-domain.ngrok-free.app"
export API_TOKEN="your-secure-api-token"

bundle exec ruby server.rb
```

The server will now generate publicly accessible short URLs
instead of localhost URLs.

### Important considerations

- Ngrok is optional for local development.
- Both ngrok and the Ruby server must remain running for
  public short URLs to work.
- Always use a secure API token when exposing the server.
- Keep the same public domain to preserve existing short URLs.
- The ngrok free plan may display a browser warning page.

For more information, visit the
[official ngrok documentation](https://ngrok.com/docs/).
