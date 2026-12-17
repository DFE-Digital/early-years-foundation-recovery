require "rails_helper"

RSpec.describe "Front page" do
  context "with an authenticated user" do
    include_context "with user"

    it "logged in content" do
      visit "/"

      expect(page).to have_text "Learn more"

      expect(page).to have_no_text "Learn more about this training"
      expect(page).to have_no_text "Start your training now"

      # banner
      expect(page).to have_no_text "Access to this website is changing"
      expect(page).to have_no_link href: "https://www.gov.uk/using-your-gov-uk-one-login"
    end
  end

  context "with an unauthenticated visitor" do
    it "log in content" do
      visit "/"

      expect(page).to have_text "Learn more about this training"
      expect(page).to have_text "Register or sign in"

      # banner
      expect(page).to have_no_text "Access to this website is changing"
      expect(page).to have_no_link href: "https://www.gov.uk/using-your-gov-uk-one-login"
    end
  end
end
