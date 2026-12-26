require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "subscription ids round-trip through the existing JSONB metadata" do
    ApplicationRecord.connected_to(role: :writing) do
      User.transaction do
        user = User.create!(metadata: {"unchanged" => "demo"}, subscription_ids: [17, 42])
        assert_equal [17, 42], user.reload.subscription_ids
        assert_equal [17, 42], user.metadata.fetch("subscription_ids")
        assert_equal "demo", user.metadata.fetch("unchanged")

        user.update!(subscription_ids: [42, 58])
        assert_equal [42, 58], user.reload.subscription_ids
        assert_equal [42, 58], user.metadata.fetch("subscription_ids")
        assert_equal "demo", user.metadata.fetch("unchanged")
        assert_not User.column_names.include?("subscription_ids")
      end
    end
  end
end
