require "test_helper"

class PeopleControllerTest < ActionDispatch::IntegrationTest
  test "charts show only the five most common age and city groups" do
    people = [
      [ "Ana", 40, "São Paulo" ],
      [ "Bia", 40, "São Paulo" ],
      [ "Caio", 40, "São Paulo" ],
      [ "Dani", 35, "Rio de Janeiro" ],
      [ "Eva", 30, "Campinas" ],
      [ "Fabio", 25, "Curitiba" ],
      [ "Gabi", 20, "Recife" ],
      [ "Hugo", 18, "Salvador" ]
    ]
    people.each do |name, age, city|
      Person.create!(name: name, sex: "woman", age: age, country: "Brasil", city: city)
    end

    get root_url

    assert_response :success
    assert_select ".overview-card", count: 4
    assert_select ".pie-chart[role='img']", count: 4
    assert_select ".card-women .pie-chart-center", "100%"
    assert_select ".card-men .pie-chart-center", "0%"
    assert_select ".card-age .pie-legend li", count: 6
    assert_select ".card-age .pie-legend li:first-child .legend-label", "40 anos"
    assert_select ".card-age .pie-legend li:last-child .legend-label", "Outras idades"
    assert_select ".card-age .pie-legend li:last-child .legend-count", "1"
    assert_select ".card-city .pie-legend li", count: 6
    assert_select ".card-city .pie-legend li:first-child .legend-label", "São Paulo"
    assert_select ".card-city .pie-legend li:last-child .legend-label", "Outras cidades"
    assert_select ".card-city .pie-legend li:last-child .legend-count", "1"
  end

  test "creates a person from the home page" do
    assert_difference("Person.count", 1) do
      post people_url, params: {
        person: { name: "Ana", sex: "woman", age: 40, country: "Brasil", city: "São Paulo" }
      }
    end

    assert_redirected_to root_url
  end

  test "searches the people list by a part of the name" do
    Person.create!(name: "Ana Silva", sex: "woman", age: 40, country: "Brasil", city: "São Paulo")
    Person.create!(name: "Bruno Costa", sex: "man", age: 28, country: "Brasil", city: "Campinas")

    get root_url, params: { search: "Ana" }

    assert_response :success
    assert_select "#people-search[value='Ana']"
    assert_select ".list-count", "1"
    assert_select ".person-row", count: 1
    assert_select ".person-info strong", "Ana Silva"
  end
end
