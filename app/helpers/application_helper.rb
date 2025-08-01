module ApplicationHelper
  def generate_policy_number
    # Generate a unique 12-digit policy number
    # Format: YYYYMMDD + 4 random digits
    date_part = Date.current.strftime("%Y%m%d")
    random_part = sprintf("%04d", rand(10000))
    "#{date_part}#{random_part}"
  end
end
