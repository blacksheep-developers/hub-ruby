# frozen_string_literal: true

# Made by sdks/generate.py from the API description. Change that, not this.

def every(hub)
  hub.contacts.list(limit: 7, cursor: "0", email: "Zoë & Co", phone: "Zoë & Co", q: "Zoë & Co", updated_since: "2027-03-04T15:30:00-06:00", group_id: 7)
  hub.contacts.all(limit: 7, email: "Zoë & Co", phone: "Zoë & Co", q: "Zoë & Co", updated_since: "2027-03-04T15:30:00-06:00", group_id: 7).to_a
  hub.contacts.create(last_name: "Zoë & Co", email: "Zoë & Co", phone: "Zoë & Co", phone_secondary: "Zoë & Co", company: "Zoë & Co", job_title: "Zoë & Co", address: "Zoë & Co", city: "Zoë & Co", state: "Zoë & Co", zip: "Zoë & Co", country: "Zoë & Co", source: "Zoë & Co", marketing_channel: "Zoë & Co", marketing_campaign: "Zoë & Co", notes: "Zoë & Co", type: "Zoë & Co", stage: "prospect", tags: ["Zoë & Co"], do_not_contact: true, text_opt_out: true, email_opt_out: true, first_name: "Zoë & Co")
  hub.contacts.get(7)
  hub.contacts.update(7, last_name: "Zoë & Co", email: "Zoë & Co", phone: "Zoë & Co", phone_secondary: "Zoë & Co", company: "Zoë & Co", job_title: "Zoë & Co", address: "Zoë & Co", city: "Zoë & Co", state: "Zoë & Co", zip: "Zoë & Co", country: "Zoë & Co", source: "Zoë & Co", marketing_channel: "Zoë & Co", marketing_campaign: "Zoë & Co", notes: "Zoë & Co", type: "Zoë & Co", stage: "prospect", tags: ["Zoë & Co"], do_not_contact: true, text_opt_out: true, email_opt_out: true, first_name: "Zoë & Co", add_tags: ["Zoë & Co"], remove_tags: ["Zoë & Co"])
  hub.contacts.delete(7)
  hub.contacts.merge(7, duplicate_id: 7)
  hub.groups.list
  hub.groups.create(name: "Zoë & Co", description: "Zoë & Co")
  hub.groups.get(7)
  hub.groups.delete(7)
  hub.groups.add_contacts(7, contact_ids: [7])
  hub.groups.remove_contact(7, 7)
  hub.notes.list(7)
  hub.notes.create(7, text: "Zoë & Co", pinned: true)
  hub.messages.list(7, limit: 7, cursor: "0")
  hub.messages.all(7, limit: 7).to_a
  hub.messages.send(7, channel: "text", text: "Zoë & Co", subject: "Zoë & Co")
  hub.tasks.list(limit: 7, cursor: "0", status: "pending", contact_id: 7, due_before: "2027-03-04")
  hub.tasks.all(limit: 7, status: "pending", contact_id: 7, due_before: "2027-03-04").to_a
  hub.tasks.create(description: "Zoë & Co", due_date: "2027-03-04", due_time: "Zoë & Co", priority: "low", assigned_to: 7, title: "Zoë & Co", contact_id: 7)
  hub.tasks.people
  hub.tasks.get(7)
  hub.tasks.update(7, description: "Zoë & Co", due_date: "2027-03-04", due_time: "Zoë & Co", priority: "low", assigned_to: 7, title: "Zoë & Co", completed: true)
  hub.tasks.delete(7)
  hub.reminders.list(limit: 7, cursor: "0", completed: true)
  hub.reminders.all(limit: 7, completed: true).to_a
  hub.reminders.create(title: "Zoë & Co", remind_at: "2027-03-04T15:30:00-06:00", description: "Zoë & Co", contact_id: 7, repeats: "one_time", email: true)
  hub.reminders.get(7)
  hub.reminders.update(7, title: "Zoë & Co", remind_at: "2027-03-04T15:30:00-06:00", description: "Zoë & Co", completed: true)
  hub.reminders.delete(7)
  hub.pipelines.list
  hub.deals.list(limit: 7, cursor: "0", pipeline_id: 7, contact_id: 7, archived: true)
  hub.deals.all(limit: 7, pipeline_id: 7, contact_id: 7, archived: true).to_a
  hub.deals.create(description: "Zoë & Co", deal_type: "Zoë & Co", contact_id: 7, pipeline_id: 7, stage_id: 7, expected_close_date: "2027-03-04", property_address: "Zoë & Co", property_city: "Zoë & Co", property_state_id: 7, property_zip: "Zoë & Co", arv_cents: 7, asking_price_cents: 7, repair_estimate_cents: 7, offer_cash_cents: 7, buy_price_cents: 7, resale_price_cents: 7, closing_costs_cents: 7, source: "Zoë & Co", probability: 7, priority: "low", earnest_money_due_date: "2027-03-04", option_end_date: "2027-03-04", inspection_date: "2027-03-04", title_commitment_due_date: "2027-03-04", title_objection_due_date: "2027-03-04", financing_due_date: "2027-03-04", assignment_due_date: "2027-03-04", buyer_earnest_money_due_date: "2027-03-04", a_to_b_closing_date: "2027-03-04", b_to_c_closing_date: "2027-03-04", dates_done: ["earnest_money_due_date"], title: "Zoë & Co", value_cents: 7)
  hub.deals.get(7)
  hub.deals.update(7, description: "Zoë & Co", deal_type: "Zoë & Co", contact_id: 7, pipeline_id: 7, stage_id: 7, expected_close_date: "2027-03-04", property_address: "Zoë & Co", property_city: "Zoë & Co", property_state_id: 7, property_zip: "Zoë & Co", arv_cents: 7, asking_price_cents: 7, repair_estimate_cents: 7, offer_cash_cents: 7, buy_price_cents: 7, resale_price_cents: 7, closing_costs_cents: 7, source: "Zoë & Co", probability: 7, priority: "low", earnest_money_due_date: "2027-03-04", option_end_date: "2027-03-04", inspection_date: "2027-03-04", title_commitment_due_date: "2027-03-04", title_objection_due_date: "2027-03-04", financing_due_date: "2027-03-04", assignment_due_date: "2027-03-04", buyer_earnest_money_due_date: "2027-03-04", a_to_b_closing_date: "2027-03-04", b_to_c_closing_date: "2027-03-04", dates_done: ["earnest_money_due_date"], title: "Zoë & Co", value_cents: 7)
  hub.deals.delete(7)
  hub.appointments.list(limit: 7, cursor: "0", contact_id: 7, status: "set", starts_after: "2027-03-04T15:30:00-06:00")
  hub.appointments.all(limit: 7, contact_id: 7, status: "set", starts_after: "2027-03-04T15:30:00-06:00").to_a
  hub.appointments.create(contact_id: 7, starts_at: "2027-03-04T15:30:00-06:00", place: "Zoë & Co", note: "Zoë & Co", tell_contact: true)
  hub.appointments.get(7)
  hub.appointments.move(7, starts_at: "2027-03-04T15:30:00-06:00")
  hub.appointments.cancel(7)
  hub.campaigns.list
  hub.campaigns.list_contacts(7, limit: 7, cursor: "0")
  hub.campaigns.list_contacts_all(7, limit: 7).to_a
  hub.campaigns.add_contact(7, contact_id: 7)
  hub.campaigns.stop_contact(7, 7)
  hub.lists.list
  hub.lists.list_contacts(7, limit: 7, cursor: "0")
  hub.lists.list_contacts_all(7, limit: 7).to_a
  hub.lists.buy(7, max_leads: 7)
  hub.homes.analyze_deal(address: "Zoë & Co", price_cents: 7, repairs_cents: 7, arv_cents: 7, as_is_cents: 7, rent_cents: 7, condition: "A", beds: 7, baths: 1.5, sqft: 7, year_built: 7)
  hub.homes.get_property_record(address: "Zoë & Co", zip: "Zoë & Co")
  hub.account.me
  hub.account.profile
  hub.transactions.list(status: "open", limit: 7, cursor: "0")
  hub.transactions.all(status: "open", limit: 7).to_a
  hub.events.list
  hub.classes.list
  hub.reports.kpis(from_month: "Zoë & Co", to_month: "Zoë & Co", source: "Zoë & Co")
  hub.reports.marketing(by: "source", period: "30_days")
  hub.reports.mail_campaigns(limit: 7, cursor: "0", status: "draft")
  hub.reports.mail_campaigns_all(limit: 7, status: "draft").to_a
  hub.reports.mail_campaign(7)
  hub.webhooks.list
  hub.webhooks.create(url: "Zoë & Co", events: ["Zoë & Co"])
  hub.webhooks.delete(7)
  hub.webhooks.enable(7)
  hub.webhooks.test(7)
  hub.webhooks.deliveries(7, limit: 7, cursor: "0")
  hub.webhooks.deliveries_all(7, limit: 7).to_a
end
