require "rails_helper"

RSpec.describe "Summative assessment", type: :system do
  include_context "with progress"
  include_context "with user"

  let(:first_question_path) { "/modules/alpha/questionnaires/1-3-2-1" }

  before do
    view_pages_upto alpha, "summative"
  end

  describe "intro" do
    before do
      visit "/modules/alpha/content-pages/1-3-2"
    end

    it "uses generic content" do
      expect(page).to have_text("End of module test")
        .and have_text("This end of module test is here to revisit what you have learned")
    end
  end

  context "when a user has reached the assessment" do
    before do
      visit "/modules/alpha"
      first(:link_or_button, "Resume module").click
    end

    it "can resume from the module overview page" do
      expect(page).to have_current_path(first_question_path, ignore_query: true)
    end
  end

  context "when on a summative question page" do
    before do
      visit first_question_path
    end

    specify do
      expect(page).to have_link "Back to module overview", href: "/modules/alpha"
    end

    context "and no answer is selected" do
      before do
        click_on "Save and continue"
      end

      it "displays error message" do
        expect(page).to have_text "Please select an answer"
      end
    end
  end

  describe "results" do
    context "when every question is answered correctly" do
      include_context "with automated path"

      let(:fixture) { "spec/support/ast/alpha-pass-response-skip-feedback.yml" }

      before do
        visit "/modules/alpha/assessment-result/1-3-2-11"
      end

      it "displays score with no wrong answers" do
        expect(page).to have_text "You scored 100%"

        expect(page).to have_text("Congratulations")
          .and have_text("you have scored highly enough to receive a certificate of achievement for this module.")

        expect(page).to have_no_text "Question One"
        expect(page).to have_no_text "Question Two"
        expect(page).to have_no_text "Question Three"
        expect(page).to have_no_text "Question Four"
        expect(page).to have_no_text "Question Five"
        expect(page).to have_no_text "Question Six"
        expect(page).to have_no_text "Question Seven"
        expect(page).to have_no_text "Question Eight"
        expect(page).to have_no_text "Question Nine"
        expect(page).to have_no_text "Question Ten"
      end

      it "links to the confidence check from module overview page" do
        visit "/modules/alpha"

        expect(page).to have_link "Reflect on your learning"
      end

      it "is not able to be retaken" do
        visit first_question_path

        expect(page).to have_css ".govuk-checkboxes__input:disabled"
      end
    end

    context "when failed" do
      include_context "with automated path"

      let(:fixture) { "spec/support/ast/alpha-fail-response.yml" }

      it "displays score with wrong answers" do
        expect(page).to have_text "You scored 0%"

        expect(page).to have_text("Revisit the module")
          .and have_text("Unfortunately you have not scored highly enough to receive a certificate.")

        # Lookup AST question labels
        expect(page).to have_text("Question One")
          .and have_text("Question Two")
          .and have_text("Question Three")
          .and have_text("Question Four")
          .and have_text("Question Five")
          .and have_text("Question Six")
          .and have_text("Question Seven")
          .and have_text("Question Eight")
          .and have_text("Question Nine")
          .and have_text("Question Ten")
      end

      it "does not link to confidence check from the module overview page" do
        visit "/modules/alpha"

        expect(page).to have_text "Reflect on your learning"
        expect(page).to have_no_link "Reflect on your learning"
      end

      it "can be retaken" do
        click_on "Retake test"
        click_on "Start test"

        expect(page).to have_no_css ".govuk-checkboxes__input:disabled"
      end

      it "links back to content" do
        expect(page).to have_link "revisit topic"
      end
    end
  end
end
