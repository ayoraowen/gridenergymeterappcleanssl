class User < ApplicationRecord
    has_secure_password

    validates :first_name, :last_name, :email, presence: true
    validates :email, uniqueness: true

    has_many :meters, dependent: :destroy
    has_many :behaviors, dependent: :destroy

end
