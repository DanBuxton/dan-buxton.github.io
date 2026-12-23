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
expected_count = Dir.glob('_posts/techno-tim/*.md').length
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
