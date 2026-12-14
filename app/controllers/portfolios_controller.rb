class PortfoliosController < ApplicationController
  include VisitorIdentification

  before_action :ensure_visitor_token

  def index
    @query = params[:q].to_s.presence
    @letter = params[:letter].to_s.presence

    portfolios_scope = Portfolio.active
                                .starting_with(@letter)
                                .search(@query)

    @pagy, @portfolios = pagy(portfolios_scope, limit: 12)
    @liked_ids = Like.liked_portfolio_ids(visitor_digest, @portfolios)

    respond_to do |format|
      format.html
      format.turbo_stream
    end
  end
end
