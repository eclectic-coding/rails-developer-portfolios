# == Schema Information
#
# Table name: likes
#
#  id             :integer          not null, primary key
#  portfolio_id   :integer          not null
#  visitor_digest :string           not null
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#
# Indexes
#
#  index_likes_on_portfolio_id_and_visitor_digest  (portfolio_id,visitor_digest) UNIQUE
#

FactoryBot.define do
  factory :like do
    association :portfolio, active: true
    sequence(:visitor_digest) { |n| Like.digest("visitor-#{n}") }
  end
end
