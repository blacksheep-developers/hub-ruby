# frozen_string_literal: true

# The code shown in the README and at theblacksheephub.com/developers/docs. Tested with the rest.

require "blacksheep_hub"

module Samples
  module_function

  def connect
    # sample: connect
    hub = BlackSheepHub::Client.new(ENV.fetch("HUB_API_KEY"))
    # sample end
    hub
  end

  def read(hub)
    # sample: read
    hub.contacts.all(q: "Garcia").each do |contact|
      puts "#{contact[:first_name]} #{contact[:phone]}"
    end
    # sample end
  end

  def write(hub)
    # sample: write
    contact = hub.contacts.create(first_name: "Ana", email: "ana@example.com")
    hub.tasks.create(title: "Call Ana", contact_id: contact[:id], due_date: "2027-03-04")
    hub.contacts.update(contact[:id], city: "Waco", phone: nil) # nil empties a value
    # sample end
  end

  def errors(hub)
    # sample: errors
    begin
      hub.contacts.get(404)
    rescue BlackSheepHub::Error => e
      puts "#{e.status} #{e.code} #{e.message} #{e.request_id}"
    end
    # sample end
  end

  def buy(hub)
    # sample: buy
    key = "order-1042" # your own order number: send it again if you retry
    order = hub.lists.buy(7, max_leads: 10, idempotency_key: key)
    puts "#{order[:bought]} #{order[:cost_cents]}"
    # sample end
  end

  def webhook(body, signature, secret)
    # sample: webhook
    # body: the raw request body. signature: the Hub-Signature header.
    event = BlackSheepHub.verify_webhook(body, signature, secret)
    puts "#{event[:type]} #{event[:data][:id]}"
    # sample end
    event
  end
end
