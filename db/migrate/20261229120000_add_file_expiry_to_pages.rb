class AddFileExpiryToPages < ActiveRecord::Migration[8.1]
  def change
    add_column :pages, :file_byte_size, :bigint, null: false, default: 0
    add_column :pages, :file_expires_at, :datetime
    add_index :pages, :file_expires_at
  end
end
