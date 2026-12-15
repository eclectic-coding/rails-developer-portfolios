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

require 'rails_helper'

RSpec.describe Like, type: :model do
  let(:portfolio) { create(:portfolio, active: true) }
  let(:visitor) { Like.digest('visitor-token') }

  it 'requires a visitor digest' do
    expect(build(:like, visitor_digest: nil)).not_to be_valid
  end

  it 'does not store the raw token' do
    expect(visitor).not_to include('visitor-token')
  end

  it 'is unique per portfolio and visitor at the database level' do
    create(:like, portfolio: portfolio, visitor_digest: visitor)

    expect { create(:like, portfolio: portfolio, visitor_digest: visitor) }
      .to raise_error(ActiveRecord::RecordNotUnique)
  end

  describe 'Portfolio#like_by and #unlike_by' do
    it 'counts one like per visitor, however often they like' do
      2.times { portfolio.like_by(visitor) }

      expect(portfolio.reload.likes_count).to eq(1)
    end

    it 'counts different visitors separately' do
      portfolio.like_by(visitor)
      portfolio.like_by(Like.digest('someone-else'))

      expect(portfolio.reload.likes_count).to eq(2)
    end

    it 'removes only that visitor, and is safe to repeat' do
      portfolio.like_by(visitor)
      portfolio.like_by(Like.digest('someone-else'))

      2.times { portfolio.unlike_by(visitor) }

      expect(portfolio.reload.likes_count).to eq(1)
    end

    it 'does not change updated_at, which the card cache is keyed on' do
      expect { portfolio.like_by(visitor) }.not_to change { portfolio.reload.updated_at }
    end
  end

  describe '.liked_portfolio_ids' do
    it 'returns which of the given portfolios the visitor liked' do
      other = create(:portfolio, active: true)
      portfolio.like_by(visitor)
      other.like_by(Like.digest('someone-else'))

      expect(Like.liked_portfolio_ids(visitor, [portfolio, other])).to eq([portfolio.id].to_set)
    end
  end
end
