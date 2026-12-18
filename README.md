# CareTrack — Assisted Living Management System

## Project concept

CareTrack is a proposed Python application for assisted living staff to manage resident service appointments. Staff could schedule appointments, assign caregivers, attach services, and review workloads and service demand. This repository implements the relational database backend, not the app interface.

All sample names and appointment records are fictional.

## Schema (3NF)

| Table | Purpose | Primary key |
|---|---|---|
| residents | Stores resident names and admission dates | resident_id |
| caregivers | Stores staff names and job titles | caregiver_id |
| services | Defines the services the facility provides | service_id |
| appointments | Associates one resident and one caregiver with a date, time and status | appointment_id |
| appointment_services | Connects appointments and services without repeating fields | appointment_id + service_id |

Relationships:
- One resident can have many appointments; each appointment has one resident.
- One caregiver can have many appointments; each appointment has one caregiver.
- One appointment can include multiple services, and each service can be attached to multiple appointments. The appointment_services junction table resolves this many-to-many relationship.

The schema satisfies 1NF because each column stores a single value. It satisfies 2NF because non-key attributes depend on the entire primary key; the junction table has no non-key attributes. It satisfies 3NF because resident, caregiver and service details live in their own tables, with no non-key attributes depending on other non-key attributes. Foreign keys prevent orphaned records when SQLite foreign key enforcement is enabled. The composite key prevents duplicate service assignments.

## How to run

1. Open DB Browser for SQLite and click New Database. Save as caretrack.db and cancel the Create Table dialog if prompted.
2. Open the Execute SQL tab. Open or paste the contents of caretrack.sql into the editor.
3. Click Execute all SQL and then Write Changes to save the database.
4. Use Browse Data to inspect each table. To demonstrate individual results, select one complete SELECT query and execute the selected SQL.
5. Run against a new, empty database; this script intentionally does not delete existing tables.

## Analytical queries and expected results

1. **Caregiver workload:** Alicia Reed has 2 appointments (1 scheduled); Marcus Lee, Nina Patel and Jordan Miller each have 1; Sofia Garcia has 0. A LEFT JOIN keeps unassigned caregivers visible.
2. **Upcoming service schedule:** three scheduled appointments appear with residents, date, time, caregiver and service. This query joins all five tables.
3. **Service demand:** Meal Assistance and Medication Assistance are each requested twice and completed once. Mobility Assistance, Recreational Activity and Wellness Check appear once each. Cancelled appointments do not count.

## Project files

- caretrack.dbml — conceptual schema for dbdiagram.io
- caretrack_erd.pdf — independently rendered visual ERD
- caretrack.sql — CREATE TABLE, INSERT and SELECT statements

For a literal export of the dbdiagram.io canvas, import the DBML in dbdiagram.io and use its PDF export (if unavailable, use a print-to-PDF option if it captures the full canvas).
