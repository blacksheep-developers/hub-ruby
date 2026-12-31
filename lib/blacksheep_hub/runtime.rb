# frozen_string_literal: true

require "date"
require "json"
require "net/http"
require "openssl"
require "securerandom"
require "time"
require "uri"

module BlackSheepHub
  VERSION = "1.2.0"
  BASE_URL = "https://theblacksheephub.com/api/developer/v1"

  # The API said no, or could not be reached (then status is 0 and code is "connection").
  class Error < StandardError
    attr_reader :status, :code, :field, :request_id

    def initialize(message, status: 0, code: "connection", field: nil, request_id: nil)
      super(message)
      @status = status
      @code = code
      @field = field
      @request_id = request_id
    end
  end

  # Sends requests and retries them only when that is safe.
  class Http
    VERBS = { "GET" => Net::HTTP::Get, "POST" => Net::HTTP::Post, "PATCH" => Net::HTTP::Patch,
              "DELETE" => Net::HTTP::Delete }.freeze
    LOST = [SystemCallError, SocketError, IOError, Timeout::Error, OpenSSL::SSL::SSLError,
            Net::ProtocolError, Net::HTTPBadResponse].freeze

    def initialize(api_key, base_url: BASE_URL, timeout: 30, max_retries: 2)
      raise ArgumentError, "Pass your API key." if api_key.to_s.empty?

      @api_key = api_key
      @base_url = base_url.sub(%r{/+\z}, "")
      @timeout = timeout
      @max_retries = max_retries
    end

    def inspect = "#<#{self.class.name}>"

    def send_request(method, path, query: {}, body: nil, key: nil)
      uri = URI(@base_url + path)
      asked = query.compact.transform_values { |v| plain(v) }
      uri.query = URI.encode_www_form(asked) unless asked.empty?
      repeatable = %w[GET PATCH].include?(method) || !key.nil?
      tried = 0
      loop do
        last = tried >= @max_retries
        begin
          answer = once(uri, method, body, key)
        rescue *LOST
          raise Error, "Could not reach the Black Sheep Hub." if last || !repeatable

          answer = nil
        end
        status = answer ? answer.code.to_i : 0
        return parse(answer.body) if status.between?(200, 299)

        wait = answer ? answer["Retry-After"].to_i : 0
        again = [0, 429, 503].include?(status) || (repeatable && [502, 504].include?(status))
        raise refusal(status, answer) if !again || last || wait > 60

        sleep(wait.positive? ? wait : 0.5 * (2**tried))
        tried += 1
      end
    end

    # Every row of a paged list, asking for the next page only when it is needed.
    def pages(path, query)
      Enumerator.new do |rows|
        cursor = nil
        loop do
          page = send_request("GET", path, query: query.merge(cursor: cursor))
          page[:data].each { |row| rows << row }
          cursor = page[:next_cursor]
          break unless cursor
        end
      end
    end

    private

    def once(uri, method, body, key)
      request = VERBS.fetch(method).new(uri)
      request["Authorization"] = "Bearer #{@api_key}"
      request["Accept"] = "application/json"
      request["User-Agent"] = "blacksheep-hub-ruby/#{VERSION}"
      request["Idempotency-Key"] = key if key
      if body
        request["Content-Type"] = "application/json"
        request.body = JSON.generate(body.transform_values { |v| plain(v) })
      end
      Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https", max_retries: 0,
                                          open_timeout: @timeout, read_timeout: @timeout) do |http|
        http.request(request)
      end
    end

    def plain(value)
      case value
      when Time then value.iso8601
      when Date then value.iso8601
      else value
      end
    end

    def parse(text)
      text.nil? || text.empty? ? nil : JSON.parse(text, symbolize_names: true)
    end

    def refusal(status, answer)
      error = begin
        parse(answer.body)[:error] || {}
      rescue JSON::ParserError, TypeError, NoMethodError # not ours: a proxy's page
        {}
      end
      Error.new(error[:message] || "The Black Sheep Hub answered #{status}.",
                status: status, code: error[:code] || "server_error", field: error[:field],
                request_id: error[:request_id] || answer["X-Request-Id"])
    end
  end

  def self.part(value) = URI.encode_www_form_component(value.to_s)

  # Check that a webhook came from the Hub, and read it. +payload+ is the raw request body, before
  # any JSON parsing. Raises BlackSheepHub::Error when it is not ours.
  def self.verify_webhook(payload, signature, secret, tolerance: 300, now: Time.now)
    parts = /\At=(\d+),v1=([0-9a-f]{64})\z/.match(signature.to_s.strip)
    raise Error.new("The Hub-Signature header is missing or not readable.", code: "bad_signature") unless parts

    want = OpenSSL::HMAC.hexdigest("SHA256", secret, "#{parts[1]}.".b + payload.b)
    unless OpenSSL.fixed_length_secure_compare(want, parts[2])
      raise Error.new("The signature does not match.", code: "bad_signature")
    end
    raise Error.new("The webhook is too old.", code: "bad_signature") if (now.to_i - parts[1].to_i).abs > tolerance

    JSON.parse(payload, symbolize_names: true)
  end
end
