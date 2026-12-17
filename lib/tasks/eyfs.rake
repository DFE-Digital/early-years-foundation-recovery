# rake --tasks eyfs
#
namespace :eyfs do
  # curl -H "BOT: #{ENV['BOT_TOKEN']}" http://localhost:3000/audit
  desc "Generate secure bot user"
  task bot: :environment do
    bot_token = ENV.fetch("BOT_TOKEN", SecureRandom.hex(12))

    unless User.find_by(email: "#{bot_token}@example.com")
      User.create!(
        email: "#{bot_token}@example.com",
        password: Rails.configuration.user_password,
        confirmed_at: Time.zone.now,
        terms_and_conditions_agreed_at: Time.zone.now,
        first_name: "Bot",
        last_name: "User",
        setting_type_id: "other",
        setting_type_other: "Childminder",
        local_authority: "Lewisham",
        role_type: "other",
        role_type_other: "Childminder",
        registration_complete: true,
        display_whats_new: false,
      )
    end
  end

  namespace :jobs do
    # Queueing a dashboard job via Rake inverts the default and will not
    #   upload files to Looker Studio unless explicitly requested.
    #
    # @example
    #
    #   $ rake 'eyfs:jobs:dashboard[upload]'
    #   $ rake eyfs:jobs:dashboard
    #
    desc "Update dashboard data sources (optional upload)"
    task :dashboard, [:upload] => :environment do |_task, upload: false|
      DashboardJob.enqueue(upload: upload.present?)
    end
  end

  # @example
  #
  #   $ rake eyfs:whats_new
  #   $ rake 'eyfs:whats_new[confirmed@example.com,registered@example.com]'
  #   $ rake "eyfs:whats_new[`cat emails.csv`]"
  #
  desc "Enable the post login 'What's new' page"
  task whats_new: :environment do |_task, args|
    number_updated = 0
    total_records = 0

    users =
      if args.present?
        User.where(email: args.to_a)
      else
        User.registration_complete
      end

    users.map do |user|
      user.display_whats_new = true
      user.save!(validate: false)

      number_updated += 1 if user.display_whats_new
      total_records += 1
    end

    puts "Updated #{number_updated} of #{total_records} records"
  end

  # FIXME: not suitable for running on a deployment outside a worker job
  desc "Fake completed course for an existing user"
  task :state, [:email] => :environment do |_task, args|
    require "content_seed"

    email = args[:email] || ENV["STATE_USER_EMAIL"]
    raise ArgumentError, "Provide a user email as eyfs:state[email] or STATE_USER_EMAIL" if email.blank?

    user = User.find_by!(email: email)

    Training::Module.ordered.reject(&:draft?).each do |mod|
      ContentSeed.new(mod: mod, user: user).call
    end
  end

  namespace :dashboard do
    desc "Summarise the dashboard datasets"
    task summary: :environment do |_task, _args|
      Dashboard::DATA_SOURCES.map do |source|
        name = source[:model]
        records = name.constantize.dashboard.count
        puts "#{name}: #{records}"
      end
    end
  end

  namespace :unsubscribe do
    desc "Unsubscribe a list of users from all emails"
    task :user, [:emails] => :environment do |_task, args|
      email_list = args.to_a.join(",").presence || ENV["UNSUBSCRIBE_USER_EMAILS"]
      raise ArgumentError, "Provide a list of user emails as eyfs:unsubscribe:user[emails] or UNSUBSCRIBE_USER_EMAILS" if email_list.blank?

      emails = email_list.split(",").map(&:strip).reject(&:blank?)
      users = User.where(email: emails)

      puts "Unsubscribing the following users from all emails:"
      users.each do |user|
        puts "- id: #{user.id}, email: #{user.email}, subscribed: #{user.training_emails_recipient? ? 'yes' : 'no'}"
      end

      $stdout.puts "Continue? (y/n)"
      input = $stdin.gets&.strip

      if input == "y"
        puts "Continuing..."
        users.each do |user|
          user.update!(training_emails: false)
          puts "User #{user.email} unsubscribed from all emails"
        end
      else
        puts "Aborting..."
        exit 1
      end
    end
  end
end
