# Employee Attendance System (PostgreSQL)

A relational database system for managing company structure, employees, attendance records, absences, and project assignments.

## Overview

This project was developed as a database design and SQL implementation assignment.  
It models a company environment including departments, employees, projects, attendance tracking, and absences.

The system is fully implemented in PostgreSQL and demonstrates relational database design, normalization, foreign key constraints, and structured SQL querying.

## Database Structure

The database includes the following core entities:

- **Spoločnosť (Company)**
- **Oddelenie (Department)**
- **Zamestnanec (Employee)**
- **Dochádzka (Attendance)**
- **Absencia (Absence)**
- **Projekt (Project)**
- **Zamestnanec_Projekt (Many-to-Many relationship)**

### Key Relationships

- One company → multiple departments
- One department → multiple employees
- Employee → attendance records
- Employee → absence records
- Employee ↔ projects (many-to-many)
- Self-referencing relationship for employee supervisor (id_nadriadený)

## Features

- Fully normalized relational schema
- Primary and foreign key constraints
- Self-referencing employee hierarchy
- Many-to-many project assignment
- Attendance tracking (arrival & departure)
- Absence tracking with status and reason
- Structured SQL scripts for schema creation and data manipulation

## Technologies

- PostgreSQL
- SQL
- Relational Database Design
- ER Modeling

## Learning Outcomes

- Designing normalized relational databases
- Implementing complex relationships (1:N, M:N, self-referencing)
- Writing structured SQL queries
- Managing constraints and referential integrity
- Translating ER model into physical database schema


## Author

Jozef Tirdil
