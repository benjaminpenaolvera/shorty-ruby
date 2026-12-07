require 'minitest/autorun'
require 'tmpdir'
require_relative '../lib/link_store'

class LinkStoreTest < Minitest::Test
  def test_creation_deduplication_and_persistence
    Dir.mktmpdir do |dir|
      path = File.join(dir, 'links.json')
      store = LinkStore.new(path)
      url = 'https://example.com/?q=' + 'a' * 10_000
      code = store.create(url)
      assert_match(/\A[A-Za-z0-9]{8}\z/, code)
      assert_equal code, store.create(url)
      assert_equal url, LinkStore.new(path).find(code)
      assert_nil store.find('missing')
      refute_equal code, store.create('https://example.org')
    end
  end
end
