module PagesHelper
  def attachment_badge(content_type)
    case content_type
    when %r{/pdf} then "PDF"
    when %r{image/} then "IMG"
    when %r{/zip} then "ZIP"
    when %r{video/} then "VID"
    else "FILE"
    end
  end
end
