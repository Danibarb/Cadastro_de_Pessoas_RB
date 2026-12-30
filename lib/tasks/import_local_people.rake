namespace :data do
  desc "Import local SQLite people into the configured PostgreSQL database"
  task import_local_people: :environment do
    unless ENV["DATABASE_URL"].present? && Person.connection.adapter_name == "PostgreSQL"
      abort "Set DATABASE_URL to the Render PostgreSQL database before importing."
    end

    source_path = Rails.root.join("storage", "development.sqlite3")
    abort "Local SQLite database not found: #{source_path}" unless source_path.file?

    source = SQLite3::Database.new(source_path.to_s)
    source.results_as_hash = true
    rows = source.execute(
      "SELECT id, name, sex, age, country, city, created_at, updated_at FROM people ORDER BY id"
    )

    imported = 0
    skipped = 0

    Person.transaction do
      rows.each do |row|
        if Person.exists?(id: row["id"])
          skipped += 1
          next
        end

        Person.create!(
          id: row["id"],
          name: row["name"],
          sex: row["sex"],
          age: row["age"],
          country: row["country"],
          city: row["city"],
          created_at: row["created_at"],
          updated_at: row["updated_at"]
        )
        imported += 1
      end

      Person.connection.reset_pk_sequence!("people")
    end

    puts "Imported #{imported} people; skipped #{skipped} existing IDs."
  ensure
    source&.close
  end
end
