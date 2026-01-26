require "helper"

module Mollie
  class WebhookTest < Test::Unit::TestCase
    CREATE_WEBHOOK = read_fixture("webhooks/create.json")
    GET_WEBHOOK = read_fixture("webhooks/get.json")
    UPDATE_WEBHOOK = read_fixture("webhooks/update.json")
    LIST_WEBHOOKS = read_fixture("webhooks/list.json")

    def test_create_webhook
      minified_body = JSON.parse(CREATE_WEBHOOK).to_json
      stub_request(:post, "https://api.mollie.com/v2/webhooks")
        .with(body: minified_body)
        .to_return(status: 201, body: GET_WEBHOOK, headers: {})

      webhook = Webhook.create(
        name: "Payment webhook",
        url: "https://webshop.example.org/webhooks/payments",
        event_types: [
          "payment.paid",
          "payment.failed",
          "payment.canceled"
        ]
      )

      assert_kind_of Webhook, webhook
      assert_equal "hook_7UhSN1zuXS", webhook.id
    end

    def test_get_webhook
      stub_request(:get, "https://api.mollie.com/v2/webhooks/hook_7UhSN1zuXS")
        .to_return(status: 200, body: GET_WEBHOOK, headers: {})

      webhook = Webhook.get("hook_7UhSN1zuXS")

      assert_equal "hook_7UhSN1zuXS", webhook.id
      assert_equal "Payment webhook", webhook.name
      assert_equal "https://webshop.example.org/webhooks/payments", webhook.url
      assert_equal ["payment.paid", "payment.failed", "payment.canceled"], webhook.event_types
      assert_equal Time.parse("2024-01-15T10:30:00+00:00"), webhook.created_at
    end

    def test_update_webhook
      minified_body = JSON.parse(UPDATE_WEBHOOK).to_json
      stub_request(:patch, 'https://api.mollie.com/v2/webhooks/hook_7UhSN1zuXS')
        .with(body: minified_body)
        .to_return(status: 200, body: GET_WEBHOOK, headers: {})

      webhook = Webhook.update("hook_7UhSN1zuXS", JSON.parse(UPDATE_WEBHOOK))

      assert_kind_of Webhook, webhook
      assert_equal "hook_7UhSN1zuXS", webhook.id
    end

    def test_delete_webhook
      stub_request(:delete, 'https://api.mollie.com/v2/webhooks/hook_7UhSN1zuXS')
        .to_return(status: 204, body: GET_WEBHOOK, headers: {})

      webhook = Webhook.delete("hook_7UhSN1zuXS")
      assert_nil webhook
    end

    def test_list_webhooks
      stub_request(:get, "https://api.mollie.com/v2/webhooks")
        .to_return(status: 200, body: LIST_WEBHOOKS, headers: {})

      webhooks = Webhook.all
      assert_equal 3, webhooks.size
      assert_equal "hook_one", webhooks[0].id
      assert_equal "hook_two", webhooks[1].id
      assert_equal "hook_three", webhooks[2].id
    end

    def test_test_webhook
      stub_request(:get, "https://api.mollie.com/v2/webhooks/hook_7UhSN1zuXS")
        .to_return(status: 200, body: GET_WEBHOOK, headers: {})

      stub_request(:post, "https://api.mollie.com/v2/webhooks/hook_7UhSN1zuXS/test")
        .to_return(status: 200, body: %({}), headers: {})

      webhook = Webhook.get("hook_7UhSN1zuXS")
      result = webhook.test!

      assert_equal({}, result)
    end
  end
end
