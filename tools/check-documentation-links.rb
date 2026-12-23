# Check the generated archive against its configured original source.
require 'yaml'
require 'nokogiri'
require 'json'

output, config_paths = ARGV
source = config_paths.split(',').filter_map do |config|
  YAML.safe_load_file(config, aliases: true)['documentation_source_url']
end.last.to_s.strip.sub(%r{/$}, '')
raise 'Missing documentation_source_url' unless source.match?(%r{^https?://[^/]+})

read = ->(path) { Nokogiri::HTML(File.read(File.join(output, path))) }
archive = read.call('documentation/index.html')
entries = archive.css('a[data-archived-guide]')
expected_count = Dir.glob('_posts/*.md').length
raise "Expected #{expected_count} archived guides, found #{entries.length}" unless entries.length == expected_count
seen = []
entries.each do |entry|
  path = entry['href'][%r{/posts/[^/]+/$}]
  raise "Invalid archive link: #{entry['href']}" unless path
  expected_url = source + path
  original = entry.parent.at_css('a[data-original-guide]')
  raise "Incorrect archive original URL: #{path}" unless original && original['href'] == expected_url

  guide = read.call(path.delete_prefix('/') + 'index.html')
  original = guide.at_css('a[data-original-guide]')
  raise "Incorrect guide original URL: #{path}" unless original && original['href'] == expected_url
  author = guide.at_css('meta[name="author"]')
  raise "Incorrect archive author: #{path}" unless author && author['content'] == 'Techno Tim'
  seen << entry['href']
end
raise 'Duplicate guide links' unless seen.uniq.length == expected_count

about = read.call('about/index.html')
raise 'About source link missing' unless about.css('a').any? { |a| a['href'] == source + '/' }
note = read.call('notes/check-the-recording/index.html')
raise 'Archive banner on personal note' if note.at_css('a[data-original-guide]')
search = JSON.parse(File.read(File.join(output, 'assets/js/data/search.json')))
raise 'Archived guides missing from search' unless (seen - search.map { |entry| entry['url'] }).empty?
puts "Verified #{seen.length} archived guides and their original URLs."

notes = read.call('notes/index.html')
personal_entries = notes.css('a[data-personal-post]')
expected_personal = Dir.glob('_posts/dan-buxton/*.md').length
raise "Expected #{expected_personal} personal posts, found #{personal_entries.length}" unless personal_entries.length == expected_personal
feed = Nokogiri::XML(File.read(File.join(output, 'feed.xml')))
namespace = { 'atom' => 'http://www.w3.org/2005/Atom' }
feed_entries = feed.xpath('//atom:entry', namespace)
raise 'Archived guides leaked into the personal feed' if feed_entries.any? do |entry|
  seen.any? { |guide_url| entry.at_xpath('atom:id', namespace).text.end_with?(guide_url) }
end
personal_entries.each do |entry|
  path = entry['href'][%r{/posts/[^/]+/$}]
  raise "Invalid personal post path: #{entry['href']}" unless path
  article = read.call(path.delete_prefix('/') + 'index.html')
  raise "Archive attribution on personal post: #{path}" if article.at_css('a[data-original-guide]')
  author = article.at_css('meta[name="author"]')
  raise "Incorrect personal author: #{path}" unless author && author['content'] == 'Dan Buxton'
  raise "Personal post missing from search: #{path}" unless search.any? { |item| item['url'] == entry['href'] }
  feed_entry = feed_entries.find { |item| item.at_xpath('atom:id', namespace).text.end_with?(entry['href']) }
  raise "Personal post missing or incorrectly attributed in feed: #{path}" unless feed_entry && feed_entry.at_xpath('atom:author/atom:name', namespace).text == 'Dan Buxton'
end
puts "Verified #{personal_entries.length} personal posts in Notes, search and RSS."
