# frozen_string_literal: true

# Made by sdks/generate.py from the API description. Change that, not this.

def examples(hub)
  # all reads every page. list reads one.
  hub.contacts.all.each do |contact|
    puts "#{contact[:id]} #{contact[:first_name]}"
  end
  contact = hub.contacts.create(
    first_name: "Ana",
    last_name: "Garcia",
    email: "ana@example.com"
  )
  puts "#{contact[:id]} #{contact[:first_name]}"
  contact = hub.contacts.get(4021)
  puts "#{contact[:id]} #{contact[:first_name]}"
  contact = hub.contacts.update(4021, last_name: "Garcia")
  puts "#{contact[:id]} #{contact[:first_name]}"
  hub.contacts.delete(4021)
  contact = hub.contacts.merge(4021, duplicate_id: 4022)
  puts "#{contact[:id]} #{contact[:first_name]}"
  hub.groups.list[:data].each do |group|
    puts "#{group[:id]} #{group[:name]}"
  end
  group = hub.groups.create(name: "Spring sellers", description: "Ask about the roof")
  puts "#{group[:id]} #{group[:name]}"
  group = hub.groups.get(7)
  puts "#{group[:id]} #{group[:name]}"
  hub.groups.delete(7)
  group = hub.groups.add_contacts(7, contact_ids: [4021])
  puts "#{group[:id]} #{group[:name]}"
  hub.groups.remove_contact(7, 4021)
  hub.notes.list(4021)[:data].each do |note|
    puts "#{note[:id]} #{note[:text]}"
  end
  note = hub.notes.create(4021, text: "Left a voicemail", pinned: false)
  puts "#{note[:id]} #{note[:text]}"
  # all reads every page. list reads one.
  hub.messages.all(4021).each do |message|
    puts "#{message[:id]} #{message[:text]}"
  end
  message = hub.messages.send(
    4021,
    channel: "text",
    text: "Is Thursday at 2 still good?",
    idempotency_key: "order-1042"
  )
  puts "#{message[:id]} #{message[:text]}"
  # all reads every page. list reads one.
  hub.tasks.all.each do |task|
    puts "#{task[:id]} #{task[:title]}"
  end
  task = hub.tasks.create(
    title: "Call Ana",
    description: "Ask about the roof",
    due_date: "2027-03-04"
  )
  puts "#{task[:id]} #{task[:title]}"
  hub.tasks.people[:data].each do |person|
    puts "#{person[:id]} #{person[:name]}"
  end
  task = hub.tasks.get(7)
  puts "#{task[:id]} #{task[:title]}"
  task = hub.tasks.update(7, description: "Ask about the roof")
  puts "#{task[:id]} #{task[:title]}"
  hub.tasks.delete(7)
  # all reads every page. list reads one.
  hub.reminders.all.each do |reminder|
    puts "#{reminder[:id]} #{reminder[:title]}"
  end
  reminder = hub.reminders.create(
    title: "Call Ana",
    remind_at: "2027-03-04T14:30:00-06:00",
    description: "Ask about the roof",
    contact_id: 4021
  )
  puts "#{reminder[:id]} #{reminder[:title]}"
  reminder = hub.reminders.get(7)
  puts "#{reminder[:id]} #{reminder[:title]}"
  reminder = hub.reminders.update(7, title: "Call Ana")
  puts "#{reminder[:id]} #{reminder[:title]}"
  hub.reminders.delete(7)
  hub.pipelines.list[:data].each do |pipeline|
    puts "#{pipeline[:id]} #{pipeline[:name]}"
  end
  # all reads every page. list reads one.
  hub.deals.all.each do |deal|
    puts "#{deal[:id]} #{deal[:title]}"
  end
  deal = hub.deals.create(
    title: "100 Sample St",
    description: "Listing for Ana Garcia",
    deal_type: "Listing"
  )
  puts "#{deal[:id]} #{deal[:title]}"
  deal = hub.deals.get(7)
  puts "#{deal[:id]} #{deal[:title]}"
  deal = hub.deals.update(7, description: "Listing for Ana Garcia")
  puts "#{deal[:id]} #{deal[:title]}"
  hub.deals.delete(7)
  # all reads every page. list reads one.
  hub.appointments.all.each do |appointment|
    puts "#{appointment[:id]} #{appointment[:status]}"
  end
  appointment = hub.appointments.create(
    contact_id: 4021,
    starts_at: "2027-03-04T14:30:00-06:00",
    place: "100 Sample St",
    note: "Bring the listing packet"
  )
  puts "#{appointment[:id]} #{appointment[:status]}"
  appointment = hub.appointments.get(7)
  puts "#{appointment[:id]} #{appointment[:status]}"
  appointment = hub.appointments.move(7, starts_at: "2027-03-04T14:30:00-06:00")
  puts "#{appointment[:id]} #{appointment[:status]}"
  appointment = hub.appointments.cancel(7)
  puts "#{appointment[:id]} #{appointment[:status]}"
  hub.campaigns.list[:data].each do |campaign|
    puts "#{campaign[:id]} #{campaign[:name]}"
  end
  # list_contacts_all reads every page. list_contacts reads one.
  hub.campaigns.list_contacts_all(7).each do |member|
    puts "#{member[:contact_id]} #{member[:status]}"
  end
  member = hub.campaigns.add_contact(7, contact_id: 4021)
  puts "#{member[:contact_id]} #{member[:status]}"
  hub.campaigns.stop_contact(7, 4021)
  hub.lists.list[:data].each do |lead_list|
    puts "#{lead_list[:id]} #{lead_list[:name]}"
  end
  # list_contacts_all reads every page. list_contacts reads one.
  hub.lists.list_contacts_all(7).each do |contact|
    puts "#{contact[:id]} #{contact[:first_name]}"
  end
  order = hub.lists.buy(7, max_leads: 10, idempotency_key: "order-1042")
  puts "#{order[:bought]} #{order[:cost_cents]}"
  analysis = hub.homes.analyze_deal(
    address: "100 Sample St, Austin, TX 78701",
    price_cents: 17000000,
    arv_cents: 41000000
  )
  puts "#{analysis[:best_plan]} #{analysis[:condition]}"
  record = hub.homes.get_property_record(
    address: "100 Sample St, Austin, TX 78701",
    zip: "78701"
  )
  puts "#{record[:owner_name]} #{record[:year_built]}"
  me = hub.account.me
  puts "#{me[:app]} #{me[:mode]}"
  profile = hub.account.profile
  puts "#{profile[:name]} #{profile[:email]}"
  # all reads every page. list reads one.
  hub.transactions.all.each do |transaction|
    puts "#{transaction[:id]} #{transaction[:status]}"
  end
  hub.events.list[:data].each do |hub_event|
    puts "#{hub_event[:id]} #{hub_event[:title]}"
  end
  hub.classes.list[:data].each do |ce_class|
    puts "#{ce_class[:id]} #{ce_class[:name]}"
  end
  report = hub.reports.kpis
  puts "#{report[:from_month]} #{report[:to_month]}"
  hub.reports.marketing[:data].each do |row|
    puts "#{row[:name]} #{row[:profit_cents]}"
  end
  # mail_campaigns_all reads every page. mail_campaigns reads one.
  hub.reports.mail_campaigns_all.each do |mail_campaign|
    puts "#{mail_campaign[:name]} #{mail_campaign[:responses]}"
  end
  mail_campaign = hub.reports.mail_campaign(7)
  puts "#{mail_campaign[:name]} #{mail_campaign[:responses]}"
  hub.webhooks.list[:data].each do |webhook|
    puts "#{webhook[:id]} #{webhook[:status]}"
  end
  webhook = hub.webhooks.create(
    url: "https://example.com/hub-webhook",
    events: ["contact.created", "task.completed"]
  )
  puts "#{webhook[:id]} #{webhook[:secret]}"
  hub.webhooks.delete(7)
  webhook = hub.webhooks.enable(7)
  puts "#{webhook[:id]} #{webhook[:status]}"
  ping = hub.webhooks.test(7)
  puts "#{ping[:event_id]}"
  # deliveries_all reads every page. deliveries reads one.
  hub.webhooks.deliveries_all(7).each do |delivery|
    puts "#{delivery[:event]} #{delivery[:status]}"
  end
end
