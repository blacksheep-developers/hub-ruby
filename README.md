# The Black Sheep Hub API for Ruby

Work with one StepStone agent's CRM: contacts, tasks, deals, appointments, campaigns and lead lists.

[Documentation](https://theblacksheephub.com/developers/docs) · [Get a key](https://theblacksheephub.com/developers)

## Install

```bash
gem install blacksheep-hub
```

Needs Ruby 3.1 or newer.

## Use it

```ruby
require "blacksheep_hub"

hub = BlackSheepHub::Client.new(ENV.fetch("HUB_API_KEY"))

hub.contacts.all(q: "Garcia").each do |contact|
  puts "#{contact[:first_name]} #{contact[:phone]}"
end
```

A `bsk_test_` key works with made-up data. A `bsk_live_` key works with the agent's real CRM, once the agent and StepStone have approved your app. Keep keys on your server, never in a web page or a phone app.

## Add and change

```ruby
contact = hub.contacts.create(first_name: "Ana", email: "ana@example.com")
hub.tasks.create(title: "Call Ana", contact_id: contact[:id], due_date: "2027-03-04")
hub.contacts.update(contact[:id], city: "Waco", phone: nil) # nil empties a value
```

## Errors

```ruby
begin
  hub.contacts.get(404)
rescue BlackSheepHub::Error => e
  puts "#{e.status} #{e.code} #{e.message} #{e.request_id}"
end
```

Calls that are safe to repeat are tried up to two more times when the Hub is busy or cannot be reached.

## Buying leads

```ruby
key = "order-1042" # your own order number: send it again if you retry
order = hub.lists.buy(7, max_leads: 10, idempotency_key: key)
puts "#{order[:bought]} #{order[:cost_cents]}"
```

This spends the agent's money. The key makes sure one order is placed once, however many times you send it.

## Webhooks

```ruby
# body: the raw request body. signature: the Hub-Signature header.
event = BlackSheepHub.verify_webhook(body, signature, secret)
puts "#{event[:type]} #{event[:data][:id]}"
```

An error here means the notice did not come from the Hub: answer 400 and ignore it.

## Changing this library

It is made from the API's own description, so changes made here are overwritten. Tell us about a problem in Issues. MIT license.
