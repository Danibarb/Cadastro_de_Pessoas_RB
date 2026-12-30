class Person < ApplicationRecord
  GENDERS = {
    "Mulher" => "woman",
    "Homem" => "man",
    "Outro" => "other",
    "Prefiro não informar" => "undisclosed"
  }.freeze

  validates :name, :sex, :country, :city, presence: true
  validates :sex, inclusion: { in: GENDERS.values }
  validates :age, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
end
