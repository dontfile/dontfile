class FilesController < ApplicationController
  before_action :set_page
  # One visitor cannot fill the storage: 40 files of 100 MB stay below the total limit.
  rate_limit to: 40, within: 1.day, only: :update, with: :refuse_upload
  before_action :require_upload, only: :update

  def update
    if @page.store_file(file_params[:file])
      redirect_to page_path(@page.url), status: :see_other
    else
      render "pages/show", status: :unprocessable_content
    end
  end

  def destroy
    @page.delete_file
    redirect_to page_path(@page.url), status: :see_other
  end

  private
    def set_page
      @page = Page.find_by!(url: params[:url])
    end

    def refuse_upload
      @page.errors.add(:base, "Too many uploads from your network today. Try again tomorrow.")
      render "pages/show", status: :too_many_requests
    end

    # Active Storage also accepts the id of a stored file, which skips the limits in Page.
    def require_upload
      head :bad_request unless file_params[:file].is_a?(ActionDispatch::Http::UploadedFile)
    end

    def file_params
      params.expect(page: [ :file ])
    end
end
