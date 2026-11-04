# frozen_string_literal: true

require "json"
require "net/http"
require "open3"
require "tempfile"
require "uri"

module Kubik
  class VnuValidator
    Finding = HtmlLint::Finding

    class << self
      def available?
        validator_url.present? || jar_available?
      end

      def call(html)
        via_url(html) || via_jar(html)
      rescue StandardError
        nil
      end

      def validator_url
        configured_url.presence || ENV["VNU_VALIDATOR_URL"].presence
      end

      def jar_path
        path = configured_jar_path.presence || ENV["VNU_JAR_PATH"].presence
        path = "/usr/local/lib/vnu/vnu.jar" if path.blank?
        File.file?(path) ? path : nil
      end

      private

      def configured_url
        KubikPublishable.config.html_validator_url if defined?(KubikPublishable)
      end

      def configured_jar_path
        KubikPublishable.config.html_validator_jar_path if defined?(KubikPublishable)
      end

      def jar_available?
        jar_path.present? && java_executable.present?
      end

      def java_executable
        command = configured_java_command.presence || ENV["VNU_JAVA"].presence || "java"
        _, status = Open3.capture2("which", command)
        status.success? ? command : nil
      end

      def configured_java_command
        KubikPublishable.config.html_validator_java if defined?(KubikPublishable)
      end

      def via_url(html)
        url = validator_url
        return unless url.present?

        uri = URI.parse(url)
        params = URI.decode_www_form(uri.query.to_s)
        params << ["out", "json"] unless params.any? { |key, _| key == "out" }
        uri.query = URI.encode_www_form(params)

        response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https", open_timeout: 5, read_timeout: 30) do |http|
          request = Net::HTTP::Post.new(uri)
          request["Content-Type"] = "text/html; charset=utf-8"
          request.body = html.to_s
          http.request(request)
        end

        return unless response.is_a?(Net::HTTPSuccess)

        parse_json(response.body)
      end

      def via_jar(html)
        return unless jar_available?

        Tempfile.create(["vnu", ".html"]) do |file|
          file.write(html.to_s)
          file.flush

          stdout, _stderr, _status = Open3.capture3(
            java_executable,
            "-jar",
            jar_path,
            "--format",
            "json",
            "--stdout",
            file.path
          )

          return parse_json(stdout) if stdout.present?
        end

        nil
      end

      def parse_json(body)
        payload = JSON.parse(body)
        messages = payload["messages"] || []
        findings = messages.filter_map { |message| finding_from_message(message) }

        {
          parse_findings: findings,
          lint_findings: [],
          findings: findings,
          validator: "vnu"
        }
      end

      def finding_from_message(message)
        return if message["type"] == "info"

        severity = message["type"] == "error" ? :error : :warning
        line = message["lastLine"] || message["firstLine"]
        column = message["firstColumn"]

        Finding.new(
          code: "vnu_#{message['type']}",
          severity: severity,
          line: line,
          column: column,
          message: message["message"].to_s
        )
      end
    end
  end
end
