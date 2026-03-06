require "test_helper"

class TagTest < ActiveSupport::TestCase
  test "valid tag" do
    tag = Tag.new(name: "NewTag")
    assert tag.valid?
  end

  test "requires name" do
    tag = Tag.new
    assert_not tag.valid?
    assert tag.errors[:name].any?
  end

  test "name must be unique" do
    tag = Tag.new(name: tags(:ruby).name)
    assert_not tag.valid?
  end

  test "name max length is 50" do
    tag = Tag.new(name: "a" * 51)
    assert_not tag.valid?
  end

  test "to_param returns name" do
    assert_equal "Ruby", tags(:ruby).to_param
  end

  test "with_article_count scope" do
    results = Tag.with_article_count
    ruby_tag = results.find { |t| t.name == "Ruby" }
    assert ruby_tag
    assert_equal 1, ruby_tag.article_count
  end
end
