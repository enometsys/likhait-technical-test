class AddIndexToExpensesDate < ActiveRecord::Migration[7.2]
  # CRITIQUE: the expense list is ordered and filtered by `date` (see BUG-001 and
  # the monthly filter fix), but the column had no index, so MySQL had to filesort
  # / scan as the table grows. Add an index to back those queries.
  def change
    add_index :expenses, :date
  end
end
