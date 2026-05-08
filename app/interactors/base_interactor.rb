class BaseInteractor
  include Interactor

  delegate :current_user, to: :context
  delegate :params, to: :context

  def access_denied
    context.message = ['Access Denied']
    context.status = :forbidden
    context.fail!
  end

  def not_found
    context.status = :not_found
    context.message = ['Not Found']
    context.fail!
  end

  def bad_outcome
    context.message = current_form.errors.to_h
    context.fail!
  end
end
