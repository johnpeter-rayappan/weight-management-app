# Weight Manager — User Guide

Weight Manager helps you track your weight day by day and stay motivated —
without accounts, ads, or cloud storage. **There is no sign-in and no
sign-up.** Open the app and start using it; everything you record stays on
your own device.

The screenshots in this guide use sample data (six weeks of daily
weigh-ins) so you can see what the app looks like once it's been in use
for a while. Your app starts empty and fills up as you log.

## The five tabs

The bottom bar (on phones) takes you everywhere:

- **Home** — log today's weight and see your key numbers.
- **Log** — your full history, grouped by day.
- **Trends** — charts and insights about your progress.
- **Goals** — set a target weight and date, and track your pace.
- **Settings** — themes, reminders, language, and your data.

## Home: log today's weight

<img src="screenshots/01-dashboard.png" width="280" alt="Home screen with quick weight entry, stats and BMI">

The first thing on the Home screen is **Today's weight**. Type your weight,
tap **Save**, done — that's the whole daily routine. The field is pre-filled
with your latest weight, so often you only need to adjust it slightly.

Below the entry you can see:

- **Current weight** — your most recent weigh-in.
- **Day streak** — how many days in a row you've logged. Logging every day
  builds the streak; missing a day resets it.
- **Last 7 days / Last 30 days** — how your weight has changed over those
  periods. A negative number means you're losing weight.
- **BMI** — shown only if you've filled in the optional profile (height).
  It also shows the healthy weight range for your height.
- **Water today** and activity — quick-add buttons for habits (see
  [Habits](#habits-water-and-activity)).

Scroll down on Home for the trend chart, your goal progress, a daily
motivational quote, and your achievement badges.

Every time you save a weight, the app celebrates with you:

<img src="screenshots/07-celebration.png" width="280" alt="Celebration overlay with confetti after logging a weight">

Bigger moments — a new badge, a streak milestone, reaching your goal —
get a bigger celebration. Prefer calm? Turn animations off in
**Settings → Animations**; the encouraging message still appears, just
without the confetti.

## Logging at multiple times of day

Weight naturally fluctuates during the day, so you can log more than once
— morning, afternoon, evening, night, or a custom time. The quick entry on
Home records the current time automatically. For a back-dated or extra
entry, use **Log → Add entry** and pick the date, time slot, and an
optional note (for example, "After a long walk").

## Log: your history

<img src="screenshots/02-log.png" width="280" alt="Weight history grouped by day">

The Log tab lists every weigh-in, newest first, grouped by day. Each entry
shows the weight, the time slot and time, and your note if you added one.
Tap the **pencil** to edit an entry or the **trash** icon to delete it.
The **Add entry** button adds a weigh-in for any date and time.

## Trends: see your progress

<img src="screenshots/03-trends.png" width="280" alt="Trend chart with goal line and insight cards">

Trends draws your weight as a line chart. Use the **7d / 30d / 90d / All**
selector to change the time window. The dashed line is your goal weight,
so you can see the distance left at a glance.

Under the chart, insight cards summarize your progress:

- **7-day average** — smooths out daily fluctuations; this is the number
  to watch week to week.
- **Current rate** — how fast your weight is changing, in kg per week.
- **Lowest / Highest** — your extremes in the selected period.
- **Logging consistency** — the share of days you logged in the last
  30 days. Consistency is what makes the trend meaningful.
- **Day streak** — current and best streaks.

## Goals: set a target

<img src="screenshots/04-goals.png" width="280" alt="Goal progress ring, target form and pace guidance">

On the Goals tab, enter a **target weight** and **target date**, then save.
The app then shows:

- A **progress ring** — how far you've come from your start weight to
  your target, and how much is left.
- **Required pace** — the weekly change needed to hit your date, with
  guidance on whether it's a safe, sustainable rate (roughly
  0.25–1.0 kg per week). If the pace looks too aggressive, pick a later
  date.
- **Projected finish** — when you'll reach the target if your current
  rate continues.
- **Calorie target** — if you've filled in the optional profile, an
  estimated daily calorie intake for your goal pace.

You can update or remove the goal at any time; removing it doesn't delete
any weigh-ins.

## Habits: water and activity

On the Home screen you can track two daily habits alongside your weight:

- **Water** — tap **Add a glass** (250 ml) each time you drink. The bar
  fills toward your daily goal (default 2.0 L).
- **Activity** — log steps and active minutes, with an optional label
  like "Morning walk" or "Cycling".

Change the daily water and step goals in **Settings → Habit goals**.

## Themes: make it yours

<img src="screenshots/05-themes.png" width="280" alt="Theme picker with ten color themes">

**Settings → Theme** offers ten color themes — Ocean, Forest, Sunset,
Midnight, Cinema, Sky, Coral, Violet, Mono and Citrus. Tap one and the
whole app recolors instantly; your choice is remembered on the device.
Each theme works in **light**, **dark**, or **system** mode (the Mode
selector under the theme grid).

| Dark mode | Sunset theme |
| --- | --- |
| <img src="screenshots/08-dashboard-dark.png" width="240" alt="Dashboard in dark mode"> | <img src="screenshots/09-dashboard-sunset.png" width="240" alt="Dashboard in the Sunset theme"> |

## Reminders

<img src="screenshots/06-settings.png" width="280" alt="Settings with reminders, habit goals and data controls">

In **Settings → Daily reminders** you can set several reminder times a
day — for example 7:00 AM for your morning weigh-in and 8:00 PM for an
evening log. Each reminder has its own label and on/off switch.

Reminders use local notifications in the installed app (iOS, Android,
desktop). In the browser version they are saved but cannot notify in the
background — there is no push server, by design.

## Your data stays on your device

There is no account, no server, and no analytics. Everything — weigh-ins,
goal, habits, settings — is stored only in the app's local storage on
your device (browser `localStorage` for the web version).

In **Settings → Your data** you stay in full control:

- **Export data (JSON)** — save a single backup file with everything.
  Keep it somewhere safe, or use it to move to a new phone.
- **Import data (JSON)** — restore from a backup file, replacing the
  current data.
- **Delete all data** — permanently erase everything on this device.

Tip: export a backup before switching devices or clearing browser data,
since local storage is the only copy.

## Units, language and profile

- **Units** — metric (kg, cm) or imperial (lb, ft/in), chosen in the
  profile. Data is always stored in kg/cm internally, so switching units
  never loses precision.
- **Language** — English and Tamil are included; pick in
  **Settings → Language** or follow your device language.
- **Profile (optional)** — height, date of birth, sex and activity level,
  used only for BMI and calorie estimates. The app works fully without
  it, and the profile never leaves your device.

## Tips for good results

- Weigh yourself at the same time each day — morning, after waking, is
  the most consistent.
- Judge progress by the **7-day average** and the trend line, not by
  single-day jumps; daily weight can swing by a kilogram or more.
- A sustainable pace is about **0.25–1.0 kg per week**. The Goals tab
  warns you if your target date demands more.
- Protect your **streak**: even a quick log on a busy day keeps the
  habit — and the data — alive.

---

*This guide's screenshots are generated from the real app with sample
data. Developers: regenerate them with
`flutter test tool/screenshots_test.dart`.*
