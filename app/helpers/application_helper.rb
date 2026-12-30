module ApplicationHelper
  def pie_chart_gradient(distribution, colors)
    counts = distribution.filter_map { |_, count| count if count.positive? }
    total = counts.sum
    return "conic-gradient(#{colors.last} 0% 100%)" if total.zero?

    start = 0.0
    slices = counts.each_with_index.map do |count, index|
      finish = index == counts.length - 1 ? 100.0 : start + count.fdiv(total) * 100
      slice = "#{colors[index % colors.length]} #{start.round(2)}% #{finish.round(2)}%"
      start = finish
      slice
    end

    "conic-gradient(#{slices.join(', ')})"
  end
end
