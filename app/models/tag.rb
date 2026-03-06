class Tag < ApplicationRecord
  has_many :article_tags, dependent: :destroy
  has_many :articles, through: :article_tags

  validates :name, presence: true, uniqueness: true, length: { maximum: 50 }

  scope :with_article_count, -> {
    joins(:articles)
      .where(articles: { status: "published" })
      .group("tags.id")
      .select("tags.*, COUNT(articles.id) AS article_count")
      .order("article_count DESC")
  }

  def to_param
    name
  end
end
