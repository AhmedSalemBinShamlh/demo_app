class User < ApplicationRecord
  store_accessor(:metadata, %i[subscription_ids])
  attribute :subscription_ids, :array
  attribute :other_data, :jsonb, array: true
end
