require 'rails_helper'

RSpec.describe User, type: :model do
  it 'is valid after registration' do
    expect(build(:user, :registered)).to be_valid
  end

  describe '#guest?' do
    specify do
      expect(build(:user, :registered)).not_to be_guest
    end
  end

  describe '#first_name' do
    it 'must be present' do
      expect(build(:user, :registered, first_name: nil)).not_to be_valid
    end
  end

  describe '#last_name' do
    it 'must be present' do
      expect(build(:user, :registered, last_name: nil)).not_to be_valid
    end
  end

  describe '#setting_type_id' do
    it 'must be present' do
      expect(build(:user, :registered, setting_type_id: nil)).not_to be_valid
    end

    it 'must be in list' do
      expect(build(:user, :registered, setting_type_id: 'wrong')).not_to be_valid
    end
  end

  describe '#role_type' do
    subject(:user) do
      build(:user, :registered, setting_type_id: setting, role_type: nil)
    end

    context 'when setting is other' do
      let(:setting) { 'other' }

      it 'role must be present' do
        expect(user).not_to be_valid
      end
    end

    context 'when setting is childminder' do
      let(:setting) { 'childminder' }

      it 'role must be present' do
        expect(user).not_to be_valid
      end
    end

    %w[
      training_provider
      central_government
      department_for_education
      local_authority
    ].each do |setting|
      context "when setting is #{setting}" do
        let(:setting) { setting }

        it 'role is not required' do
          expect(user).to be_valid
        end
      end
    end
  end

  describe '#course' do
    subject(:user) { create(:user, :registered) }

    it 'provides modules by state' do
      expect(user.course.current_modules).to be_an Array
      expect(user.course.available_modules).to be_an Array
      expect(user.course.upcoming_modules).to be_an Array
      expect(user.course.completed_modules).to be_an Array
    end
  end

  describe 'course engagement' do
    include_context 'with progress'

    describe '#module_ttc' do
      subject(:user) do
        create(:user,
               module_time_to_completion: {
                 foo: 9,
                 bravo: 2,
                 alpha: 4,
               })
      end

      it 'lists seconds taken to complete published modules in order' do
        expect(user.module_ttc).to eq({ 'alpha' => 4, 'bravo' => 2, 'charlie' => nil })
      end
    end

    describe '#module_time_from_progress' do
      subject(:user) { create(:user, :registered) }

      let(:started_at) { Time.zone.local(2025, 1, 1, 10, 0, 0) }
      let(:completed_at) { Time.zone.local(2025, 1, 1, 10, 30, 0) } # 30 minutes = 1800 seconds

      before do
        UserModuleProgress.create!(user: user, module_name: 'alpha', started_at: started_at, completed_at: completed_at)
        UserModuleProgress.create!(user: user, module_name: 'bravo', started_at: started_at, completed_at: nil)
      end

      it 'returns time in seconds for each module keyed by position' do
        times = user.module_time_from_progress
        expect(times["module_#{alpha.id}_time"]).to eq 1800   # completed: 30 mins in seconds
        expect(times["module_#{bravo.id}_time"]).to eq 0      # started but not completed
        expect(times["module_#{charlie.id}_time"]).to be_nil  # not started
      end
    end

    describe '#course_started?' do
      it 'is true once a module is started' do
        expect(user).not_to be_course_started
        start_module(alpha)
        expect(user).to be_course_started
      end
    end

    describe '#module_in_progress?' do
      it 'is true if a module is incomplete' do
        expect(user).not_to be_module_in_progress
        start_module(bravo)
        expect(user).to be_module_in_progress
        sleep(1) # time taken to complete
        complete_module(bravo)
        expect(user).not_to be_module_in_progress
      end
    end

    describe '#modules_in_progress' do
      it 'lists started modules' do
        expect(user.modules_in_progress).to be_empty
        start_module(charlie)
        expect(user.modules_in_progress).not_to be_empty
      end
    end
  end

  # describe '#registered_at' do
  # end

  describe '.to_csv' do
    let(:alpha) { Training::Module.by_name(:alpha) }
    let(:bravo) { Training::Module.by_name(:bravo) }
    let(:charlie) { Training::Module.by_name(:charlie) }

    let(:module_1_started) { Time.zone.local(2025, 1, 1, 10, 0, 0) }
    let(:module_1_completed) { Time.zone.local(2025, 1, 1, 10, 30, 0) }
    let(:module_2_started) { Time.zone.local(2025, 1, 2, 9, 0, 0) }
    let(:module_2_completed) { Time.zone.local(2025, 1, 2, 9, 45, 0) }
    let(:module_3_started) { Time.zone.local(2025, 1, 3, 14, 0, 0) }

    before do
      described_class.delete_all
      UserModuleProgress.delete_all

      user1 = create(:user, :registered,
                     private_beta_registration_complete: true,
                     id: 1,
                     created_at: Time.zone.local(2000, 0o1, 0o1, 0, 0, 0),
                     local_authority: 'Watford Borough Council',
                     early_years_experience: 'na',
                     module_time_to_completion: {
                       alpha: 4,
                       bravo: 2,
                       charlie: 0,
                     })
      UserModuleProgress.create!(user: user1, module_name: 'alpha', started_at: module_1_started, completed_at: module_1_completed)
      UserModuleProgress.create!(user: user1, module_name: 'bravo', started_at: module_2_started, completed_at: module_2_completed)
      UserModuleProgress.create!(user: user1, module_name: 'charlie', started_at: module_3_started, completed_at: nil)

      user2 = create(:user, :registered,
                     id: 2,
                     created_at: Time.zone.local(2000, 0o1, 0o1, 0, 0, 0),
                     local_authority: 'Leeds City Council',
                     role_type: 'Trainer or lecturer',
                     role_type_other: nil,
                     early_years_experience: '2-5',
                     module_time_to_completion: {
                       alpha: 1,
                       bravo: 0,
                     })
      UserModuleProgress.create!(user: user2, module_name: 'alpha', started_at: module_1_started, completed_at: module_1_completed)
      UserModuleProgress.create!(user: user2, module_name: 'bravo', started_at: module_2_started, completed_at: nil)

      user3 = create(:user, :registered,
                     id: 3,
                     created_at: Time.zone.local(2023, 0o1, 12, 10, 15, 59),
                     local_authority: 'City of London',
                     module_time_to_completion: {
                       alpha: 3,
                     },
                     notify_callback: {
                       status: 'delivered',
                     })
      UserModuleProgress.create!(user: user3, module_name: 'alpha', started_at: module_1_started, completed_at: module_1_completed)

      Event.new(
        user: user3,
        visit: Visit.new,
        name: 'user_registration',
        time: Time.zone.local(2023, 0o1, 12, 10, 15, 59),
      ).save!

      create(:user, :confirmed, id: 4, created_at: Time.zone.local(2000, 0o1, 0o1, 0, 0, 0))
    end

    # module_1: 10:00 to 10:30 = 1800 seconds
    # module_2: 09:00 to 09:45 = 2700 seconds
    # module_3: started but not completed = 0
    it 'exports formatted attributes as CSV with module time in seconds' do
      expect(described_class.to_csv(batch_size: 2)).to eq <<~CSV
        id,local_authority,setting_type,setting_type_other,role_type,role_type_other,early_years_experience,registration_complete,private_beta_registration_complete,registration_complete_any?,registered_at,terms_and_conditions_agreed_at,training_emails,email_delivery_status,gov_one?,module_#{alpha.id}_time,module_#{bravo.id}_time,module_#{charlie.id}_time
        1,Watford Borough Council,,DfE,other,Developer,na,true,true,true,2000-01-01 00:00:00,2000-01-01 00:00:00,true,unknown,true,1800,2700,0
        2,Leeds City Council,,DfE,Trainer or lecturer,,2-5,true,false,true,2000-01-01 00:00:00,2000-01-01 00:00:00,true,unknown,true,1800,0,
        3,City of London,,DfE,other,Developer,,true,false,true,2023-01-12 10:15:59,2000-01-01 00:00:00,true,delivered,true,1800,,
        4,,,,,,,false,false,false,,2000-01-01 00:00:00,,unknown,true,,,
      CSV
    end
  end

  describe '#redact!' do
    subject(:user) { create(:user, :registered) }

    before do
      user.mail_events.create!(template: '000')
      user.notes.create!(training_module: 'alpha', body: 'this is a note')
    end

    it 'redacts personal information' do
      expect(user.mail_events.count).to be 1
      expect(user.notes.count).to be 1
      user.redact!
      expect(user.mail_events.count).to be 0
      expect(user.notes.count).to be 0

      expect(user.gov_one_id).to start_with "#{user.id}urn:fdc:gov.uk:2022:"
      expect(user.first_name).to eq 'Redacted'
      expect(user.last_name).to eq 'User'
      expect(user.notify_callback).to be_nil
      expect(user.email).to eq "redacted_user#{user.id}@example.com"
      expect(user.valid_password?('RedactedUser12!@')).to be true
      expect(user.closed_at).to be_within(30).of(Time.zone.now)
    end
  end

  describe '#active_modules' do
    subject(:user) { create(:user, :registered) }

    before do
      # Create in-progress modules (started but not completed)
      create(:user_module_progress, user: user, module_name: 'alpha', started_at: 1.day.ago, completed_at: nil)
      create(:user_module_progress, user: user, module_name: 'bravo', started_at: 2.days.ago, completed_at: nil)
    end

    it 'filters by user progress state' do
      expect(user.active_modules.map(&:name)).to eq %w[alpha bravo]
    end
  end

  describe '.new_module_mail_job_recipients' do
    subject(:user) { create(:user, :registered) }

    let(:contentful_entry_id) { 'module-alpha-id' }

    context 'without mail event' do
      it 'includes user' do
        expect(described_class.new_module_mail_job_recipients(contentful_entry_id)).to include(user)
        expect(described_class.with_new_module_mail_events(contentful_entry_id)).not_to include(user)
      end
    end

    context 'with mail event' do
      before do
        create :mail_event,
               user: user,
               template: NotifyMailer::TEMPLATE_IDS[:new_module],
               personalisation: { contentful_entry_id: contentful_entry_id }
      end

      it 'excludes user' do
        expect(described_class.new_module_mail_job_recipients(contentful_entry_id)).not_to include(user)
        expect(described_class.with_new_module_mail_events(contentful_entry_id)).to include(user)
      end
    end
  end

  describe '.start_training_mail_job_recipients' do
    subject(:user) { create(:user, :registered, confirmed_at: 1.week.ago) }

    context 'without mail event or queued delivery job' do
      it 'includes user' do
        expect(described_class.start_training_mail_job_recipients).to include(user)
      end
    end

    context 'with delivered start training mail event' do
      before do
        create :mail_event,
               user: user,
               template: NotifyMailer::TEMPLATE_IDS[:start_training]
      end

      it 'excludes user' do
        expect(described_class.start_training_mail_job_recipients).not_to include(user)
        expect(described_class.with_start_training_mail_events).to include(user)
      end
    end

    context 'with queued start training delivery job' do
      before do
        create :job,
               job_class: 'ActionMailer::MailDeliveryJob',
               args: [
                 {
                   arguments: [
                     'NotifyMailer',
                     'start_training',
                     'deliver_now',
                     {
                       'args': [
                         {
                           '_aj_globalid': "gid://early-years-foundation-recovery/User/#{user.id}",
                         },
                       ],
                     },
                   ],
                 },
               ]
      end

      it 'excludes user' do
        expect(described_class.start_training_mail_job_recipients).not_to include(user)
      end
    end
  end

  describe '.drop_off_survey_mail_job_recipients' do
    subject(:recipients) { described_class.drop_off_survey_mail_job_recipients }

    let(:user) do
      create :user, :registered,
             created_at: 1.month.ago,
             training_emails: true
    end

    before do
      travel_to Time.zone.local(2026, 10, 8, 12)
    end

    after do
      travel_back
    end

    context 'without progress records' do
      it 'includes an account created exactly two weeks ago' do
        user.update!(created_at: 2.weeks.ago)

        expect(recipients).to include(user)
      end

      it 'excludes a newer account' do
        user.update!(created_at: 13.days.ago)

        expect(recipients).not_to include(user)
      end

      it 'excludes an older account' do
        user.update!(created_at: 15.days.ago)

        expect(recipients).not_to include(user)
      end
    end

    context 'with module progress' do
      before do
        create :user_module_progress,
               user: user,
               started_at: 3.weeks.ago,
               updated_at: 2.weeks.ago
      end

      it 'includes activity from exactly two weeks ago' do
        expect(recipients).to include(user)
      end

      it 'excludes more recent activity in another module' do
        create :user_module_progress,
               user: user,
               module_name: 'beta',
               started_at: 1.week.ago,
               updated_at: 1.week.ago

        expect(recipients).not_to include(user)
      end

      it 'excludes activity older than two weeks' do
        user.user_module_progress.first.update!(updated_at: 15.days.ago)

        expect(recipients).not_to include(user)
      end

      it 'does not include users with no email preference set' do
        user.update!(training_emails: nil)

        expect(recipients).not_to include(user)
      end

      it 'excludes users who opted out' do
        user.update!(training_emails: false)

        expect(recipients).not_to include(user)
      end

      it 'excludes previous survey recipients' do
        create :mail_event,
               user: user,
               template: NotifyMailer::TEMPLATE_IDS[:drop_off_survey]

        expect(recipients).not_to include(user)
      end

      it 'excludes users with a queued survey email' do
        create :job,
               job_class: 'ActionMailer::MailDeliveryJob',
               args: [
                 {
                   arguments: [
                     'NotifyMailer',
                     'drop_off_survey',
                     'deliver_now',
                     {
                       args: [
                         {
                           '_aj_globalid' =>
                             "gid://early-years-foundation-recovery/User/#{user.id}",
                         },
                       ],
                     },
                   ],
                 },
               ]

        expect(recipients).not_to include(user)
      end
    end
  end

  describe 'learning log' do
    subject(:user) { create(:user, :registered) }

    context 'with notes' do
      before { create(:note, user: user) }

      it '#notes? is true' do
        expect(user).to be_notes
      end

      it '#with_notes includes the user' do
        expect(described_class.with_notes).to include(user)
      end

      it '#without_notes excludes the user' do
        expect(described_class.without_notes).not_to include(user)
      end
    end

    context 'without notes' do
      it '#notes? is false' do
        expect(user).not_to be_notes
      end

      it '#with_notes excludes the user' do
        expect(described_class.with_notes).not_to include(user)
      end

      it '#without_notes includes the user' do
        expect(described_class.without_notes).to include(user)
      end
    end
  end

  describe '.find_or_create_from_gov_one' do
    let(:email) { 'current@test.com' }
    let(:gov_one_id) { 'urn:fdc:gov.uk:2022:23-random-alpha-numeric' }

    context 'without an existing account' do
      before do
        described_class.find_or_create_from_gov_one(**params)
      end

      let(:params) do
        { email: email, gov_one_id: gov_one_id }
      end

      it 'creates a new user' do
        expect(described_class.count).to eq 1
        expect(described_class.first.email).to eq params[:email]
        expect(described_class.first.gov_one_id).to eq params[:gov_one_id]
      end
    end

    context 'with an existing account' do
      before do
        described_class.find_or_create_from_gov_one(**params)
      end

      context 'and using GovOne for the first time' do
        let(:user) do
          create :user, :registered, email: email, gov_one_id: nil
        end

        let(:params) do
          { email: user.email, gov_one_id: gov_one_id }
        end

        it 'associates GovOne ID' do
          expect(user.reload.gov_one_id).to eq gov_one_id
        end
      end

      context 'and using GovOne with a new email' do
        let(:user) do
          create :user, :registered, email: 'old@test.com', gov_one_id: gov_one_id
        end

        let(:params) do
          { email: email, gov_one_id: user.gov_one_id }
        end

        it 'updates email' do
          expect(user.reload.email).to eq email
        end
      end
    end
  end

  describe '.random_password' do
    it 'generates a valid password' do
      expect(described_class.random_password).to be_a String
      expect(described_class.random_password.scan(/[A-Z]/).count).to be >= 2
      expect(described_class.random_password.scan(/[a-z]/).count).to be >= 2
      expect(described_class.random_password.scan(/[0-9]/).count).to be >= 2
      expect(described_class.random_password.scan(/[^A-Za-z0-9]/).count).to be >= 2
    end
  end

  describe '#response_for' do
    subject(:response) { user.response_for(question) }

    let(:user) { create :user, :registered }
    let(:question) do
      # default formative used in factory
      Training::Module.by_name('alpha').page_by_name('1-1-4-1')
    end

    context 'with duplicates' do
      before do
        create :response, user: user, answers: [2], correct: false, created_at: Time.zone.local(2020, 1, 1)
        create :response, user: user, answers: [2], correct: false, created_at: Time.zone.local(2021, 1, 1)
        create :response, user: user, answers: [1], correct: true, created_at: Time.zone.local(2022, 1, 1)
      end

      it 'selects the most recent' do
        expect(response.answers).to eq [1]
      end
    end

    context 'with a summative question and a stray empty attempt' do
      let(:question) { Training::Module.by_name('alpha').page_by_name('1-3-2-2') }
      let!(:attempt) { create :assessment, user: user, started_at: 1.minute.ago }

      before do
        create :response, user: user, assessment: attempt, training_module: 'alpha',
                          question_name: '1-3-2-1', question_type: 'summative', answers: [1, 3]
        create :assessment, user: user, started_at: Time.zone.now
      end

      it 'uses the answered attempt' do
        expect(response.assessment_id).to eq attempt.id
      end
    end

    context 'when concurrent first responses select an attempt' do
      let(:question) { Training::Module.by_name('alpha').page_by_name('1-3-2-1') }

      it 'serializes selection and creation and reuses the incomplete attempt' do
        expect(user).to receive(:with_lock).twice.and_call_original

        first_response = user.response_for(question)
        second_response = user.response_for(question)

        expect(first_response.assessment_id).to eq second_response.assessment_id
        expect(user.assessments.incomplete.where(training_module: 'alpha').count).to eq 1
      end
    end

    context 'with multiple passed summative attempts' do
      let(:question) { Training::Module.by_name('alpha').page_by_name('1-3-2-2') }
      let!(:older_attempt) do
        create :assessment, :passed, user: user, started_at: 5.minutes.ago, completed_at: 4.minutes.ago
      end
      let!(:latest_attempt) do
        create :assessment, :passed, user: user, started_at: 2.minutes.ago, completed_at: 1.minute.ago
      end

      it 'uses the latest passed attempt' do
        expect(response.assessment_id).to eq latest_attempt.id
        expect(response.assessment_id).not_to eq older_attempt.id
      end
    end

    context 'with a passed attempt in another module' do
      let(:question) { Training::Module.by_name('bravo').page_by_name('1-3-2-1') }

      before do
        create :assessment, :passed, user: user, training_module: 'alpha',
                                     started_at: 5.minutes.ago, completed_at: 4.minutes.ago
      end

      it 'creates a new attempt for the current module' do
        expect(response.assessment_id).not_to be_nil
        expect(Assessment.find(response.assessment_id).training_module).to eq 'bravo'
      end
    end

    context 'with duplicate responses in a partial summative attempt' do
      let(:question) { Training::Module.by_name('alpha').page_by_name('1-3-2-10') }
      let!(:partial_attempt) { create :assessment, user: user, started_at: 2.minutes.ago }
      let!(:full_attempt) { create :assessment, user: user, started_at: 1.minute.ago }

      before do
        9.times do |index|
          question_name = "1-3-2-#{index + 1}"
          create :response, user: user, assessment: partial_attempt, training_module: 'alpha',
                            question_name: question_name, question_type: 'summative', answers: [3]
        end
        create :response, user: user, assessment: partial_attempt, training_module: 'alpha',
                          question_name: '1-3-2-1', question_type: 'summative', answers: [3]

        10.times do |index|
          create :response, user: user, assessment: full_attempt, training_module: 'alpha',
                            question_name: "1-3-2-#{index + 1}", question_type: 'summative', answers: [3]
        end
      end

      it 'uses the attempt with the most distinct answered questions' do
        expect(response.assessment_id).to eq full_attempt.id
      end
    end

    context 'with a partial attempt started before a completed failed attempt' do
      let(:question) { Training::Module.by_name('alpha').page_by_name('1-3-2-2') }
      let!(:partial_attempt) { create :assessment, user: user, started_at: 3.minutes.ago }
      let!(:failed_attempt) do
        create :assessment, :failed, user: user, started_at: 2.minutes.ago, completed_at: 1.minute.ago
      end

      before do
        create :response, user: user, assessment: partial_attempt, training_module: 'alpha',
                          question_name: '1-3-2-1', question_type: 'summative', answers: [3]
        create :response, user: user, assessment: failed_attempt, training_module: 'alpha',
                          question_name: '1-3-2-1', question_type: 'summative', answers: [2]
      end

      it 'ignores the stale partial attempt and creates a fresh attempt' do
        expect(response.assessment_id).not_to eq partial_attempt.id
        expect(response.assessment_id).not_to eq failed_attempt.id
        expect(user.assessments.incomplete.where(training_module: 'alpha').count).to eq 2
      end
    end

    context 'with a retake started after a completed failed attempt' do
      let(:question) { Training::Module.by_name('alpha').page_by_name('1-3-2-2') }
      let!(:failed_attempt) do
        create :assessment, :failed, user: user, started_at: 3.minutes.ago, completed_at: 2.minutes.ago
      end
      let!(:retake_attempt) { create :assessment, user: user, started_at: 1.minute.ago }

      before do
        create :response, user: user, assessment: failed_attempt, training_module: 'alpha',
                          question_name: '1-3-2-1', question_type: 'summative', answers: [3]
        create :response, user: user, assessment: retake_attempt, training_module: 'alpha',
                          question_name: '1-3-2-1', question_type: 'summative', answers: [1, 3]
      end

      it 'reuses the retake instead of creating another attempt' do
        expect { response }.not_to change(user.assessments, :count)
        expect(response.assessment_id).to eq retake_attempt.id
      end
    end

    context 'with a summative question after a failed attempt' do
      let(:question) { Training::Module.by_name('alpha').page_by_name('1-3-2-1') }

      before do
        create :assessment, user: user, started_at: 2.minutes.ago
        create :assessment, :failed, user: user, started_at: 2.minutes.ago, completed_at: 1.minute.ago
      end

      it 'starts a fresh attempt instead of reusing the stale empty one' do
        expect { response }.to change(user.assessments, :count).by(1)
      end
    end

    context 'with only a graded empty failed attempt' do
      let(:question) { Training::Module.by_name('alpha').page_by_name('1-3-2-2') }

      let!(:failed_attempt) do
        create :assessment, :failed, user: user, training_module: 'alpha'
      end

      it 'preserves the failed attempt for the retake link and result state' do
        expect(user.current_assessment('alpha')).to eq failed_attempt
        expect { response }.to change(user.assessments, :count).by(1)
      end
    end
  end

  describe '#training_emails' do
    context 'when registration is complete' do
      let(:user) { create :user, :registered, training_emails: training_emails }

      context 'and training_emails is nil' do
        let(:training_emails) { nil }

        it 'returns false' do
          expect(user.training_emails).to be false
        end
      end

      context 'and training_emails is true' do
        let(:training_emails) { true }

        it 'returns true' do
          expect(user.training_emails).to be true
        end
      end

      context 'and training_emails is false' do
        let(:training_emails) { false }

        it 'returns false' do
          expect(user.training_emails).to be false
        end
      end
    end

    context 'when registration is not complete' do
      let(:user) { create :user, :named, training_emails: training_emails }

      context 'and training_emails is nil' do
        let(:training_emails) { nil }

        it 'returns nil' do
          expect(user.training_emails).to be_nil
        end
      end

      context 'and training_emails is true' do
        let(:training_emails) { true }

        it 'returns true' do
          expect(user.training_emails).to be true
        end
      end

      context 'and training_emails is false' do
        let(:training_emails) { false }

        it 'returns false' do
          expect(user.training_emails).to be false
        end
      end
    end
  end

  describe '#email_preferences_complete?' do
    context 'when registration is complete' do
      let(:user) { create :user, :registered, training_emails: training_emails }

      context 'and training_emails is nil' do
        let(:training_emails) { nil }

        it 'returns false' do
          expect(user.email_preferences_complete?).to be false
        end
      end

      context 'and training_emails is true' do
        let(:training_emails) { true }

        it 'returns true' do
          expect(user.email_preferences_complete?).to be true
        end
      end

      context 'and training_emails is false' do
        let(:training_emails) { false }

        it 'returns false' do
          expect(user.email_preferences_complete?).to be true
        end
      end
    end

    context 'when registration is not complete' do
      let(:user) { create :user, :named, training_emails: training_emails }

      context 'and training_emails is nil' do
        let(:training_emails) { nil }

        it 'returns false' do
          expect(user.email_preferences_complete?).to be false
        end
      end

      context 'and training_emails is true' do
        let(:training_emails) { true }

        it 'returns true' do
          expect(user.email_preferences_complete?).to be true
        end
      end

      context 'and training_emails is false' do
        let(:training_emails) { false }

        it 'returns true' do
          expect(user.email_preferences_complete?).to be true
        end
      end
    end
  end
end
