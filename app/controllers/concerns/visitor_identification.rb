# Identifies a visitor, without logins, by a random token in a signed cookie.
# Clearing cookies makes a new visitor, so this is best effort by design.
module VisitorIdentification
  extend ActiveSupport::Concern

  COOKIE = :visitor_token

  private

  def ensure_visitor_token
    return if cookies.signed[COOKIE].present?

    cookies.signed.permanent[COOKIE] = { value: SecureRandom.uuid, httponly: true, same_site: :lax }
  end

  # nil when the request carries no valid visitor cookie
  def visitor_digest
    token = cookies.signed[COOKIE]
    Like.digest(token) if token.present?
  end
end
