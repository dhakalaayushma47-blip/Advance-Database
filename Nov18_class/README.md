# Nov 18 class · SQL for a bank (SajiloBank)

Everything for the class is in this folder. "SajiloBank" is a fictional bank; all data is made up.

| File | What it is |
|---|---|
| `index.html` | The slides (106). Open it in a browser. Keys: ← → move, **F** full screen, **Esc** overview, **S** speaker notes |
| `Nov18_SajiloBank_Complete_Queries.txt` | **Every query**, from CREATE DATABASE to backup, with comments. The labs name its SECTION numbers |
| `Nov18_Lab_sajilo_bank.sql` | **Upload-ready script** for SQLyog / DBeaver: create an empty database, make it active, run this file. Tables, data, practice queries, views. Works in any database name |
| `Nov18_SajiloBank_extras_admin.sql` | Optional, run **after** the file above with an admin account: users and roles, transfer procedure, audit trigger |
| `assets/`, `lib/` | Styles and slide engine. Keep them next to `index.html` |

## Slide types
- **📖 THEORY**: dark blue slide with a grey tag. Watch and ask questions.
- **🧪 LAB**: green slide with a bright green tag and a lab footer. Open MySQL and type.
  Each lab starts with a "lab intro" slide (goal, steps, done-when).

## Open in VS Code
```bash
cd "/Users/mac/Documents/TBC Classes/TBC-Advance Database/all classes/Nov18_class"
code .
```
(or VS Code → File → Open Folder…). Terminal → Run Task has two ready-made tasks:
**Serve slides (8080)** and **Public link (ngrok)**.

## Preview locally
```bash
python3 -m http.server 8080
```
Then open http://localhost:8080 . (Or install the "Live Server" extension and click Go Live.)

## Make it public with ngrok
One-time setup:
```bash
brew install ngrok
ngrok config add-authtoken YOUR_TOKEN_HERE
```
(Free account and token: https://dashboard.ngrok.com/get-started/your-authtoken)

Every class, in two terminals:
```bash
# terminal 1: serve the folder
python3 -m http.server 8080
```
```bash
# terminal 2: open the public tunnel
ngrok http 8080
```
ngrok prints a `https://….ngrok-free.app` (or `.ngrok.dev`) link: send it to students.
They open it in any browser; the .txt file is at `<link>/Nov18_SajiloBank_Complete_Queries.txt`.
Request log: http://127.0.0.1:4040 . Stop with **Ctrl+C** in both terminals when class ends.

If ngrok says your account has no dev domain, create one in the dashboard (Domains) and run:
```bash
ngrok http 8080 --url=YOUR-DOMAIN.ngrok-free.app
```

Notes: anyone with the link can open the slides while the tunnel is up. The free plan may show a
one-time "Visit Site" warning page the first time. The lab passwords inside the .txt are lab-only.

## Run the SQL (SQLyog or DBeaver)
Needs MySQL 8.0.16 or newer (older versions ignore CHECK rules).
1. Create an **empty** database with any name and make it the active one:
   `CREATE DATABASE my_bank CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;`
   (SQLyog: select it in the left panel. DBeaver: double-click it so it is bold.)
2. Open `Nov18_Lab_sajilo_bank.sql` and run it as a **script** (DBeaver: Alt+X, SQLyog: execute all / Execute SQL Script).
   It does not create a database or say `USE`, so it runs in the active one. It is safe to run again: it drops and rebuilds only the SajiloBank tables first.
3. Optional (admin account): then run `Nov18_SajiloBank_extras_admin.sql` in the same database.

The `.txt` file is the teaching version: it creates its own database called `sajilo_bank` (and drops it first),
so use it for reading or in MySQL Workbench with a local root account. Terminal: `mysql -u root -p < Nov18_SajiloBank_Complete_Queries.txt`
