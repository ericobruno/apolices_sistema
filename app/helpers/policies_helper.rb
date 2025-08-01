module PoliciesHelper
  def policy_status_badge(status)
    case status
    when 'ativa'
      'bg-success'
    when 'cancelada'
      'bg-danger'
    when 'vencida'
      'bg-warning'
    when 'suspensa'
      'bg-secondary'
    else
      'bg-secondary'
    end
  end
end
