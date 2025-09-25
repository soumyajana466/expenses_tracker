module ApplicationHelper
  def format_inr_currency(amount)
    return "₹0" if amount.nil? || amount == 0
    
    # Convert to absolute value for formatting
    abs_amount = amount.abs
    
    # Format with Indian numbering system (lakhs and crores)
    if abs_amount >= 10000000 # 1 crore or more
      formatted = "₹%.2f Cr" % (abs_amount / 10000000.0)
    elsif abs_amount >= 100000 # 1 lakh or more
      formatted = "₹%.2f L" % (abs_amount / 100000.0)
    elsif abs_amount >= 1000 # 1 thousand or more
      formatted = "₹%s" % number_with_delimiter(abs_amount, delimiter: ",")
    else
      formatted = "₹%.2f" % abs_amount
    end
    
    # Add negative sign if original amount was negative
    amount < 0 ? "-#{formatted}" : formatted
  end
  
  def format_inr_simple(amount)
    return "₹0" if amount.nil? || amount == 0
    "₹#{number_with_delimiter(amount, delimiter: ',')}"
  end
end
