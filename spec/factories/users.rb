# frozen_string_literal: true

FactoryBot.define do
  factory :user do
    name { FFaker::Name.first_name }
    email { FFaker::Internet.email }
    password { 'Password1' }
    password_confirmation { 'Password1' }
  end
end
