class Page < ApplicationRecord
  has_one_attached :file

  validates :url, presence: true, uniqueness: true
  validate :file_size
  validate :storage_has_room, if: :file_byte_size_changed?

  scope :with_expired_file, -> { where(file_expires_at: ..Time.current) }

  broadcasts_refreshes

  def self.max_file_size
    Rails.configuration.dontfile.max_file_size
  end

  def self.max_total_file_size
    Rails.configuration.dontfile.max_total_file_size
  end

  def self.file_lifetime_in_hours
    Rails.configuration.dontfile.file_lifetime_in_hours
  end

  def self.delete_expired_files
    with_expired_file.find_each(&:delete_expired_file)
  end

  def store_file(upload)
    with_lock do
      update(file: upload, file_byte_size: upload.size, file_expires_at: expiry_for_new_file)
    end
  end

  def delete_file
    with_lock do
      file.purge
      update!(file_byte_size: 0, file_expires_at: nil)
    end
  end

  def delete_expired_file
    with_lock do
      delete_file if file_expired?
    end
  end

  private
    def file_expired?
      file_expires_at&.past?
    end

    def expiry_for_new_file
      self.class.file_lifetime_in_hours.hours.from_now
    end

    def file_size
      return unless file.attached? && file.byte_size > self.class.max_file_size

      self.file = nil
      errors.add(:file, "is too big")
    end

    def storage_has_room
      return if file_byte_size.zero?

      other_files = Page.where.not(id: id).sum(:file_byte_size)
      return if errors.any? || other_files + file_byte_size <= self.class.max_total_file_size

      self.file = nil
      errors.add(:base, "Dontfile is full right now. Try again later.")
    end
end
