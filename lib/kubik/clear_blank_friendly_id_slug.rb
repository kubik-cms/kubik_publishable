# frozen_string_literal: true

module Kubik
  # ActiveAdmin often submits slug as "". FriendlyId regenerates from the slugged
  # attribute when slug is nil, not when it is an empty string.
  module ClearBlankFriendlyIdSlug
    extend ActiveSupport::Concern

    included do
      before_validation :kubik_clear_blank_slug_for_friendly_id
    end

    def kubik_clear_blank_slug_for_friendly_id
      self.slug = nil if has_attribute?(:slug) && slug.blank?
    end
  end
end