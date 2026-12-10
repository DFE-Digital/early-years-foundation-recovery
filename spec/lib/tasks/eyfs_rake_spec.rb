require "rails_helper"

RSpec.describe "eyfs:unsubscribe:user" do
  subject(:invoke_task) { Rake::Task["eyfs:unsubscribe:user"].invoke(*task_args) }

  let(:task_args) { [] }
  let(:task) { Rake::Task["eyfs:unsubscribe:user"] }

  let!(:first_user) { create(:user, email: "first@example.com", training_emails: true) }
  let!(:second_user) { create(:user, email: "second@example.com", training_emails: true) }

  before do
    Rails.application.load_tasks unless Rake::Task.task_defined?("eyfs:unsubscribe:user")
    allow($stdout).to receive(:puts)
    task.reenable
  end

  after do
    ENV.delete(" ")
  end

  context "when no email is provided" do
    it "raises an argument error" do
      ENV.delete("UNSUBSCRIBE_USER_EMAILS")

      expect { invoke_task }.to raise_error(
        ArgumentError,
        "Provide a list of user emails as eyfs:unsubscribe:user[emails] or UNSUBSCRIBE_USER_EMAILS",
      )
    end
  end

  context "when the user confirms" do
    let(:task_args) { ["first@example.com, second@example.com"] }

    before do
      allow($stdin).to receive(:gets).and_return("y\n")
    end

    it "unsubscribes all matching users" do
      invoke_task

      expect(first_user.reload.training_emails).to be false
      expect(second_user.reload.training_emails).to be false
    end
  end

  context "when the emails are supplied by the environment" do
    before do
      ENV["UNSUBSCRIBE_USER_EMAILS"] = "first@example.com, second@example.com"
      allow($stdin).to receive(:gets).and_return("y\n")
    end

    it "unsubscribes the matching users" do
      invoke_task

      expect(first_user.reload.training_emails).to be false
      expect(second_user.reload.training_emails).to be false
    end
  end

  context "when the user aborts" do
    let(:task_args) { ["first@example.com, second@example.com"] }

    before do
      allow($stdin).to receive(:gets).and_return("n\n")
    end

    it "does not unsubscribe the user" do
      expect { invoke_task }.to raise_error(SystemExit) do |error|
        expect(error.status).to eq 1
      end

      expect(first_user.reload.training_emails).to be true
      expect(second_user.reload.training_emails).to be true
    end
  end
end
