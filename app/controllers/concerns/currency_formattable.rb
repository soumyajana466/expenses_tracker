module CurrencyFormattable
  extend ActiveSupport::Concern
  
  private
  
  def format_currency_in_json(data)
    case data
    when Hash
      data.transform_values { |value| format_currency_in_json(value) }
    when Array
      data.map { |item| format_currency_in_json(item) }
    when Numeric
      # If this looks like a currency field based on context, format it
      data
    else
      data
    end
  end
  
  def add_formatted_currency(json_data, currency_fields = [])
    return json_data unless json_data.is_a?(Hash) || json_data.is_a?(Array)
    
    if json_data.is_a?(Array)
      return json_data.map { |item| add_formatted_currency(item, currency_fields) }
    end
    
    currency_fields.each do |field|
      if json_data[field].present?
        json_data["#{field}_formatted"] = helpers.format_inr_currency(json_data[field])
      end
    end
    
    json_data
  end
end