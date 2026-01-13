require "helper"

module Mollie
  class UnmatchedCreditTransferTest < Test::Unit::TestCase
    GET_UNMATCHED_CREDIT_TRANSFER = read_fixture("unmatched_credit_transfers/get.json")
    LIST_UNMATCHED_CREDIT_TRANSFERS = read_fixture("unmatched_credit_transfers/list.json")
    MATCH_RESPONSE = read_fixture("unmatched_credit_transfers/match.json")
    RETURN_RESPONSE = read_fixture("unmatched_credit_transfers/return.json")

    def test_status_open?
      assert UnmatchedCreditTransfer.new(status: "open").open?
      assert_false UnmatchedCreditTransfer.new(status: "matched").open?
    end

    def test_status_matched?
      assert UnmatchedCreditTransfer.new(status: "matched").matched?
      assert_false UnmatchedCreditTransfer.new(status: "open").matched?
    end

    def test_status_returned?
      assert UnmatchedCreditTransfer.new(status: "returned").returned?
      assert_false UnmatchedCreditTransfer.new(status: "open").returned?
    end

    def test_status_expired?
      assert UnmatchedCreditTransfer.new(status: "expired").expired?
      assert_false UnmatchedCreditTransfer.new(status: "open").expired?
    end

    def test_get_unmatched_credit_transfer
      stub_request(:get, "https://api.mollie.com/v2/unmatched-credit-transfers/uct_abcDEFghij123456789")
        .to_return(status: 200, body: GET_UNMATCHED_CREDIT_TRANSFER, headers: {})

      uct = UnmatchedCreditTransfer.get("uct_abcDEFghij123456789")

      assert_equal "uct_abcDEFghij123456789", uct.id
      assert_equal "pfl_abcDEFghi", uct.profile_id
      assert_equal 120.00, uct.amount.value
      assert_equal "EUR", uct.amount.currency
      assert_equal "open", uct.status
      assert uct.open?

      # Source
      assert_equal "iban", uct.source.format
      assert_equal "Dhr J Doe", uct.source.account_holder_name
      assert_equal "NL12ABCD1234567890", uct.source.iban
      assert_equal "TESTNL2A", uct.source.bic

      # Remittance information
      assert_equal "transfer text field goes here", uct.remittance_information.unstructured
      assert_equal "RF0000000000", uct.remittance_information.references.creditor_reference
      assert_equal "ABC123", uct.remittance_information.references.end_to_end_id

      # Timestamps
      assert_equal Time.parse("2025-10-09T11:49:47.0Z"), uct.created_at
      assert_equal Time.parse("2025-09-26T14:13:00.0Z"), uct.expires_at
    end

    def test_list_unmatched_credit_transfers
      stub_request(:get, "https://api.mollie.com/v2/unmatched-credit-transfers")
        .to_return(status: 200, body: LIST_UNMATCHED_CREDIT_TRANSFERS, headers: {})

      ucts = UnmatchedCreditTransfer.all

      assert_equal 2, ucts.size
      assert_equal "uct_one", ucts[0].id
      assert_equal "uct_two", ucts[1].id
      assert ucts[0].open?
      assert ucts[1].matched?
    end

    def test_match_unmatched_credit_transfer
      stub_request(:get, "https://api.mollie.com/v2/unmatched-credit-transfers/uct_abcDEFghij123456789")
        .to_return(status: 200, body: GET_UNMATCHED_CREDIT_TRANSFER, headers: {})

      stub_request(:post, "https://api.mollie.com/v2/unmatched-credit-transfers/uct_abcDEFghij123456789/match")
        .with(body: { paymentIds: ["tr_newPaYMentTOKENHere"] }.to_json)
        .to_return(status: 201, body: MATCH_RESPONSE, headers: {})

      uct = UnmatchedCreditTransfer.get("uct_abcDEFghij123456789")
      response = uct.match!(["tr_newPaYMentTOKENHere"])

      assert_equal "uct-act_xyz789", response["id"]
      assert_equal "settle", response["type"]
      assert_equal "pending", response["status"]
    end

    def test_return_unmatched_credit_transfer
      stub_request(:get, "https://api.mollie.com/v2/unmatched-credit-transfers/uct_abcDEFghij123456789")
        .to_return(status: 200, body: GET_UNMATCHED_CREDIT_TRANSFER, headers: {})

      stub_request(:post, "https://api.mollie.com/v2/unmatched-credit-transfers/uct_abcDEFghij123456789/return")
        .with(body: {}.to_json)
        .to_return(status: 201, body: RETURN_RESPONSE, headers: {})

      uct = UnmatchedCreditTransfer.get("uct_abcDEFghij123456789")
      response = uct.return!

      assert_equal "uct-act_xyz789", response["id"]
      assert_equal "return", response["type"]
      assert_equal "pending", response["status"]
    end
  end
end
