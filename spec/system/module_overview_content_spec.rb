require "rails_helper"

RSpec.describe "Module overview" do
  include_context "with progress"
  include_context "with user"

  before do
    visit "/modules/alpha"
  end

  it "has back button" do
    expect(page).to have_link "Back to My modules", href: "/my-modules"
  end

  it "has the module name" do
    expect(page).to have_text "First Training Module"
  end

  it "has the module description" do
    expect(page).to have_text "first module description"
  end

  it "has a call to action button to start the module" do
    expect(page).to have_link "Start module"
  end

  it "has the section headings" do
    expect(page).to have_text("The first submodule")
      .and have_text("The second submodule")
      .and have_text("Summary and next steps")
  end

  it "hides feedback section" do
    expect(page).to have_text "Reflect on your learning"
    expect(page).to have_no_text "Additional feedback"
  end

  it "has the topic names" do
    expect(page).to have_text("1-1-1")
      .and have_text("1-1-2")
      .and have_text("1-1-3")
      .and have_text("1-1-4")
      .and have_text("1-2-1")
      .and have_text("Recap")
      .and have_text("End of module test")
      .and have_text("Reflect on your learning")
  end
end
