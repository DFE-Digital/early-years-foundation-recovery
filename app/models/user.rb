class User < ApplicationRecord
  include ToCsv

  # @return [Array<String>] non-identifiable attributes for KPI tracking
  DASHBOARD_ATTRS = %w[
    id
    local_authority
    setting_type
    setting_type_other
    role_type
    role_type_other
    early_years_experience
    registration_complete
    private_beta_registration_complete
    registration_complete_any?
    registered_at
    terms_and_conditions_agreed_at
    training_emails
    email_delivery_status
    gov_one?
  ].freeze

  # @return [Array<String>]
  def self.dashboard_headers
    DASHBOARD_ATTRS + Training::Module.live.map { |mod| "module_#{mod.id}_time" }
  end

  # @return [String]
  def self.random_password
    special_characters = ['!', '@', '#', '$', '%', '^', '&', '*', '(', ')', '-', '_', '=', '+']
    SecureRandom.alphanumeric(5).upcase + SecureRandom.alphanumeric(5).downcase + special_characters.sample(3).join + SecureRandom.hex(5)
  end

  # @param email [String]
  # @param gov_one_id [String]
  # @return [User]
  def self.find_or_create_from_gov_one(email:, gov_one_id:)
    if (user = find_by(email: email) || find_by(gov_one_id: gov_one_id))
      user.update_column(:email, email)
      user.update_column(:gov_one_id, gov_one_id) if user.gov_one_id.nil?
    else
      user = new(
        email: email,
        gov_one_id: gov_one_id,
        confirmed_at: Time.zone.now,
        password: random_password,
      )
    end
    user.save!
    user
  end

  attr_accessor :context

  devise :database_authenticatable,
         :timeoutable,
         :omniauthable,
         omniauth_providers: [:openid_connect]

  # OPTIMIZE: User fields to delete
  #           confirmation_sent_at
  #           confirmation_token
  #           confirmed_at
  #           encrypted_password
  #           failed_attempts
  #           locked_at
  #           private_beta_registration_complete
  #           remember_created_at
  #           reset_password_sent_at
  #           reset_password_token
  #           unconfirmed_email
  #           unlock_token

  has_many :responses
  has_many :assessments
  has_many :visits
  has_many :events
  has_many :mail_events
  has_many :notes
  has_many :user_module_progress
  has_many :confidence_check_progress
  has_many :feedback_responses, -> { where(question_type: 'feedback') }, class_name: 'Response'

  scope :gov_one, -> { where.not(gov_one_id: nil) }

  # feedback
  scope :with_feedback, -> { joins(:responses).merge(Response.feedback) }

  # confidence
  scope :leader_or_manager_only, -> { where(role_type: 'Manager or team leader') }
  scope :with_confidence_score, -> { joins(:responses).merge(Response.confidence) }

  # account status
  scope :public_beta_only_registration_complete, -> { registered_since_private_beta.registration_complete }
  scope :since_public_beta, -> { where(created_at: Rails.application.public_beta_launch_date..Time.zone.now) }
  scope :confirmed, -> { where.not(confirmed_at: nil) }
  scope :unconfirmed, -> { where(confirmed_at: nil) }
  scope :locked_out, -> { where.not(locked_at: nil) }
  scope :closed, -> { where.not(closed_at: nil) }
  scope :not_closed, -> { where(closed_at: nil) }
  # created an account within public beta but still not using service
  scope :registration_incomplete, -> { where(registration_complete: false) }
  # completed registration within public beta (may include private beta users)
  scope :registration_complete, -> { where(registration_complete: true) }
  # @note
  #   The default for :registration_complete was originally nil,
  #   when the registration journey was revised,
  #   the existing :registration_complete boolean was renamed,
  #   and the default changed to false
  #
  scope :registered_since_private_beta, -> { where(private_beta_registration_complete: false) }
  # completed registration in both private and public beta
  scope :reregistered, -> { where(private_beta_registration_complete: true, registration_complete: true) }
  # only registered to completion within private beta
  scope :private_beta_only_registration_complete, -> { where(private_beta_registration_complete: true, registration_complete: false) }
  # registered within private beta but never completed
  scope :private_beta_only_registration_incomplete, -> { where(private_beta_registration_complete: nil) }
  scope :registration_complete_all_users, -> { registration_complete.or(where(private_beta_registration_complete: true)) }

  # training activity
  scope :course_in_progress, -> { select(&:course_in_progress?) }

  # notes
  scope :with_notes, -> { joins(:notes).merge(Note.filled) }
  scope :without_notes, lambda {
    left_outer_joins(:notes)
      .where(notes: { id: nil })
      .or(
        left_outer_joins(:notes)
          .where(notes: { body: [nil, Types::EMPTY_STRING] }),
      )
  }

  # assessments
  scope :with_assessments, -> { joins(:assessments) }
  scope :with_passing_assessments, -> { with_assessments.merge(Assessment.passed) }

  # events
  scope :with_events, -> { joins(:events) }

  # module progress
  scope :with_module_progress, -> { joins(:user_module_progress) }
  scope :with_started_modules, -> { with_module_progress.merge(UserModuleProgress.started) }
  scope :with_completed_modules, -> { with_module_progress.merge(UserModuleProgress.completed) }
  scope :completed_available_modules, -> { with_completed_modules.group('users.id').having('count(user_module_progress.id) = ?', ModuleRelease.count) }
  scope :started_training, -> { with_started_modules.distinct }
  scope :with_module_start_events, -> { with_events.merge(Event.module_start) }
  scope :not_started_training, -> { where.not(id: with_started_modules).where.not(id: with_module_start_events) }
  scope :with_module_in_progress, -> { where(id: with_module_progress.merge(UserModuleProgress.in_progress)) }
  scope :last_module_progress_two_weeks_ago, -> { where(id: UserModuleProgress.last_activity_two_weeks_ago.select(:user_id)) }

  scope :no_module_progress_two_weeks_after_signup, lambda {
    where(created_at: 2.weeks.ago.all_day)
      .where.not(id: UserModuleProgress.select(:user_id))
  }

  # visits
  scope :with_visits, -> { joins(:visits) }
  scope :visits_within_month, -> { with_visits.merge(Visit.within_4_weeks).distinct }
  scope :month_old_visits, -> { with_visits.merge(Visit.month_old).distinct }
  scope :no_visits_this_month, -> { where.not(id: visits_within_month) }
  scope :last_visit_4_weeks_ago, -> { where(id: month_old_visits).where.not(id: visits_within_month) }

  scope :visits_within_week, -> { with_visits.merge(Visit.within_1_week).distinct }
  scope :week_old_visits, -> { with_visits.merge(Visit.week_old).distinct }
  scope :last_visit_1_week_ago, -> { where(id: week_old_visits).where.not(id: visits_within_week) }

  # emails
  scope :training_email_recipients, -> { order(:id).where(training_emails: true).distinct }
  scope :complete_registration_mail_job_recipients, lambda {
    order(:id)
      .where(training_emails: [true, nil])
      .month_old_confirmation
      .registration_incomplete
      .distinct
  }
  scope :start_training_mail_job_recipients, lambda {
    training_email_recipients.week_old_confirmation.registration_complete.not_started_training
      .where.not(id: with_start_training_mail_events)
      .where.not(id: Job.start_training_mail.map(&:mail_user_id))
      .distinct
  }
  scope :continue_training_mail_job_recipients, lambda { |contentful_entry_id|
    eligible_users = last_visit_1_week_ago.with_module_in_progress.distinct

    training_email_recipients
      .merge(eligible_users)
      .where.not(id: with_continue_training_mail_events(contentful_entry_id))
      .where.not(
        id: Job.continue_training_mail(contentful_entry_id).map(&:mail_user_id),
      )
      .distinct
  }
  scope :drop_off_survey_mail_job_recipients, lambda {
    eligible_users = last_module_progress_two_weeks_ago
      .or(no_module_progress_two_weeks_after_signup)

    training_email_recipients
      .merge(eligible_users)
      .where.not(id: with_drop_off_survey_mail_events)
      .where.not(id: Job.drop_off_survey_mail.map(&:mail_user_id))
      .distinct
  }

  # @note
  #
  #   Bulk mail like 'New Module' publication notifications are sent to nearly the entire dataset.
  #   In order to prevent duplicate messages in the event of an exception causing the job to restart
  #   or the worker container crashing, we exclude users from the recipient list if a delivered MailEvent exists
  #   or if a queued mail delivery Job exists.
  #
  scope :new_module_mail_job_recipients, lambda { |contentful_entry_id|
    training_email_recipients.not_closed
      .where.not(id: with_new_module_mail_events(contentful_entry_id))
      .where.not(
        id: Job.module_release_mail(contentful_entry_id).map(&:mail_user_id),
      )
      .distinct
  }

  # @note prefix/suffix ensures testing of invalid email
  # @example "person@education.gov.uk."
  scope :test_bulk_mail_job_recipients, -> { where("lower(email) LIKE '%@education.gov.uk%'").distinct }

  # email callbacks
  scope :with_mail_events, -> { joins(:mail_events) }
  scope :with_new_module_mail_events, lambda { |contentful_entry_id|
    with_mail_events
      .merge(MailEvent.for_module_release_email(contentful_entry_id))
      .distinct
  }
  scope :with_start_training_mail_events, -> { with_mail_events.where(mail_events: { template: StartTrainingMailJob.template_id }).distinct }
  scope :with_drop_off_survey_mail_events, lambda {
    with_mail_events
      .where(mail_events: { template: NotifyMailer::TEMPLATE_IDS[:drop_off_survey] })
      .distinct
  }

  scope :with_continue_training_mail_events, lambda { |contentful_entry_id|
    with_mail_events
      .merge(MailEvent.for_continue_training_email(contentful_entry_id))
      .distinct
  }

  scope :email_status, lambda { |status|
    where(training_emails: [true, nil])
      .where('notify_callback @> ?', { notification_type: 'email', status: status }.to_json).distinct
  }
  scope :email_delivered_days_ago, lambda { |num|
    email_status('delivered').where("CAST(notify_callback ->> 'sent_at' AS DATE) = CURRENT_DATE - #{num.to_i}")
  }
  scope :email_delivered_today, -> { email_delivered_days_ago(0) }
  scope :last_email_delivered, lambda { |template_id|
    email_status('delivered').where('notify_callback @> ?', { template_id: template_id }.to_json)
  }

  # data
  scope :dashboard, -> { not_closed }
  scope :week_old_confirmation, -> { where(confirmed_at: 1.week.ago.beginning_of_day..1.week.ago.end_of_day) }
  scope :month_old_confirmation, -> { where(confirmed_at: 4.weeks.ago.beginning_of_day..4.weeks.ago.end_of_day) }
  scope :with_local_authority, -> { where.not(local_authority: nil) }

  validates :closed_reason,
            presence: true,
            if: -> { context == :close_account }
  validates :closed_reason_custom,
            presence: true,
            if: proc { |u| u.closed_reason == 'other' }
  validates :first_name, :last_name, :setting_type_id,
            presence: true,
            if: proc { |u| u.registration_complete? }
  validates :role_type,
            presence: true,
            if: proc { |u| u.role_type_required? }
  validate :validate_setting_type_id,
           if: proc { |u| u.registration_complete? }
  validates :terms_and_conditions_agreed_at,
            presence: true,
            allow_nil: false,
            on: :update,
            if: proc { |u| u.registration_complete? }

  # @return [Boolean]
  def notes?
    notes.any?(&:filled?)
  end

  # @return [Boolean]
  def gov_one?
    !gov_one_id.nil?
  end

  # @return [Boolean]
  def guest?
    false
  end

  # @see FeedbackPaginationDecorator
  #
  # Checks all feedback forms for answers
  #
  # @param question [Training::Question]
  # @return [Boolean]
  def skip_question?(question)
    return false unless question.skippable?

    (Training::Module.live.to_a << Course.config).any? do |form|
      response_for_shared(question, form).responded?
    end
  end

  # @see ResponsesController#response_params
  # @param content [Training::Question]
  # @return [Response]
  def response_for_shared(content, mod)
    responses.find_or_initialize_by(
      question_type: content.page_type,
      question_name: content.name,
      training_module: mod.name,
    )
  end

  # @see ResponsesController#response_params
  # @param content [Training::Question]
  # @return [Response]
  def response_for(content)
    if content.summative_question?
      assessment = with_lock do
        assessments.where(training_module: content.parent.name).passed.order(:completed_at).last ||
          open_assessment(content.parent.name) ||
          assessments.create!(training_module: content.parent.name, started_at: Time.zone.now)
      end
    end

    responses.order('created_at DESC').find_or_initialize_by(
      assessment_id: assessment&.id,
      training_module: content.parent.name,
      question_name: content.name,
      question_type: content.page_type,
    )
  end

  # The attempt answers are saved to and graded from.
  # Stray empty attempts (e.g. from concurrent requests) are ignored.
  #
  # @param mod_name [String]
  # @return [Assessment, nil]
  def current_assessment(mod_name)
    attempts = assessments.where(training_module: mod_name)

    passed = attempts.passed.order(:completed_at).last
    return passed if passed

    open = open_assessment(mod_name)
    return open if open

    answered = attempts.complete
      .joins(:responses)
      .where(responses: { question_type: 'summative' })
      .order(:completed_at)
      .last
    answered || attempts.complete.order(:completed_at).last
  end

  # Prefers the incomplete attempt with the most answers. An empty attempt
  # only counts if it started after the latest attempt was completed.
  #
  # @param mod_name [String]
  # @return [Assessment, nil]
  def open_assessment(mod_name)
    attempts = assessments.where(training_module: mod_name)
    incomplete = attempts.incomplete.to_a
    return if incomplete.empty?

    latest_answered_completion_at = attempts.complete
      .joins(:responses)
      .where(responses: { question_type: 'summative' })
      .maximum(:completed_at)

    incomplete = incomplete.select do |attempt|
      latest_answered_completion_at.nil? ||
        (attempt.started_at.present? && attempt.started_at > latest_answered_completion_at)
    end
    return if incomplete.empty?

    counts = responses.summative
      .where(assessment_id: incomplete.map(&:id))
      .distinct
      .pluck(:assessment_id, :question_name)
      .each_with_object(Hash.new(0)) { |(assessment_id, _question_name), totals| totals[assessment_id] += 1 }

    answered = incomplete.select { |attempt| counts[attempt.id].to_i.positive? }
    return answered.max_by { |attempt| [counts[attempt.id], attempt.started_at.to_f] } if answered.any?

    last_completed_at = attempts.complete.maximum(:completed_at)
    incomplete = incomplete.select do |attempt|
      last_completed_at.nil? ||
        (attempt.started_at.present? && attempt.started_at > last_completed_at)
    end
    return if incomplete.empty?

    incomplete.max_by { |attempt| attempt.started_at.to_f }
  end

  # @return [Array<Training::Module>]
  def active_modules
    started_module_names = user_module_progress.started.pluck(:module_name)
    Training::Module.live.select do |mod|
      started_module_names.include?(mod.name)
    end
  end

  # @return [String]
  def name
    [first_name, last_name].compact.join(' ')
  end

  # @return [String]
  def email_delivery_status
    notify_callback.to_h.symbolize_keys.fetch(:status, 'unknown')
  end

  # @return [CourseProgress] course activity query interface
  # OPTIMIZE: this is a heavy object, consider caching user events here for course progress to use in moduleprogress
  def course
    @course ||= CourseProgress.new(user: self)
  end

  # @return [Boolean]
  def course_started?
    user_module_progress.started.exists?
  end

  # @return [Boolean]
  def module_in_progress?
    user_module_progress.in_progress.exists?
  end

  # @return [Array<String>]
  def modules_in_progress
    user_module_progress.in_progress.pluck(:module_name)
  end

  # @param module_name [String]
  # @return [Boolean]
  def module_completed?(module_name)
    user_module_progress.completed.exists?(module_name: module_name)
  end

  # @return [Integer]
  def modules_completed
    module_time_to_completion.values.compact.count(&:positive?)
  end

  # @return [String]
  def authority_name
    return local_authority.presence || 'Multiple' if country.to_s.casecmp('England').zero?

    'Not applicable'
  end

  # @return [String]
  def setting_name
    setting_other? ? setting_type_other : setting.title
  end

  # @return [String]
  def role_name
    role_other? ? role_type_other : role_type
  end

  # @return [Boolean]
  def childminder?
    setting_other? ? false : setting.role_type.eql?('childminder')
  end

  # @return [Boolean]
  def role_type_required?
    return false unless setting_type_id
    return false unless registration_complete?

    return false unless setting_valid?

    true if select_new_role?
  end

  # @return [Boolean]
  def setting_valid?
    return true if Trainee::Setting.valid_types.include?(setting_type_id)
    return true if setting_type_id == setting_type_id_was

    Trainee::Setting.by_name(setting_type_id)&.active?
  end

  # @return [Boolean]
  def select_new_role?
    return false unless setting_type_id_changed?

    new_value = setting_type_id_change[1]

    Trainee::Setting.by_name(new_value).has_role?
  end

  # @return [Boolean]
  def setting_local_authority?
    setting_type_id == 'local_authority'
  end

  # @return [Boolean]
  def setting_other?
    setting_type_id == 'other'
  end

  # @return [Boolean]
  def role_other?
    role_type == 'other'
  end

  # @return [Boolean]
  def training_emails_recipient?
    training_emails || training_emails.nil?
  end

  # @return [Boolean]
  def training_emails
    return false if registration_complete && self[:training_emails].nil?

    self[:training_emails]
  end

  # @return [Boolean]
  def research_participant?
    !!research_participant
  end

  # @return [Boolean]
  def private_beta_registration_complete?
    !!private_beta_registration_complete
  end

  # @return [Boolean]
  def registration_complete_any?
    private_beta_registration_complete? || !!registration_complete
  end

  # @return [Datetime]
  def registered_at
    return unless registration_complete?

    created_at
  end

  # @return [Trainee::Setting, nil]
  def setting
    return unless setting_type_id

    Trainee::Setting.by_name(setting_type_id)
  end

  # @return [Boolean]
  def email_preferences_complete?
    !self[:training_emails].nil?
  end

  # @return [Hash{Symbol => Integer}]
  def module_ttc
    Training::Module.live.map(&:name).index_with do |mod|
      module_time_to_completion[mod]
    end
  end

  # @note
  #   Restoration of closed accounts is possible using #gov_one_id to associate
  #   a new record to an existing closed one by cloning the email address.
  #
  # @see User.find_or_create_from_gov_one
  def redact!
    update!(gov_one_id: "#{id}#{gov_one_id}",
            first_name: 'Redacted',
            last_name: 'User',
            email: "redacted_user#{id}@example.com",
            closed_at: Time.zone.now,
            password: 'RedactedUser12!@',
            notify_callback: nil)

    responses.feedback.update_all(text_input: nil)
    mail_events.destroy_all
    notes.destroy_all
  end

  # @see ToCsv#dashboard_row
  # @return [Hash] override
  def dashboard_row
    data_attributes.dup.merge(module_time_from_progress)
  end

  # @return [Hash{String => Integer, nil}] module time in seconds from user_module_progress table
  #   - nil: not started
  #   - 0: started but not completed
  #   - positive integer: seconds taken to complete
  def module_time_from_progress
    progress_by_module = user_module_progress.index_by(&:module_name)

    Training::Module.live.each_with_object({}) do |mod, hash|
      progress = progress_by_module[mod.name]
      hash["module_#{mod.id}_time"] = calculate_module_time(progress)
    end
  end

  # @return [Boolean]
  def profile_updated?
    events.any? && events.last.name.eql?('profile_page')
  end

  # @return [Boolean]
  def completed_available_modules?
    available_modules = ModuleRelease.pluck(:name)
    available_modules.all? { |mod_name| module_completed?(mod_name) }
  end

  # @return [Boolean]
  def completed_modules_available_at_last_progress?
    last_progress_at = user_module_progress.maximum(:updated_at)
    return false unless last_progress_at

    available_module_names = ModuleRelease
      .where(first_published_at: ..last_progress_at)
      .pluck(:name)

    return false if available_module_names.empty?

    completed_module_names = user_module_progress
      .completed
      .where(completed_at: ..last_progress_at)
      .pluck(:module_name)

    (available_module_names - completed_module_names).empty?
  end

  # @return [Boolean]
  def continue_training_recipient?
    recent_visits = Visit.last_4_weeks
    old_visits = Visit.month_old.reject { |visit| recent_visits.pluck(:user_id).include?(visit.user_id) }
    old_visits.pluck(:user_id).include?(id)
  end

  # @return [VisitChanges] changes since last visit
  def content_changes
    @content_changes ||= ContentChanges.new(user: self)
  end

  # @return [Boolean]
  def completed_course_feedback?
    responses.course_feedback.count.eql? Course.config.feedback_questions.count
  end

  # @return [String]
  def visit_token
    visits.last&.visit_token
  end

  def feedback_attributes
    data_attributes
  end

  # @return [Response]
  def user_research_response
    responses.feedback.find { |response| response.question.skippable? }
  end

private

  # @return [Hash]
  def data_attributes
    DASHBOARD_ATTRS.map { |field| { field => send(field) } }.reduce(&:merge)
  end

  # @param progress [UserModuleProgress, nil]
  # @return [Integer, nil] seconds taken to complete module
  def calculate_module_time(progress)
    return nil unless progress&.started_at

    return 0 unless progress.completed_at

    (progress.completed_at - progress.started_at).to_i
  end

  def validate_setting_type_id
    return if Trainee::Setting.valid_types.include?(setting_type_id)
    return if setting_type_id == setting_type_id_was
    return if Trainee::Setting.by_name(setting_type_id)&.active?

    errors.add(:setting_type_id, :inclusion)
  end

  # Eager load user_module_progress for dashboard exports
  scope :dashboard, -> { not_closed.includes(:user_module_progress) }
end
