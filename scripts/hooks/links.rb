#!/usr/bin/env ruby
# Relative links in Markdown must point to an existing file and heading. External URLs are not checked.
def slugs(file)
  text = File.read(file, encoding: 'utf-8').gsub(/^\s*```.*?^\s*```/m, '')
  text.scan(/^#+ +(.*)$/).map { |(h)| h.strip.downcase.gsub(/[^\p{Word}\- ]/, '').tr(' ', '-') }
end

# macOS ships Ruby 2.6: no filter_map
bad = ARGV.flat_map do |file|
  text = File.read(file, encoding: 'utf-8').gsub(/^\s*```.*?^\s*```/m, '').gsub(/`[^`\n]*`/, '')
  text.scan(/\]\(([^)\s]+)\)/).flatten.reject { |l| l.match?(/\A[a-z]+:/) }.map do |link|
    path, anchor = link.split('#', 2)
    target = path.to_s.empty? ? file : File.join(File.dirname(file), path)
    next "#{file}: broken link #{link}" unless File.exist?(target) && (!anchor || slugs(target).include?(anchor))
  end.compact
end
puts bad
exit(bad.empty? ? 0 : 1)
