class Behavior < ApplicationRecord
  belongs_to :meter
  belongs_to :user

  # store symptoms and solutions as arrays in db (serialize to/from JSON)
  # serialize :symptoms, Array
  # serialize :solutions, Array



  validates :title, presence: true, length: { minimum: 3, maximum: 100 }
  validates :description, presence: true, length: { minimum: 10, maximum: 500 }
  # validates :severity, presence: true, inclusion: { in: %w[low medium high critical] }
  validates :symptoms, presence: true
  validates :solutions, presence: true




end
