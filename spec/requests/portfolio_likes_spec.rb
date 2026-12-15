require 'rails_helper'

RSpec.describe 'Portfolio likes', type: :request do
  let!(:portfolio) { create(:portfolio, name: 'Liked Dev', active: true) }

  def visit_index
    get portfolios_path
  end

  def like
    post portfolio_like_path(portfolio), as: :turbo_stream
  end

  def unlike
    delete portfolio_like_path(portfolio), as: :turbo_stream
  end

  def button(body = response.body)
    Nokogiri::HTML5(body).at_css("#like_button_portfolio_#{portfolio.id}")
  end

  describe 'visitor cookie' do
    it 'is set on page load as an HttpOnly, long-lived cookie' do
      visit_index

      set_cookie = Array(response.headers['set-cookie']).join("\n")
      expect(set_cookie).to match(/^visitor_token=.*expires=.*httponly/i)
    end

    it 'is kept on later page loads' do
      visit_index
      token = cookies[:visitor_token]

      visit_index

      expect(cookies[:visitor_token]).to eq(token)
    end
  end

  describe 'liking' do
    before { visit_index }

    it 'adds one like and replaces only the button' do
      expect { like }.to change(Like, :count).by(1)

      expect(response.media_type).to eq(Mime[:turbo_stream])
      expect(response.body).to include(%(target="like_portfolio_#{portfolio.id}"))
      expect(response.body).to include('aria-pressed="true"')
    end

    it 'ignores a repeated like' do
      like

      expect { like }.not_to change(Like, :count)
      expect(response).to have_http_status(:ok)
    end

    it 'can be undone, and undone again harmlessly' do
      like

      expect { unlike }.to change(Like, :count).by(-1)
      expect { unlike }.not_to change(Like, :count)
      expect(response.body).to include('aria-pressed="false"')
    end

    it 'redirects back for a plain HTML submission' do
      post portfolio_like_path(portfolio)

      expect(response).to redirect_to(root_path)
    end

    it 'refuses inactive portfolios' do
      portfolio.update!(active: false)

      expect { like }.not_to change(Like, :count)
      expect(response).to have_http_status(:not_found)
    end

    it 'refuses requests over the rate limit' do
      allow(Portfolios::LikesController.cache_store).to receive(:increment).and_return(1_000)

      expect { like }.not_to change(Like, :count)
      expect(response).to have_http_status(:too_many_requests)
    end
  end

  describe 'without the visitor cookie' do
    it 'refuses to like' do
      expect { like }.not_to change(Like, :count)
      expect(response).to have_http_status(:forbidden)
    end

    it 'refuses a tampered cookie' do
      cookies[:visitor_token] = 'made-up'

      expect { like }.not_to change(Like, :count)
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe 'the button on the index page' do
    it 'shows no count at zero' do
      visit_index

      expect(button.at_css('.like-count')).to be_nil
      expect(button['aria-pressed']).to eq('false')
    end

    it 'shows the count from one, without marking it liked for other visitors' do
      create(:like, portfolio: portfolio)

      visit_index

      expect(button.at_css('.like-count').text).to eq('1')
      expect(button['aria-pressed']).to eq('false')
    end

    it 'marks the portfolios this visitor liked' do
      visit_index
      like

      visit_index

      expect(button['aria-pressed']).to eq('true')
    end

    it 'has a translated label' do
      get portfolios_path, headers: { 'Accept-Language' => 'es' }

      expect(button.text).to include('Dar me gusta a Liked Dev')
    end
  end
end
