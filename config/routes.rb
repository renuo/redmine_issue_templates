# frozen_string_literal: true

resources :projects do
  resources :issue_templates, except: %i[show]
end
