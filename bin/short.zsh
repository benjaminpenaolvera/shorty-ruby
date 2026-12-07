short() {
  setopt localoptions pipefail

  local project_dir="$HOME/shorty-ruby"
  local api_url="http://127.0.0.1:4567"
  local API_TOKEN
  local url="${1:-$(pbpaste)}"
  local result

  # Load credentials
  if [[ ! -f "$project_dir/.env" ]]; then
    echo "Error: .env file not found."
    return 1
  fi

  source "$project_dir/.env"

  # Validate URL
  if [[ -z "$url" ]]; then
    echo "Usage: short <url>"
    return 1
  fi

  # Generate short URL
  result=$(
    jq -n --arg url "$url" '{url: $url}' |
      curl -fsS --max-time 10 \
        "$api_url/links" \
        -H "Authorization: Bearer $API_TOKEN" \
        -H "Content-Type: application/json" \
        --data-binary @- |
      jq -er '.short_url'
  ) || {
    echo "Error: Failed to shorten URL."
    return 1
  }

  # Copy to clipboard
  printf '%s' "$result" | pbcopy || return 1

  echo "🔗 $result"
  echo "✓ Copied to clipboard."
}
