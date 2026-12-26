class User < ApplicationRecord
  store_accessor(:metadata, %i[subscription_ids])
  attribute :other_data, :jsonb, array: true
end
