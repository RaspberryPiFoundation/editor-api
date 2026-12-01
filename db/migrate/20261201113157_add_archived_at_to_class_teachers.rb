class AddArchivedAtToClassTeachers < ActiveRecord::Migration[8.1]
  def change
    add_column :class_teachers, :archived_at, :datetime
  end
end
