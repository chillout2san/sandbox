class ArchiveDoneTodosWorker
  include Shoryuken::Worker

  shoryuken_options queue: "archive", body_parser: :json, auto_delete: true

  def perform(_sqs_msg, body)
    before = Time.zone.iso8601(body["before"])
    count = ArchiveDoneTodos.call(before:)

    Rails.logger.info("#{count} 件の Todo をアーカイブしました")
  end
end
