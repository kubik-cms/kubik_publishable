# frozen_string_literal: true

module Kubik
  module HtmlValidator
    module_function

    def call(html)
      if use_vnu? && (result = Kubik::VnuValidator.call(html))
        return result
      end

      Kubik::HtmlLint.call(html).merge(validator: "html_lint")
    end

    def use_vnu?
      return false if defined?(KubikPublishable) && KubikPublishable.config.html_validator_enabled == false

      Kubik::VnuValidator.available?
    end
  end
end
