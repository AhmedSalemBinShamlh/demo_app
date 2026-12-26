# Only run against CI-created independent disposable primary/replica databases.
raise "Use test environment only" unless Rails.env.test?

# The proxy respects explicit connected_to scopes before classifying SQL.
# The unscoped writing-role connection is what exercises automatic routing.
# Bypass Rails query caching only within this probe so every assertion observes
# an actual SQL execution rather than a prior identical query result.
ApplicationRecord.uncached do
  raise "unexpected default role" unless ApplicationRecord.current_role == :writing
  raise "default SELECT should use replica" unless ApplicationRecord.connection.select_value("SELECT current_database()") == "demo_app_test_replica"

  ApplicationRecord.connected_to(role: :writing) do
    raise "explicit writing scope should use primary" unless ApplicationRecord.connection.select_value("SELECT current_database()") == "demo_app_test"
  end

  ApplicationRecord.transaction do
    raise "transaction should use primary" unless ApplicationRecord.connection.select_value("SELECT current_database()") == "demo_app_test"
    user = User.create!(subscription_ids: [17, 42])
    raise "JSONB subscription_ids did not round-trip on primary" unless user.reload.subscription_ids == [17, 42]
    raise "JSONB metadata differs" unless user.metadata.fetch("subscription_ids") == [17, 42]
    raise ActiveRecord::Rollback
  end

  ApplicationRecord.connected_to(role: :reading) do
    raise "wrong replica" unless ApplicationRecord.connection.select_value("SELECT current_database()") == "demo_app_test_replica"
    User.count
  end
end
puts "Verified automatic replica SELECT, explicit primary scope, real primary transaction, explicit reading role, and JSONB round-trip."
