require "test_helper"

class PersonTest < ActiveSupport::TestCase
  test "requires a valid person record" do
    person = Person.new(name: "Ana", sex: "woman", age: 40, country: "Brasil", city: "São Paulo")

    assert person.valid?
  end

  test "rejects a sex value outside the available options" do
    person = Person.new(name: "Ana", sex: "invalid", age: 40, country: "Brasil", city: "São Paulo")

    assert_not person.valid?
    assert_includes person.errors.attribute_names, :sex
  end
end
