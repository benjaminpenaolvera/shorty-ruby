require 'webrick'
require 'json'
require 'uri'
require 'openssl'
require_relative 'lib/link_store'

PORT = Integer(ENV.fetch('PORT', '4567'))
BASE_URL = ENV.fetch('BASE_URL', "http://localhost:#{PORT}").sub(%r{/+$}, '')
TOKEN = ENV.fetch('API_TOKEN') { abort 'Set API_TOKEN before starting the server.' }
abort 'API_TOKEN must not be empty' if TOKEN.empty?
MAX_URL_BYTES = 16_384
store = LinkStore.new(File.join(__dir__, 'data', 'links.json'))

server = WEBrick::HTTPServer.new(Port: PORT, BindAddress: '127.0.0.1', AccessLog: [])

def json(res, status, payload)
  res.status = status
  res['Content-Type'] = 'application/json'
  res.body = JSON.generate(payload)
end

def valid_url?(url)
  return false unless url.is_a?(String) && url.bytesize <= MAX_URL_BYTES
  return false if url.match?(/[[:cntrl:][:space:]]/)
  uri = URI.parse(url)
  %w[http https].include?(uri.scheme) && uri.host && !uri.host.empty? && !uri.userinfo
rescue URI::InvalidURIError
  false
end

server.mount_proc '/' do |req, res|
  res['Cache-Control'] = 'no-store'
  case [req.request_method, req.path]
  when ['GET', '/health']
    json(res, 200, { status: 'ok' })
  when ['POST', '/links']
    unless OpenSSL.fixed_length_secure_compare(OpenSSL::Digest::SHA256.digest(req["Authorization"].to_s), OpenSSL::Digest::SHA256.digest("Bearer #{TOKEN}"))
      json(res, 401, { error: 'Unauthorized' })
      next
    end
    begin
      body = req.body.to_s
      if body.bytesize > 131_072
        json(res, 413, { error: 'Request too large' })
        next
      end
      payload = JSON.parse(body)
      url = payload.is_a?(Hash) ? payload['url'] : nil
      unless valid_url?(url)
        json(res, 422, { error: 'Invalid HTTP(S) URL or URL exceeds 16 KiB' })
        next
      end
      code = store.create(url)
      json(res, 201, { code: code, short_url: "#{BASE_URL}/#{code}" })
    rescue JSON::ParserError
      json(res, 400, { error: 'Invalid JSON' })
    end
  else
    if req.request_method == 'GET' && req.path.match?(%r{\A/[A-Za-z0-9]{8}\z}) && (url = store.find(req.path.delete_prefix('/')))
      res.status = 302
      res['Location'] = url
      res.body = ''
    else
      json(res, 404, { error: 'Not found' })
    end
  end
end

%w[INT TERM].each { |signal| trap(signal) { server.shutdown } }
server.start
