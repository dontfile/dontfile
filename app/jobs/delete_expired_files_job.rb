class DeleteExpiredFilesJob < ApplicationJob
  def perform
    Page.delete_expired_files
  end
end
