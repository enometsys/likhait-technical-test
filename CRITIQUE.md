# Critique & "Above and Beyond" Notes

Issues I found while building and running the project. Items marked **[fixed]** are addressed in
this PR (alongside BONUS-001, the future-date validation); the rest are documented with a
recommended approach to keep this PR low-risk and focused.

## Fixed in this PR

1. **Docker build is broken — missing `libyaml-dev`. [fixed]**
   `backend/Dockerfile` installs build deps but not `libyaml-dev`, so `bundle install` fails
   building the `psych` gem (`An error occurred while installing psych`). The documented
   `docker compose up` therefore never starts. Added `libyaml-dev` (and `pkg-config`).

2. **Monthly filter uses `created_at` instead of the expense `date`. [fixed]**
   `ExpensesController#index` filtered the month view with
   `where(created_at: start.beginning_of_day..end.end_of_day)`. A back-dated expense (entered now,
   dated last month) was attributed to the *current* month and missing from its real one. Changed to
   `where(date: start_date..end_date)`. (The closely-related ordering bug is handled in the BUG-001 PR.)

3. **No index on `expenses.date`. [fixed]**
   The list is ordered and filtered by `date`, but the column was unindexed → filesort/scan as the
   table grows. Added a migration (`add_index :expenses, :date`) and updated `schema.rb`.

4. **Money is serialized as a binary float. [fixed]**
   `format_expense` did `amount: expense.amount.to_f`, converting a `DECIMAL(10,2)` to a float
   (rounding risk) — and it also made the *provided* request spec fail, because that spec asserts
   `json["amount"] == "150.5"` (a string) while `to_f` returns a number. Returning the raw
   `BigDecimal` lets Rails serialize it as a precise JSON string, which both fixes the rounding risk
   and makes the shipped spec pass. The frontend now coerces with `Number()` in `formatCurrency`.

5. **Broken/inaccurate factories. [fixed]**
   `spec/factories/expenses.rb` referenced a non-existent `payer_name` column and `category { nil }`
   (the FK is `NOT NULL`), so `build(:expense)` would raise; `categories` used a fixed name that
   would collide on uniqueness. Rewrote both to produce valid records.

## Documented (recommended, not changed here)

6. **`db/init.sql` has drifted from the Rails schema.**
   The raw seed SQL creates `expenses` with a `payer_name` column and **no `date`**, while the
   models, migrations, and `schema.rb` use `date` and have no `payer_name`. The app code reads
   `expense.date`, so a dev DB built purely from `init.sql` is inconsistent with the app (and the
   `CREATE TABLE`s collide with `rails db:migrate`). **Recommendation:** make `init.sql` create only
   the databases (dev + test) and let Rails migrations own the schema, or regenerate it from the
   current schema. (The RSpec suite is unaffected — the test DB is built from `schema.rb`.)

7. **`createExpense` does an extra round-trip.**
   `frontend/src/services/api.ts` fetches *all* categories on every create just to map the selected
   name → id. **Recommendation:** carry `category_id` in the form/state (or let the API accept a
   category name), removing the per-submit `GET /categories`.

8. **No pagination on `GET /api/expenses`.**
   The endpoint returns every expense and the client paginates in memory (`CalendarExpenseTable`
   slices a 10-per-page view), while a `Pagination` Vibe already exists. With years of seed data this
   ships a large payload each load. **Recommendation:** page/limit server-side and pass through the
   existing component.

9. **No `amount`/`description` validation on `Expense`.**
   The provided specs assert that negative amounts and blank descriptions still persist (so I left
   that behavior untouched), but in a real system these should be validated
   (`numericality: { greater_than: 0 }`, `presence: true`). Flagged intentionally rather than changed,
   to avoid breaking the given test contract.
