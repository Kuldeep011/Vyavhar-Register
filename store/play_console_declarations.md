# Google Play Console Declarations — Vyavhar Register

## 1. Data Safety Form Answers
- **Does your app collect or share any of the required user data types?**
  **Yes** (solely due to Google Mobile Ads SDK / AdMob in the free version; your own app backend does not exist and collects nothing).
- **Is all of the user data collected by your app encrypted in transit?**
  **Yes** (Google Mobile Ads SDK / Google Play Billing use HTTPS/TLS in transit).
- **Do you provide a way for users to request that their data is deleted?**
  **No** (Not applicable — no account/server data is stored by the developer; users can delete local data anytime in-app or by uninstalling).
- **Data Types Collected (via Google Mobile Ads SDK):**
  1. **Device or other IDs** (Advertising ID)
     - Collected: **Yes**
     - Shared: **Yes** (with Google AdMob for ad serving)
     - Ephemeral: No
     - Required or Optional: Optional (subject to UMP consent / OS ad personalization settings; disabled if user upgrades to Pro)
     - Purposes: Advertising or marketing, Analytics, Fraud prevention / security
  2. **App activity** -> *App interactions* (ad impressions/clicks via AdMob SDK)
     - Collected: **Yes**
     - Shared: **Yes**
     - Purposes: Advertising or marketing, Analytics
  3. **Financial info** -> *Purchase history* (Google Play Billing for `vyavhar_pro`)
     - Collected: **Yes** (handled by Google Play Billing)
     - Shared: No
     - Purposes: App functionality
- **User-entered Register Data (Events, Names, Villages, Amounts):**
  - **Not collected and not shared.** Stored 100% locally on the device SQLite database.

---

## 2. Ads Declaration
- **Does your app contain ads?**
  **Yes, my app contains ads** (Google AdMob banner ad in the free version; removed on one-time Pro purchase).

---

## 3. Target Audience & Content Rating
- **Target Age Group:** **18 and over** (Household / family financial & social ledger).
- **Designed for Families / Children:** **No** (Do NOT opt into Designed for Families).
- **Content Rating Questionnaire (IARC):**
  - Category: **Utility, Productivity, Communication, or Other**
  - Violence / Fear / Sexuality / Gambling / Drugs / Profanity: **No** to all
  - User-generated content / Social sharing / Chat: **No** (exports are user-initiated local file shares)
  - Location sharing: **No**
  - Digital purchases: **Yes** (one-time Pro unlock via Google Play Billing)
  - Expected Rating: **Rated for 3+ / Everyone**.
