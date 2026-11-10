require "test_helper"

class PagesHelperTest < ActionView::TestCase
  test "labels videos" do
    assert_equal "VID", attachment_badge("video/mp4")
  end

  test "labels images" do
    assert_equal "IMG", attachment_badge("image/jpeg")
  end

  test "labels zip files" do
    assert_equal "ZIP", attachment_badge("application/zip")
  end

  test "labels PDFs" do
    assert_equal "PDF", attachment_badge("application/pdf")
  end

  test "labels other files" do
    assert_equal "FILE", attachment_badge("application/csv")
  end
end
