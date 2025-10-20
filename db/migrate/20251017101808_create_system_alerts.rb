class CreateSystemAlerts < ActiveRecord::Migration[8.0]
  def change
    create_table :system_alerts do |t|
      t.string :title, null: false
      t.text :description, null: false
      t.string :severity, default: 'medium'
      t.string :category, default: 'system'
      t.boolean :auto_resolve, default: false
      t.datetime :resolved_at

      t.timestamps
    end

    add_index :system_alerts, :severity
    add_index :system_alerts, :category
    add_index :system_alerts, :resolved_at
    add_index :system_alerts, [:severity, :resolved_at]
  end
end
