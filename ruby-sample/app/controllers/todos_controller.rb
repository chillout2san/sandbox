class TodosController < ApplicationController
  before_action :set_todo, only: [ :show, :update, :destroy ]

  def index
    todos = Todo.includes(:user).order(created_at: :desc)

    render json: todos, include: { user: { only: [ :id, :name ] } }
  end

  def show
    render json: @todo
  end

  def create
    todo = Todo.new(todo_params)

    if todo.save
      render json: todo, status: :created
    else
      render json: { errors: todo.errors }, status: :unprocessable_content
    end
  end

  def update
    if @todo.update(todo_params)
      render json: @todo
    else
      render json: { errors: @todo.errors }, status: :unprocessable_content
    end
  end

  def destroy
    @todo.destroy!

    head :no_content
  end

  def archive_done
    before = Time.zone.iso8601(params.expect(:before))
    ArchiveDoneTodosWorker.perform_async({ before: before.iso8601 })

    head :accepted
  rescue ArgumentError
    render json: { errors: { before: [ "は ISO 8601 形式の日時で指定してください" ] } }, status: :bad_request
  end

  private

  def set_todo
    @todo = Todo.find(params[:id])
  end

  def todo_params
    params.expect(todo: [ :title, :content, :status, :archived, :due_date ])
  end
end
