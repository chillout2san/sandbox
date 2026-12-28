class TodosController < ApplicationController
  before_action :set_todo, only: [:show, :update, :destroy]

  def index
    todos = Todo.order(created_at: :desc)

    render json: todos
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

  private

  def set_todo
    @todo = Todo.find(params[:id])
  end

  def todo_params
    params.expect(todo: [:title, :content, :status, :archived, :due_date])
  end
end
