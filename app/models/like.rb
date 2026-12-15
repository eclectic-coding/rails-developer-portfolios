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

# One anonymous visitor's like of one portfolio. The unique index on
# (portfolio_id, visitor_digest) is what enforces one like per visitor.
class Like < ApplicationRecord
  belongs_to :portfolio, counter_cache: true

  validates :visitor_digest, presence: true

  # Only a digest of the visitor's cookie token is ever stored.
  def self.digest(token)
    Digest::SHA256.hexdigest(token)
  end

  def self.liked_portfolio_ids(visitor_digest, portfolios)
    where(visitor_digest: visitor_digest, portfolio_id: portfolios.map(&:id)).pluck(:portfolio_id).to_set
  end
end
