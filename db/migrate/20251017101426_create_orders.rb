class CreateOrders < ActiveRecord::Migration[8.0]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.string :order_number, null: false
      t.string :status, default: 'pending'
      t.decimal :total_amount, precision: 10, scale: 2, null: false
      t.text :description

      t.timestamps
    end
    
    add_index :orders, :order_number, unique: true
    add_index :orders, :status
    add_index :orders, [:user_id, :status]
  end
end
