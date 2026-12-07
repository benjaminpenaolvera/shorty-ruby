require 'json'
require 'securerandom'
require 'thread'
require 'tempfile'
require 'time'

class LinkStore
  def initialize(path)
    @path = path
    @mutex = Mutex.new
    @links = File.exist?(path) ? JSON.parse(File.read(path)) : {}
  end

  def create(url)
    @mutex.synchronize do
      existing = @links.find { |_, link| link['url'] == url }
      return existing.first if existing

      code = SecureRandom.alphanumeric(8)
      code = SecureRandom.alphanumeric(8) while @links.key?(code)
      updated = @links.merge(code => { 'url' => url, 'created_at' => Time.now.utc.iso8601 })
      Tempfile.create('links', File.dirname(@path)) do |file|
        file.write(JSON.pretty_generate(updated))
        file.flush
        file.fsync
        File.rename(file.path, @path)
      end
      @links = updated
      code
    end
  end

  def find(code)
    @mutex.synchronize { @links.dig(code, 'url') }
  end
end
