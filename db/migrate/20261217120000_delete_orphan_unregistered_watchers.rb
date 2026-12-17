class DeleteOrphanUnregisteredWatchers < ActiveRecord::Migration[5.2]
  def up
    execute <<~SQL
      DELETE FROM unregistered_watchers
      WHERE issue_id IS NULL
         OR NOT EXISTS (SELECT 1 FROM issues WHERE issues.id = unregistered_watchers.issue_id)
    SQL
  end

  def down
    # Deleted orphans cannot be restored
  end
end
