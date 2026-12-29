require "application_system_test_case"

class PagesTest < ApplicationSystemTestCase
  test "going to a page from the home page" do
    visit root_url
    fill_in "Page name", with: "my-page"
    click_on "Go"

    assert_current_path page_path("my-page")
    assert_title "Dontfile | my-page"
  end

  test "saving the text automatically" do
    visit page_url(pages(:one).url)
    fill_in "Text", with: "Saved text"
    assert_text "Saved"

    visit page_url(pages(:one).url)

    assert_field "Text", with: "Saved text"
  end

  test "retrying a save that failed" do
    visit page_url(pages(:one).url)

    page.driver.browser.network.emulate_network_conditions(offline: true)
    fill_in "Text", with: "Offline text"
    assert_text "Couldn’t save"

    page.driver.browser.network.emulate_network_conditions(offline: false)
    click_on "Retry"
    assert_text "Saved"

    visit page_url(pages(:one).url)
    assert_field "Text", with: "Offline text"
  end

  test "seeing the text from another visitor" do
    visit page_url(pages(:one).url)
    using_session(:other_visitor) { visit page_url(pages(:one).url) }

    perform_enqueued_jobs do
      fill_in "Text", with: "Shared text"

      using_session(:other_visitor) { assert_field "Text", with: "Shared text" }
    end
  end

  test "uploading and deleting a file" do
    visit page_url(pages(:one).url)
    attach_file "File", file_fixture("dontfile.png")

    assert_text "dontfile.png"
    assert_text "Expires in 1 day"
    assert_link "Download File"

    click_on "Delete File"
    assert_text "Delete dontfile.png?"
    click_on "Delete file"

    assert_no_text "dontfile.png"
    assert_no_link "Download File"
  end

  test "refusing a file when the storage is full" do
    pages(:one).update_columns(file_byte_size: Page.max_total_file_size)
    visit page_url("other-page")

    attach_file "File", file_fixture("dontfile.png")

    assert_text "Dontfile is full right now. Try again later."
    click_on "OK"
    assert_no_link "Download File"
  end

  test "refusing a file bigger than the limit" do
    big_file = Tempfile.create([ "big", ".txt" ])
    big_file.write("x" * (Page.max_file_size + 1))
    big_file.flush
    visit page_url(pages(:one).url)

    attach_file "File", big_file.path

    assert_text "That file is too big"
    assert_text "Files can be up to 16 KB."
    assert_no_button "Cancel"
    click_on "OK"
    assert_no_text "That file is too big"
    assert_no_link "Download File"
  end
end
