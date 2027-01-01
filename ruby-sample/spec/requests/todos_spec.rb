require "rails_helper"

RSpec.describe "/todos", type: :request do
  describe "GET /todos" do
    it "作成日時の新しい順に一覧を返す" do
      Todo.create!(title: "古い", created_at: 2.days.ago)
      Todo.create!(title: "新しい", created_at: 1.day.ago)

      get "/todos"

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.map { |todo| todo["title"] }).to eq([ "新しい", "古い" ])
    end

    it "持ち主の名前も返し、持ち主がいなければ user を含めない" do
      user = User.create!(name: "Alice")
      Todo.create!(title: "持ち主あり", user: user, created_at: 1.day.ago)
      Todo.create!(title: "持ち主なし", created_at: 2.days.ago)

      get "/todos"

      owned, unowned = response.parsed_body
      expect(owned["user"]).to eq("id" => user.id, "name" => "Alice")
      expect(unowned).not_to have_key("user")
    end
  end

  describe "GET /todos/:id" do
    it "指定した Todo を返す" do
      todo = Todo.create!(title: "牛乳を買う")

      get "/todos/#{todo.id}"

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body).to include("id" => todo.id, "title" => "牛乳を買う", "status" => "todo")
    end

    it "存在しない ID なら 404 を返す" do
      get "/todos/unknown"

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /todos" do
    it "Todo を作成して 201 を返す" do
      expect {
        post "/todos", params: { todo: { title: "牛乳を買う", due_date: "2027-01-01" } }, as: :json
      }.to change(Todo, :count).by(1)

      expect(response).to have_http_status(:created)
      expect(response.parsed_body).to include("title" => "牛乳を買う", "due_date" => "2027-01-01")
    end

    it "title が空なら作成せずに 422 を返す" do
      expect {
        post "/todos", params: { todo: { title: "" } }, as: :json
      }.not_to change(Todo, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body["errors"]).to have_key("title")
    end

    it "本文が空なら 400 を返す" do
      post "/todos", params: {}, as: :json

      expect(response).to have_http_status(:bad_request)
    end
  end

  describe "PATCH /todos/:id" do
    it "送った項目だけを更新して 200 を返す" do
      todo = Todo.create!(title: "牛乳を買う")

      patch "/todos/#{todo.id}", params: { todo: { status: "done" } }, as: :json

      expect(response).to have_http_status(:ok)
      expect(todo.reload).to have_attributes(title: "牛乳を買う", status: "done")
    end

    it "status が一覧にない値なら更新せずに 422 を返す" do
      todo = Todo.create!(title: "牛乳を買う")

      patch "/todos/#{todo.id}", params: { todo: { status: "unknown" } }, as: :json

      expect(response).to have_http_status(:unprocessable_content)
      expect(todo.reload.status).to eq("todo")
    end
  end

  describe "DELETE /todos/:id" do
    it "Todo を削除して 204 を返す" do
      todo = Todo.create!(title: "牛乳を買う")

      delete "/todos/#{todo.id}"

      expect(response).to have_http_status(:no_content)
      expect(Todo.exists?(todo.id)).to be(false)
    end
  end

  describe "POST /todos/archive_done" do
    it "ワーカーにメッセージを送り、202 を返す" do
      allow(ArchiveDoneTodosWorker).to receive(:perform_async)

      post "/todos/archive_done", params: { before: "2026-12-01T00:00:00Z" }, as: :json

      expect(response).to have_http_status(:accepted)
      expect(ArchiveDoneTodosWorker).to have_received(:perform_async).with({ before: "2026-12-01T00:00:00Z" }).once
    end

    it "before が日時として読めなければ、送らずに 400 を返す" do
      allow(ArchiveDoneTodosWorker).to receive(:perform_async)

      post "/todos/archive_done", params: { before: "きのう" }, as: :json

      expect(response).to have_http_status(:bad_request)
      expect(ArchiveDoneTodosWorker).not_to have_received(:perform_async)
    end
  end
end
