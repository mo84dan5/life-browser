class Article < ApplicationRecord
  has_many :article_tags, dependent: :destroy
  has_many :tags, through: :article_tags

  validates :title, presence: true, length: { maximum: 200 }
  validates :slug, presence: true,
                   uniqueness: true,
                   length: { maximum: 100 },
                   format: { with: /\A[a-z0-9\-]+\z/, message: "は半角英数字とハイフンのみ使用できます" }
  validates :status, presence: true, inclusion: { in: %w[draft published] }

  scope :published, -> { where(status: "published") }
  scope :draft, -> { where(status: "draft") }
  scope :recent, -> { order(created_at: :desc) }
  scope :search, ->(query) {
    return all if query.blank?
    keywords = query.split(/\s+/)
    keywords.inject(all) do |scope, keyword|
      escaped = "%#{sanitize_sql_like(keyword)}%"
      scope.where("title LIKE ? OR body LIKE ?", escaped, escaped)
    end
  }
  scope :tagged_with, ->(tag_name) {
    joins(:tags).where(tags: { name: tag_name })
  }

  after_update :rename_upload_directory, if: :saved_change_to_slug?
  after_destroy :remove_upload_directory

  def to_param
    slug
  end

  def published?
    status == "published"
  end

  def draft?
    status == "draft"
  end

  def update_tags(tag_list_string)
    tag_names = tag_list_string.to_s.split(",").map(&:strip).reject(&:blank?)
    new_tags = tag_names.map { |name| Tag.find_or_create_by!(name: name) }
    self.tags = new_tags
  end

  def tag_list
    tags.pluck(:name).join(", ")
  end

  def excerpt(length = 120)
    body.to_s.truncate(length)
  end

  private

  def rename_upload_directory
    old_slug = slug_before_last_save
    old_dir = Rails.root.join("public", "uploads", old_slug)
    new_dir = Rails.root.join("public", "uploads", slug)
    FileUtils.mv(old_dir, new_dir) if Dir.exist?(old_dir)
  end

  def remove_upload_directory
    dir = Rails.root.join("public", "uploads", slug)
    FileUtils.rm_rf(dir) if Dir.exist?(dir)
  end
end
