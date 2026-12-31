# Task Management System

A full-featured task management system designed to help organizations manage departments, users, tasks, and daily workflows. The system provides role-based access for administrators, department managers, and employees.

The project consists of a Laravel backend and a Flutter mobile application connected through a REST API.

---

## Table of Contents

1. [Project Overview](#project-overview)
2. [Technologies Used](#technologies-used)
3. [User Roles and Permissions](#user-roles-and-permissions)
4. [Main Features](#main-features)
5. [Project Structure](#project-structure)
6. [Requirements](#requirements)
7. [Backend Installation](#backend-installation)
8. [Flutter Application Setup](#flutter-application-setup)
9. [Database Configuration](#database-configuration)
10. [Demo Accounts](#demo-accounts)
11. [Application Screenshots](#application-screenshots)
12. [Database ERD](#database-erd)
13. [Demo Video](#demo-video)
14. [Testing Checklist](#testing-checklist)
15. [Security](#security)
16. [Project Links](#project-links)

---

## Project Overview

The Task Management System is designed to simplify task organization and improve collaboration within an organization.

It allows administrators to manage users and departments, department managers to organize and assign tasks, and employees to track and update their assigned work.

The system provides a centralized environment where users can:

- Manage tasks and assignments.
- Monitor task progress.
- Organize employees by department.
- Communicate through task comments.
- Receive notifications about important updates.
- Review task activity and changes.

The application uses role-based permissions to ensure that each user can access only the functionality allowed by their role.

## Technologies Used

| Technology | Purpose |
|---|---|
| Laravel 11 | Backend framework |
| PHP | Backend programming language |
| Flutter | Mobile application framework |
| Dart | Mobile application programming language |
| MySQL | Relational database |
| REST API | Communication between frontend and backend |
| Git | Version control |
| GitHub | Source code hosting |

## User Roles and Permissions

The system supports three main user roles.

### 1. Admin

The Admin has administrative access to the system.

Main responsibilities:

- Manage users.
- Create, update, and manage departments.
- Assign roles to users.
- Assign users to departments.
- Activate or deactivate user accounts.
- Monitor the overall system.

### 2. Department Manager

The Department Manager is responsible for managing tasks within their department.

Main responsibilities:

- Create and manage department tasks.
- Assign tasks to department employees.
- Monitor task progress.
- Review task comments.
- Track task activity.
- Follow up on deadlines and pending tasks.

### 3. Employee

Employees use the application to manage their assigned work.

Main responsibilities:

- View assigned tasks.
- View task details and deadlines.
- Update task status according to permissions.
- Add comments to tasks.
- Receive notifications.
- Track task progress.

## Main Features

### User Management
- Create and manage user accounts.
- Assign roles and departments.
- Activate and deactivate accounts.

### Department Management
- Manage organizational departments.
- View department information.
- Monitor department employees and tasks.

### Task Management
- Create and update tasks.
- Set task priorities.
- Manage task statuses.
- Set task deadlines.
- View task details.

### Task Assignment
- Assign tasks to employees.
- Associate tasks with departments.
- Track assigned responsibilities.

### Search and Filtering
- Search and filter tasks using available task information.
- Organize tasks for easier management.

### Comments
- Add comments to tasks.
- Review task discussions.

### Task Activity History
- Track important task activities and changes.
- Review task history.

### Notifications
- Notify relevant users about task-related updates.
- View notifications and their read status.

### Role-Based Dashboards
- Display relevant information according to the logged-in user's role.
- Provide an overview of tasks and system activity.

---

## Project Structure

The repository is organized into two main application components:

```text
task-management-system/
│
├── backend/
│   └── backend/
│       ├── app/
│       ├── bootstrap/
│       ├── config/
│       ├── database/
│       ├── routes/
│       ├── storage/
│       └── ...
│
├── frontend/
│   ├── lib/
│   ├── assets/
│   ├── android/
│   ├── test/
│   └── pubspec.yaml
│
└── README.md
```

*Note: This is the general project layout. Some directories may differ depending on the repository version.*

## Requirements

Before running the project, make sure the following tools are installed:

- PHP compatible with Laravel 11.
- Composer.
- MySQL.
- Flutter SDK.
- Dart SDK.
- Android Studio or an Android device.
- XAMPP for the local PHP and MySQL environment.
- Git.

---

## Backend Installation

### 1. Navigate to the Backend Directory

Open PowerShell and run:

```powershell
cd C:\task-management-system\backend\backend
```

### 2. Install Dependencies

```powershell
composer install
```

### 3. Configure Environment

If the `.env` file does not exist:

```powershell
copy .env.example .env
```

Generate the application key if needed:

```powershell
php artisan key:generate
```

### 4. Configure the Database

Update the database settings in `.env`:

```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=task_mamagement_system
DB_USERNAME=root
DB_PASSWORD=

CACHE_STORE=file
SESSION_DRIVER=file
QUEUE_CONNECTION=sync
```

The database name is intentionally written exactly as used in the current development environment.

Make sure MySQL is running before starting Laravel.

### 5. Start the Laravel Server

```powershell
php artisan serve --host=0.0.0.0 --port=8000
```

The backend will be available at:

```text
http://127.0.0.1:8000
```

You can check the application health endpoint:

```text
http://127.0.0.1:8000/up
```

---

## Flutter Application Setup

### 1. Navigate to the Frontend Directory

Open a second PowerShell window:

```powershell
cd C:\task-management-system\frontend
```

### 2. Install Flutter Dependencies

```powershell
flutter pub get
```

### 3. Check Connected Devices

```powershell
flutter devices
```

### 4. Run the Application

Example command used in the current development environment:

```powershell
flutter run -d 07356251CD000602 --dart-define=API_BASE_URL=http://192.168.1.214:8000/api
```

**Important:**

- Make sure the Laravel backend is running.
- The Android device and computer should be connected to the same network.
- Replace the IP address with your computer's current local IP address if it changes.
- Replace the device ID if you use another Android device.

---

## Database Configuration

The application uses MySQL as its relational database.

The database stores information related to:

- Users.
- Roles.
- Departments.
- Tasks.
- Task assignments.
- Task comments.
- Task activity history.
- Notifications.
- Other related application records.

### Database Backup

To create a local database backup using XAMPP:

```powershell
C:\xampp\mysql\bin\mysqldump.exe -u root task_mamagement_system --result-file="C:\task-management-system\backups\task_management_backup.sql"
```

### Important Database Warning

Avoid running destructive database commands on a database containing important information.

Do not run:

```bash
php artisan migrate:fresh
php artisan db:wipe
```

These commands can delete existing database data.

Always create a backup before performing database maintenance.

---

## Demo Accounts

The following accounts are available for testing the application.

### Default Password for New Demo Accounts

```text
Demo@12345
```

### Admin Account

| Role | Email | Password |
|---|---|---|
| Admin | husseinali@gmail.com | Existing account password |

### Department Managers

| Department | Email | Password |
|---|---|---|
| HR | hussein@gmail.com | Existing account password |
| IT | manager.it@demo.local | Demo@12345 |
| Finance | manager.finance@demo.local | Demo@12345 |
| Marketing | manager.marketing@demo.local | Demo@12345 |

### Employee Accounts

| Department | Email | Password |
|---|---|---|
| IT | it.employee1@demo.local | Demo@12345 |
| IT | it.employee2@demo.local | Demo@12345 |
| HR | hr.employee1@demo.local | Demo@12345 |
| HR | hr.employee2@demo.local | Demo@12345 |
| Finance | finance.employee1@demo.local | Demo@12345 |
| Finance | finance.employee2@demo.local | Demo@12345 |
| Marketing | marketing.employee1@demo.local | Demo@12345 |
| Marketing | marketing.employee2@demo.local | Demo@12345 |

**Note:** The Admin and HR Manager accounts existed before the demo seeder was executed. Their original passwords were not changed.

These credentials are intended for the local demonstration environment only.

---

## Application Screenshots

This section showcases the main interfaces of the Task Management System, including the Admin, Department Manager, and Employee experiences.

### 1. Login Screen
![Login Screen](docs/screenshots/01-login.png)

### 2. Admin Dashboard
![Admin Dashboard](docs/screenshots/02-admin-dashboard.png)

### 3. User Management
![User Management](docs/screenshots/03-users.png)

### 4. Department Management
![Department Management](docs/screenshots/04-departments.png)

### 5. Task Details and Comments
![Task Details and Comments](docs/screenshots/06-task-details.png)

### 6. Department Manager Dashboard
![Department Manager Dashboard](docs/screenshots/07-manager-dashboard.png)

### 7. Employee Dashboard and Tasks
![Employee Dashboard and Tasks](docs/screenshots/08-employee-tasks.png)

### 8. Notifications
![Notifications](docs/screenshots/09-notifications.png)

### 9. Employee My Tasks
![Employee My Tasks](docs/screenshots/11-employee-my-tasks.png)

### 10. Task Reports
![Task Reports](docs/screenshots/12-task-reports.png)

### 11. Employee Notifications
![Employee Notifications](docs/screenshots/13-employee-notifications.png)

---

All screenshots are stored in the `docs/screenshots/` directory and demonstrate the application's main functionality across different user roles.

---

## Database ERD

The Entity Relationship Diagram illustrates the database tables and their relationships.

Add the actual database diagram here:

![Database ERD](docs/erd.png)

*The ERD image should be added to the `docs` directory before final submission.*

---

## Demo Video

A demonstration video will showcase the main system functionality and the three user roles.

The video should cover:

- Admin functionality.
- Department Manager functionality.
- Employee functionality.
- Main task management operations.
- Application navigation and notifications.

**Required video duration:** 5–7 minutes.

 [watch the Tour video ](docs/videos/tour.mp4)

---

## Testing Checklist

The following scenarios should be tested before final submission.

### Authentication and Permissions

- [ ] Admin login works correctly.
- [ ] Department Manager login works correctly.
- [ ] Employee login works correctly.
- [ ] Users cannot access unauthorized functionality.
- [ ] Department managers cannot assign tasks to employees from another department.

### Task Management

- [ ] Tasks can be created successfully.
- [ ] Tasks can be updated successfully.
- [ ] Task status can be changed.
- [ ] Task assignments work correctly.
- [ ] Task comments can be added.
- [ ] Task activity history is displayed correctly.

### Notifications

- [ ] Relevant users receive task notifications.
- [ ] Notifications can be viewed.
- [ ] Notification read status works correctly.

### Administration

- [ ] User management works correctly.
- [ ] Department management works correctly.
- [ ] Account activation and deactivation work correctly.

### User Interface

- [ ] Application interfaces display correctly.
- [ ] No unwanted UI overflow appears.
- [ ] The application works correctly on an Android device.
- [ ] Navigation works correctly for all roles.

---

## Security

The following security practices should be followed:

- Never upload `.env` files to GitHub.
- Never publish real passwords or API keys.
- Never upload database backups containing private information.
- Use demo accounts for screenshots and video demonstrations.
- Keep sensitive configuration values private.
- Avoid exposing personal user information in public repositories.

---

## Project Links

| Resource | Link |
|---|---|
| GitHub Repository | Add repository URL |
| GitHub Release | v1.0.0 |
| Demo Video | Add video URL |

---

## Final Notes

This project was developed as a comprehensive Task Management System combining Laravel backend services with a Flutter mobile application.

It demonstrates task organization, user and department management, role-based access, task assignments, notifications, and activity tracking.

**Task Management System – Graduation Project**
