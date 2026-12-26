# Only run against CI-created independent disposable primary/replica databases.
raise "Use test environment only" unless Rails.env.test?

ApplicationRecord.connected_to(role: :writing) do
  raise "default SELECT should use replica" unless ApplicationRecord.connection.select_value("SELECT current_database()") == "demo_app_test_replica"
  ApplicationRecord.transaction do
    raise "transaction should use primary" unless ApplicationRecord.connection.select_value("SELECT current_database()") == "demo_app_test"
    user = User.create!(subscription_ids: [17, 42])
    raise "JSONB subscription_ids did not round-trip on primary" unless user.reload.subscription_ids == [17, 42]
    raise "JSONB metadata differs" unless user.metadata.fetch("subscription_ids") == [17, 42]
    raise ActiveRecord::Rollback
  end
end
ApplicationRecord.connected_to(role: :reading) do
  raise "wrong replica" unless ApplicationRecord.connection.select_value("SELECT current_database()") == "demo_app_test_replica"
  User.count
end
puts "Verified real primary transaction, replica SELECT, explicit reading role, and JSONB round-trip."
