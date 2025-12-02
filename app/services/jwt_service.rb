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
