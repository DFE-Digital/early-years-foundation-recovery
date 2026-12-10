module Registration
  class SettingTypeOtherForm < BaseForm
    attr_accessor :setting_type_other

    validates :setting_type_other, presence: true

    # @return [Boolean]
    def save
      return false unless valid?

      user.update!(
        setting_type: "other",
        setting_type_id: "other",
        setting_type_other: setting_type_other,
        role_type: I18n.t(:na),
        local_authority: I18n.t(:na),
        early_years_experience: ("na" if england_or_country_unspecified?),
      )
    end

  private

    # Match the controller: users outside England are asked for experience.
    def england_or_country_unspecified?
      country = user.country.to_s
      country.blank? || country.casecmp("England").zero?
    end
  end
end
