# Airline Management System

A Windows desktop application for managing flights, passengers, tickets and cancellations, built with C# WinForms (.NET Framework 4.7.2) and SQL Server LocalDB.

## Features
- Login with Admin and Employee roles
- Add, view, update and delete passengers
- Add, view, update and delete flights
- Book tickets
- Record ticket cancellations

## Project structure
| Path | Content |
|---|---|
| `src/AirlineManagementSystem/` | Application source |
| `database/` | Table definitions and demo data |
| `scripts/` | Build, run and screenshot script |
| `docs/screenshots/` | Screenshots of the forms |

## Run without Visual Studio
Requires Windows with .NET Framework 4.x and SQL Server Express LocalDB.

```powershell
powershell -ExecutionPolicy Bypass -STA -File .\scripts\run_and_screenshot.ps1
```

The script uses a separate `AirlineDemoDb` database. Demo logins: `admin` / `admin123` and `emp1` / `1234`.

## Run with Visual Studio
1. Create a database named `AirlineDb` on `(LocalDB)\MSSQLLocalDB`.
2. Run `database/schema.sql`, then `database/demo_data.sql`.
3. Open `AirlineManagementSystem.sln` and press F5.

## Notes
- Every form connects to `(LocalDB)\MSSQLLocalDB` with the connection string written in its own class.
- Cancelling a ticket adds a row to `CancelTbl` and removes the ticket from `TicketTbl`.
- There is no registration screen; users are added directly to `UserTbl`.
- Passwords are stored as plain text, so use demo accounts only.

## Screenshots
Produced by `scripts/run_and_screenshot.ps1` against the demo database.

| Login | Admin Dashboard | Employee Dashboard |
|---|---|---|
| ![Login](docs/screenshots/Login.png) | ![Admin Dashboard](docs/screenshots/AdminDashboard.png) | ![Employee Dashboard](docs/screenshots/EmployeeDashboard.png) |

| Add Passenger | View Passengers | Record Flight |
|---|---|---|
| ![Add Passenger](docs/screenshots/AddPassenger.png) | ![View Passengers](docs/screenshots/ViewPassenger.png) | ![Record Flight](docs/screenshots/FlightTbl.png) |

| View Flights | Ticket Booking | Ticket Cancellation |
|---|---|---|
| ![View Flights](docs/screenshots/ViewFlights.png) | ![Ticket Booking](docs/screenshots/Ticket.png) | ![Ticket Cancellation](docs/screenshots/CancellationTbl.png) |
