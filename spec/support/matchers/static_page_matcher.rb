RSpec::Matchers.define :be_successful do
  match(&:successful?)
end
