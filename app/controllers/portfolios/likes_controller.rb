class Portfolios::LikesController < ApplicationController
  include VisitorIdentification

  # A plain head keeps Turbo from swapping an error page into the cards frame.
  rate_limit to: 30, within: 1.minute, with: -> { head :too_many_requests }

  before_action :require_visitor
  before_action :set_portfolio

  def create
    @portfolio.like_by(visitor_digest)
    respond_with_button(liked: true)
  end

  def destroy
    @portfolio.unlike_by(visitor_digest)
    respond_with_button(liked: false)
  end

  private

  # Without this, a script that drops cookies would be a new visitor every time.
  def require_visitor
    head :forbidden unless visitor_digest
  end

  def set_portfolio
    @portfolio = Portfolio.active.find_by(id: params[:portfolio_id])
    head :not_found unless @portfolio
  end

  def respond_with_button(liked:)
    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace(
          helpers.dom_id(@portfolio, :like),
          partial: "portfolios/like_button",
          locals: { portfolio: @portfolio.reload, liked: liked }
        )
      end
      format.html { redirect_back_or_to root_path, status: :see_other }
    end
  end
end
