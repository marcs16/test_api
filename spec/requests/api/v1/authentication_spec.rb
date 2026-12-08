require "swagger_helper"

RSpec.describe "Authentication API", type: :request, openapi_spec: "v1/swagger.yaml" do
  path "/api/v1/authenticate" do
    post "Authenticates a user" do
      tags "Authentication"
      consumes "application/json"
      produces "application/json"

      parameter name: :credentials,
                in: :body,
                schema: { "$ref" => "#/components/schemas/authentication_request" }

      response "201", "user authenticated" do
        schema "$ref" => "#/components/schemas/authentication_response"

        let(:credentials) do
          {
            user: {
              email: "test@test.com",
              password: "12345678"
            }
          }
        end

        run_test! do |response|
          expect(JSON.parse(response.body)).to eq("token" => "123")
        end
      end

      response "422", "email is missing" do
        schema "$ref" => "#/components/schemas/authentication_error"

        let(:credentials) do
          {
            user: {
              password: "12345678"
            }
          }
        end

        run_test! do |response|
          expect(JSON.parse(response.body)["errors"]).to include(
            "param is missing or the value is empty: email"
          )
        end
      end

      response "422", "password is missing" do
        schema "$ref" => "#/components/schemas/authentication_error"

        let(:credentials) do
          {
            user: {
              email: "test@test.com"
            }
          }
        end

        run_test! do |response|
          expect(JSON.parse(response.body)["errors"]).to include(
            "param is missing or the value is empty: password"
          )
        end
      end
    end
  end
end
