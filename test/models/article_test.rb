require "test_helper"

class ArticleTest < ActiveSupport::TestCase
  test "valid article" do
    article = Article.new(title: "Test", slug: "test", status: "draft")
    assert article.valid?
  end

  test "requires title" do
    article = Article.new(slug: "test", status: "draft")
    assert_not article.valid?
    assert article.errors[:title].any?
  end

  test "requires slug" do
    article = Article.new(title: "Test", status: "draft")
    assert_not article.valid?
    assert article.errors[:slug].any?
  end

  test "slug must be unique" do
    article = Article.new(title: "Another", slug: articles(:published_article).slug, status: "draft")
    assert_not article.valid?
    assert article.errors[:slug].any?
  end

  test "slug format allows lowercase alphanumeric and hyphens" do
    article = Article.new(title: "Test", status: "draft")

    article.slug = "valid-slug-123"
    assert article.valid?

    article.slug = "INVALID"
    assert_not article.valid?

    article.slug = "invalid slug"
    assert_not article.valid?
  end

  test "title max length is 200" do
    article = Article.new(title: "a" * 201, slug: "long-title", status: "draft")
    assert_not article.valid?
  end

  test "status must be draft or published" do
    article = Article.new(title: "Test", slug: "status-test", status: "invalid")
    assert_not article.valid?
  end

  test "published scope" do
    assert_includes Article.published, articles(:published_article)
    assert_not_includes Article.published, articles(:draft_article)
  end

  test "draft scope" do
    assert_includes Article.draft, articles(:draft_article)
    assert_not_includes Article.draft, articles(:published_article)
  end

  test "search scope" do
    results = Article.search("テスト")
    assert_includes results, articles(:published_article)
  end

  test "tagged_with scope" do
    results = Article.tagged_with("Ruby")
    assert_includes results, articles(:published_article)
    assert_not_includes results, articles(:draft_article)
  end

  test "to_param returns slug" do
    assert_equal "test-article", articles(:published_article).to_param
  end

  test "published? and draft?" do
    assert articles(:published_article).published?
    assert_not articles(:published_article).draft?
    assert articles(:draft_article).draft?
    assert_not articles(:draft_article).published?
  end

  test "update_tags" do
    article = articles(:draft_article)
    article.update_tags("Ruby, JavaScript")
    assert_equal 2, article.tags.count
    assert_includes article.tags.pluck(:name), "Ruby"
    assert_includes article.tags.pluck(:name), "JavaScript"
  end

  test "tag_list" do
    assert_includes articles(:published_article).tag_list, "Ruby"
  end

  test "excerpt" do
    article = Article.new(body: "a" * 200)
    assert_equal 120, article.excerpt.length
  end
end
