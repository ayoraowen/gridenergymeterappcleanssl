# class TursoClient
#   include HTTParty
#   base_uri ENV.fetch("TURSO_DATABASE_URL")  # DB URL

#   def self.run(sql, args = [])
#     auth = ENV.fetch("TURSO_AUTH_TOKEN")

#     # Build args objects if provided
#     arguments = args.map do |val|
#       { type: "text", value: val.to_s }
#     end

#     body = {
#       requests: [
#         {
#           type: "execute",
#           stmt: {
#             sql: sql,
#             args: arguments
#           }
#         },
#         {
#           type: "close"
#         }
#       ]
#     }.to_json

#     response = post(
#       "/v2/pipeline",
#       headers: {
#         "Authorization" => "Bearer #{auth}",
#         "Content-Type" => "application/json"
#       },
#       body: body
#     )

#     JSON.parse(response.body)
#   rescue JSON::ParserError => e
#     Rails.logger.error "Turso HTTP API parse error: #{e.message} – body: #{response.body}"
#     {}
#   end
# end