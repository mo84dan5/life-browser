require "test_helper"

module Admin
  class ArticlesControllerTest < ActionDispatch::IntegrationTest
    setup do
      login_as_admin
    end

    test "index requires login" do
      delete logout_path
      get admin_articles_path
      assert_redirected_to login_path
    end

    test "index returns success" do
      get admin_articles_path
      assert_response :success
    end

    test "index shows all articles including drafts" do
      get admin_articles_path
      assert_match articles(:published_article).title, response.body
      assert_match articles(:draft_article).title, response.body
    end

    test "new returns success" do
      get new_admin_article_path
      assert_response :success
    end

    test "create article" do
      assert_difference "Article.count", 1 do
        post admin_articles_path, params: {
          article: { title: "New Article", slug: "new-article", body: "Content", status: "draft", tag_list: "Ruby, Test" }
        }
      end
      assert_redirected_to admin_articles_path
    end

    test "create article with invalid params" do
      assert_no_difference "Article.count" do
        post admin_articles_path, params: {
          article: { title: "", slug: "", body: "", status: "draft" }
        }
      end
      assert_response :unprocessable_entity
    end

    test "edit returns success" do
      get edit_admin_article_path(articles(:published_article))
      assert_response :success
    end

    test "update article" do
      article = articles(:published_article)
      patch admin_article_path(article), params: {
        article: { title: "Updated Title", slug: article.slug, body: article.body, status: article.status }
      }
      assert_redirected_to admin_articles_path
      assert_equal "Updated Title", article.reload.title
    end

    test "destroy article" do
      assert_difference "Article.count", -1 do
        delete admin_article_path(articles(:draft_article))
      end
      assert_redirected_to admin_articles_path
    end

    test "toggle_status" do
      article = articles(:draft_article)
      assert article.draft?
      patch toggle_status_admin_article_path(article)
      assert_redirected_to admin_articles_path
      assert article.reload.published?
    end
  end
end
