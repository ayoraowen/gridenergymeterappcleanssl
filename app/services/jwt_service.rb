require 'jwt'

class JwtService
  ALGORITHM = 'HS256'.freeze
  # Use Rails credentials or ENV var:
  SECRET = Rails.application.credentials.jwt_secret || ENV['JWT_SECRET']

  def self.encode(payload, exp: 15.minutes.from_now)
    raise "Missing JWT secret" unless SECRET.present?
    payload = payload.dup
    payload[:exp] = exp.to_i
    JWT.encode(payload, SECRET, ALGORITHM)
  end

  def self.decode(token)
    raise "Missing JWT secret" unless SECRET.present?
    decoded = JWT.decode(token, SECRET, true, { algorithm: ALGORITHM })
    HashWithIndifferentAccess.new(decoded[0])
  rescue JWT::ExpiredSignature
    raise JWT::ExpiredSignature
  rescue JWT::DecodeError => e
    raise e
  end
end

# A SUBSEQUENT SUGGESTED PAIRPROGRAMMED VERSION DIFFERENT FROM THE ONE ABOVE IS AS FOLLOWS:
# # app/services/jwt_service.rb
# class JwtService
#   SECRET = Rails.application.credentials.jwt_secret ||
#            ENV['JWT_SECRET'] ||
#            'temporary_development_secret_change_me'

#   DEFAULT_EXP = 3600 # 1 hour

#   def self.encode(payload = {}, exp: DEFAULT_EXP)
#     payload = payload.dup
#     payload[:exp] = Time.now.to_i + exp
#     JWT.encode(payload, SECRET, 'HS256')
#   end

#   def self.decode(token)
#     return nil unless token
#     decoded = JWT.decode(token, SECRET, true, { algorithm: 'HS256' })
#     HashWithIndifferentAccess.new(decoded[0])
#   rescue JWT::ExpiredSignature, JWT::DecodeError => e
#     Rails.logger.info "JWT decode failed: #{e.class} #{e.message}"
#     nil
#   end
# end