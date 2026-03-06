require "test_helper"

class ArticlesControllerTest < ActionDispatch::IntegrationTest
  test "index returns success" do
    get root_path
    assert_response :success
  end

  test "index shows only published articles" do
    get root_path
    assert_match articles(:published_article).title, response.body
    assert_no_match(/下書き記事/, response.body)
  end

  test "index with search" do
    get root_path, params: { q: "テスト" }
    assert_response :success
    assert_match articles(:published_article).title, response.body
  end

  test "index with tag filter" do
    get root_path, params: { tag: "Ruby" }
    assert_response :success
    assert_match articles(:published_article).title, response.body
  end

  test "show published article" do
    get article_path(articles(:published_article))
    assert_response :success
    assert_match articles(:published_article).title, response.body
  end

  test "show draft article as guest returns not found" do
    get article_path(articles(:draft_article))
    assert_response :not_found
  end

  test "show draft article as admin" do
    login_as_admin
    get article_path(articles(:draft_article))
    assert_response :success
  end
end
