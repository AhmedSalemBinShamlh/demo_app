require "active_record/connection_adapters/postgresql_adapter"

class User < ApplicationRecord
  store_accessor(:metadata, %i[subscription_ids])
  # The proxy adapter does not register PostgreSQL-specific symbolic types.
  # Supply the same native JSONB-array type explicitly for this virtual attribute.
  attribute :other_data, ActiveRecord::ConnectionAdapters::PostgreSQL::OID::Array.new(
    ActiveRecord::ConnectionAdapters::PostgreSQL::OID::Jsonb.new
  )
end
