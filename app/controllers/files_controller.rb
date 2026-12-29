class FilesController < ApplicationController
  include PageScoped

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
    # Active Storage also accepts the id of a stored file, which skips the limits in Page.
    def require_upload
      head :bad_request unless file_params[:file].is_a?(ActionDispatch::Http::UploadedFile)
    end

    def file_params
      params.expect(page: [ :file ])
    end
end
