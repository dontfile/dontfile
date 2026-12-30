require "test_helper"

class FilesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @page = Page.create!(url: "page_url", content: "Some content")
  end

  test "uploads a file" do
    patch page_file_path(@page.url), params: { page: { file: fixture_file_upload("dontfile.png", "image/png") } }

    assert_redirected_to page_path(@page.url)
    assert @page.reload.file.attached?
  end

  test "refuses a file bigger than the maximum size" do
    big_file = Rack::Test::UploadedFile.new(file_bigger_than_the_limit, "text/plain", original_filename: "big.txt")

    patch page_file_path(@page.url), params: { page: { file: big_file } }

    assert_response :unprocessable_content
    assert_not @page.reload.file.attached?
  end

  test "refuses a file when the storage is full" do
    pages(:one).update_columns(file_byte_size: Page.max_total_file_size)

    patch page_file_path(@page.url), params: { page: { file: fixture_file_upload("dontfile.png", "image/png") } }

    assert_response :unprocessable_content
    assert_select "[role=alert]", "Dontfile is full right now. Try again later."
  end

  test "does not accept the id of a stored file" do
    @page.store_file(fixture_file_upload("dontfile.png", "image/png"))

    assert_no_changes -> { @page.reload.attributes } do
      patch page_file_path(@page.url), params: { page: { file: @page.file.signed_id } }
    end

    assert_response :bad_request
  end

  test "does not accept direct uploads" do
    blob = { filename: "big.bin", byte_size: 1.terabyte, checksum: "checksum", content_type: "text/plain" }

    assert_no_difference("ActiveStorage::Blob.count") do
      post rails_direct_uploads_path, params: { blob: blob }, as: :json
    end

    assert_response :not_found
  end

  test "refuses too many uploads from one address" do
    file = -> { fixture_file_upload("dontfile.png", "image/png") }
    40.times { patch page_file_path(@page.url), params: { page: { file: file.call } } }
    assert_redirected_to page_path(@page.url)

    patch page_file_path(@page.url), params: { page: { file: file.call } }

    assert_response :too_many_requests
    assert_select "[data-upload-error]", "Too many uploads from your network today. Try again tomorrow."
  end

  test "does not create a page" do
    assert_no_difference("Page.count") { delete page_file_path("missing") }

    assert_response :not_found
  end

  test "deletes the file" do
    @page.store_file(fixture_file_upload("dontfile.png", "image/png"))

    assert_difference("ActiveStorage::Attachment.count", -1) do
      delete page_file_path(@page.url)
    end

    assert_redirected_to page_path(@page.url)
    assert_not @page.reload.file.attached?
  end
end
