require "rails_helper"

RSpec.describe "About" do
  before { visit(path) }

  describe "the course" do
    let(:path) { course_overview_path }

    it { expect(page).to have_current_path "/about-training" }

    it "has a hero section" do
      within "#hero-layout" do
        live_module_count = Training::Module.live.count
        expect(page).to have_text "About this training course"
        expect(page).to have_text "The course has #{live_module_count} modules"
      end
    end
  end

  describe "the experts" do
    let(:path) { experts_path }

    it { expect(page).to have_current_path "/about/the-experts" }

    it "has a hero section" do
      within "#hero-layout" do
        expect(page).to have_text "The experts"
        expect(page).to have_text "This training course has been created by early years experts."
      end
    end
  end

  describe "the first module" do
    let(:path) { about_path(:alpha) }

    it { expect(page).to have_current_path "/about/alpha" }

    it "has a hero section" do
      within "#hero-layout" do
        expect(page).to have_text "First Training Module"
        expect(page).to have_text "first module description"
      end
    end
  end
end
