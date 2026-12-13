# LibraryManagement — Current Features

Source baseline: `main` at `5e5c60fa11c39dedd0fe001ebda3c50b8c00598d` (2026-12-13). This inventory describes implemented source code, not a certification that every workflow has been runtime-tested.

## 1. Accounts and access

- Registration, login, logout and personal profile.
- Session-based authentication and BCrypt password hashing.
- Three roles: STUDENT (member), LIBRARIAN (staff), ADMIN.
- Active/disabled accounts.
- Staff can list users and inspect individual borrowing histories.
- Admin can create and edit accounts, update passwords and roles, promote/demote librarians, disable and reactivate accounts.
- Controllers provide `isLoggedIn`, `isAdmin` and `canManage` to JSP.

## 2. Book catalog

- Browse books in grid/list layouts, search by keyword, filter by category or availability.
- Book detail modal and borrowing action.
- Book metadata including title, author, category, publisher, publication year and description.
- Cover image upload and serving.
- Staff can add, edit and delete books and manage copy quantities.
- Deletion is blocked for books with borrowing history.
- Available copies are tracked separately from total copies.

## 3. Borrowing registration and pickup

1. Signed-in member registers to borrow an available book, optionally adding notes.
2. System reserves one copy, creates a PENDING record and generates a five-digit pickup code.
3. Registration success popup displays the code and next-day pickup schedule: 07:00–11:30 or 13:00–17:00.
4. Member can revisit the code in borrowing views.
5. Staff selects the pending record and enters the pickup code.
6. Valid confirmation changes status to ACTIVE, sets actual borrowing date and a 14-day due date, clears the pickup code and generates a return code.

Unavailable books and duplicate pending/active loans for the same member and book are rejected. Invalid pickup codes do not change the record.

## 4. Active loans and history

- Active page includes pending and active records.
- Members see their own records; Admin and Librarian see all records.
- History includes all statuses within the user's permitted scope.
- Search by book title, borrower name, exact record ID, pickup code or return code; optional leading # is accepted.
- Detail page shows book, borrower, dates, status, notes and fine information.
- Detail controller restricts direct code display to the record owner.
- Staff can access an overdue list.
- Staff can create borrowing records on behalf of users, edit active due dates/notes and delete records. Deleting an open record restores a reserved copy.

## 5. Returns and fines

- Five-digit return code is generated upon pickup confirmation (also for seeded active loans).
- Staff confirmation dialogs request the relevant pickup or return code.
- Server validates record status, code and staff permission before return.
- Successful return records the date, clears the code and restores one available copy.
- Late returns incur 2,000 VND per overdue day.
- Fine payment records a paid flag; no payment gateway is integrated.
- Success/error flash messages are used for operations.

| Status | Vietnamese label | Meaning |
| --- | --- | --- |
| PENDING | Chưa lấy | Reserved, awaiting pickup |
| ACTIVE | Đang mượn | Collected and not returned |
| RETURNED | Đã trả | Returned on time |
| RETURNED_LATE | Trả trễ | Returned late |

Overdue is derived from an ACTIVE record's due date, not a separate stored status.

## 6. Digital documents

- Public document catalog.
- Signed-in users can upload PDF, DOC and DOCX files (documented limit: 50 MB).
- Metadata: title, author, description and document type.
- PDF inline viewing and file downloads; download counts are tracked.
- Staff can edit metadata, replace files and delete documents.

## 7. Administration and reports

The administration landing route redirects to reports. Staff management pages include books, borrowing, users, documents and reports.

Current report data:
- Total book titles and copies.
- Available copies and unavailable copies (total minus available, including reservations).
- Current-month borrowing count, excluding pending reservations.
- Current-month return count.
- Current overdue count.
- Total collected fines (paid records).
- Top ten most-borrowed books, excluding pending reservations.

## 8. Main pages and routes

| Route | Purpose |
| --- | --- |
| /login, /register, /logout, /profile | Accounts |
| /books | Book catalog |
| /borrow/active | Pending and active loans |
| /borrow/history | Borrowing history |
| /borrow/detail/{id} | Record details |
| /borrow/overdue | Staff overdue list |
| /documents | Digital catalog |
| /documents/upload | Upload form |
| /documents/download/{id} | File delivery |
| /admin/books | Staff book management |
| /admin/borrowing | Staff loan management |
| /admin/users | User management |
| /admin/users/{id}/history | Individual user history |
| /admin/documents | Staff document management |
| /admin/reports | Reports |

## 9. Architecture and interface

- Java 17, Spring MVC 5, JSP/JSTL, Maven WAR, Tomcat 9.
- Java base package: `com.tdc.nhom6.doanjava1`.
- Controllers: Admin, Auth, Book, Borrow, Document.
- Services: Account, Book, Borrow, Document.
- Models: Account, Book, BorrowRecord, DigitalDocument.
- Vietnamese interface, shared `static/app.css` and `static/app.js`, Bootstrap Icons.
- In-memory services and demo seed data; no database or additional persistence layer.
- Build with `mvn clean package`; deploy the WAR to Tomcat 9 (see README).

## 10. Limitations and planned features

- All data and uploaded files reset on application restart.
- Pickup opening hours are informational; no automatic reservation expiry.
- Codes are generated randomly per record, not guaranteed globally unique; confirmation uses the record ID and code.
- The current statistics are aggregate counts and rankings. A monthly borrowing bar chart is planned.
- Book comments and ratings (1–10) are planned, not implemented.
- User feedback and staff feedback management are planned, not implemented.
- This documentation is based on static source inspection. Maven, JSP compilation and browser workflows still need verification.

Keep the Controller–Service–Model architecture simple for coursework. Implement future features in separate pull requests based on the latest main branch.
