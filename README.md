# Netflix 2.0

A full-stack Netflix-inspired streaming platform built as a Database Systems project. Features a cinematic frontend, a Node.js REST API backend, and a richly structured Microsoft SQL Server database complete with stored procedures, views, triggers, and functions.

---

## Preview

> A dark-themed, single-page web app with login, content browsing, watchlist, ratings, search, and an admin dashboard — all powered by a live SQL Server backend.

---

## Project Structure

```
netflix2/
├── Index.html               # Frontend — single-page app (HTML/CSS/JS)
├── server.js                # Backend — Node.js + Express REST API
├── db.js                    # Database connection (mssql)
└── Netflix2_AllQueries.sql  # Full database schema, data & queries
```

---

## Tech Stack

| Layer      | Technology                          |
|------------|-------------------------------------|
| Frontend   | HTML, CSS, Vanilla JavaScript       |
| Backend    | Node.js, Express.js                 |
| Database   | Microsoft SQL Server (via ODBC 17)  |
| DB Driver  | `mssql` / `msnodesqlv8`             |

---

## Database Schema

The SQL file creates and populates the full **Netflix2.0** database.

**Tables (11)**
`Users` , `Plans` , `Subscriptions` , `Content` , `Categories` , `Episodes` , `WatchHistory` , `Ratings` , `Recommendations` , `SearchHistory` , `WatchList`

**Views (11)**
`vw_ActiveSubscriptions` , `vw_ContentStats` , `vw_Top5MostWatched` , `vw_UserWatchSummary` , `vw_EpisodeDetails` , `vw_RevenueByPlan` , `vw_WatchList` , `vw_UserGenreBreakdown` , `vw_RecentWatchHistory` , `vw_ExpiringSubscriptions` , `vw_ContentDetails`

**Stored Procedures (13)**
`sp_SignIn` , `sp_RegisterUser` · `sp_RecordWatch` , `sp_RateContent` , `sp_GetRecommendations` , `sp_SearchContent` , `sp_CancelSubscription` , `sp_ChangePlan` , `sp_UserDashboard` , `sp_PlatformStats` · `sp_AddToWatchList` , `sp_RemoveFromWatchList` , `sp_GetWatchList` , `sp_DeleteUser` , `sp_RenewSubscription` , `sp_GetContentByGenre`

**Functions (8)**
`fn_TotalWatchMinutes` , `fn_AvgContentRating` , `fn_IsSubscriptionActive` , `fn_WatchCompletionPct` , `fn_ContentByType` , `fn_IsInWatchList` , `fn_WatchListCount` , `fn_DaysUntilExpiry`

**Triggers (5)**
`trg_AutoExpireSubscription` , `trg_BlockWatchWithoutSubscription` , `trg_RecommendOnHighRating` , `trg_LogRatingDelete` , `trg_RemoveFromWatchListOnWatch` , `trg_PreventDuplicateActiveSub`

---

## Getting Started (Local Setup)

### Prerequisites
- [Node.js](https://nodejs.org/) v16+
- Microsoft SQL Server (Express edition is fine)
- ODBC Driver 17 for SQL Server

### 1. Clone the repository
```bash
git clone https://github.com/YOUR_USERNAME/netflix2.git
cd netflix2
```

### 2. Install dependencies
```bash
npm install express mssql msnodesqlv8
```

### 3. Set up the database
- Open **SQL Server Management Studio (SSMS)**
- Run the full `Netflix2_AllQueries.sql` script
- This creates the database, all tables, views, procedures, functions, triggers, and sample data

### 4. Configure the database connection
Edit `db.js` and update the connection string to match your SQL Server instance:
```js
const config = {
    connectionString: 'Driver={ODBC Driver 17 for SQL Server};Server=YOUR_SERVER\\SQLEXPRESS;Database=Netflix2;Trusted_Connection=yes;'
};
```

### 5. Start the server
```bash
node server.js
```

### 6. Open the app
Visit [http://localhost:3000](http://localhost:3000) in your browser.

---

##  API Endpoints

| Method | Endpoint                    | Description               |
|--------|-----------------------------|---------------------------|
| POST   | `/api/signin`               | User authentication       |
| GET    | `/api/content`              | Fetch all content         |
| GET    | `/api/watchlist/:userId`    | Get user's watchlist      |
| POST   | `/api/watchlist`            | Add item to watchlist     |
| GET    | `/api/stats/dashboard`      | Admin dashboard stats     |

---

##  Features

-  **User Authentication** — Sign in via stored procedure
-  **Content Browser** — Browse movies, series, documentaries
-  **Watchlist** — Add/remove content to personal list
-  **Ratings** — Rate content, view average ratings
-  **Search** — Search content by title/genre
-  **Admin Dashboard** — Platform stats (users, avg rating)
-  **TMDB Integration** — Real movie posters and trailers
-  **Responsive UI** — Works on desktop and mobile

---

## 🚢 Deployment

To deploy this project globally:

| Layer    | Recommended Service   |
|----------|-----------------------|
| Database | Azure SQL Database    |
| Backend  | Railway / Render      |
| Frontend | Netlify / GitHub Pages|


## Authors
-> **Abeer Fatima** — Database Design, Backend
-> **Maheen Safder** — Database Design, Frontend
-> **Fizza Khalid** — Database Design

##  License
This project was built for academic purposes as part of a Database Systems course.
