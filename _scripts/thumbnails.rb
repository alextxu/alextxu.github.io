# Run with `ruby _scripts/thumbnails.rb` and commit the generated WebPs.
# GitHub Pages serves these files directly. Only process listed shoots.
require "date"
require "fileutils"
require "yaml"

Dir.chdir(File.expand_path("..", __dir__))
albums = YAML.safe_load(File.read("_data/albums.yml"), permitted_classes: [Date])
albums.each do |album|
  slug = album.fetch("slug")
  originals = File.join("images/photos", slug)
  output = File.join("images/thumbnails", slug)
  FileUtils.mkdir_p(output)

  Dir.children(originals).sort.each do |name|
    next unless name.match?(/\.(jpe?g|png|webp)\z/i)

    source = File.join(originals, name)
    stem = File.basename(name, ".*")
    # Small viewer strip and larger timeline previews, both uncropped.
    { 192 => 72, 640 => 80 }.each do |width, quality|
      target = File.join(output, "#{stem}-#{width}.webp")
      ok = system("cwebp", "-quiet", "-preset", "photo", "-q", quality.to_s,
                  "-resize", width.to_s, "0", "-metadata", "none", source, "-o", target)
      abort "Failed to generate #{target}. Check that cwebp is installed." unless ok
    end
  end
end
