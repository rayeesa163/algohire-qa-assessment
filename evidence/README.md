# Evidence Index

Store your captured screenshots, DevTools HAR/response captures, and SQL query outputs in this folder using the naming convention below so every finding in `report/report.pdf` links cleanly to its evidence.

| Evidence File | Linked Bug / Test ID | Description |
| :--- | :--- | :--- |
| `BUG-01_phone_alpha_accepted.png` | `BUG-01`, `TC-17` | Single Room reservation accepts 11 alphabetic chars (`abcdefghijk`) |
| `BUG-02_single_room_broken_img_404.png` | `BUG-02`, `TC-01`, `TC-25` | Single Room broken image + placeholder description + empty features + DevTools `room1.jpg` `404` |
| `BUG-03_admin_login_logout_btn.png` | `BUG-03`, `TC-04` | Unauthenticated `/admin` Login page shows `Logout` button (cropped without personal email) |
| `BUG-04_admin_report_room_dropdown.png` | `BUG-04`, `BUG-05`, `TC-15`, `TC-27` | Admin Report modal `Select room` unselectable + raw `"must be greater than or equal to 1"` + DevTools `room 200` / `booking 400` |
| `BUG-06_admin_rooms_overlap_and_400.png` | `BUG-06`, `TC-03`, `TC-09` | Admin Rooms `Refreshments` overlaps `Safe` checkbox + generic `"Failed to create room"` + Console `400` |
| `S1_contact_confirmation_nav_clip.png` | `Session 1`, `TC-02` | Public Contact confirmation (`Alex Rivera`) + clipped `Adm` navbar link |
| `S2_admin_messages_network.png` | `Session 2`, `Session 3` | Admin Messages table + repeated `message`/`count` XHR calls in DevTools (cropped) |
| `API_postman_runner_results.png` | `Part 4` | Postman Collection Runner output for `api/collection.json` |
| `SQL_dbfiddle_outputs.png` | `Part 5` | PostgreSQL `dbfiddle.uk` execution output for `sql/queries.sql` |
