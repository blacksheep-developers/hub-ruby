# frozen_string_literal: true

require "blacksheep_hub"
require "json"
require "openssl"
require_relative "every"
require_relative "examples"
require_relative "samples"

def client(key = "bsk_test_full", **options)
  BlackSheepHub::Client.new(key, base_url: ENV.fetch("HUB_TEST_URL"), **options)
end

def same(want, got) = want == got || raise("wanted #{want.inspect}, got #{got.inspect}")

def refused
  yield
rescue BlackSheepHub::Error => e
  e
else
  raise "it was not refused"
end

hub = client
every(hub)
every(client("bsk_test_empty"))

Samples.connect
examples(hub)
%i[read write errors buy].each { |name| Samples.public_send(name, hub) }

same [1, 2, 3, 4, 5], hub.contacts.all(limit: 2).map { |c| c[:id] }

made = hub.contacts.create(first_name: "Zoë", email: nil)
same ["Zoë", nil, true], [made[:first_name], made[:email], !made[:phone].nil?]
same nil, hub.contacts.update(3, phone: nil)[:phone]

error = refused { hub.contacts.get(404) }
same [404, "not_found", "contact_id", "req_mock"], [error.status, error.code, error.field, error.request_id]
same "unauthenticated", refused { client("wrong").contacts.get(7) }.code

same true, hub.contacts.get(429)[:id].positive?
same "Flaky", hub.contacts.create(first_name: "Flaky")[:first_name]
same "try 1", refused { hub.contacts.delete(502) }.message

away = BlackSheepHub::Client.new("bsk_test_x", base_url: "http://127.0.0.1:1", max_retries: 0)
error = refused { away.contacts.get(7) }
same [0, "connection"], [error.status, error.code]

body = JSON.generate(id: "evt_1", type: "contact.created", occurred_at: "2027-03-04T15:30:00Z", data: { id: 7 })
sign = ->(at) { "t=#{at},v1=#{OpenSSL::HMAC.hexdigest("SHA256", "whsec", "#{at}.#{body}")}" }
now = Time.now.to_i
same "contact.created", Samples.webhook(body, sign[now], "whsec")[:type]
same 7, BlackSheepHub.verify_webhook(body, sign[now], "whsec")[:data][:id]
[["#{body} ", sign[now]], [body, sign[now - 600]], [body, ""]].each do |payload, signature|
  same "bad_signature", refused { BlackSheepHub.verify_webhook(payload, signature, "whsec") }.code
end

puts "all good"
