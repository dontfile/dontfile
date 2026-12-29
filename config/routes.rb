Rails.application.routes.draw do
  root "pages#index"

  # Active Storage opens this route to everyone, and it ignores the size limits in Page.
  post "/rails/active_storage/direct_uploads", to: "direct_uploads#create"

  get "/:url", to: "pages#show", as: :page
  patch "/:url", to: "pages#update"

  patch "/:url/file", to: "files#update", as: :page_file
  delete "/:url/file", to: "files#destroy"
end
