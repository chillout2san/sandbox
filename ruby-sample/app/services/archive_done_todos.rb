class ArchiveDoneTodos
  def self.call(...)
    new(...).call
  end

  def initialize(before:)
    @before = before
  end

  def call
    todos = Todo.done.unarchived.where(updated_at: ...@before)

    Todo.transaction do
      todos.each(&:archive!)
    end

    todos.size
  end
end
