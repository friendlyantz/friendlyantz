# frozen_string_literal: true

require "erb"

# Renders Obsidian image embeds on the Jekyll site, so notes can keep using
# Obsidian syntax and still show images on friendlyantz.me:
#
#   ![[explain.png]]           -> <img src="/…/explain.png" alt="explain">
#   ![[avatar.jpg|50x50]]      -> <img … width="50" height="50">
#   ![[temp topp topK.png|500]] -> <img … width="500">
#
# The file is looked up by name among the site's static files (anywhere in the
# repo, like Obsidian does). Embeds inside code spans/blocks are left alone, as
# are embeds whose file can't be found.
module ObsidianEmbeds
  IMAGE_EXT = /\.(?:png|jpe?g|gif|svg|webp|avif)\z/i
  PATTERN = /
    (?<fence>^[ \t]*(?<ticks>```|~~~).*?^[ \t]*\k<ticks>[ \t]*$) # fenced code
    |(?<code>`[^`\n]*`)                                         # inline code
    |!\[\[(?<name>[^\]|]+?)(?:\|(?<w>\d+)(?:x(?<h>\d+))?)?\]\]  # embed
  /mx

  def self.convert(doc)
    return unless doc.content&.include?("![[")

    index = static_index(doc.site)
    doc.content = doc.content.gsub(PATTERN) do
      m = Regexp.last_match
      next m[0] if m[:fence] || m[:code]

      name = m[:name].strip
      file = index[name]
      next m[0] unless file && name.match?(IMAGE_EXT)

      # collection files come back already %-encoded, plain static files don't
      path = file.url.gsub(/%\h\h/) { |m| m[1..].hex.chr }
      src = doc.site.baseurl.to_s + path.split("/").map { |s| ERB::Util.url_encode(s) }.join("/")
      attrs = %(src="#{src}" alt="#{ERB::Util.html_escape(File.basename(name, ".*"))}" loading="lazy")
      attrs += %( width="#{m[:w]}") if m[:w]
      attrs += %( height="#{m[:h]}") if m[:h]
      "<img #{attrs}>"
    end
  end

  def self.static_index(site)
    @index ||= {}
    @index[site.object_id] ||= site.static_files.each_with_object({}) do |f, h|
      h[File.basename(f.path)] ||= f
    end
  end

  Jekyll::Hooks.register :site, :post_read do |site|
    @index&.delete(site.object_id) # rebuild on each (re)build
  end
end

Jekyll::Hooks.register [:documents, :pages], :pre_render do |doc|
  ObsidianEmbeds.convert(doc)
end
