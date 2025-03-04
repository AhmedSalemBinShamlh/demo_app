class Users < ActiveRecord::Migration[7.1]
  def change
    create_table :users do |t|
      t.string :name
      t.string :email
      t.string :password
      t.string :typ
      t.jsonb :metadata, default: {}

      t.timestamps
    end

  end
end
