# Part 1 – Product Brief

## Product

A Bed & Breakfast website where guests can view rooms, see the price per night, check the location and contact details, and book a room for specific dates. The owner manages rooms, bookings, messages and branding through an admin area.

## Users

| #   | User              | What they want                                                      |
| --- | ----------------- | ------------------------------------------------------------------- |
| 1   | **Guest**         | Find a room, see the price, book it for chosen dates                |
| 2   | **Visitor**       | Ask the hotel a question through the contact form, without booking  |
| 3   | **Admin / owner** | Manage rooms, see bookings and messages, change the site's branding |

## Core flows

**Guest – book a room**
Home page → view rooms → choose a room → pick dates in the calendar → enter name, email, phone → **Reserve Now** → confirmation with the booked dates.

**Visitor – send a message**
Home page → contact form → enter name, email, phone, subject, message → **Submit** → "thank you" confirmation.

**Admin – manage the hotel**
`/admin` → log in → **Rooms** (add / edit / delete rooms) · **Report** (bookings on a calendar) · **Messages** (contact messages) · **Branding** (site details) → log out.

**Verified end to end:** a booking made as a guest (Single room, 5–6 Dec) appeared in **Report**, and a contact message ("Test message 1") appeared in **Messages**.

## Top 5 risks (highest first)

Ranked by **impact × likelihood** – loss of money and guest trust first.

| Rank | Risk                                                                       | Why it matters                                                         |
| ---- | -------------------------------------------------------------------------- | ---------------------------------------------------------------------- |
| 1    | **Same room booked twice for the same dates**                              | Two guests arrive for one room → angry customers, refunds, bad reviews |
| 2    | **Someone who is not the owner gets into the admin area**                  | They could change prices, delete rooms, or read guests' personal data  |
| 3    | **Wrong price or total shown**                                             | Hotel loses money, or the guest is overcharged and loses trust         |
| 4    | **Invalid dates accepted** (past dates, checkout before checkin, 0 nights) | Broken bookings, wrong bills, rooms blocked for nothing                |
| 5    | **Booking confirmed without any payment**                                  | Fake or spam bookings can block every room at no cost                  |

## Assumptions

- Prices are per night, in a single currency.
- Payment is taken at the hotel (there is no online payment step).
- There is one admin account for the owner.
- Checkout day is free for the next guest (a guest leaving on the 6th frees the room for a new arrival on the 6th).
- This is a shared demo environment whose data resets regularly.

## Questions for the product owner

1. A booking is confirmed with no payment – is payment taken at the hotel? How are fake bookings prevented?
2. Can a guest cancel or change a booking? How?
3. Is there a minimum or maximum length of stay?
4. Is the owner notified (e.g. by email) of a new booking or message, or only through the admin page?
5. Should one person be able to book the same room for overlapping dates?
