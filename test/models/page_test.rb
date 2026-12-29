require "test_helper"

class PageTest < ActiveSupport::TestCase
  setup do
    @page = Page.new(url: "page_url", content: "Some text")
  end

  test "saves a page" do
    assert @page.save
  end

  test "saves a page with a file attached" do
    @page.file.attach(io: file_fixture("dontfile.png").open, filename: "dontfile.png")

    assert @page.save
    assert @page.file.attached?
  end

  test "saves a page without content" do
    @page.content = ""

    assert @page.save
  end

  test "requires a URL" do
    @page.url = ""

    assert_not @page.save
  end

  test "requires a unique URL" do
    @page.save!

    assert_not Page.new(url: @page.url).save
  end

  test "refuses a file bigger than the maximum size" do
    @page.file.attach(io: file_bigger_than_the_limit, filename: "big.txt")

    error = assert_raises(ActiveRecord::RecordInvalid) { @page.save! }

    assert_equal "Validation failed: File is too big", error.message
    assert_not @page.file.attached?
  end

  test "stores a file with its size and expiry" do
    freeze_time

    @page.store_file(upload)

    assert @page.reload.file.attached?
    assert_equal file_fixture("dontfile.png").size, @page.file_byte_size
    assert_equal 24.hours.from_now, @page.file_expires_at
  end

  test "refuses a file when the total size is over the limit" do
    fill_storage

    assert_not @page.store_file(upload)

    assert_equal [ "Dontfile is full right now. Try again later." ], @page.errors.full_messages
    assert_not @page.file.attached?
  end

  test "saves a page without a file when the storage is over the limit" do
    pages(:one).update_columns(file_byte_size: Page.max_total_file_size + 1)

    assert @page.save
  end

  test "does not count the file that a new one replaces" do
    @page.store_file(upload)
    pages(:one).update_columns(file_byte_size: Page.max_total_file_size - @page.file_byte_size)

    assert @page.store_file(upload)
  end

  test "makes room when it deletes a file" do
    @page.store_file(upload)

    @page.delete_file

    assert_not @page.reload.file.attached?
    assert_equal 0, @page.file_byte_size
    assert_nil @page.file_expires_at
  end

  test "deletes expired files and keeps the text" do
    @page.store_file(upload)
    travel 24.hours + 1.second

    DeleteExpiredFilesJob.perform_now

    assert_not @page.reload.file.attached?
    assert_equal "Some text", @page.content
  end

  test "keeps files that have not expired" do
    @page.store_file(upload)
    travel 23.hours

    DeleteExpiredFilesJob.perform_now

    assert @page.reload.file.attached?
  end

  test "keeps a new file that replaces an expired one while the job runs" do
    @page.store_file(upload)
    travel 24.hours + 1.second
    expired_page = Page.find(@page.id)
    @page.store_file(upload)

    expired_page.delete_expired_file

    assert @page.reload.file.attached?
  end

  test "counts a file that replaces one deleted by another visitor" do
    @page.store_file(upload)
    outdated_page = Page.find(@page.id)
    @page.delete_file

    outdated_page.store_file(upload)

    assert_equal file_fixture("dontfile.png").size, @page.reload.file_byte_size
  end

  test "does not analyze videos" do
    video = ActiveStorage::Blob.new(filename: "video.mp4", content_type: "video/mp4")

    assert_empty ActiveStorage.analyzers.select { |analyzer| analyzer.accept?(video) }
  end

  private
    def upload
      Rack::Test::UploadedFile.new(file_fixture("dontfile.png"), "image/png")
    end

    def fill_storage
      pages(:one).update_columns(file_byte_size: Page.max_total_file_size)
    end
end
