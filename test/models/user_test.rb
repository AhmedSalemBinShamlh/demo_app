require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "other data retains native PostgreSQL JSONB array casting" do
    value = [{"key" => "demo"}, {"key" => "second"}]
    user = User.new(other_data: value)
    assert_equal value, user.other_data
    assert_equal :jsonb, User.type_for_attribute("other_data").type
    assert_not User.column_names.include?("other_data")
  end

  test "subscription ids round-trip through the existing JSONB metadata" do
    ApplicationRecord.connected_to(role: :writing) do
      User.transaction do
        # Set the JSONB document before writing its accessor: Rails defers
        # nested hashes in mass assignment and may replace the whole document.
        user = User.new(metadata: {"unchanged" => "demo"})
        user.subscription_ids = [17, 42]
        user.save!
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
