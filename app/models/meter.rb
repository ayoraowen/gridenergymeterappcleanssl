class Meter < ApplicationRecord
  belongs_to :user
  has_many :behaviors, dependent: :destroy

#   validates :brand, uniqueness: {
#     scope: [:model, :connection_type, :user_id],
#     case_sensitive: false,
#     message: "with same model and connection type already exists for this user"
#   }



    # Normalize text before validation (so comparisons ignore case/spacing)


  validates :brand, uniqueness: {
    scope: [:model, :connection_type],
    case_sensitive: false,
    message: "with same model and connection type already exists for this user"
  }

  validates :year_of_manufacture,
            allow nil: true,#presence: true,#or allow nil: true
            numericality: {
              only_integer: true,
              greater_than_or_equal_to: 1980,
              less_than_or_equal_to: Time.current.year,
              message: "must be between 1980 and the current year"
            }

  # Normalize text before validation (so comparisons ignore case/spacing)
  before_validation :normalize_text_fields

  private

  def normalize_text_fields
    self.brand = brand.strip.downcase if brand.present?
    self.model = model.strip.downcase if model.present?
    self.connection_type = connection_type.strip.downcase if connection_type.present?
    #self.year_of_manufacture = year_of_manufacture.to_s.strip.presence if year_of_manufacture.present?
  end
end


