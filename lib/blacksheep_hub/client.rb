# frozen_string_literal: true

# Made by sdks/generate.py from the API description. Change that, not this.

module BlackSheepHub
  class Account
    def initialize(http)
      @http = http
    end

    # Check a key: its app, its permissions and its spending.
    def me
      @http.send_request("GET", "/me")
    end

    # Get the agent's profile. Needs `profile:read`.
    def profile
      @http.send_request("GET", "/profile")
    end
  end

  class Contacts
    def initialize(http)
      @http = http
    end

    # List contacts. Needs `contacts:read`.
    #   limit
    #   cursor
    #   email
    #   phone
    #   q: Name, company or address
    #   updated_since
    #   group_id
    def list(**query)
      @http.send_request("GET", "/contacts", query: query)
    end

    # List contacts, page after page: an Enumerator. Needs `contacts:read`.
    def all(**query)
      @http.pages("/contacts", query)
    end

    # Add a contact. Needs `contacts:write`.
    #   last_name
    #   email
    #   phone
    #   phone_secondary
    #   company
    #   job_title
    #   address
    #   city
    #   state
    #   zip
    #   country
    #   source: Where this person came from
    #   notes
    #   type: Buyer, Seller, Lead and so on
    #   first_name (needed)
    def create(idempotency_key: nil, **body)
      @http.send_request("POST", "/contacts", key: idempotency_key || SecureRandom.uuid, body: body)
    end

    # Get a contact. Needs `contacts:read`.
    def get(contact_id)
      @http.send_request("GET", "/contacts/#{BlackSheepHub.part(contact_id)}")
    end

    # Change a contact. Needs `contacts:write`.
    #   last_name
    #   email
    #   phone
    #   phone_secondary
    #   company
    #   job_title
    #   address
    #   city
    #   state
    #   zip
    #   country
    #   source: Where this person came from
    #   notes
    #   type: Buyer, Seller, Lead and so on
    #   first_name
    def update(contact_id, **body)
      @http.send_request("PATCH", "/contacts/#{BlackSheepHub.part(contact_id)}", body: body)
    end

    # Remove a contact. Needs `contacts:write`.
    def delete(contact_id)
      @http.send_request("DELETE", "/contacts/#{BlackSheepHub.part(contact_id)}")
    end
  end

  class Groups
    def initialize(http)
      @http = http
    end

    # List groups. Needs `contacts:read`.
    def list
      @http.send_request("GET", "/groups")
    end

    # Add a group. Needs `contacts:write`.
    #   name (needed)
    #   description
    def create(idempotency_key: nil, **body)
      @http.send_request("POST", "/groups", key: idempotency_key || SecureRandom.uuid, body: body)
    end

    # Get a group. Needs `contacts:read`.
    def get(group_id)
      @http.send_request("GET", "/groups/#{BlackSheepHub.part(group_id)}")
    end

    # Remove a group. Its contacts stay. Needs `contacts:write`.
    def delete(group_id)
      @http.send_request("DELETE", "/groups/#{BlackSheepHub.part(group_id)}")
    end

    # Put contacts in a group. Needs `contacts:write`.
    #   contact_ids (needed)
    def add_contacts(group_id, idempotency_key: nil, **body)
      @http.send_request("POST", "/groups/#{BlackSheepHub.part(group_id)}/contacts", key: idempotency_key || SecureRandom.uuid, body: body)
    end

    # Take a contact out of a group. Needs `contacts:write`.
    def remove_contact(group_id, contact_id)
      @http.send_request("DELETE", "/groups/#{BlackSheepHub.part(group_id)}/contacts/#{BlackSheepHub.part(contact_id)}")
    end
  end

  class Notes
    def initialize(http)
      @http = http
    end

    # List a contact's notes. Needs `notes:read`.
    def list(contact_id)
      @http.send_request("GET", "/contacts/#{BlackSheepHub.part(contact_id)}/notes")
    end

    # Add a note to a contact. Needs `notes:write`.
    #   text (needed)
    #   pinned: Keep it above the other notes
    def create(contact_id, idempotency_key: nil, **body)
      @http.send_request("POST", "/contacts/#{BlackSheepHub.part(contact_id)}/notes", key: idempotency_key || SecureRandom.uuid, body: body)
    end
  end

  class Tasks
    def initialize(http)
      @http = http
    end

    # List tasks. Needs `tasks:read`.
    #   limit
    #   cursor
    #   status
    #   contact_id
    #   due_before
    def list(**query)
      @http.send_request("GET", "/tasks", query: query)
    end

    # List tasks, page after page: an Enumerator. Needs `tasks:read`.
    def all(**query)
      @http.pages("/tasks", query)
    end

    # Add a task. Needs `tasks:write`.
    #   description
    #   due_date
    #   due_time: 24 hour, Central: 14:30
    #   priority
    #   title (needed)
    #   contact_id
    def create(idempotency_key: nil, **body)
      @http.send_request("POST", "/tasks", key: idempotency_key || SecureRandom.uuid, body: body)
    end

    # Get a task. Needs `tasks:read`.
    def get(task_id)
      @http.send_request("GET", "/tasks/#{BlackSheepHub.part(task_id)}")
    end

    # Change, finish or reopen a task. Needs `tasks:write`.
    #   description
    #   due_date
    #   due_time: 24 hour, Central: 14:30
    #   priority
    #   title
    #   completed: true finishes it, false reopens it
    def update(task_id, **body)
      @http.send_request("PATCH", "/tasks/#{BlackSheepHub.part(task_id)}", body: body)
    end

    # Remove a task. Needs `tasks:write`.
    def delete(task_id)
      @http.send_request("DELETE", "/tasks/#{BlackSheepHub.part(task_id)}")
    end
  end

  class Reminders
    def initialize(http)
      @http = http
    end

    # List reminders. Needs `reminders:read`.
    #   limit
    #   cursor
    #   completed
    def list(**query)
      @http.send_request("GET", "/reminders", query: query)
    end

    # List reminders, page after page: an Enumerator. Needs `reminders:read`.
    def all(**query)
      @http.pages("/reminders", query)
    end

    # Add a reminder. Needs `reminders:write`.
    #   title (needed)
    #   remind_at (needed): With an offset: 2027-02-03T09:00:00-06:00
    #   description
    #   contact_id
    #   repeats
    #   email: Email the agent too, not only the Hub's bell
    def create(idempotency_key: nil, **body)
      @http.send_request("POST", "/reminders", key: idempotency_key || SecureRandom.uuid, body: body)
    end

    # Get a reminder. Needs `reminders:read`.
    def get(reminder_id)
      @http.send_request("GET", "/reminders/#{BlackSheepHub.part(reminder_id)}")
    end

    # Change, finish or reopen a reminder. Needs `reminders:write`.
    #   title
    #   remind_at
    #   description
    #   completed
    def update(reminder_id, **body)
      @http.send_request("PATCH", "/reminders/#{BlackSheepHub.part(reminder_id)}", body: body)
    end

    # Remove a reminder. Needs `reminders:write`.
    def delete(reminder_id)
      @http.send_request("DELETE", "/reminders/#{BlackSheepHub.part(reminder_id)}")
    end
  end

  class Pipelines
    def initialize(http)
      @http = http
    end

    # List pipelines and their stages. Needs `deals:read`.
    def list
      @http.send_request("GET", "/pipelines")
    end
  end

  class Deals
    def initialize(http)
      @http = http
    end

    # List deals. Needs `deals:read`.
    #   limit
    #   cursor
    #   pipeline_id
    #   contact_id
    #   archived
    def list(**query)
      @http.send_request("GET", "/deals", query: query)
    end

    # List deals, page after page: an Enumerator. Needs `deals:read`.
    def all(**query)
      @http.pages("/deals", query)
    end

    # Add a deal. Needs `deals:write`.
    #   description
    #   deal_type
    #   contact_id
    #   pipeline_id: Leave out for the agent's default
    #   stage_id: Leave out for the first stage
    #   expected_close_date
    #   property_address
    #   property_city
    #   property_state_id: Texas is 51
    #   property_zip
    #   arv_cents
    #   asking_price_cents
    #   repair_estimate_cents
    #   offer_cash_cents
    #   source
    #   probability
    #   priority
    #   earnest_money_due_date: Earnest money and option fee
    #   option_end_date: End of the option period
    #   inspection_date: Inspection or walkthrough
    #   title_commitment_due_date: Title commitment
    #   title_objection_due_date: Title objections
    #   financing_due_date: Financing approval
    #   assignment_due_date: Assignment signed by
    #   buyer_earnest_money_due_date: Your buyer's earnest money
    #   dates_done: The dates already met. Replaces the list
    #   title (needed)
    #   value_cents
    def create(idempotency_key: nil, **body)
      @http.send_request("POST", "/deals", key: idempotency_key || SecureRandom.uuid, body: body)
    end

    # Get a deal. Needs `deals:read`.
    def get(deal_id)
      @http.send_request("GET", "/deals/#{BlackSheepHub.part(deal_id)}")
    end

    # Change or move a deal. Needs `deals:write`.
    #   description
    #   deal_type
    #   contact_id
    #   pipeline_id: Leave out for the agent's default
    #   stage_id: Leave out for the first stage
    #   expected_close_date
    #   property_address
    #   property_city
    #   property_state_id: Texas is 51
    #   property_zip
    #   arv_cents
    #   asking_price_cents
    #   repair_estimate_cents
    #   offer_cash_cents
    #   source
    #   probability
    #   priority
    #   earnest_money_due_date: Earnest money and option fee
    #   option_end_date: End of the option period
    #   inspection_date: Inspection or walkthrough
    #   title_commitment_due_date: Title commitment
    #   title_objection_due_date: Title objections
    #   financing_due_date: Financing approval
    #   assignment_due_date: Assignment signed by
    #   buyer_earnest_money_due_date: Your buyer's earnest money
    #   dates_done: The dates already met. Replaces the list
    #   title
    #   value_cents
    def update(deal_id, **body)
      @http.send_request("PATCH", "/deals/#{BlackSheepHub.part(deal_id)}", body: body)
    end

    # Remove a deal. Needs `deals:write`.
    def delete(deal_id)
      @http.send_request("DELETE", "/deals/#{BlackSheepHub.part(deal_id)}")
    end
  end

  class Appointments
    def initialize(http)
      @http = http
    end

    # List appointments. Needs `appointments:read`.
    #   limit
    #   cursor
    #   contact_id
    #   status
    #   starts_after
    def list(**query)
      @http.send_request("GET", "/appointments", query: query)
    end

    # List appointments, page after page: an Enumerator. Needs `appointments:read`.
    def all(**query)
      @http.pages("/appointments", query)
    end

    # Book an appointment. Needs `appointments:write`.
    #   contact_id (needed)
    #   starts_at (needed): With an offset: 2027-02-03T09:00:00-06:00
    #   place
    #   note: For the agent. The contact never sees it.
    #   tell_contact: Text or email the contact as the agent, now and before the visit
    def create(idempotency_key: nil, **body)
      @http.send_request("POST", "/appointments", key: idempotency_key || SecureRandom.uuid, body: body)
    end

    # Get an appointment. Needs `appointments:read`.
    def get(appointment_id)
      @http.send_request("GET", "/appointments/#{BlackSheepHub.part(appointment_id)}")
    end

    # Move an appointment to another time. Needs `appointments:write`.
    #   starts_at (needed)
    def move(appointment_id, **body)
      @http.send_request("PATCH", "/appointments/#{BlackSheepHub.part(appointment_id)}", body: body)
    end

    # Cancel an appointment. Needs `appointments:write`.
    def cancel(appointment_id, idempotency_key: nil)
      @http.send_request("POST", "/appointments/#{BlackSheepHub.part(appointment_id)}/cancel", key: idempotency_key || SecureRandom.uuid)
    end
  end

  class Campaigns
    def initialize(http)
      @http = http
    end

    # List campaigns. Needs `campaigns:read`.
    def list
      @http.send_request("GET", "/campaigns")
    end

    # List who is in a campaign. Needs `campaigns:read`.
    #   limit
    #   cursor
    def list_contacts(campaign_id, **query)
      @http.send_request("GET", "/campaigns/#{BlackSheepHub.part(campaign_id)}/contacts", query: query)
    end

    # List who is in a campaign, page after page: an Enumerator. Needs `campaigns:read`.
    def list_contacts_all(campaign_id, **query)
      @http.pages("/campaigns/#{BlackSheepHub.part(campaign_id)}/contacts", query)
    end

    # Put a contact in a campaign. Needs `campaigns:write`.
    #   contact_id (needed)
    def add_contact(campaign_id, idempotency_key: nil, **body)
      @http.send_request("POST", "/campaigns/#{BlackSheepHub.part(campaign_id)}/contacts", key: idempotency_key || SecureRandom.uuid, body: body)
    end

    # Stop a campaign for a contact. Needs `campaigns:write`.
    def stop_contact(campaign_id, contact_id)
      @http.send_request("DELETE", "/campaigns/#{BlackSheepHub.part(campaign_id)}/contacts/#{BlackSheepHub.part(contact_id)}")
    end
  end

  class Lists
    def initialize(http)
      @http = http
    end

    # List lead lists. Needs `lists:read`.
    def list
      @http.send_request("GET", "/lists")
    end

    # List who is on a lead list. Needs `lists:read`.
    #   limit
    #   cursor
    def list_contacts(list_id, **query)
      @http.send_request("GET", "/lists/#{BlackSheepHub.part(list_id)}/contacts", query: query)
    end

    # List who is on a lead list, page after page: an Enumerator. Needs `lists:read`.
    def list_contacts_all(list_id, **query)
      @http.pages("/lists/#{BlackSheepHub.part(list_id)}/contacts", query)
    end

    # Buy more leads for a list, from the agent's wallet. Needs `leads:buy`.
    #   max_leads (needed): The most to buy now
    def buy(list_id, idempotency_key: nil, **body)
      @http.send_request("POST", "/lists/#{BlackSheepHub.part(list_id)}/buy", key: idempotency_key || SecureRandom.uuid, body: body)
    end
  end

  class Homes
    def initialize(http)
      @http = http
    end

    # Analyze a deal. Needs `analysis:read`.
    #   address (needed): Street, city and ZIP code: 100 Sample St, Austin, TX 78701
    #   price_cents: What you would pay for it
    #   repairs_cents: Repairs to make it like new, before any cushion. The agent's cushion, 10% unless they changed it, is added.
    #   arv_cents: Worth fixed up
    #   as_is_cents: Worth today
    #   rent_cents: Rent a month
    #   condition: A is like new, C needs cosmetic work, F is a gut job
    #   beds
    #   baths
    #   sqft
    #   year_built
    def analyze_deal(**body)
      @http.send_request("POST", "/deal-analysis", body: body)
    end

    # Look up a county property record. Needs `property:read`.
    #   address (needed): The street address, with any unit: 100 Sample St
    #   zip (needed): Its five digit ZIP code
    def get_property_record(**body)
      @http.send_request("POST", "/property-record", body: body)
    end
  end

  class Transactions
    def initialize(http)
      @http = http
    end

    # List the agent's own transactions. Needs `transactions:read`.
    #   status
    #   limit
    #   cursor
    def list(**query)
      @http.send_request("GET", "/transactions", query: query)
    end

    # List the agent's own transactions, page after page: an Enumerator. Needs `transactions:read`.
    def all(**query)
      @http.pages("/transactions", query)
    end
  end

  class Events
    def initialize(http)
      @http = http
    end

    # List upcoming Hub events. Needs `events:read`.
    def list
      @http.send_request("GET", "/events")
    end
  end

  class Classes
    def initialize(http)
      @http = http
    end

    # List upcoming CE classes. Needs `classes:read`.
    def list
      @http.send_request("GET", "/classes")
    end
  end

  class Webhooks
    def initialize(http)
      @http = http
    end

    # List webhooks. Needs `webhooks:manage`.
    def list
      @http.send_request("GET", "/webhooks")
    end

    # Add a webhook. Needs `webhooks:manage`.
    #   url (needed): An https:// address of yours
    #   events (needed): Any of: contact.created, contact.updated, contact.deleted, task.created, task.updated, task.completed, task.deleted, deal.created, deal.updated, deal.deleted, appointment.created, appointment.updated
    def create(**body)
      @http.send_request("POST", "/webhooks", body: body)
    end

    # Remove a webhook. Needs `webhooks:manage`.
    def delete(webhook_id)
      @http.send_request("DELETE", "/webhooks/#{BlackSheepHub.part(webhook_id)}")
    end

    # Turn a webhook back on. Needs `webhooks:manage`.
    def enable(webhook_id)
      @http.send_request("POST", "/webhooks/#{BlackSheepHub.part(webhook_id)}/enable")
    end

    # Send a test notice. Needs `webhooks:manage`.
    def test(webhook_id, idempotency_key: nil)
      @http.send_request("POST", "/webhooks/#{BlackSheepHub.part(webhook_id)}/test", key: idempotency_key || SecureRandom.uuid)
    end

    # See what was sent and what you answered. Needs `webhooks:manage`.
    #   limit
    #   cursor
    def deliveries(webhook_id, **query)
      @http.send_request("GET", "/webhooks/#{BlackSheepHub.part(webhook_id)}/deliveries", query: query)
    end

    # See what was sent and what you answered, page after page: an Enumerator. Needs `webhooks:manage`.
    def deliveries_all(webhook_id, **query)
      @http.pages("/webhooks/#{BlackSheepHub.part(webhook_id)}/deliveries", query)
    end
  end

  # One agent's Hub. Make a key at theblacksheephub.com/developers.
  class Client
    attr_reader :account, :contacts, :groups, :notes, :tasks, :reminders, :pipelines, :deals, :appointments, :campaigns, :lists, :homes, :transactions, :events, :classes, :webhooks

    # Options: base_url, timeout (seconds) and max_retries.
    def initialize(api_key, **options)
      http = Http.new(api_key, **options)
      @account = Account.new(http)
      @contacts = Contacts.new(http)
      @groups = Groups.new(http)
      @notes = Notes.new(http)
      @tasks = Tasks.new(http)
      @reminders = Reminders.new(http)
      @pipelines = Pipelines.new(http)
      @deals = Deals.new(http)
      @appointments = Appointments.new(http)
      @campaigns = Campaigns.new(http)
      @lists = Lists.new(http)
      @homes = Homes.new(http)
      @transactions = Transactions.new(http)
      @events = Events.new(http)
      @classes = Classes.new(http)
      @webhooks = Webhooks.new(http)
    end

    def inspect = "#<#{self.class.name}>"
  end
end
