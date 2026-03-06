class ImageUploader
  ALLOWED_CONTENT_TYPES = %w[image/png image/jpeg image/gif image/webp].freeze
  MAX_FILE_SIZE = 10.megabytes

  def initialize(slug:, file:)
    @slug = slug
    @file = file
  end

  def upload
    validate!
    ensure_directory!
    filename = unique_filename
    File.open(destination_path(filename), "wb") { |f| f.write(@file.read) }
    { url: "/uploads/#{@slug}/#{filename}", filename: filename }
  end

  private

  def validate!
    raise ArgumentError, "非対応の形式です" unless ALLOWED_CONTENT_TYPES.include?(@file.content_type)
    raise ArgumentError, "ファイルサイズが10MBを超えています" if @file.size > MAX_FILE_SIZE
  end

  def ensure_directory!
    FileUtils.mkdir_p(upload_dir)
  end

  def upload_dir
    Rails.root.join("public", "uploads", @slug)
  end

  def destination_path(filename)
    upload_dir.join(filename)
  end

  def unique_filename
    sanitized = @file.original_filename.gsub(/[^\w.\-]/, "_")
    return sanitized unless File.exist?(destination_path(sanitized))

    ext = File.extname(sanitized)
    base = File.basename(sanitized, ext)
    counter = 1
    counter += 1 while File.exist?(destination_path("#{base}_#{counter}#{ext}"))
    "#{base}_#{counter}#{ext}"
  end
end
