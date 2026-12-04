require 'rails_helper'

RSpec.describe 'Registration custom settings', type: :request do
  subject(:user) { create :user, :named }

  before { sign_in user }

  describe 'GET /registration/setting_type_other/edit' do
    it 'returns http success' do
      get edit_registration_setting_type_other_path
      expect(response).to have_http_status(:success)
    end
  end

  describe 'PATCH /registration/setting_type_other' do
    let(:update_user) do
      patch registration_setting_type_other_path, params: {
        user: {
          setting_type_other: setting,
        },
      }
    end

    context 'with custom setting' do
      let(:setting) { 'user defined setting' }

      it 'updates setting_type_other' do
        expect { update_user }.to change { user.reload.setting_type_other }.to(setting)
      end

      it 'updates setting_type_id' do
        expect { update_user }.to change { user.reload.setting_type_id }.to('other')
      end

      it 'redirects to training emails form' do
        update_user
        expect(response).to redirect_to edit_registration_training_emails_path
      end

      context 'when the user lives in England' do
        subject(:user) { create :user, :named, country: 'England' }

        it 'records experience as not applicable and skips the question' do
          update_user

          expect(user.reload.early_years_experience).to eq 'na'
          expect(response).to redirect_to edit_registration_training_emails_path
        end
      end

      context 'when the user lives outside England' do
        subject(:user) { create :user, :named, country: 'Scotland', early_years_experience: 'na' }

        it 'clears experience so the user must choose an answer after their role' do
          update_user

          expect(user.reload.early_years_experience).to be_nil
          expect(response).to redirect_to edit_registration_role_type_path
        end
      end
    end
  end
end
