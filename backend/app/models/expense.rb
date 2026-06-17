class Expense < ApplicationRecord
  belongs_to :category

  # Added validation rules
  validates :date, presence: true
  validate :date_cannot_be_in_the_future

  private

  # <Function> Validates that the expense transaction date is not set in the future.
  def date_cannot_be_in_the_future
    if date.present? && date > Date.current
      errors.add(:date, "cannot be in the future")
    end
  end
end