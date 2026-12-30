class PeopleController < ApplicationController
  before_action :set_person, only: %i[edit update destroy]

  def index
    @person ||= Person.new
    @search_query = params[:search].to_s.strip
    @people = Person.order(created_at: :desc)
    if @search_query.present?
      @people = @people.where("name LIKE ?", "%#{Person.sanitize_sql_like(@search_query)}%")
    end
    @people_count = @people.count
    @total_people_count = Person.count
    @women_count = Person.where(sex: "woman").count
    @men_count = Person.where(sex: "man").count
    @age_distribution = Person.group(:age).count.sort_by { |age, count| [ -count, age ] }.first(5)
    @city_distribution = Person.group(:city).count.sort_by { |city, count| [ -count, city ] }.first(5)
    @age_chart_data = @age_distribution.map do |age, count|
      [ age == 1 ? "1 ano" : "#{age} anos", count ]
    end
    @city_chart_data = @city_distribution.dup
    @age_other_count = @total_people_count - @age_distribution.sum(&:last)
    @city_other_count = @total_people_count - @city_distribution.sum(&:last)
    @age_chart_data << [ "Outras idades", @age_other_count ] if @age_other_count.positive?
    @city_chart_data << [ "Outras cidades", @city_other_count ] if @city_other_count.positive?
    @women_percent = percentage(@women_count, @total_people_count)
    @men_percent = percentage(@men_count, @total_people_count)
  end

  def create
    @person = Person.new(person_params)

    if @person.save
      redirect_to root_path, notice: "Pessoa cadastrada com sucesso."
    else
      index
      render :index, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @person.update(person_params)
      redirect_to root_path, notice: "Cadastro atualizado com sucesso."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @person.destroy!
    redirect_to root_path, notice: "Pessoa removida do cadastro."
  end

  private

  def set_person
    @person = Person.find(params[:id])
  end

  def person_params
    params.require(:person).permit(:name, :sex, :age, :country, :city)
  end

  def percentage(part, total)
    return 0 if total.zero?

    (part.fdiv(total) * 100).round
  end
end
