class ApplicationController < ActionController::API
  include HandleStatusCode
  attr_reader :current_user, :current_token

  private

  def authorize_access_request!
    token = request.headers['Authorization']&.split(' ')&.last

    return not_authorized unless token

    check_exp_token(token)
  end

  def check_exp_token(token)
    @current_token ||= AccessToken.find_by(token:, active: true)
    @current_user ||= @current_token&.user
    not_authorized if @current_user.nil?
  end

  def not_authorized
    render json: { error: I18n.t('session.errors.not_autorized') }, status: :unauthorized
  end
end
